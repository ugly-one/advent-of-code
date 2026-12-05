package main

import io "../shared"
import "core:fmt"
import "core:strings"

part1 :: proc(lines: []string) -> int {

	rows := len(lines)
	columns := len(lines[0])

	fmt.printfln("%d, %d", rows, columns)
	fmt.println(lines)

	squares_count := 0

	for line, top_left_y in lines {
		for char, top_left_x in line {
			if lines[top_left_y][top_left_x] == '#' { 	// top left
				for top_right_y := top_left_y; top_right_y < rows; top_right_y += 1 {
					for top_right_x := top_left_x + 1; top_right_x < columns; top_right_x += 1 {
						if lines[top_right_y][top_right_x] == '#' { 	// top right
							distance_x := top_right_x - top_left_x
							distance_y := top_right_y - top_left_y

							bottom_left_y := top_left_y + distance_x
							bottom_left_x := top_left_x - distance_y

							if bottom_left_y < rows &&
							   bottom_left_x >= 0 &&
							   lines[bottom_left_y][bottom_left_x] == '#' { 	// bottom left

								bottom_right_y := top_right_y + distance_x
								bottom_right_x := top_right_x - distance_y
								if bottom_right_y < rows && bottom_right_x >= 0 && lines[bottom_right_y][bottom_right_x] == '#' {

									squares_count += 1
								}
							}
						}
					}

				}
			}
		}
	}

	return squares_count
}

run :: proc(lines: []string) {
	result := part1(lines)
	fmt.println("Result", result)
}

run_test :: proc(test: string) {
	lines := strings.split_lines(test)
	run(lines)
}

main :: proc() {

	test: string
	lines: []string

	run_test(`#...#
.....
.....
.....
#...#`)

	run_test(`.#..#
.....
.....
.#..#
.....`)

	run_test(`.##..
.##.#
.....
#.##.
..##.`)

	run_test(`#.#.#
.....
#.#.#
.....
#.#.#`)

	run_test(`#####
#####
#####
#####
#####`)

	run_test(`.#...
....#
.....
#....
...#.`)

	run_test(`#.###
.##.#
##.##
.#.#.
.##.#`)

	run_test(`#######
#######
#######
#######
#######
#######
#######`)

	run(io.Load(3))
}
