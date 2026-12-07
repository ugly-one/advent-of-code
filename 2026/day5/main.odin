package main

import helpers "../shared"
import "core:fmt"
import "core:log"
import "core:math"
import "core:strconv"
import "core:strings"
import "core:unicode/utf8"

Append :: struct {
	value: int,
}
Multiply :: struct {
	value: int,
}
Divide :: struct {
	value: int,
}
Replace :: struct {
	from: rune,
	to:   rune,
}
Octal :: struct {}
Backspace :: struct {}

Operation :: union {
	Append,
	Multiply,
	Divide,
	Replace,
	Octal,
	Backspace,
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

	log.debug(execute_press(0, Append{value = 9}))
	log.debug(execute_press(1, Append{value = 9}))
	log.debug(execute_press(1, Divide{value = 9}))
	log.debug(execute_press(34, Divide{value = 9}))
	log.debug(execute_press(2, Multiply{value = 9}))
	log.debug(execute_press(123, Octal{}))
	log.debug(execute_press(173, Octal{}))
	log.debug(execute_press(173, Backspace{}))
	log.debug(execute_press(0, Backspace{}))
	log.debug(execute_press(2, Backspace{}))
	log.debug(execute_press(101, Replace{from = '1', to = '8'}))

	operations := []Operation {
		Append{value = 9},
		Multiply{value = 9},
		Divide{value = 2},
		Replace{from = '1', to = '9'},
		Octal{},
		Backspace{},
	}
	sum := run_part1(operations)
	fmt.println(sum)

	sum = run_part2(operations)
	fmt.println(sum)

	operations = []Operation {
		Replace{from = '1', to = '9'},
		Octal{},
		Multiply{value = 9},
		Append{value = 3},
		Replace{from = '0', to = '9'},
		Backspace{},
		Divide{value = 2},
		Multiply{value = 8},
		Append{value = 7},
	}
	sum = run_part1(operations)
	fmt.println(sum)

    sum = run_part2(operations)
	fmt.println(sum)
}

press :: proc(
	current_number: int,
	pressed_counter: int,
	operations: []Operation,
	all_generated_numbers: ^map[int]bool,
) {
	if pressed_counter >= 3 {
		return
	}

	for operation in operations {
		new_number := execute_press(current_number, operation)
		all_generated_numbers[new_number] = true
		press(new_number, pressed_counter + 1, operations, all_generated_numbers)
	}
}

press_part2 :: proc(
	current_number: int,
	pressed_counter: int,
	operations: []Operation,
	all_generated_numbers: ^map[int]int,
    sum: int
) {
    // log.debug(sum)
    // log.debug(all_generated_numbers)
	for operation in operations {
		new_number := execute_press(current_number, operation)
		if new_number > 9999 {
			continue
		}

		new_pressed_counter := pressed_counter + 1

		value, ok := all_generated_numbers[new_number]
		if !ok {
			all_generated_numbers[new_number] = new_pressed_counter
			press_part2(new_number, new_pressed_counter, operations, all_generated_numbers, sum + new_number)
		}
	}
}

execute_press :: proc(number: int, operation: Operation) -> int {
	switch op in operation {
	case Append:
		if number == 0 {
			return op.value
		}
		return number * 10 + op.value
	case Multiply:
		return number * op.value
	case Divide:
		return number / op.value
	case Replace:
		number_string := fmt.aprint(number)
		log.debug(number_string)
		new_number := make([dynamic]rune)

		for char in number_string {
			if char == op.from {
				append(&new_number, op.to)
			} else {
				append(&new_number, char)
			}
		}

		new_number_string, _ := utf8.runes_to_string(new_number[:])
		new_number_int, _ := strconv.parse_int(new_number_string)
		return new_number_int
	case Octal:
		if number == 0 {
			return 0
		}

		oct_str := fmt.aprintf("%o", number)
		oct, _ := strconv.parse_int(oct_str)
		return oct
	case Backspace:
		return number / 10
	}
	return 0
}

run_part1 :: proc(operations: []Operation) -> int {
	log.debug(operations)

	result := make(map[int]bool)
	result[0] = true
	press(0, 0, operations, &result)

	sum := 0
	for press, _ in result {
		sum += press
	}

	return sum
}

run_part2 :: proc(operations: []Operation) -> int {

	result := make(map[int]int)

	press_part2(0, 0, operations, &result, 0)
	sum := 0
	for press, _ in result {
		sum += press
	}

	return sum
}
