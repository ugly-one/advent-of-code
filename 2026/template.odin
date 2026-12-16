package main

import "core:log"
import helpers "../shared"
import "core:fmt"
import "core:strings"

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

    input := helpers.Load(DAY, test = true)

    log.debug(input)
}

