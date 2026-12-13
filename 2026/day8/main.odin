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

        letters := seed[step-1 : step -1 + step]

        letters_reversed := strings.reverse(letters)

        to_delete := seed
        seed = fmt.aprintf("%s%s", seed, letters_reversed)

        delete(to_delete)
        delete(letters_reversed)

        if len(seed) >= start - 1 + length {
            password := strings.clone(seed[start-1 : start - 1 + length])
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
    fmt.println(start)

    // TODO dont create new seed in a loop, try to CALCULATE each character separately instead
    return ""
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
	log.debug(seed, pass_start, pass_length)

    password := part1(seed, pass_start, pass_length)
    fmt.println(password)
    delete(password)

    password_part2 := part1(seed, pass_start + 100000000000000, pass_length)
    fmt.println(password_part2)
}
