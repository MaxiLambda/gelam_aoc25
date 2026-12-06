import gleam/int
import gleam/list
import gleam/result
import gleam/string
import utils/parsing

pub fn run() -> Result(Int, String) {
  use lines <- result.try(parsing.read_file_lines("priv/day5.txt"))

  let #(ranges_strings, _) = list.split_while(lines, string.contains(_, "-"))

  use ranges <- result.try(
    ranges_strings |> list.map(parse_range) |> result.all,
  )

  ranges
  //sort by starting points
  |> list.sort(fn(r1, r2) { int.compare(r1.0, r2.0) })
  |> list.fold([], fn(acc: List(#(Int, Int)), val) {
    case acc {
      [] -> [val]
      //if val.0 <= r.1 then the ranges overlap
      [r, ..rs] ->
        case val.0 <= r.1 {
          True -> [#(r.0, int.max(r.1, val.1)), ..rs]
          False -> [val, r, ..rs]
        }
    }
  })
  |> list.map(fn(r) { r.1 - r.0 + 1 })
  |> list.reduce(int.add)
  |> result.replace_error("no ranges found")
}

fn parse_range(line: String) -> Result(#(Int, Int), String) {
  use #(start, end) <- result.try(
    string.split_once(line, "-")
    |> result.replace_error("'" <> line <> "' is not a range"),
  )
  use s <- result.try(
    int.parse(start)
    |> result.replace_error("unable to parse " <> start <> " into an int"),
  )
  use e <- result.map(
    int.parse(end)
    |> result.replace_error("unable to parse " <> end <> " into an int"),
  )
  #(s, e)
}
