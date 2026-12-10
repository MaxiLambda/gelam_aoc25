import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/order.{type Order}
import gleam/result
import gleam/string
import gleamy/leftist_heap.{type Heap}
import utils/parsing
import utils/union_find.{type UnionFind}

pub fn run() -> Result(Int, String) {
  use nodes_string <- result.try(parsing.read_file_lines(
    "priv/day8.txt",
  ))
  // 10 for example, 1000 for real
  // let connections = 1000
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
  task2(nodes)
}

// fn task1(
//   nodes: List(#(Int, Int, Int)),
//   connections: Int,
// ) -> Result(Int, String) {
//   let union_find = union_find.from_list(nodes)

//   let heap =
//     list.combination_pairs(nodes)
//     |> to_heap(compare_pait_tuples_distances)

//   use unions <- result.map(loop(connections, 0, union_find, heap))

//   union_find.roots(unions)
//   |> dict.values
//   |> list.sort(fn(a, b) { int.compare(a, b) |> order.negate })
//   |> list.take(3)
//   |> int.product
// }

// fn loop(
//   limit: Int,
//   counter: Int,
//   union_find: UnionFind(#(Int, Int, Int)),
//   heap: Heap(#(#(Int, Int, Int), #(Int, Int, Int))),
// ) -> Result(UnionFind(#(Int, Int, Int)), String) {
//   case limit == counter {
//     True -> Ok(union_find)
//     False -> {
//       use #(#(p1, p2), new_heap) <- result.try(
//         leftist_heap.delete_min(heap)
//         |> result.replace_error("unable to take element from heap"),
//       )
//       use #(union_find1, equals) <- result.try(
//         union_find.equals(union_find, p1, p2)
//         |> result.replace_error("error while comparing points"),
//       )
//       case equals {
//         True -> loop(limit, counter + 1, union_find1, new_heap)
//         False ->
//           loop(
//             limit,
//             counter + 1,
//             union_find.merge(union_find1, p1, p2),
//             new_heap,
//           )
//       }
//     }
//   }
// }

fn task2(nodes: List(#(Int, Int, Int))) -> Result(Int, String) {
  let union_find = union_find.from_list(nodes)

  let heap =
    list.combination_pairs(nodes)
    |> to_heap(compare_pait_tuples_distances)

  use #(x1, x2) <- result.map(loop2(union_find, heap))
  x1 * x2
}

fn loop2(
  union_find: UnionFind(#(Int, Int, Int)),
  heap: Heap(#(#(Int, Int, Int), #(Int, Int, Int))),
) -> Result(#(Int, Int), String) {
  use #(#(p1, p2), new_heap) <- result.try(
    leftist_heap.delete_min(heap)
    |> result.replace_error("unable to take element from heap"),
  )
  use #(new_union_find, equals) <- result.try(
    union_find.equals(union_find, p1, p2)
    |> result.replace_error("error while comparing points"),
  )

  case equals {
    True -> loop2(new_union_find, new_heap)
    False -> {
      let new_new_union_find = union_find.merge(new_union_find, p1, p2)
      case union_find.roots(new_new_union_find) |> dict.size {
        1 -> #(p1.0, p2.0) |> Ok
        _ -> loop2(new_new_union_find, new_heap)
      }
    }
  }
}

fn as_triple(input: List(Int)) -> Result(#(Int, Int, Int), String) {
  case input {
    [x, y, z] -> Ok(#(x, y, z))
    _ -> Error(string.inspect(input) <> " is not a triple")
  }
}

fn compare_pait_tuples_distances(
  pair1: #(#(Int, Int, Int), #(Int, Int, Int)),
  pair2: #(#(Int, Int, Int), #(Int, Int, Int)),
) -> Order {
  float.compare(distance(pair1.0, pair1.1), distance(pair2.0, pair2.1))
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

fn to_heap(values: List(val), compare: fn(val, val) -> Order) -> Heap(val) {
  values
  |> list.fold(leftist_heap.new(compare), leftist_heap.insert)
}
