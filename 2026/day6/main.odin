package main

import helpers "../shared"
import "core:container/queue"
import "core:fmt"
import "core:log"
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

	part1(real_input)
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
		calculate_distances(point, points, &distances, &q)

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
calculate_distances :: proc(id: Id, points: map[Id]Connections, distances: ^map[Id]Distance,q : ^queue.Queue(Id)) {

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

		log.debug(line_string)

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
