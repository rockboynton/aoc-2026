import aoc_2026
import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/pair
import gleam/string

pub fn main() {
  aoc_2026.run(1, part1, part2)
}

pub fn part1(input: String) -> Int {
  product_of_top3(input, by: fn(a, b) { int.compare(b.1, a.1) })
}

pub fn part2(input: String) -> Int {
  product_of_top3(input, by: fn(a, b) { int.compare(a.1, b.1) })
}

// Count each ID, sort the counts with `compare`, and multiply the first 3 IDs.
fn product_of_top3(input, by compare) -> Int {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(parse_id)
  |> list.fold(dict.new(), count_id)
  |> dict.to_list
  |> list.sort(by: compare)
  |> list.take(3)
  |> list.map(pair.first)
  |> int.product
}

fn parse_id(line) {
  let assert Ok(id) = int.parse(line)
  id
}

fn count_id(counts, id) {
  dict.upsert(counts, id, increment)
}

fn increment(n) {
  option.unwrap(n, 0) + 1
}
