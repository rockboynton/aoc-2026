use std::{collections::HashMap, fs, str::FromStr};

use anyhow::Context;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct Point {
    x: i64,
    y: i64,
}

impl Point {
    fn apply_offset(self, offset: &Offset) -> Self {
        Self {
            x: self.x + offset.delta_x,
            y: self.y + offset.delta_y,
        }
    }

    fn midpoint(self, other: Point) -> Self {
        Self {
            x: (self.x - other.x) / 2 + other.x,
            y: (self.y - other.y) / 2 + other.y,
        }
    }
}

impl FromStr for Point {
    type Err = anyhow::Error;

    fn from_str(coordinates: &str) -> Result<Self, Self::Err> {
        let (x, y) = parse_coordinates(coordinates)?;
        Ok(Self { x, y })
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct Offset {
    delta_x: i64,
    delta_y: i64,
}

#[derive(Debug, Clone)]
enum LocationInstruction {
    Exact(Point),
    Offset(Offset, LocationName),
    Between(LocationName, LocationName),
}

impl FromStr for LocationInstruction {
    type Err = anyhow::Error;

    fn from_str(line: &str) -> Result<Self, Self::Err> {
        if let Some(coordinates) = line.strip_prefix("at ") {
            coordinates.parse().map(Self::Exact)
        } else if let Some(names) = line.strip_prefix("between ") {
            let (first, second) = names
                .split_once(" and ")
                .context("expected two location names separated by `and`")?;
            Ok(Self::Between(parse_name(first)?, parse_name(second)?))
        } else if let Some((offset, from)) = line.split_once(" from ") {
            let (delta_x, delta_y) = parse_coordinates(offset)?;
            Ok(Self::Offset(Offset { delta_x, delta_y }, parse_name(from)?))
        } else {
            anyhow::bail!("unknown location instruction {line:?}")
        }
    }
}

fn parse_coordinates(coordinates: &str) -> anyhow::Result<(i64, i64)> {
    let (x, y) = coordinates
        .split_once(',')
        .context("expected coordinates in x,y form")?;
    Ok((
        x.parse()
            .with_context(|| format!("invalid x coordinate {x:?}"))?,
        y.parse()
            .with_context(|| format!("invalid y coordinate {y:?}"))?,
    ))
}

fn parse_name(name: &str) -> anyhow::Result<LocationName> {
    anyhow::ensure!(
        !name.is_empty() && name.bytes().all(|byte| byte.is_ascii_uppercase()),
        "invalid location name {name:?}"
    );
    Ok(name.to_owned())
}

struct LocationInstructions(HashMap<LocationName, LocationInstruction>);

type LocationName = String;

impl FromStr for LocationInstructions {
    type Err = anyhow::Error;

    fn from_str(input: &str) -> Result<Self, Self::Err> {
        let parse_line = |line: &str| -> anyhow::Result<_> {
            let (name, instruction) = line.split_once(" is ").context("expected `NAME is ...`")?;
            Ok((
                parse_name(name)?,
                instruction.parse::<LocationInstruction>()?,
            ))
        };

        let instructions = input.lines().enumerate().try_fold(
            HashMap::new(),
            |mut instructions, (index, line)| -> anyhow::Result<_> {
                let line_number = index + 1;
                let (name, instruction) = parse_line(line)
                    .with_context(|| format!("invalid instruction on line {line_number}"))?;
                instructions.insert(name, instruction);
                Ok(instructions)
            },
        )?;
        Ok(Self(instructions))
    }
}

impl LocationInstructions {
    fn resolve(&self, name: &str) -> anyhow::Result<Point> {
        let instruction = self
            .0
            .get(name)
            .with_context(|| format!("location {name:?} not in instruction set"))?;

        match instruction {
            LocationInstruction::Exact(point) => Ok(*point),
            LocationInstruction::Offset(offset, from_location) => {
                let from_location = self.resolve(from_location)?;
                Ok(from_location.apply_offset(offset))
            }
            LocationInstruction::Between(point, other) => {
                let point = self.resolve(point)?;
                let other = self.resolve(other)?;
                Ok(point.midpoint(other))
            }
        }
    }
}

fn main() -> anyhow::Result<()> {
    let input = fs::read_to_string("input/day07.txt").context("could not read input/day07.txt")?;
    let location_instructions = LocationInstructions::from_str(&input)?;
    let Point { x, y } = part1(&location_instructions)?;
    println!("Part 1: {x},{y}");
    let Point { x, y } = part2(&location_instructions)?;
    println!("Part 2: {x},{y}");
    Ok(())
}

fn part1(location_instructions: &LocationInstructions) -> anyhow::Result<Point> {
    location_instructions.resolve("SHOVEL")
}

fn part2(location_instructions: &LocationInstructions) -> anyhow::Result<Point> {
    location_instructions.resolve("X")
}

#[cfg(test)]
mod tests {
    use super::{LocationInstruction, LocationInstructions, Offset, Point, part1, part2};

    const EXAMPLE: &str = "\
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
";

    fn parse_and_run(input: &str) -> anyhow::Result<Point> {
        let instructions = input.parse::<LocationInstructions>()?;
        part1(&instructions)
    }

    #[test]
    fn parser_recognizes_an_offset_with_two_negative_deltas() {
        let instructions = "SHOVEL is -2,-8 from BASE"
            .parse::<LocationInstructions>()
            .unwrap();
        assert!(matches!(
            instructions.0.get("SHOVEL"),
            Some(LocationInstruction::Offset(Offset { delta_x: -2, delta_y: -8 }, from))
                if from == "BASE"
        ));
    }

    #[test]
    fn parser_preserves_midpoint_references() {
        let instructions = EXAMPLE.parse::<LocationInstructions>().unwrap();
        assert!(matches!(
            instructions.0.get("SHOVEL"),
            Some(LocationInstruction::Between(first, second)) if first == "F" && second == "C"
        ));
    }

    #[test]
    fn part1_finds_the_shovel_in_the_example() {
        assert_eq!(
            parse_and_run(EXAMPLE).unwrap(),
            Point { x: 10185, y: 13797 }
        );
    }

    #[test]
    fn part1_reads_absolute_coordinates() {
        assert_eq!(
            parse_and_run("SHOVEL is at 123,456").unwrap(),
            Point { x: 123, y: 456 }
        );
    }

    #[test]
    fn part1_applies_a_signed_offset_to_a_later_location() {
        let input = "SHOVEL is -2,+8 from BASE\nBASE is at 123,456";
        assert_eq!(parse_and_run(input).unwrap(), Point { x: 121, y: 464 });
    }

    #[test]
    fn part1_finds_a_midpoint() {
        let input = "SHOVEL is between LEFT and RIGHT\nLEFT is at 123,456\nRIGHT is at 121,464";
        assert_eq!(parse_and_run(input).unwrap(), Point { x: 122, y: 460 });
    }

    #[test]
    fn part2_finds_x() {
        let input = "\
X is between LEFT and RIGHT
LEFT is at 12,20
RIGHT is at 16,26
SHOVEL is at 5,8
";
        let instructions = input.parse::<LocationInstructions>().unwrap();
        assert_eq!(part2(&instructions).unwrap(), Point { x: 14, y: 23 });
    }
}
