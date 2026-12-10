import day/day8
import gleam/int
import gleam/io

pub fn main() -> Nil {
  case day8.run() {
    Ok(res) -> res |> int.to_string |> io.println
    Error(e) -> io.println(e)
  }
}
