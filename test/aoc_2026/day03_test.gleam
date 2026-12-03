import aoc_2026/day03

const example = ""

pub fn part1_one_square_test() {
  assert day03.part1(
      "#...#
.....
.....
.....
#...#",
    )
    == 1
  assert day03.part1(
      ".#..#
.....
.....
.#..#
.....",
    )
    == 1
  assert day03.part1(
      ".....
.....
.##..
.##..
.....",
    )
    == 1
  assert day03.part1(
      "#.###
.##.#
##.##
.#.#.
.##.#",
    )
    == 1
}

pub fn part1_two_squares_test() {
  assert day03.part1(
      "#..#
.##.
.##.
#..#",
    )
    == 2
  assert day03.part1(
      "#...#
.....
..#.#
.....
#.#.#",
    )
    == 2
  assert day03.part1(
      "#...#..
.......
..#...#
.......
#...#..
.......
..#...#",
    )
    == 2
  assert day03.part1(
      ".##..
.##.#
.....
#.##.
..##.",
    )
    == 2
}

pub fn part1_five_squares_test() {
  assert day03.part1(
      "#.#.#
.....
#.#.#
.....
#.#.#",
    )
    == 5
}

pub fn part1_thirty_squares_test() {
  assert day03.part1(
      "#####
#####
#####
#####
#####",
    )
    == 30
}

pub fn part2_test() {
  assert day03.part2(example) == 0
}
