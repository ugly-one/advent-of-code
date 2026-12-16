package helpers

import "core:fmt"
import "core:os"
import "core:strings"

Load :: proc(day: uint, test: bool = false, input_id: int = 1) -> []string {
	filename := "input"
	if test {
		if input_id == 1 {
			filename = "test_input"
		}
        else {
            filename = fmt.tprintf("test_input%d", input_id)
        }
	}
	input_path: string = fmt.tprintf(
		"../../../advent-of-code-input/2026/day%d/%s.txt",
		day,
		filename,
	)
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

Run_lines :: proc(input: []string, fn: proc(_: []string) -> int, expected: int) -> bool {
	fmt.printfln("#### RUNNING. input: %s", input)
	result := fn(input[:])

	if expected == result {
		fmt.println("#### OK")
		return true
	}

	fmt.printfln("FAIL. Expected: %d. Got: %d", expected, result)
	return false
}

Run_line :: proc(input: string, fn: proc(_: []string) -> int, expected: int) -> bool {
	lines: [1]string = {input}
	return Run_lines(lines[:], fn, expected)
}
