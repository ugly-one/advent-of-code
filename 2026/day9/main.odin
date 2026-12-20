package main

import helpers "../shared"
import "core:container/queue"
import "core:fmt"
import "core:log"
import "core:slice"
import "core:strings"

Tile :: struct {
	value: rune,
	row:   int,
	col:   int,
}

Mainboard :: struct {
	data:        []rune,
	width:       int,
	height:      int,
	walls_count: int,
}


traces := [6]rune{'-', '|', 'L', 'F', 'J', '7'}

print :: proc(mainboard: ^Mainboard) {
	mainboard_string_builder := strings.builder_make()
	defer strings.builder_destroy(&mainboard_string_builder)

	strings.builder_init_len(&mainboard_string_builder, mainboard.width * mainboard.height)

	for tile, index in mainboard.data {

		if index > 0 && index % mainboard.width == 0 {
			strings.write_string(&mainboard_string_builder, "\n")
		}
		strings.write_rune(&mainboard_string_builder, tile)
	}

	mainboard_string := strings.to_string(mainboard_string_builder)
	log.debug(mainboard_string)
}

try_get_value_2 :: proc(mainboard: ^Mainboard, i: int) -> (bool, rune) {
	if i < 0 || i > mainboard.width * mainboard.height {
		return false, 0
	}

	return true, mainboard.data[i]
}

try_get_value :: proc(mainboard: ^Mainboard, x: int, y: int) -> (bool, rune) {
	if y < 0 || x < 0 {
		return false, 0
	}
	if y >= mainboard.height || x >= mainboard.width {
		return false, 0
	}
	return true, mainboard.data[y * mainboard.width + x]
}

try_enqueue :: proc(mainboard: ^Mainboard, x: int, y: int, tiles_to_check: ^queue.Queue(Tile)) {
	if ok, value := try_get_value(mainboard, x, y); ok {
		// log.debugf("enqueued x:%d y:%d", x, y)
		if value == '.' {
			queue.push_front(tiles_to_check, Tile{value = value, row = y, col = x})
		}
	}

}

try_enqueu_neighbours :: proc(
	mainboard: ^Mainboard,
	x: int,
	y: int,
	tiles_to_check: ^queue.Queue(Tile),
) {
	try_enqueue(mainboard, x - 1, y, tiles_to_check)
	try_enqueue(mainboard, x + 1, y, tiles_to_check)
	try_enqueue(mainboard, x, y - 1, tiles_to_check)
	try_enqueue(mainboard, x, y + 1, tiles_to_check)
}

is_connected_vertically :: proc() -> bool {
	return false
}

Status :: enum {
	Wall,
	HorizontalConnection,
	VerticalConnection,
	Unknown,
}

add_damaged_traces :: proc(mainboard: ^Mainboard, tiles_to_check: ^queue.Queue(Tile)) {
	for row_index := 0; row_index < mainboard.height; row_index += 1 {
		for column_index := 0; column_index < mainboard.width; column_index += 1 {
			ok, value := try_get_value(mainboard, column_index, row_index)
			if value == '.' {
				queue.push_back(
					tiles_to_check,
					Tile{value = value, row = row_index, col = column_index},
				)
			}
		}
	}
}

