package main

import helpers "../shared"
import "core:fmt"
import "core:log"
import "core:strconv"
import "core:strings"

Coordinates :: struct {
	x: int,
	y: int,
}

DirectCoordinates :: struct {
	coordinates: Coordinates,
}

Move :: struct {
	from:   string,
	vector: Coordinates,
}

Between :: struct {
	location1: string,
	location2: string,
}

Operation :: union {
	DirectCoordinates,
	Move,
	Between,
}
Instruction :: struct {
	location:  string,
	operation: Operation,
}

parse_input :: proc(input: []string) -> map[string]Instruction {

	instructions := make(map[string]Instruction)

	for line in input {
		splits := strings.split(line, " is ")
		location := splits[0]
		operation_string := splits[1]

		instruction: Instruction

		if strings.contains(operation_string, "between") {
			splits := strings.split(operation_string, "between ")
			splits = strings.split(splits[1], " and ")
			location1 := splits[0]
			location2 := splits[1]
			instruction = Instruction {
				location = location,
				operation = Between{location1 = location1, location2 = location2},
			}

		} else if strings.contains(operation_string, "from") {
			splits := strings.split(operation_string, " ")
			vector_string := splits[0]
			coordinates := strings.split(vector_string, ",")
			x, _ := strconv.parse_int(coordinates[0])
			y, _ := strconv.parse_int(coordinates[1])

			from := splits[2]
			instruction = Instruction {
				location = location,
				operation = Move{vector = Coordinates{x = x, y = y}, from = from},
			}

		} else {
			splits = strings.split(operation_string, " ")

			coordinates_string := splits[1]
			splits = strings.split(coordinates_string, ",")
			x, _ := strconv.parse_int(splits[0])
			y, _ := strconv.parse_int(splits[1])
			instruction = Instruction {
				location = location,
				operation = DirectCoordinates{coordinates = Coordinates{x = x, y = y}},
			}
		}

		instructions[instruction.location] = instruction
	}

	return instructions
}

execute :: proc(instruction: Instruction, instructions: map[string]Instruction) -> Coordinates {
	log.debug(instruction)
	assert(instruction.location != "")

	coordinates: Coordinates
	switch v in instruction.operation {
	case DirectCoordinates:
		coordinates = v.coordinates
	case Move:
		source_location_instruction := instructions[v.from]
		source_location := execute(source_location_instruction, instructions)
		coordinates = Coordinates {
			x = v.vector.x + source_location.x,
			y = v.vector.y + source_location.y,
		}
	case Between:
		location1_instruction := instructions[v.location1]
		location2_instruction := instructions[v.location2]
		location1 := execute(location1_instruction, instructions)
		location2 := execute(location2_instruction, instructions)
		coordinates = Coordinates {
			x = location1.x + (location2.x - location1.x) / 2,
			y = location1.y + (location2.y - location1.y) / 2,
		}
	}

	log.debugf("instruction %s = %d %d", instruction.location, coordinates.x, coordinates.y)
	return coordinates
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

	input := helpers.Load(7, test = false)
	instructions := parse_input(input)
	defer (delete(instructions))

	shovel_instruction := instructions["SHOVEL"]
	result := execute(shovel_instruction, instructions)
	fmt.printfln("%s", result)

	x_instruction := instructions["X"]
	result = execute(x_instruction, instructions)
	fmt.printfln("%s", result)
}
