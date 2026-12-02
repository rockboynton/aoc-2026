import gleam/int
import gleam/io
import gleam/string
import simplifile

pub fn run(
  day: Int,
  part1: fn(String) -> Int,
  part2: fn(String) -> Int,
) -> Nil {
  let name = "day" <> string.pad_start(int.to_string(day), 2, "0")
  let assert Ok(input) = simplifile.read("input/" <> name <> ".txt")
  io.println(name <> " part1: " <> int.to_string(part1(input)))
  // io.println(name <> " part2: " <> int.to_string(part2(input)))
}