reconstruct :: proc(mainboard: ^Mainboard) {

	tiles_to_check: queue.Queue(Tile)

	queue.init(&tiles_to_check)
	defer (queue.destroy(&tiles_to_check))

	add_damaged_traces(mainboard, &tiles_to_check)

	// try fixing damaged traces until we run out of tiles to check
	for {
		if queue.len(tiles_to_check) == 0 {
			break
		}

		tile := queue.pop_front(&tiles_to_check)

		if tile.value != '.' {
			continue
		}

		// log.debugf("checking x:%d, y:%d", tile.col, tile.row)

		is_tile_above, tile_above := try_get_value(mainboard, tile.col, tile.row - 1)
		is_tile_below, tile_below := try_get_value(mainboard, tile.col, tile.row + 1)
		is_tile_left, tile_left := try_get_value(mainboard, tile.col - 1, tile.row)
		is_tile_right, tile_right := try_get_value(mainboard, tile.col + 1, tile.row)

		statuses: [4]Status
		// 0 above, 1 right, 2, below, 3 left

		if is_tile_above {
			if tile_above == '#' || tile_above == 'J' || tile_above == '-' || tile_above == 'L' {
				statuses[0] = .Wall
			} else if tile_above == '.' {
				statuses[0] = .Unknown
			} else {
				statuses[0] = .VerticalConnection
			}
		} else {
			statuses[0] = .Wall
		}


		if is_tile_right {
			if tile_right == '#' || tile_right == 'F' || tile_right == '|' || tile_right == 'L' {
				statuses[1] = .Wall
			} else if tile_right == '.' {
				statuses[1] = .Unknown
			} else {
				statuses[1] = .HorizontalConnection
			}
		} else {
			statuses[1] = .Wall
		}

		if is_tile_below {
			if tile_below == '#' || tile_below == '7' || tile_below == '-' || tile_below == 'F' {
				statuses[2] = .Wall
			} else if tile_below == '.' {
				statuses[2] = .Unknown
			} else {
				statuses[2] = .VerticalConnection
			}
		} else {
			statuses[2] = .Wall
		}

		if is_tile_left {
			if tile_left == '#' || tile_left == 'J' || tile_left == '|' || tile_left == '7' {
				statuses[3] = .Wall
			} else if tile_left == '.' {
				statuses[3] = .Unknown
			} else {
				statuses[3] = .HorizontalConnection
			}
		} else {
			statuses[3] = .Wall
		}

		walls_counts := 0
		horizontal_counts := 0
		vertical_counts := 0

		for status in statuses {
			if status == .Wall {
				walls_counts += 1
			}
			if status == .VerticalConnection {
				vertical_counts += 1
			}
			if status == .HorizontalConnection {
				horizontal_counts += 1
			}
		}

		if walls_counts == 2 {
			if statuses[0] == .Wall && statuses[1] == .Wall {
				set(mainboard, tile.col, tile.row, '7', &tiles_to_check)
			}

			if statuses[0] == .Wall && statuses[2] == .Wall {
				set(mainboard, tile.col, tile.row, '-', &tiles_to_check)
			}

			if statuses[0] == .Wall && statuses[3] == .Wall {
				set(mainboard, tile.col, tile.row, 'F', &tiles_to_check)
			}

			if statuses[1] == .Wall && statuses[2] == .Wall {
				set(mainboard, tile.col, tile.row, 'J', &tiles_to_check)
			}

			if statuses[1] == .Wall && statuses[3] == .Wall {
				set(mainboard, tile.col, tile.row, '|', &tiles_to_check)
			}

			if statuses[2] == .Wall && statuses[3] == .Wall {
				set(mainboard, tile.col, tile.row, 'L', &tiles_to_check)
			}
		} else if horizontal_counts == 2 {
			set(mainboard, tile.col, tile.row, '-', &tiles_to_check)
		} else if vertical_counts == 2 {
			set(mainboard, tile.col, tile.row, '|', &tiles_to_check)
		} else if vertical_counts == 1 && horizontal_counts == 1 {

			if statuses[0] == .VerticalConnection && statuses[1] == .HorizontalConnection {
				set(mainboard, tile.col, tile.row, 'L', &tiles_to_check)
			}

			if statuses[2] == .VerticalConnection && statuses[1] == .HorizontalConnection {
				set(mainboard, tile.col, tile.row, 'F', &tiles_to_check)
			}

			if statuses[0] == .VerticalConnection && statuses[3] == .HorizontalConnection {
				set(mainboard, tile.col, tile.row, 'J', &tiles_to_check)
			}

			if statuses[2] == .VerticalConnection && statuses[3] == .HorizontalConnection {
				set(mainboard, tile.col, tile.row, '7', &tiles_to_check)
			}
		}
	}
}

part1 :: proc(width: int, height: int, mainboard_data: []rune) {

	mainboard := Mainboard {
		data   = mainboard_data,
		width  = width,
		height = height,
	}

	reconstruct(&mainboard)

	print_time := get_print_time(&mainboard)
	fmt.println(print_time)
}

init_direction :: proc(field: rune) -> [2]int {

	direction := [2]int{0, 0}

	switch field {
	case '-':
		direction = [2]int{1, 0}
	case '|':
		direction = [2]int{0, 1}
	case 'J':
		direction = [2]int{0, -1}
	case 'F':
		direction = [2]int{1, 0}
	case 'L':
		direction = [2]int{1, 0}
	case '7':
		direction = [2]int{-1, 0}
	}

	return direction
}

get_new_direction :: proc(field: rune, previous_direction: [2]int) -> (bool, [2]int) {

	switch field {
	case '-':
		if previous_direction.x == 0 {
			return false, previous_direction
		}
		return true, previous_direction
	case '|':
		if previous_direction.y == 0 {
			return false, previous_direction
		}
		return true, previous_direction
	case 'J':
		if previous_direction == {0, 1} {
			return true, [2]int{-1, 0}
		}
		if previous_direction == {1, 0} {
			return true, [2]int{0, -1}
		}
		return false, previous_direction
	case 'F':
		if previous_direction == {0, -1} {
			return true, [2]int{1, 0}
		}
		if previous_direction == {-1, 0} {
			return true, [2]int{0, 1}
		}
	case 'L':
		if previous_direction == {0, 1} {
			return true, [2]int{1, 0}
		}
		if previous_direction == {-1, 0} {
			return true, [2]int{0, -1}
		}
		return false, previous_direction
	case '7':
		if previous_direction == {0, -1} {
			return true, [2]int{-1, 0}
		}
		if previous_direction == {1, 0} {
			return true, [2]int{0, 1}
		}
		return false, previous_direction
	}

	return false, previous_direction
}

