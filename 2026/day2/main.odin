package main

import "core:fmt"
import "core:os"

WAYPOINTS_COUNT :: 6
waypoints: [WAYPOINTS_COUNT]byte = {'r', 'o', 'y', 'g', 'b', 'v'}

calculate_all_distances :: proc() -> map[byte]map[byte]int {

	distances_map := make(map[byte]map[byte]int)

	for source_index := 0; source_index < WAYPOINTS_COUNT; source_index += 1 {

		source_waypoint := waypoints[source_index]
		distances := make(map[byte]int)

		for destination_index := 0; destination_index < WAYPOINTS_COUNT; destination_index += 1 {
			distance := 0


			destination_waypoint := waypoints[destination_index]
			if source_index == destination_index {
				distance = WAYPOINTS_COUNT
			} else if destination_index > source_index {
				distance = destination_index - source_index
			} else {
				distance = WAYPOINTS_COUNT - source_index + destination_index
			}

			distances[destination_waypoint] = distance

		}

		distances_map[source_waypoint] = distances
	}

	return distances_map
}

calculate_total_distance :: proc(data: []byte, distances_map: map[byte]map[byte]int) -> int {

	distance: int = 0
	current_index := 0
	current_waypoint := waypoints[current_index]

	for target_waypoint in data {
		step := distances_map[current_waypoint][target_waypoint]
		distance += step

		current_index += step
		current_index = current_index % (WAYPOINTS_COUNT)
		current_waypoint = waypoints[current_index]
	}

	return distance
}

main :: proc() {

	data: []byte
	test := false

	if test {
		// data = transmute([]byte)string("obbvb")
		// data = transmute([]byte)string("roygbv")
		// data = transmute([]byte)string("vbgyor")
		// data = transmute([]byte)string("vvvvvv")
		data = transmute([]byte)string("vrvbvg")
		data = transmute([]byte)string("roygbvroygbvroygbv")
		// data = transmute([]byte)string("rybryb")

	} else {
		input_path: string = "../../../advent-of-code-input/2026/day2/input.txt"
		err: os.Error
		data, err = os.read_entire_file(input_path, context.allocator)
		if err != nil {
			fmt.println("Error reading file %s, %v", input_path, err)
			return
		}
	}

	distances_map := calculate_all_distances()
	fmt.println(distances_map)

	counts := make(map[byte]int)

	for byte in data {
		if (byte == 10) {
			// new line character, skip
			continue
		}
		counts[byte] += 1
	}
	fmt.println(counts)

	current_waypoint := waypoints[0]

	total_distance := 0
	for i := 0; i < 20; i += 1 {

		target_waypoint: byte
		biggest_distance := 0
		for waypoint, counter in counts {
			distance := distances_map[current_waypoint][waypoint]
			if distance > biggest_distance {
				biggest_distance = distance
				target_waypoint = waypoint
			}
		}

		if (current_waypoint == target_waypoint) {
			total_distance += biggest_distance * counts[target_waypoint]
			counts[target_waypoint] = 0
		} else {
			total_distance += biggest_distance
			counts[target_waypoint] -= 1
		}

		if counts[target_waypoint] == 0 {
			delete_key(&counts, target_waypoint)
		}

		current_waypoint = target_waypoint

		if len(counts) == 0 {
			break
		}

	}
	fmt.println(total_distance)
}
