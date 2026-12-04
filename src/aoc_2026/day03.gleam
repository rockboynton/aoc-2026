import aoc_2026
import gleam/dict.{type Dict}
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub fn main() {
  aoc_2026.run(3, part1, part2)
}

/// Count the squares that have their sides along the rows and columns. Such
/// a square always has a horizontal edge, so only pairs of trees in the same
/// row can start one.
pub fn part1(input: String) -> Int {
  let rows = parse(input)

  use total, row, cols <- dict.fold(rows, 0)
  let same_row =
    cols
    |> set.to_list
    |> list.map(fn(col) { Coord(row:, col:) })
    |> list.combination_pairs

  total + count_squares(rows, same_row)
}

/// Count the squares at any rotation. Every pair of trees can start one.
pub fn part2(input: String) -> Int {
  let rows = parse(input)

  count_squares(rows, list.combination_pairs(trees(rows)))
}

/// The trees in a map: each row number maps to the columns that hold a tree.
type Rows =
  Dict(Int, Set(Int))

/// A position on the map.
type Coord {
  Coord(row: Int, col: Int)
}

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

/// Every tree in the map.
fn trees(rows: Rows) -> List(Coord) {
  use all, row, cols <- dict.fold(rows, [])
  use all, col <- set.fold(cols, all)
  [Coord(row:, col:), ..all]
}

/// Whether there is a tree at this position.
fn has_tree(in rows: Rows, at coord: Coord) -> Bool {
  dict.get(rows, coord.row)
  |> result.map(set.contains(_, coord.col))
  |> result.unwrap(False)
}

/// Count the squares that stand on one of the given pairs of trees.
///
/// A square has four edges, and exactly one of them points right and not up.
/// Count a square only from that edge: orient each pair, then turn the edge a
/// quarter turn and check that both other corners are trees.
fn count_squares(rows: Rows, pairs: List(#(Coord, Coord))) -> Int {
  pairs
  |> list.filter_map(point_right)
  |> list.count(where: completes_square(rows, _))
}

/// Order a pair of trees so that the edge between them points right and not
/// up. Return an error if the edge is vertical, because that edge is never
/// the one that a square is counted from.
fn point_right(pair: #(Coord, Coord)) -> Result(#(Coord, Coord), Nil) {
  let #(a, b) = pair
  let rows_down = b.row - a.row
  let cols_right = b.col - a.col

  case cols_right > 0 && rows_down >= 0, cols_right < 0 && rows_down <= 0 {
    True, _ -> Ok(#(a, b))
    _, True -> Ok(#(b, a))
    _, _ -> Error(Nil)
  }
}

/// Whether a square stands on the edge from `from` to `to`. The other two
/// corners are the edge corners moved by the edge turned a quarter turn.
fn completes_square(rows: Rows, edge: #(Coord, Coord)) -> Bool {
  let #(from, to) = edge
  let rows_down = to.row - from.row
  let cols_right = to.col - from.col
  let turn = Coord(row: cols_right, col: -rows_down)

  has_tree(rows, Coord(row: from.row + turn.row, col: from.col + turn.col))
  && has_tree(rows, Coord(row: to.row + turn.row, col: to.col + turn.col))
}
