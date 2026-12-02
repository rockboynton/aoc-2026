import aoc_2026
import gleam/int
import gleam/list
import gleam/pair
import gleam/string

pub fn main() {
  aoc_2026.run(2, part1, part2)
}

pub fn part1(input: String) -> Int {
  input
  |> parse
  |> total_distance
}

pub fn part2(input: String) -> Int {
  input
  |> parse
  |> list.sort(by: farthest_first)
  |> total_distance
}

fn farthest_first(a, b) {
  int.compare(rank(a), rank(b))
}

fn parse(input) {
  input
  |> string.trim
  |> string.to_graphemes
  |> list.map(index)
}

fn total_distance(targets) {
  targets
  |> list.fold(#(0, 0), travel)
  |> pair.second
}

fn travel(state, target) {
  let #(position, total) = state
  #(target, total + distance(from: position, to: target))
}

// Visit order: r, v, b, g, y, o.
fn rank(index) {
  { 6 - index } % 6
}

fn index(color) {
  case color {
    "r" -> 0
    "o" -> 1
    "y" -> 2
    "g" -> 3
    "b" -> 4
    "v" -> 5
    _ -> panic as { "unknown waypoint color: " <> color }
  }
}

fn distance(from start, to end) {
  { end - start + 5 } % 6 + 1
}
