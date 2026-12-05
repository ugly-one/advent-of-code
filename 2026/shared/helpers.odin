package helpers

import "core:strings"
import "core:fmt"
import "core:os"
Load :: proc(day: uint) -> []string {

	input_path: string = fmt.tprintf("../../../advent-of-code-input/2026/day%d/input.txt", day)
	err: os.Error
	data: []byte
	data, err = os.read_entire_file(input_path, context.allocator)
	if err != nil {
		fmt.println("Error reading file %s, %v", input_path, err)
		return nil
	}

	lines := strings.split_lines(string(data))

	filtered := make([dynamic]string, 0, len(lines))

	for line in lines {
		clean := strings.trim_right(line, "\r")
		if len(clean) > 0 {
			append(&filtered, clean)
		}
	}
	return filtered[:]
}
