import utils/union_find
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import utils/parsing

pub fn run() -> Result(Int, String) {
  use nodes_string <- result.try(parsing.read_file_lines("priv/day8.txt"))

  use nodes_list <- result.try(
    nodes_string
    |> list.map(fn(line) {
      string.split(line, ",") |> list.map(int.parse) |> result.all
    })
    |> result.all
    |> result.replace_error("found unparsable number"),
  )
  use nodes <- result.try(
    nodes_list
    |> list.map(as_triple)
    |> result.all,
  )

  list.combination_pairs(nodes)
  |> list.sort(fn(pair1, pair2) {
    float.compare(distance(pair1.0, pair1.1), distance(pair2.0, pair2.1))
  })
  |> list.index_map(fn(val, idx) {idx})
  |> list.map(string.inspect)
  |> list.each(io.println)
  Ok(0)
}

fn as_triple(input: List(Int)) -> Result(#(Int, Int, Int), String) {
  case input {
    [x, y, z] -> Ok(#(x, y, z))
    _ -> Error(string.inspect(input) <> " is not a triple")
  }
}

fn distance(n: #(Int, Int, Int), m: #(Int, Int, Int)) -> Float {
  let assert Ok(d) =
    [
      int.to_float(n.0 - m.0) |> square,
      int.to_float(n.1 - m.1) |> square,
      int.to_float(n.2 - m.2) |> square,
    ]
    |> float.sum
    |> float.square_root

  d
}

fn square(x: Float) -> Float {
  x *. x
}
