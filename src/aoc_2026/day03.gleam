import aoc_2026
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub fn main() {
  aoc_2026.run(3, part1, part2)
}

pub fn part1(input: String) -> Int {
  input
  |> parse
  |> count_squares
}

pub fn part2(_input: String) -> Int {
  todo as "day 3 part 2"
}

/// The trees in a map: each row number maps to the columns that hold a tree.
type Rows =
  Dict(Int, Set(Int))

fn parse(input: String) -> Rows {
  input
  |> string.trim
  |> string.split(on: "\n")
  |> list.index_fold(dict.new(), fn(rows, line, row) {
    dict.insert(rows, row, tree_columns(line))
  })
}

/// The columns that hold a tree in one line of the map.
fn tree_columns(line: String) -> Set(Int) {
  line
  |> string.to_graphemes
  |> list.index_fold(set.new(), fn(cols, char, col) {
    case char {
      "#" -> set.insert(cols, col)
      _ -> cols
    }
  })
}

/// Count the squares in the map by treating each tree as a top-left corner:
///
///   for each tree at (r, c), for each tree to its right in row r at column c2:
///     let d = c2 - c
///     a square exists if row r + d has trees at both c and c2
///
/// Each square has exactly one top-left corner, so none is counted twice.
fn count_squares(rows: Rows) -> Int {
  dict.fold(rows, 0, fn(total, row, cols) {
    total + count_in_row(in: rows, at: row, cols:)
  })
}

/// Count the squares whose top edge lies in this row.
fn count_in_row(in rows: Rows, at row: Int, cols cols: Set(Int)) -> Int {
  cols
  |> set.to_list
  |> list.sort(by: int.compare)
  |> list.combination_pairs
  |> list.count(where: is_square(rows, row, _))
}

/// An edge is a (left, right) pair of trees in the same row, left < right.
fn is_square(rows: Rows, row: Int, edge: #(Int, Int)) -> Bool {
  let #(left, right) = edge
  has_both(in: rows, at: row + right - left, left:, right:)
}

/// Whether the given row has trees at both columns.
fn has_both(
  in rows: Rows,
  at row: Int,
  left left: Int,
  right right: Int,
) -> Bool {
  let cols =
    dict.get(rows, row)
    |> result.unwrap(set.new())

  set.contains(cols, left) && set.contains(cols, right)
}
