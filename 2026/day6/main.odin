package main

import helpers "../shared"
import "core:fmt"
import "core:log"
import "core:strconv"
import "core:strings"

Id :: struct {
    value: int
}

Connections :: struct {
	ids: [dynamic]Id,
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

	lines := parse_input(test_input)

	log.debug(test_input)
}

parse_input :: proc(input: []string) -> map[Id]Connections {
	lines := make(map[Id]Connections)

	number: string
	for line_string in input {
		split, _ := strings.split(line_string, "-")
		id, _ := strconv.parse_int(split[0])

		connections_strings, _ := strings.split(split[1], ",")

        line := Connections { ids = make([dynamic]Id) }

		for connection_string in connections_strings {
			connection_int, _ := strconv.parse_int(connection_string)
            append(&line.ids, Id { value = connection_int })
		}

        lines[Id { value = id} ] = line
	}

    log.debug(lines)
	return lines
}
