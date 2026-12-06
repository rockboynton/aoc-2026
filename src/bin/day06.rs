use std::collections::{HashMap, VecDeque, hash_map::Entry};
use std::fs;
use std::str::FromStr;

use anyhow::{Context, Result, anyhow, ensure};
use itertools::Itertools;
use petgraph::graphmap::UnGraphMap;
use petgraph::visit::{Dfs, Walker};

type LightGraph = UnGraphMap<u32, ()>;

struct InstructionManual(LightGraph);

impl InstructionManual {
    fn new(graph: LightGraph) -> Result<Self> {
        let manual = Self(graph);
        let [first_corner, ..] = manual.find_corners()?;
        let reachable = Dfs::new(&manual.0, first_corner).iter(&manual.0).count();
        ensure!(
            reachable == manual.0.node_count(),
            "expected all lights to be connected"
        );
        Ok(manual)
    }

    fn find_center(&self) -> Result<u32> {
        let all_distances = self
            .find_corners()?
            .map(|corner| self.distances_from(corner));

        self.0
            .nodes()
            .find(|candidate| {
                all_distances
                    .iter()
                    .map(|distances| distances[candidate])
                    .all_equal()
            })
            .context("expected a center light")
    }

    fn find_corners(&self) -> Result<[u32; 4]> {
        self.0
            .nodes()
            .filter(|&id| self.0.neighbors(id).count() == 2)
            .collect_vec()
            .try_into()
            .map_err(|corners: Vec<_>| {
                anyhow!("expected four corner lights, found {}", corners.len())
            })
    }

    fn distances_from(&self, start: u32) -> HashMap<u32, usize> {
        let mut distances = HashMap::from([(start, 0)]);
        let mut queue = VecDeque::from([start]);

        while let Some(id) = queue.pop_front() {
            let next_distance = distances[&id] + 1;
            for neighbor in self.0.neighbors(id) {
                if let Entry::Vacant(entry) = distances.entry(neighbor) {
                    entry.insert(next_distance);
                    queue.push_back(neighbor);
                }
            }
        }

        distances
    }
}

impl FromStr for InstructionManual {
    type Err = anyhow::Error;

    fn from_str(input: &str) -> Result<Self> {
        let graph = input.lines().enumerate().try_fold(
            LightGraph::new(),
            |mut graph, (index, line)| -> Result<_> {
                let light = Light::from_str(line)
                    .with_context(|| format!("invalid instruction on line {}", index + 1))?;
                graph.extend(light.into_edges());
                Ok(graph)
            },
        )?;
        Self::new(graph)
    }
}

#[derive(Debug, Clone)]
struct Light {
    id: u32,
    connected_ids: Vec<u32>,
}

impl Light {
    fn into_edges(self) -> Vec<(u32, u32)> {
        self.connected_ids
            .into_iter()
            .map(|conn| (self.id, conn))
            .collect()
    }
}

impl FromStr for Light {
    type Err = anyhow::Error;

    fn from_str(line: &str) -> Result<Self> {
        let (id, connected_ids) = line.split_once('-').context("missing dash in line")?;
        Ok(Self {
            id: parse_id(id)?,
            connected_ids: connected_ids.split(',').map(parse_id).try_collect()?,
        })
    }
}

fn main() -> Result<()> {
    let input = fs::read_to_string("input/day06.txt")?;
    let center = part1(&input)?;
    println!("day06: read {} lines", input.lines().count());
    println!("Part 1: {center}");
    Ok(())
}

fn part1(input: &str) -> Result<u64> {
    let manual = input.parse::<InstructionManual>()?;
    manual.find_center().map(u64::from)
}

fn parse_id(id: &str) -> Result<u32> {
    id.parse()
        .with_context(|| format!("could not parse {id:?} as u32"))
}

#[cfg(test)]
mod tests {
    use super::part1;

    const EXAMPLE: &str = "\
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
";

    #[test]
    fn part1_finds_the_center_of_the_example() {
        assert_eq!(part1(EXAMPLE).unwrap(), 6);
    }

    #[test]
    fn part1_rejects_disconnected_lights() {
        let error = part1(&format!("{EXAMPLE}10-11\n")).unwrap_err();
        assert_eq!(error.to_string(), "expected all lights to be connected");
    }

    #[test]
    fn part1_rejects_the_wrong_number_of_corners() {
        let error = part1("7-8").unwrap_err();
        assert_eq!(error.to_string(), "expected four corner lights, found 0");
    }

    #[test]
    fn part1_reports_the_first_bad_row() {
        let error = part1("7-8\n6-bad\nmissing dash").unwrap_err();
        assert_eq!(error.to_string(), "invalid instruction on line 2");
        assert_eq!(
            error.chain().nth(1).unwrap().to_string(),
            "could not parse \"bad\" as u32"
        );
    }
}
