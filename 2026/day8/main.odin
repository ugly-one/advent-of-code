package main

import helpers "../shared"
import "core:fmt"
import "core:log"
import "core:strconv"
import "core:strings"

part1 :: proc(seed: string, start: int, length: int) -> string {
	seed := strings.clone(seed)
	step := 1
	for {
		if step > 9999999 {
			fmt.println("????")
			delete(seed)
			break
		}

		letters := seed[step - 1:step - 1 + step]

		letters_reversed := strings.reverse(letters)

		to_delete := seed
		seed = fmt.aprintf("%s%s", seed, letters_reversed)

		delete(to_delete)
		delete(letters_reversed)

		if len(seed) >= start - 1 + length {
			password := strings.clone(seed[start - 1:start - 1 + length])
			delete(seed)
			return password
		}
		step += 1

		if step % 100 == 0 {
			log.debug(step)
		}
	}

	return ""
}

part2 :: proc(seed: string, start: int, length: int) -> string {

	seed_len := len(seed)

    password := strings.builder_make()

	for index_in_password := 0; index_in_password < length; index_in_password += 1 {

        log.debugf("########### new letter ############")
		index_to_check := start - 1 + index_in_password

		for i := 1; i < 100; i += 1 {

			if index_to_check < seed_len {
				log.debugf(
					"letter with index %d comes from index %d in seed %c ",
					index_in_password,
					index_to_check,
                    seed[index_to_check]
				)
                strings.write_byte(&password, seed[index_to_check])
				break
			}

			sum := seed_len
			step := 1
			for {

				sum += step
				if sum > index_to_check {
					break
				}

				step += 1
			}

			offset_from_right := sum - index_to_check
			index_to_check = step -1 + offset_from_right -1
			log.debugf(
				"step nr %d added target letter. \n  After adding, total length = %d.\n  index_to_check = %d \n  offset_from_right: %d",
				step,
				sum,
                index_to_check,
                offset_from_right

			)

		}
	}
	return strings.to_string(password)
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

	input := helpers.Load(8, test = false)
	log.debug(input)

	seed_splits := strings.split(input[0], " ")
	seed := seed_splits[1]

	pass_start_splits := strings.split(input[1], ": ")
	pass_start, _ := strconv.parse_int(pass_start_splits[1])

	pass_length_splits := strings.split(input[2], ": ")
	pass_length, _ := strconv.parse_int(pass_length_splits[1])

	password := part1(seed, pass_start, pass_length)
	fmt.println(password)
	delete(password)

	password_part2 := part2(seed, pass_start + 100000000000000, pass_length)
	fmt.println(password_part2)
    delete(password_part2)

}
