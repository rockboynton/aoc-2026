import aoc_2026/day05

const example = "[9] [*9] [/2] [1->9] [oct] [bksp]"

pub fn part1_test() {
  assert day05.part1(example) == 4268

  // From 0, only appending reaches a new number: 9, 99, and 999.
  assert day05.part1("[9]") == 1107
  // Every other button leaves 0 as 0.
  assert day05.part1("[*11]") == 0
  assert day05.part1("[/7]") == 0
  assert day05.part1("[oct]") == 0
  assert day05.part1("[bksp]") == 0
}

pub fn part2_test() {
  assert day05.part2(example) == 35_332_647
}