is_circle :: proc(mainboard: ^Mainboard) -> bool {

	// pick first non-broken field
	// pick a direction
	// walk the traces, count visited fields until the starting field is encountered or a broken trace encountered

	start_pos: int
	start_field: rune

	for start_pos = 0; start_pos < mainboard.height * mainboard.width; start_pos += 1 {
		field := mainboard.data[start_pos]
		if field != '.' && field != '#' {
			start_field = mainboard.data[start_pos]
			break
		}
	}

	direction := init_direction(start_field)
	current_pos := start_pos
	current_field := mainboard.data[current_pos]
	visited_fields := 0

	for {
		current_pos = current_pos + (direction.y * mainboard.width + direction.x)
		if current_pos < 0 || current_pos > mainboard.width * mainboard.height {
			return false
		}
		visited_fields += 1
		previous_field := current_field
		current_field = mainboard.data[current_pos]

		if visited_fields > mainboard.width * mainboard.height {
			return false
		}
		if current_pos == start_pos &&
		   visited_fields == mainboard.width * mainboard.height - mainboard.walls_count {
			return true
		}

		if current_pos == start_pos {
			return false
		}

		if current_field == '.' || current_field == '#' {
			log.debug("can't go further")
			return false
		}

		ok, new_direction := get_new_direction(current_field, direction)

		if !ok {
			return false
		}

		direction = new_direction

	}
	return false
}

try_reconstruct_entire_circle :: proc(mainboard: ^Mainboard) -> bool {
	pos_to_modify := 0
	found_pos := false
	traces_to_check: [3]rune

	for i := 0; i < mainboard.width * mainboard.height; i += 1 {
		if mainboard.data[i] == '.' {
			if ok, field_above := try_get_value_2(mainboard, i - mainboard.width); ok {
				if field_above == '|' || field_above == 'F' || field_above == '7' {
					pos_to_modify = i
					found_pos = true
					traces_to_check = [3]rune{'|', 'L', 'J'}
					break
				}
			}

			if ok, field_below := try_get_value_2(mainboard, i + mainboard.width); ok {
				if field_below == '|' || field_below == 'J' || field_below == 'L' {
					pos_to_modify = i
					found_pos = true
					traces_to_check = [3]rune{'|', 'F', '7'}
					break
				}
			}

			if i % mainboard.width != 0 {
				if ok, field_left := try_get_value_2(mainboard, i - 1); ok {
					if field_left == '-' || field_left == 'F' || field_left == 'L' {
						pos_to_modify = i
						found_pos = true
						traces_to_check = [3]rune{'-', 'J', '7'}
						break
					}
				}
			}

			if (i + 1) % mainboard.width != 0 {
				if ok, field_right := try_get_value_2(mainboard, i + 1); ok {
					if field_right == '-' || field_right == 'J' || field_right == '7' {
						pos_to_modify = i
						found_pos = true
						traces_to_check = [3]rune{'-', 'F', 'L'}
						break
					}
				}
			}
		}
	}

	if !found_pos {
		return false
	}

	log.debug("position to modify", pos_to_modify)

	for trace in traces_to_check {

		new_mainboard := Mainboard {
			width       = mainboard.width,
			height      = mainboard.height,
			data        = slice.clone(mainboard.data),
			walls_count = mainboard.walls_count,
		}
		defer (delete(new_mainboard.data))
		new_mainboard.data[pos_to_modify] = trace
		reconstruct(&new_mainboard)
		is_circle := is_circle(&new_mainboard)
		log.debug(is_circle)
		if is_circle {
			print(&new_mainboard)

			fmt.println(get_print_time(&new_mainboard))
			return true
		}

		success := try_reconstruct_entire_circle(&new_mainboard)
		if success {
			return true
		}
	}
	return false
}

part2 :: proc(width: int, height: int, mainboard_data: []rune, walls_count: int) {

	mainboard := Mainboard {
		data        = mainboard_data,
		width       = width,
		height      = height,
		walls_count = walls_count,
	}

	// initial reconstruction - no need to modify any fields
	reconstruct(&mainboard)

	try_reconstruct_entire_circle(&mainboard)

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

	input := helpers.Load(9, test = true, input_id = 3)

	// log.debug(input)

	width := len(input[0])
	height := len(input)

	mainboard_data := make([]rune, width * height)

	walls_count := 0
	log.debug(width, height)
	for line, row_index in input {
		for rune, column_index in line {
			mainboard_data[row_index * width + column_index] = rune
			if rune == '#' {
				walls_count += 1
			}
		}
	}

	part1(width, height, mainboard_data)

	part2(width, height, mainboard_data, walls_count)
}

get_print_time :: proc(mainboard: ^Mainboard) -> int {

	total_time := 0
	base_times := make(map[rune]int)
	base_times['|'] = 2
	base_times['-'] = 3
	base_times['F'] = 5
	base_times['7'] = 7
	base_times['L'] = 11
	base_times['J'] = 13

	for tile, index in mainboard.data {
		position_factor := 1

		row := index / mainboard.width
		column := index % mainboard.width

		position_factor += row

		position_factor += column * 1000

		total_time += base_times[tile] * position_factor
	}
	return total_time
}
set :: proc(
	mainboard: ^Mainboard,
	x: int,
	y: int,
	value: rune,
	tiles_to_check: ^queue.Queue(Tile),
) {
	mainboard.data[y * mainboard.height + x] = value
	try_enqueu_neighbours(mainboard, x, y, tiles_to_check)
}
