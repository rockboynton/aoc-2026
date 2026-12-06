use std::collections::{HashMap, VecDeque, hash_map::Entry};
use std::fs;
use std::str::FromStr;

use anyhow::{Context, Result, anyhow, ensure};
use itertools::{Itertools, iproduct};
use petgraph::graphmap::UnGraphMap;

type LightId = u32;
type LightGraph = UnGraphMap<LightId, ()>;
type Point = (i64, i64);
type Anchor = (LightId, Point);
// A local grid point and its known coordinate.
type GridAnchor = (Point, Point);
type Distances = HashMap<LightId, usize>;

#[derive(Debug)]
struct InstructionManual {
    corner_distances: [Distances; 4],
    side: i64,
}

impl InstructionManual {
    fn parse(input: &str, needed_ids: &[LightId]) -> Result<Self> {
        let graph = input.lines().enumerate().try_fold(
            LightGraph::new(),
            |mut graph, (index, line)| -> Result<_> {
                let light = Light::from_str(line)
                    .with_context(|| format!("invalid instruction on line {}", index + 1))?;
                graph.extend(light.into_edges());
                Ok(graph)
            },
        )?;
        for &id in needed_ids {
            ensure!(graph.contains_node(id), "missing required light {id}");
        }
        Self::new(graph)
    }

    fn parse_for_location(
        input: &str,
        target: LightId,
        anchors: [Anchor; 3],
    ) -> Result<(Self, LightLocation)> {
        let [
            (first, first_point),
            (second, second_point),
            (third, third_point),
        ] = anchors;
        let manual = Self::parse(input, &[first, second, third, target])?;
        let location = LightLocation {
            anchors: [
                (manual.grid_position(first)?, first_point),
                (manual.grid_position(second)?, second_point),
                (manual.grid_position(third)?, third_point),
            ],
            target: manual.grid_position(target)?,
        };
        Ok((manual, location))
    }

    fn new(graph: LightGraph) -> Result<Self> {
        let [corner, mut others @ ..]: [LightId; 4] = graph
            .nodes()
            .filter(|&id| graph.neighbors(id).count() == 2)
            .collect_vec()
            .try_into()
            .map_err(|corners: Vec<_>| {
                anyhow!("expected four corner lights, found {}", corners.len())
            })?;
        let from_corner = Self::distances_from(&graph, corner);
        ensure!(
            from_corner.len() == graph.node_count(),
            "expected all lights to be connected"
        );

        // The closest remaining corner shares a side with the first corner.
        others.sort_by_key(|id| from_corner[id]);
        let side = from_corner[&others[0]] as i64;
        let [from_adjacent, from_third, from_fourth] =
            others.map(|id| Self::distances_from(&graph, id));
        Ok(Self {
            corner_distances: [from_corner, from_adjacent, from_third, from_fourth],
            side,
        })
    }

    /// Part 1
    fn find_center(&self) -> Result<LightId> {
        self.corner_distances[0]
            .keys()
            .copied()
            .find(|candidate| {
                self.corner_distances
                    .iter()
                    .map(|distances| distances[candidate])
                    .all_equal()
            })
            .context("expected a center light")
    }

    fn grid_position(&self, id: LightId) -> Result<Point> {
        let [from_corner, from_adjacent, ..] = &self.corner_distances;
        // parse_for_location checked this ID before computing distances.
        let a = from_corner[&id] as i64;
        let b = from_adjacent[&id] as i64;
        // The two distances are x + y and side - x + y.
        let twice_x = a - b + self.side;
        ensure!(twice_x % 2 == 0, "light {id} does not land on a grid point");
        let x = twice_x / 2;
        Ok((x, a - x))
    }

    fn distances_from(graph: &LightGraph, start: LightId) -> Distances {
        let mut distances = HashMap::from([(start, 0)]);
        let mut queue = VecDeque::from([start]);

        while let Some(id) = queue.pop_front() {
            let next_distance = distances[&id] + 1;
            for neighbor in graph.neighbors(id) {
                if let Entry::Vacant(entry) = distances.entry(neighbor) {
                    entry.insert(next_distance);
                    queue.push_back(neighbor);
                }
            }
        }

        distances
    }
}

