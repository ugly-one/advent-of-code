package main

import helpers "../shared"
import "core:container/queue"
import "core:fmt"
import "core:log"
import "core:strings"

Tile :: struct {
	value: rune,
	row:   int,
	col:   int,
}

Mainboard :: struct {
	data:   []rune,
	width:  int,
	height: int,
}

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
		log.debugf("enqueued x:%d y:%d", x, y)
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

reconstruct :: proc(mainboard : ^Mainboard) {

	tiles_to_check: queue.Queue(Tile)

	queue.init(&tiles_to_check)
	defer (queue.destroy(&tiles_to_check))

	// add all damaged traces to be checked
	for row_index:=0; row_index < mainboard.height; row_index += 1{
		for column_index:=0; column_index < mainboard.width; column_index +=1 {
			ok, value := try_get_value(mainboard, column_index, row_index)
			if value == '.' {
				queue.push_back(
					&tiles_to_check,
					Tile{value = value, row = row_index, col = column_index},
				)
			}
		}
	}

	// try fixing damaged traces until we run out of tiles to check
	for {
		if queue.len(tiles_to_check) == 0 {
			break
		}

		tile := queue.pop_front(&tiles_to_check)

		if tile.value != '.' {
			continue
		}

		log.debugf("checking x:%d, y:%d", tile.col, tile.row)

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
		}
        else if horizontal_counts == 2 {
			set(mainboard, tile.col, tile.row, '-', &tiles_to_check)
		}
        else if vertical_counts == 2 {
			set(mainboard, tile.col, tile.row, '|', &tiles_to_check)
		} 
        else if vertical_counts == 1 && horizontal_counts == 1 {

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

	print(mainboard)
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

	input := helpers.Load(9, test = false, input_id = 3)

	log.debug(input)

	width := len(input[0])
	height := len(input)

	mainboard_data := make([]rune, width * height)

	log.debug(width, height)
	for line, row_index in input {
		for rune, column_index in line {
			mainboard_data[row_index * width + column_index] = rune
		}
	}

	mainboard := Mainboard {
		data   = mainboard_data,
		width  = width,
		height = height,
	}

	print(&mainboard)

    reconstruct(&mainboard)

    print_time := get_print_time(&mainboard)
    fmt.println(print_time)
}

get_print_time :: proc(mainboard : ^Mainboard) -> int {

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
