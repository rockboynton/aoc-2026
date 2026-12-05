import aoc_2026
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub fn main() {
  aoc_2026.run(5, part1, part2)
}

/// The screen shows at most four digits, so a value of 10,000 or more is too big.
const screen_limit = 10_000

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

/// The screen shows at most four digits, so there are only 10,000 values.
/// Search over values, not over sequences of presses.
pub fn part2(input: String) -> Int {
  input
  |> parse
  |> result.lazy_unwrap(or: fn() { panic })
  |> reachable(seen: set.new(), frontier: [0])
  |> set.to_list
  |> int.sum
}

/// Every value reachable from the frontier. Each round presses every button on
/// every new value, and keeps only the values that nothing reached before.
fn reachable(
  buttons: List(Button),
  seen seen: Set(Int),
  frontier frontier: List(Int),
) -> Set(Int) {
  case frontier {
    [] -> seen
    _ -> {
      let new =
        frontier
        |> list.flat_map(press_all(buttons, _))
        |> set.from_list
        |> set.difference(seen)

      reachable(buttons, set.union(seen, new), set.to_list(new))
    }
  }
}

/// The value that each button gives when it is pressed on its own.
fn press_all(buttons: List(Button), value: Int) -> List(Int) {
  list.map(buttons, press_within_limit(value, _))
}

/// Press a button. If the value would grow past four digits, nothing happens.
fn press_within_limit(value: Int, button: Button) -> Int {
  case press_button(value, button) {
    pressed if pressed >= screen_limit -> value
    pressed -> pressed
  }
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
