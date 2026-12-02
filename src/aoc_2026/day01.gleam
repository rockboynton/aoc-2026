import aoc_2026
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/string

pub fn main() {
  aoc_2026.run(1, part1, part2)
}

pub fn part1(input: String) -> Int {
  // identify the 3 most common IDs from the input list, multiply them
  let assert Ok(container_ids) =
    input
    |> string.trim
    |> string.split(on: "\n")
    |> list.try_map(int.parse)

  // construct a map of ID to count
  let counts =
    list.fold(container_ids, dict.new(), fn(acc, id) {
      dict.upsert(acc, id, fn(n) {
        case n {
          Some(n) -> n + 1
          None -> 1
        }
      })
    })

  // find the 3 IDs with the highest counts, and multiply them
  counts
  |> dict.to_list
  |> list.sort(by: fn(a, b) { int.compare(b.1, a.1) })
  |> list.take(3)
  |> list.map(fn(entry) { entry.0 })
  |> int.product
}

pub fn part2(input: String) -> Int {
  let _ = input
  todo as "day 1 part 2"
}
