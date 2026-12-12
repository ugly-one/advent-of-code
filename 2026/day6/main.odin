package main

import helpers "../shared"
import "core:container/queue"
import "core:fmt"
import "core:log"
import "core:math"
import "core:strconv"
import "core:strings"

Id :: struct {
	value: int,
}

Connections :: struct {
	ids: [dynamic]Id,
}

Distance :: struct {
	value: int,
}

CandidatePosition :: struct {
	position: [2]int,
	rejected: bool,
}

main :: proc() {
	when ODIN_DEBUG {
		min_level := log.Level.Debug
	} else {
		min_level := log.Level.Info
	}
	opts :=
		log.Default_Console_Logger_Opts -
		{.Line, .Procedure, .Time, .Date, .Short_File_Path, .Level}
	logger := log.create_console_logger(min_level, opts)
	context.logger = logger

	test_input_string := `7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3`

	test_input := strings.split_lines(test_input_string)
	part1(test_input)

	real_input := helpers.Load(6)

	// part1(real_input)

	// part2(test_input, [2]int{11, 20}, [2]int{10, 22}, [2]int{12, 20}, 7)

	points := parse_input(real_input)


	candidate_target_positions_map := make([dynamic]CandidatePosition)

	distances_from_target := get_distances(2026, &points)

	candidate_target_positions := get_candidate_positions(
		&points,
		[2]int{47, 30},
		[2]int{29, 59},
		[2]int{56, 35},
		2026,
	)
	for candidate in candidate_target_positions {
		append(
			&candidate_target_positions_map,
			CandidatePosition{position = candidate, rejected = false},
		)
	}
	// here we have all points with known positions
	point_position_map := make(map[Id][2]int)
	point_position_map[Id{value = 1}] = [2]int{47, 30}
	point_position_map[Id{value = 2}] = [2]int{29, 59}
	point_position_map[Id{value = 3}] = [2]int{56, 35}

	for point in points {
		positions := get_candidate_positions(
			&points,
			[2]int{47, 30},
			[2]int{29, 59},
			[2]int{56, 35},
			point.value,
		)

		if len(positions) != 1 {
			continue
		}

		point_position_map[point] = positions[0]
		distance := distances_from_target[point]
		candidates := find_all_candidate_positions(positions[0], distance)

		candidates_count := 0
		for &candidate_target_position in candidate_target_positions_map {

			if candidate_target_position.rejected {
				continue
			}

			confirmed := false

			for candidate in candidates {
				if candidate_target_position.position == candidate {
					confirmed = true
					candidates_count += 1
					break
				}
			}

			if confirmed {
			} else {
				candidate_target_position.rejected = true
			}

		}

		log.debug(candidates_count)

		if candidates_count == 1 {
			break
		}
	}

	for candidate in candidate_target_positions_map {
		if candidate.rejected {} else {log.debug(candidate)}
	}

}

get_distances :: proc(id: int, points: ^map[Id]Connections) -> map[Id]Distance {
	distances := make(map[Id]Distance)

	q: queue.Queue(Id)
	queue.init(&q)
	defer (queue.destroy(&q))

	calculate_distances(Id{value = id}, points, &distances, &q)

	return distances
}

get_candidate_positions :: proc(
	points: ^map[Id]Connections,
	point1: [2]int,
	point2: [2]int,
	point3: [2]int,
	target: int,
) -> [dynamic][2]int {

	distances_from_target := get_distances(target, points)

	distance_to_1 := distances_from_target[Id{value = 1}]
	distance_to_2 := distances_from_target[Id{value = 2}]
	distance_to_3 := distances_from_target[Id{value = 3}]

	candidates_from_1 := find_all_candidate_positions(point1, distance_to_1)
	defer (delete(candidates_from_1))

	candidates_from_2 := find_all_candidate_positions(point2, distance_to_2)
	defer (delete(candidates_from_2))

	candidates_from_3 := find_all_candidate_positions(point3, distance_to_3)
	defer (delete(candidates_from_3))

	candidate_positions := make([dynamic][2]int)

	for pos1 in candidates_from_1 {
		for pos2 in candidates_from_2 {
			for pos3 in candidates_from_3 {
				if pos1 == pos2 && pos2 == pos3 {
					append(&candidate_positions, pos1)
				}
			}
		}
	}

	return candidate_positions
}

