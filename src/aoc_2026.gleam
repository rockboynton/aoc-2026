import aoc_2026/day01
import gleam/int
import gleam/io
import simplifile

pub fn main() {
  let assert Ok(input) = simplifile.read("input/day01.txt")
  io.println("day01 part1: " <> int.to_string(day01.part1(input)))
  io.println("day01 part2: " <> int.to_string(day01.part2(input)))
}
