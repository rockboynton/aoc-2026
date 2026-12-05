import aoc_2026
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub fn main() {
  aoc_2026.run(5, part1, part2)
}

type Button {
  Oct
  Bksp
  Div(Int)
  Mul(Int)
  Replace(from: Int, to: Int)
  Append(Int)
}

fn mk_button(str) -> Result(Button, Nil) {
  let str = str |> string.remove_prefix("[") |> string.remove_suffix("]")
  case str {
    "oct" -> Ok(Oct)
    "bksp" -> Ok(Bksp)
    "/" <> number -> int.parse(number) |> result.map(Div)
    "*" <> number -> int.parse(number) |> result.map(Mul)
    str -> {
      case string.split_once(str, "->") {
        Ok(#(from, to)) -> {
          use from <- result.try(int.parse(from))
          use to <- result.try(int.parse(to))
          Ok(Replace(from, to))
        }
        Error(Nil) -> int.parse(str) |> result.map(Append)
      }
    }
  }
}

pub fn part1(input: String) -> Int {
  input
  |> parse
  |> result.lazy_unwrap(or: fn() { panic })
  |> sequence_list
  |> list.map(press_buttons)
  |> list.unique
  |> int.sum
}

pub fn part2(input: String) -> Int {
  input
  |> parse
  |> result.lazy_unwrap(or: fn() { panic })
  
}

fn parse(input: String) -> Result(List(Button), Nil) {
  input
  |> string.trim
  |> string.split(on: " ")
  |> list.map(mk_button)
  |> result.all
}

fn sequence_list(button_list: List(Button)) -> List(List(Button)) {
  [1, 2, 3]
  |> list.flat_map(sequences_of_len(_, button_list))
}

fn sequences_of_len(n: Int, button_list: List(Button)) -> List(List(Button)) {
  case n {
    0 -> [[]]
    n -> {
      let shorter = sequences_of_len(n - 1, button_list)
      use button <- list.flat_map(button_list)
      use inner <- list.map(shorter)
      [button, ..inner]
    }
  }
}

fn press_buttons(button_list: List(Button)) -> Int {
  button_list
  |> list.fold(0, press_button)
}

fn press_button(start: Int, button: Button) -> Int {
  case button {
    Oct -> int.to_base8(start) |> parse_digits
    Bksp -> start / 10
    Div(operand) -> start / operand
    Mul(operand) -> start * operand
    Replace(from:, to:) -> {
      let start = int.to_string(start)
      let from = int.to_string(from)
      let to = int.to_string(to)

      start
      |> string.replace(from, to)
      |> parse_digits
    }
    // only works for single digit appends
    Append(num) -> start * 10 + num
  }
}

fn parse_digits(s) -> Int {
  let assert Ok(num) = int.parse(s)
  num
}
