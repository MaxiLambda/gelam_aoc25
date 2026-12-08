import gleam/list
import gleam/pair
import gleam/result
import gleam/set.{type Set}
import gleam/string
import utils/parsing

pub fn run() -> Result(Int, String) {
  use lines <- result.try(parsing.read_file_lines("priv/day7.txt"))

  let assert [first_line, .._] = lines

  use initial_ray_x <- result.try({
    string.split(first_line, "")
    |> list.index_map(pair.new)
    |> list.key_filter("S")
    |> list.first
    |> result.replace_error("no strating point in input")
  })

  let splitter_x_locations =
    lines
    |> list.map(fn(line) {
      string.split(line, "")
      |> list.index_map(fn(val, idx_x) { #(val, idx_x) })
      |> list.key_filter("^")
      |> set.from_list
    })

  task1(splitter_x_locations, initial_ray_x) |> Ok
}

fn task1(splitter_x_locations: List(Set(Int)), initial_ray_x: Int) -> Int {
  splitter_x_locations
  |> list.fold(#(0, set.from_list([initial_ray_x])), next_row)
  |> pair.first
}

fn next_row(
  current: #(Int, Set(Int)),
  splitter_x_locations: Set(Int),
) -> #(Int, Set(Int)) {
  let new_split_locations = set.intersection(current.1, splitter_x_locations)

  let new_ray_locations =
    new_split_locations
    |> set.to_list
    |> list.flat_map(fn(val) { [val - 1, val + 1] })
    |> set.from_list

  let unchanged_ray_locations = set.difference(current.1, splitter_x_locations)

  #(
    current.0 + set.size(new_split_locations),
    set.union(new_ray_locations, unchanged_ray_locations),
  )
}