find_all_candidate_positions :: proc(point: [2]int, distance: Distance) -> [dynamic][2]int {
	positions := make([dynamic][2]int)

	for dx := -distance.value; dx <= distance.value; dx += 1 {

		dy1 := distance.value - math.abs(dx)
		dy2 := -(distance.value - math.abs(dx))

		if math.abs(dx) == distance.value {
			append(&positions, [2]int{point.x + dx, point.y})
		} else {
			append(&positions, [2]int{point.x + dx, point.y + dy1})
			append(&positions, [2]int{point.x + dx, point.y + dy2})
		}

	}
	return positions
}

part1 :: proc(input: []string) {

	points := parse_input(input)

	min_distance := 9999999
	id_with_min_distance: Id
	distances := make(map[Id]Distance)
	defer (delete(distances))

	q: queue.Queue(Id)
	queue.init(&q)
	defer (queue.destroy(&q))

	for point in points {

		clear(&distances)
		queue.clear(&q)
		calculate_distances(point, &points, &distances, &q)

		current_max_distance := 0
		for k, v in distances {
			if v.value > current_max_distance {
				current_max_distance = v.value
			}
		}

		if current_max_distance < min_distance {
			min_distance = current_max_distance
			id_with_min_distance = point
		}
	}

	fmt.println(id_with_min_distance.value)
}

/*
    returns a map representing a distance to each other point
   */
calculate_distances :: proc(
	id: Id,
	points: ^map[Id]Connections,
	distances: ^map[Id]Distance,
	q: ^queue.Queue(Id),
) {

	distance := Distance {
		value = 0,
	}

	distances[id] = distance

	queue.push_back(q, id)

	for {
		if q.len == 0 {
			break
		}

		id := queue.pop_front(q)

		point := points[id]

		for neighbour_id in point.ids {

			if neighbour_id not_in distances {
				distances[neighbour_id] = Distance {
					value = distances[id].value + 1,
				}
				queue.push_back(q, neighbour_id)
			}
		}
	}
}

log_points :: proc(points: map[Id]Connections) {
	sb := strings.builder_make(context.temp_allocator)
	strings.write_string(&sb, "\n")

	for node, conn in points {
		fmt.sbprintf(&sb, "  %d -> [", node.value)
		for neighbor, i in conn.ids {
			if i > 0 {
				strings.write_string(&sb, ", ")
			}
			fmt.sbprintf(&sb, "%d", neighbor.value)
		}
		strings.write_string(&sb, "]\n")
	}

	log.debug(strings.to_string(sb))
}

log_distances :: proc(points: map[Id]Distance) {
	sb := strings.builder_make(context.temp_allocator)
	strings.write_string(&sb, "\n")

	for node, distance in points {
		fmt.sbprintf(&sb, "  %d -> [", node.value)
		fmt.sbprintf(&sb, "%d", distance.value)
		strings.write_string(&sb, "]\n")
	}

	log.debug(strings.to_string(sb))
}

parse_input :: proc(input: []string) -> map[Id]Connections {
	points := make(map[Id]Connections)

	number: string
	for line_string in input {

		// log.debug(line_string)

		split, _ := strings.split(line_string, "-")
		id_int, _ := strconv.parse_int(split[0])

		connections_strings, _ := strings.split(split[1], ",")

		destinations := Connections {
			ids = make([dynamic]Id),
		}

		for connection_string in connections_strings {
			connection_int, _ := strconv.parse_int(connection_string)
			connection_id := Id {
				value = connection_int,
			}
			append(&destinations.ids, connection_id)

		}

		source_id := Id {
			value = id_int,
		}

		if source_id in points {
			// someone already created the point in the map, just add the destinations
			existing_connections := &points[source_id]

			for destination_id in destinations.ids {
				append(&existing_connections.ids, destination_id)
			}

		} else {
			points[source_id] = destinations
		}


		for destination_id in destinations.ids {
			if destination_id in points {
				existing_connections := &points[destination_id]
				append(&existing_connections.ids, source_id)

			} else {
				new_connections := Connections {
					ids = make([dynamic]Id),
				}
				append(&new_connections.ids, source_id)
				points[destination_id] = new_connections
			}
		}

		// log_points(points)
	}

	return points
}