#[derive(Debug)]
struct LightLocation {
    anchors: [GridAnchor; 3],
    target: Point,
}

impl LightLocation {
    fn locate_light(&self) -> Result<Point> {
        let [
            ((origin_x, origin_y), (anchor_x, anchor_y)),
            other_anchors @ ..,
        ] = self.anchors;

        iproduct!([false, true], [-1, 1], [-1, 1])
            .find_map(|(swap_axes, x_sign, y_sign)| {
                let place = |(x, y)| {
                    let (dx, dy) = (x - origin_x, y - origin_y);
                    let (dx, dy) = if swap_axes { (dy, dx) } else { (dx, dy) };
                    (anchor_x + x_sign * dx, anchor_y + y_sign * dy)
                };
                other_anchors
                    .iter()
                    .all(|&(local, known)| place(local) == known)
                    .then(|| place(self.target))
            })
            .context("no grid orientation matches the three anchors")
    }
}

#[derive(Debug, Clone)]
struct Light {
    id: LightId,
    connected_ids: Vec<LightId>,
}

impl Light {
    fn into_edges(self) -> Vec<(LightId, LightId)> {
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
    let (manual, location) = InstructionManual::parse_for_location(
        &input,
        2026,
        [(1, (47, 30)), (2, (29, 59)), (3, (56, 35))],
    )?;

    let center = manual.find_center()?;
    println!("Part 1: {center}");

    let (x, y) = location.locate_light()?;
    println!("Part 2: {x},{y}");

    Ok(())
}

fn parse_id(id: &str) -> Result<LightId> {
    id.parse()
        .with_context(|| format!("could not parse {id:?} as u32"))
}

#[cfg(test)]
mod tests {
    use super::InstructionManual;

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
        let manual = InstructionManual::parse(EXAMPLE, &[]).unwrap();
        assert_eq!(manual.find_center().unwrap(), 6);
    }

    #[test]
    fn part2_locates_light_seven_with_shuffled_anchors() {
        let anchors = [(3, (12, 20)), (1, (11, 20)), (2, (10, 22))];
        let (_, location) = InstructionManual::parse_for_location(EXAMPLE, 7, anchors).unwrap();
        assert_eq!(location.locate_light().unwrap(), (12, 22));
    }

    #[test]
    fn part2_parser_rejects_a_missing_target() {
        let anchors = [(1, (11, 20)), (2, (10, 22)), (3, (12, 20))];
        let error = InstructionManual::parse_for_location(EXAMPLE, 2026, anchors).unwrap_err();
        assert_eq!(error.to_string(), "missing required light 2026");
    }

    #[test]
    fn part2_parser_rejects_a_fractional_grid_position() {
        let input = format!("{EXAMPLE}1-9\n");
        let anchors = [(1, (11, 20)), (2, (10, 22)), (3, (12, 20))];
        let error = InstructionManual::parse_for_location(&input, 7, anchors).unwrap_err();
        assert_eq!(error.to_string(), "light 1 does not land on a grid point");
    }

    #[test]
    fn rejects_disconnected_lights() {
        let error = InstructionManual::parse(&format!("{EXAMPLE}10-11\n"), &[]).unwrap_err();
        assert_eq!(error.to_string(), "expected all lights to be connected");
    }

    #[test]
    fn rejects_the_wrong_number_of_corners() {
        let error = InstructionManual::parse("7-8", &[]).unwrap_err();
        assert_eq!(error.to_string(), "expected four corner lights, found 0");
    }

    #[test]
    fn rejects_missing_required_lights_before_checking_the_grid() {
        let error = InstructionManual::parse("7-8", &[7, 8, 2026]).unwrap_err();
        assert_eq!(error.to_string(), "missing required light 2026");
    }

    #[test]
    fn reports_the_first_bad_row() {
        let error = InstructionManual::parse("7-8\n6-bad\nmissing dash", &[]).unwrap_err();
        assert_eq!(error.to_string(), "invalid instruction on line 2");
        assert_eq!(
            error.chain().nth(1).unwrap().to_string(),
            "could not parse \"bad\" as u32"
        );
    }
}
