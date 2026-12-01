package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

Entry :: struct {
	key:   int,
	value: int,
}

part1 :: proc(entry1, entry2: Entry) -> bool {
	return entry1.value > entry2.value
}

part2 :: proc(entry1, entry2: Entry) -> bool {
	return entry1.value < entry2.value
}

main :: proc() {
	input_path := "input.txt"

	data, err := os.read_entire_file(input_path, context.allocator)
	if err != nil {
		fmt.println("Error reading file %s, %v", input_path, err)
		return
	}

	defer delete(data, context.allocator)

	text := string(data)

	numbers := map[int]int{}

	for line in strings.split_lines_iterator(&text) {
		line_int, ok := strconv.parse_int(line, 10)

		if value, ok := numbers[line_int]; ok {
			numbers[line_int] = numbers[line_int] + 1
		} else {
			numbers[line_int] = 1
		}
	}

	array := make([dynamic]Entry, 0, len(numbers))
	defer delete(array)

	for key, value in numbers {
		append(&array, Entry{key = key, value = value})
	}

	slice.sort_by(array[:], part2)

	result := int(array[0].key) * array[1].key * array[2].key
	fmt.println(result)
}
