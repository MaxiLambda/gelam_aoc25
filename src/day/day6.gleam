import gleam/int
import gleam/io
import gleam/list
import gleam/regexp
import gleam/result
import gleam/string
import utils/parsing
import utils/regex_help

pub fn run() -> Result(Int, String) {
  use input <- result.try(parsing.read_file_lines("priv/day6.txt"))

  use operators <- result.try({
    input
    |> list.first
    |> result.replace_error("no operators found")
    |> result.try(fn(line) {
      line
      |> string.trim
      |> regexp.split(regex_help.spaces_regex(), _)
      |> list.map(parse_operation)
      |> result.all
    })
  })

  use numbers <- result.map({
    input
    |> list.drop(1)
    |> list.map(string.split(_, ""))
    |> list.transpose
    |> list.map(string.concat)
    |> list.map(string.trim)
    |> list.chunk(string.is_empty)
    |> list.filter(fn(l) { l != [""] })
    |> list.map(fn(numbers) {
      numbers
      |> list.map(int.parse)
      |> result.all
    })
    |> result.all
    |> result.replace_error("unbale to parse a number")
  })

  task1(operators, numbers)
}

fn task1(
  operators: List(fn(List(Int)) -> Int),
  list_of_numbers: List(List(Int)),
) -> Int {
  list.map2(operators, list_of_numbers, fn(operator, numbers) {
    operator(numbers)
  })
  |> int.sum
}

fn parse_operation(input: String) -> Result(fn(List(Int)) -> Int, String) {
  case input {
    "+" -> Ok(int.sum)
    "*" -> Ok(int.product)
    _ -> Error("Invalid operation given: " <> input)
  }
}
