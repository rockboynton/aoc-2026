import aoc_2026
import gleam/dict
import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/string

pub fn main() {
  aoc_2026.run(4, part1, part2)
}

/// Add up the fewest instructions that the printer needs for each barcode.
pub fn part1(input: String) -> Int {
  input
  |> parse
  |> list.map(fewest_instructions)
  |> int.sum
}

/// The lines are one long barcode that a newline cut apart. Join them and find
/// the fewest instructions for the whole.
pub fn part2(input: String) -> Int {
  input
  |> parse
  |> list.flatten
  |> fewest_instructions
}

/// One color for each position in a barcode. `?` marks an unreadable color.
type Barcode =
  List(String)

fn parse(input: String) -> List(Barcode) {
  input
  |> string.trim
  |> string.split(on: "\n")
  |> list.map(string.to_graphemes)
}

/// The shortest instruction list that the printer can repeat into the barcode.
/// The full length always works, so the search always ends.
fn fewest_instructions(barcode: Barcode) -> Int {
  let known =
    barcode
    |> list.index_map(fn(color, position) { #(position, color) })
    |> list.filter(fn(entry) { pair.second(entry) != "?" })

  first_fit(known, from: 1)
}

fn first_fit(known: List(#(Int, String)), from length: Int) -> Int {
  case repeats_into(known, length) {
    True -> length
    False -> first_fit(known, from: length + 1)
  }
}

/// Whether a list of this many instructions can print the barcode. Each known
/// color needs the instruction at its position modulo the length. That fails
/// when one instruction would have to be two different colors.
fn repeats_into(known: List(#(Int, String)), length: Int) -> Bool {
  known
  |> list.try_fold(dict.new(), fn(needs, entry) {
    let #(position, color) = entry
    let instruction = position % length
    case dict.get(needs, instruction) {
      Ok(other) if other != color -> Error(Nil)
      _ -> Ok(dict.insert(needs, instruction, color))
    }
  })
  |> result.is_ok
}
