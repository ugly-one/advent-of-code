package main

import helpers "../shared"
import "core:fmt"
import "core:strings"
import "core:unicode/utf8"

main :: proc() {
	helpers.Run_test("rgbrgbrgbr", part1, 3)
	helpers.Run_test("rrrrr", part1, 1)
	helpers.Run_test("?rv", part1, 2)
}

part1 :: proc(lines: []string) -> int {
	total := 0

	for line in lines {
		total += part1_line(line)
	}
	return total
}

part1_line :: proc(line: string) -> int {

	window := make([dynamic]rune)
	line_bla := utf8.string_to_runes(line)
	length := len(line_bla)

	for rune, index in line {
		if len(window) == 0 {
			append(&window, rune)
		} else {

			repeated := true
			window_index := 0

			// Replace all ?
			// TODO

			// Try repeating
			for i := index; i < length; i += 1 {

				if window[window_index] != '?' && line_bla[i] != '?' && window[window_index] != line_bla[i] {
					repeated = false
					break
				}
				window_index += 1
				window_index %= len(window)
			}

			if repeated {
				fmt.printfln("%s can be repeated", window)
				break
			} else {
				append(&window, rune)
			}
		}
	}

	return len(window)
}
