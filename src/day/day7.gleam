import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/set.{type Set}
import gleam/string
import utils/parsing

pub fn run() -> Result(Int, String) {
  use lines <- result.try(parsing.read_file_lines("priv/day7.txt"))

  let assert [first_line, ..] = lines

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

  task2(splitter_x_locations, initial_ray_x) |> Ok
}

// fn task1(splitter_x_locations: List(Set(Int)), initial_ray_x: Int) -> Int {
//   splitter_x_locations
//   |> list.fold(#(0, set.from_list([initial_ray_x])), next_row)
//   |> pair.first
// }

fn task2(splitter_x_locations: List(Set(Int)), initial_ray_x: Int) -> Int {
  splitter_x_locations
  |> list.fold(dict.from_list([#(initial_ray_x, 1)]), next_row2)
  |> dict.values
  |> int.sum
}

// fn next_row(
//   current: #(Int, Set(Int)),
//   splitter_x_locations: Set(Int),
// ) -> #(Int, Set(Int)) {
//   echo current.1

//   let new_split_locations = set.intersection(current.1, splitter_x_locations)

//   let new_ray_locations =
//     new_split_locations
//     |> set.to_list
//     |> list.flat_map(fn(val) { [val - 1, val + 1] })
//     |> set.from_list

//   let unchanged_ray_locations = set.difference(current.1, splitter_x_locations)

//   #(
//     current.0 + set.size(new_split_locations),
//     set.union(new_ray_locations, unchanged_ray_locations),
//   )
// }

fn next_row2(
  current: Dict(Int, Int),
  splitter_x_locations: Set(Int),
) -> Dict(Int, Int) {
  let current_rays =
    dict.keys(current)
    |> set.from_list

  let new_split_locations =
    current_rays
    |> set.intersection(splitter_x_locations)

  let new_ray_locations =
    new_split_locations
    |> set.to_list
    |> list.flat_map(fn(val) {
      let possibilities = get_or(current, val, 0)
      [#(val - 1, possibilities), #(val + 1, possibilities)]
    })
    |> list.group(pair.first)
    |> dict.map_values(fn(_, vals) { vals |> list.map(pair.second) |> int.sum })

  let unchanged_ray_locations =
    new_split_locations
    |> set.to_list
    |> dict.drop(current, _)

  dict.combine(new_ray_locations, unchanged_ray_locations, int.add)
}

fn get_or(lookup: Dict(k, v), key: k, default: v) -> v {
  dict.get(lookup, key) |> result.unwrap(default)
}
