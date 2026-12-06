package main

import helpers "../shared"
import "core:log"
import "core:strings"
import "core:unicode/utf8"

INSTRUCTIONS :: [6]rune{'r', 'o', 'y', 'g', 'b', 'v'}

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

	helpers.Run_line("rgbrgbrgbr", part1, 3)
	helpers.Run_line("rrrrr", part1, 1)
	helpers.Run_line("?rv", part1, 2)
	helpers.Run_line("o??v???y", part1, 5)
	helpers.Run_line("??bg?v??", part1, 4)
	helpers.Run_line("??b?????", part1, 1)
	helpers.Run_line("???", part1, 1)

	test_input_part2 := `rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r`

	test_input_part2_lines := strings.split_lines(test_input_part2)

    helpers.Run_lines(test_input_part2_lines, part2_array, 16)
    helpers.Run_lines(helpers.Load(4), part2_array, 1902)
}

part2_array :: proc(lines: []string) -> int {
	long_input := make([dynamic]rune)
	for line in lines {
		for instruction in line {
			append(&long_input, instruction)
		}
	}

	return find_min_window(long_input[:])
}

part1 :: proc(lines: []string) -> int {
	total := 0

	for line_string in lines {
		line := utf8.string_to_runes(line_string)
		total += find_min_window(line)
	}
	return total
}

find_min_window :: proc(line: []rune) -> int {

	input_length := len(line)

	window_size: int
	for window_size = 1; window_size <= input_length; window_size += 1 {

		log.debug(window_size)
		valid := true

		for index := 0; index < window_size; index += 1 {
			instructions := make(map[rune]bool)

			new_index := index
			for {
				log.debug("checking", line[new_index])
				if line[new_index] in instructions {
				} else {
					instructions[line[new_index]] = true
					log.debug(instructions)
					if len(instructions) > 2 {
						log.debug("INVALID")
						valid = false
						break
					}

					if len(instructions) == 2 && '?' not_in instructions {
						log.debug("INVALID")
						valid = false
						break
					}
				}

				new_index += window_size
				if new_index >= input_length {
					break
				}
			}

			if !valid {
				// fmt.println("INVALID")
				break
			}
		}

		if valid {
			return window_size
		}
	}

	return -1
}
