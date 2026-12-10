import gleam/dict.{type Dict}
import gleam/list
import gleam/pair
import gleam/result

pub opaque type UnionFind(member) {
  UnionFind(members: Dict(member, #(member, Int)))
}

pub fn new() -> UnionFind(member) {
  UnionFind(dict.new())
}

pub fn from_list(members: List(member)) -> UnionFind(member) {
  list.fold(members, new(), add)
}

pub fn add(union_find: UnionFind(member), value: member) -> UnionFind(member) {
  case dict.has_key(union_find.members, value) {
    True -> union_find
    False -> union_find.members |> dict.insert(value, #(value, 1)) |> UnionFind
  }
}

pub fn merge(
  union_find: UnionFind(member),
  value1: member,
  value2: member,
) -> UnionFind(member) {
  let assert Ok(#(union_find1, root1)) = {
    union_find
    |> add(value1)
    |> add(value2)
    |> find(value1)
  }

  let assert Ok(#(union_find2, root2)) = {
    union_find1 |> find(value2)
  }

  case root1.0 == root2.0 {
    // same root -> no merging needed
    True -> union_find2
    False -> {
      case root1.1 < root2.1 {
        // value2 will be the parent of value1
        True -> set_parent(union_find2, root1, root2)
        // value1 will be the parent of value2
        False -> set_parent(union_find2, root2, root1)
      }
    }
  }
}

fn set_parent(
  union_find: UnionFind(member),
  node: #(member, Int),
  parent: #(member, Int),
) -> UnionFind(member) {
  union_find.members
  |> dict.insert(node.0, #(parent.0, node.1))
  |> dict.insert(parent.0, #(parent.0, node.1 + parent.1))
  |> UnionFind
}

fn find(
  union_find: UnionFind(member),
  value: member,
) -> Result(#(UnionFind(member), #(member, Int)), Nil) {
  find_rec(union_find.members, value)
  |> result.map(fn(res) { #(UnionFind(res.0), res.1) })
}

fn find_rec(
  members: Dict(member, #(member, Int)),
  value: member,
) -> Result(#(Dict(member, #(member, Int)), #(member, Int)), Nil) {
  use parent <- result.try(dict.get(members, value))

  case value == parent.0 {
    // value is the same as parent -> found root
    True -> Ok(#(members, parent))
    False -> {
      use parent_parent <- result.try(dict.get(members, parent.0))
      case parent.0 == parent_parent.0 {
        // parent is the root
        True -> Ok(#(members, parent_parent))
        // parent is not root -> set parent to parent_parent
        False ->
          members
          |> dict.insert(value, parent_parent)
          |> find_rec(parent_parent.0)
      }
    }
  }
}

pub fn equals(
  union_find: UnionFind(member),
  value1: member,
  value2: member,
) -> Result(#(UnionFind(member), Bool), Nil) {
  use #(union_find1, root1) <- result.try(find(union_find, value1))
  use #(union_find2, root2) <- result.map(find(union_find1, value2))

  #(union_find2, root1.0 == root2.0)
}

pub fn roots(union_find: UnionFind(member)) -> Dict(member, Int) {
  union_find.members
  |> dict.filter(fn(k, v) { k == v.0 })
  |> dict.values
  |> dict.from_list
}

pub fn sets(union_find: UnionFind(member)) -> Dict(member, List(member)) {
  union_find.members
  |> dict.to_list
  |> list.map(fn(val) { #(val.0, val.1.0) })
  |> list.group(pair.second)
  |> dict.map_values(fn(_, group) { list.map(group, pair.first) })
}
