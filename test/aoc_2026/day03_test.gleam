import aoc_2026/day03

// Maps from the puzzle text, named by shape. Some maps appear in both parts.

const corners =
  "#...#
.....
.....
.....
#...#"

const inner_corners =
  ".#..#
.....
.....
.#..#
....."

const block =
  ".....
.....
.##..
.##..
....."

// One square in part 1, and 5 squares once rotated squares count.
const scattered =
  "#.###
.##.#
##.##
.#.#.
.##.#"

const pinched =
  "#..#
.##.
.##.
#..#"

const corners_and_center =
  "#...#
.....
..#.#
.....
#.#.#"

const offset_pairs =
  "#...#..
.......
..#...#
.......
#...#..
.......
..#...#"

const two_blocks =
  ".##..
.##.#
.....
#.##.
..##."

const grid_of_nine =
  "#.#.#
.....
#.#.#
.....
#.#.#"

const full_5x5 =
  "#####
#####
#####
#####
#####"

const tilted =
  ".#...
....#
.....
#....
...#."

const diamond =
  "..#..
.....
#...#
.....
..#.."

const skewed =
  "....#..
.......
#......
.......
......#
.......
..#...."

const spaced_grid =
  "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#"

const tilted_six =
  "..#....
....#..
.#....#
...#...
#....#.
..#....
....#.."

const full_7x7 =
  "#######
#######
#######
#######
#######
#######
#######"

pub fn part1_test() {
  assert day03.part1(corners) == 1
  assert day03.part1(inner_corners) == 1
  assert day03.part1(block) == 1
  assert day03.part1(scattered) == 1

  assert day03.part1(pinched) == 2
  assert day03.part1(corners_and_center) == 2
  assert day03.part1(offset_pairs) == 2
  assert day03.part1(two_blocks) == 2

  assert day03.part1(grid_of_nine) == 5
  assert day03.part1(full_5x5) == 30
}

pub fn part2_test() {
  assert day03.part2(corners) == 1
  assert day03.part2(tilted) == 1
  assert day03.part2(diamond) == 1
  assert day03.part2(skewed) == 1

  assert day03.part2(spaced_grid) == 6
  assert day03.part2(tilted_six) == 6

  assert day03.part2(scattered) == 5
  assert day03.part2(full_7x7) == 196
}
