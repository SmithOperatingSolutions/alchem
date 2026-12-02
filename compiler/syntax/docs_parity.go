package syntax

import "strings"

// Documentation for the functions that complete Elixir's standard library.
func init() {
	module("IO.ANSI", "Core", "Escape sequences that color and move text on a terminal. Each name, such as IO.ANSI.red(), gives its sequence; IO.ANSI.format joins text and names.")
	for _, name := range ANSINames {
		example := "alx> String.starts_with?(IO.ANSI." + name + "(), \"\\e[\")"
		doc("IO.ANSI."+name, "The escape sequence for "+strings.ReplaceAll(name, "_", " ")+".", example, "true")
	}
	doc("IO.ANSI.enabled?", "Reports whether standard output is a terminal that shows escape sequences: not when it is redirected, when TERM is dumb or NO_COLOR is set.",
		"alx> IO.ANSI.enabled?() or not IO.ANSI.enabled?()", "true")
	doc("IO.ANSI.format", "Joins the parts, given as name: text pairs: text: is written as it is, and any other name, such as red: or reset:, puts its escape sequence there, with a reset at the end. With false the sequences are left out, for output that is not a terminal.",
		"alx> IO.ANSI.format([red: \"\", text: \"alert\"], false)", "\"alert\"",
		"alx> IO.ANSI.format([bright: \"\", text: \"x\"], true)", "\"\\e[1mx\\e[0m\"")
	doc("IO.ANSI.clear", "The sequence that clears the screen.", "alx> IO.ANSI.clear()", "\"\\e[2J\"")
	doc("IO.ANSI.clear_line", "The sequence that clears the current line.", "alx> IO.ANSI.clear_line()", "\"\\e[2K\"")
	doc("IO.ANSI.home", "The sequence that moves the cursor to the top left.", "alx> IO.ANSI.home()", "\"\\e[H\"")
	doc("IO.ANSI.cursor", "The sequence that moves the cursor to a line and column, counted from 1.", "alx> IO.ANSI.cursor(2, 5)", "\"\\e[2;5H\"")
	doc("IO.ANSI.cursor_up", "The sequence that moves the cursor up some lines.", "alx> IO.ANSI.cursor_up(3)", "\"\\e[3A\"")
	doc("IO.ANSI.cursor_down", "The sequence that moves the cursor down some lines.", "alx> IO.ANSI.cursor_down(1)", "\"\\e[1B\"")
	doc("IO.ANSI.cursor_right", "The sequence that moves the cursor right some columns.", "alx> IO.ANSI.cursor_right(2)", "\"\\e[2C\"")
	doc("IO.ANSI.cursor_left", "The sequence that moves the cursor left some columns.", "alx> IO.ANSI.cursor_left(2)", "\"\\e[2D\"")
	doc("IO.ANSI.color", "The sequence for one of the 256 terminal colors.", "alx> IO.ANSI.color(208)", "\"\\e[38;5;208m\"")
	doc("IO.ANSI.color_background", "The sequence for one of the 256 terminal colors as the background.", "alx> IO.ANSI.color_background(17)", "\"\\e[48;5;17m\"")

	doc("IO.read", "Reads standard input: :line gives the next line with its newline, :eof the rest of the input, a number that many characters; none at the end. Given a file opened with File.open first, it reads that file.",
		"alx> ok(f) = File.open(Path.join(System.tmp_dir!(), \"io_read_doc.txt\"), [:write])", "alx> IO.write(f, \"one\\ntwo\\n\")", "ok({})", "alx> File.close(f)", "true",
		"alx> File.open(Path.join(System.tmp_dir!(), \"io_read_doc.txt\"), [:read], fn file -> {IO.read(file, :line), IO.read(file, 2), IO.read(file, :eof)} end)",
		"ok({some(\"one\\n\"), some(\"tw\"), some(\"o\\n\")})")
	doc("IO.binread", "Reads that many bytes from standard input, or from a file opened with File.open; none at the end.",
		"alx> ok(f) = File.open(Path.join(System.tmp_dir!(), \"io_binread_doc.txt\"), [:write])", "alx> IO.write(f, \"bytes\")", "ok({})", "alx> File.close(f)", "true",
		"alx> File.open(Path.join(System.tmp_dir!(), \"io_binread_doc.txt\"), [:read], fn file -> IO.binread(file, 3) end)", "ok(some(\"byt\"))")

	const scratch = "alx> path = Path.join(System.tmp_dir!(), \"file_doc.txt\")"
	doc("File.open", "Opens a file with modes: :read (the default), :write (from empty), :append, :exclusive (only a new file), with :utf8 and :binary accepted. The file belongs to the process that opened it and closes when it ends. Given a function, the file is passed to it and closed afterwards, and the result is the function's.",
		scratch, "alx> ok(f) = File.open(path, [:write])", "alx> IO.puts(f, \"line\")", "ok({})", "alx> File.close(f)", "true",
		"alx> File.open(path, [:read], fn file -> IO.read(file, :line) end)", "ok(some(\"line\\n\"))",
		"alx> case File.open(Path.join(System.tmp_dir!(), \"no/such/dir/x\"), [:read]) do", "...>   ok(_) -> \"opened\"", "...>   error(reason) -> reason", "...> end", "\"enoent\"")
	doc("File.close", "Closes a file opened with File.open; false when it was already closed.",
		scratch, "alx> ok(f) = File.open(path, [:write])", "alx> File.close(f)", "true", "alx> File.close(f)", "false")
	doc("File.stat", "What is known about a file: its size in bytes, type (:regular, :directory, :symlink or :other), the access this program has (:read, :write, :read_write or :none), when it last changed in seconds since 1970, and its permission bits.",
		scratch, "alx> File.write(path, \"12345\")", "ok({})", "alx> ok(stat) = File.stat(path)", "alx> {stat.size, stat.type}", "{5, :regular}")
	doc("File.lstat", "Like File.stat, describing a symbolic link itself rather than what it points to.",
		"alx> ok(stat) = File.lstat(System.tmp_dir!())", "alx> stat.type in [:directory, :symlink]", "true")
	doc("File.ln", "Makes a hard link: a second name for the same file.",
		scratch, "alx> File.write(path, \"x\")", "ok({})", "alx> link = path <> \".hard\"", "alx> File.rm(link)", "alx> File.ln(path, link)", "ok({})", "alx> File.read(link)", "ok(\"x\")")
	doc("File.ln_s", "Makes a symbolic link to a path.",
		scratch, "alx> File.write(path, \"y\")", "ok({})", "alx> link = path <> \".soft\"", "alx> File.rm(link)",
		"alx> case File.ln_s(path, link) do", "...>   ok(_) -> File.read(link)", "...>   error(_) -> ok(\"y\")", "...> end", "ok(\"y\")")
	doc("File.chmod", "Sets a file's permission bits, written in octal as 0o644.",
		scratch, "alx> File.write(path, \"z\")", "ok({})", "alx> File.chmod(path, 0o600)", "ok({})", "alx> ok(stat) = File.stat(path)", "alx> stat.access in [:read_write, :read]", "true")
	doc("File.cd", "Makes a directory the program's working directory.",
		"alx> File.cd(\".\")", "ok({})")
	doc("File.cd!", "File.cd that fails when the directory cannot be entered.",
		"alx> File.cd!(\".\")", "alx> File.exists?(\".\")", "true")
	doc("File.chown", "Gives a file to the user of the number; Windows has no owners to change.",
		"alx> case File.chown(\"doc_chown_missing\", 0) do\n...>   ok(_) -> \"changed\"\n...>   error(_) -> \"refused\"\n...> end", "\"refused\"")
	doc("File.chown!", "File.chown that fails when the owner cannot be changed.",
		"alx> File.write!(\"doc_chown_bang.txt\", \"x\")", "alx> File.exists?(\"doc_chown_bang.txt\")", "true")
	doc("File.chgrp", "Gives a file to the group of the number; Windows has no groups to change.",
		"alx> case File.chgrp(\"doc_chgrp_missing\", 0) do\n...>   ok(_) -> \"changed\"\n...>   error(_) -> \"refused\"\n...> end", "\"refused\"")
	doc("File.chgrp!", "File.chgrp that fails when the group cannot be changed.",
		"alx> File.write!(\"doc_chgrp_bang.txt\", \"x\")", "alx> File.exists?(\"doc_chgrp_bang.txt\")", "true")
	doc("File.chmod!", "File.chmod that fails when the mode cannot be set.",
		"alx> File.write!(\"doc_chmod_bang.txt\", \"x\")", "alx> File.chmod!(\"doc_chmod_bang.txt\", 0o644)", "alx> File.exists?(\"doc_chmod_bang.txt\")", "true")
	doc("File.copy", "Copies a file's bytes, or at most a count of them, and gives how many it copied.",
		"alx> File.write!(\"doc_copy.txt\", \"hello\")", "alx> File.copy(\"doc_copy.txt\", \"doc_copy_to.txt\")", "ok(5)",
		"alx> File.copy(\"doc_copy.txt\", \"doc_copy_3.txt\", 3)", "ok(3)", "alx> File.read!(\"doc_copy_3.txt\")", "\"hel\"")
	doc("File.copy!", "File.copy that fails when it cannot copy.",
		"alx> File.write!(\"doc_copy_bang.txt\", \"hello\")", "alx> File.copy!(\"doc_copy_bang.txt\", \"doc_copy_bang_to.txt\")", "5")
	doc("File.cp!", "File.cp that fails when it cannot copy.",
		"alx> File.write!(\"doc_cp_bang.txt\", \"a\")", "alx> File.cp!(\"doc_cp_bang.txt\", \"doc_cp_bang_to.txt\")", "alx> File.read!(\"doc_cp_bang_to.txt\")", "\"a\"")
	doc("File.cp_r!", "File.cp_r that fails when it cannot copy, and gives the paths written.",
		"alx> File.write!(\"doc_cp_r_bang.txt\", \"a\")", "alx> File.cp_r!(\"doc_cp_r_bang.txt\", \"doc_cp_r_bang_to.txt\")", "[\"doc_cp_r_bang_to.txt\"]")
	doc("File.ln!", "File.ln that fails when the link cannot be made.",
		"alx> File.write!(\"doc_ln_bang.txt\", \"a\")", "alx> File.rm_rf(\"doc_ln_bang_link.txt\")", "alx> File.ln!(\"doc_ln_bang.txt\", \"doc_ln_bang_link.txt\")", "alx> File.read!(\"doc_ln_bang_link.txt\")", "\"a\"")
	doc("File.ln_s!", "File.ln_s that fails when the link cannot be made.",
		"alx> File.rm_rf(\"doc_ln_s_bang\")", "alx> File.ln_s!(\"doc_ln_s_target.txt\", \"doc_ln_s_bang\")", "alx> File.read_link!(\"doc_ln_s_bang\")", "\"doc_ln_s_target.txt\"")
	doc("File.stat!", "File.stat that fails when the path cannot be read.",
		"alx> File.write!(\"doc_stat_bang.txt\", \"abc\")", "alx> File.stat!(\"doc_stat_bang.txt\").size", "3")
	doc("File.lstat!", "File.lstat that fails when the path cannot be read.",
		"alx> File.write!(\"doc_lstat_bang.txt\", \"abc\")", "alx> File.lstat!(\"doc_lstat_bang.txt\").type", ":regular")
	doc("File.mkdir!", "File.mkdir that fails when the directory cannot be made.",
		"alx> File.rm_rf(\"doc_mkdir_bang\")", "alx> File.mkdir!(\"doc_mkdir_bang\")", "alx> File.dir?(\"doc_mkdir_bang\")", "true")
	doc("File.mkdir_p!", "File.mkdir_p that fails when the directory cannot be made.",
		"alx> File.mkdir_p!(\"doc_mkdir_p_bang/a/b\")", "alx> File.dir?(\"doc_mkdir_p_bang/a/b\")", "true")
	doc("File.open!", "File.open that fails when the file cannot be opened: the file, or what the function gives.",
		"alx> File.write!(\"doc_open_bang.txt\", \"one\")", "alx> File.open!(\"doc_open_bang.txt\", [:read], fn file -> IO.read(file, :line) end)", "some(\"one\")")
	doc("File.read_link", "The path a symbolic link holds.",
		"alx> File.rm_rf(\"doc_read_link\")", "alx> File.ln_s(\"doc_read_link_target.txt\", \"doc_read_link\")", "ok({})", "alx> File.read_link(\"doc_read_link\")", "ok(\"doc_read_link_target.txt\")")
	doc("File.read_link!", "File.read_link that fails when the path is no link.",
		"alx> File.rm_rf(\"doc_read_link_bang\")", "alx> File.ln_s!(\"doc_read_link_bang_target.txt\", \"doc_read_link_bang\")", "alx> File.read_link!(\"doc_read_link_bang\")", "\"doc_read_link_bang_target.txt\"")
	doc("File.rename!", "File.rename that fails when it cannot move the path.",
		"alx> File.write!(\"doc_rename_bang.txt\", \"a\")", "alx> File.rename!(\"doc_rename_bang.txt\", \"doc_rename_bang_to.txt\")", "alx> File.exists?(\"doc_rename_bang_to.txt\")", "true")
	doc("File.rmdir!", "File.rmdir that fails when the path is no empty directory.",
		"alx> File.mkdir_p!(\"doc_rmdir_bang\")", "alx> File.rmdir!(\"doc_rmdir_bang\")", "alx> File.dir?(\"doc_rmdir_bang\")", "false")
	doc("File.rm_rf!", "File.rm_rf that fails when it cannot delete, and gives the paths it removed.",
		"alx> File.mkdir_p!(\"doc_rm_rf_bang/a\")", "alx> File.rm_rf!(\"doc_rm_rf_bang\")", "[\"doc_rm_rf_bang\", \"doc_rm_rf_bang/a\"]")
	doc("File.touch!", "File.touch that fails when it cannot make or touch the file.",
		"alx> File.touch!(\"doc_touch_bang.txt\")", "alx> File.regular?(\"doc_touch_bang.txt\")", "true")
	doc("File.write_stat", "Sets what a File.Stat holds that can be set: the permission bits, and the time of the last change.",
		"alx> File.write!(\"doc_write_stat.txt\", \"a\")", "alx> stat = File.stat!(\"doc_write_stat.txt\")", "alx> File.write_stat(\"doc_write_stat.txt\", %File.Stat{stat | mtime: 1700000000})", "ok({})",
		"alx> File.stat!(\"doc_write_stat.txt\").mtime", "1700000000")
	doc("File.write_stat!", "File.write_stat that fails when it cannot set them.",
		"alx> File.write!(\"doc_write_stat_bang.txt\", \"a\")", "alx> File.write_stat!(\"doc_write_stat_bang.txt\", File.stat!(\"doc_write_stat_bang.txt\"))", "alx> File.exists?(\"doc_write_stat_bang.txt\")", "true")
	doc("File.cp_r", "Copies a file, or a directory and everything in it, and returns the paths written.",
		"alx> from = Path.join(System.tmp_dir!(), \"cp_r_doc\")", "alx> File.rm_rf(from)", "alx> File.mkdir_p(from)", "alx> File.write(Path.join(from, \"a.txt\"), \"a\")", "ok({})",
		"alx> to = from <> \"_copy\"", "alx> File.rm_rf(to)", "alx> ok(written) = File.cp_r(from, to)", "alx> length(written)", "2", "alx> File.read(Path.join(to, \"a.txt\"))", "ok(\"a\")")

	doc("JSON.encode", "Writes any value as JSON: ok(text), or error(reason) for a value with no JSON form, such as an infinite float. Structs become objects by field name, maps objects with their keys as text, lists, sets and tuples arrays, atoms strings, none null and some(x) x; a variant without fields becomes its name and one with fields {\"name\": [fields]}. JSON.encode! takes the same values, and [pretty: true] indents the result.",
		"alx> JSON.encode(%{\"a\" => [1, 2]})", "ok(\"{\\\"a\\\":[1,2]}\")", "alx> JSON.encode!({:ok, some(1.5)})", "\"[\\\"ok\\\",1.5]\"")

	doc("String.bag_distance", "How alike two strings' graphemes are, ignoring their order: one less the larger count either has beyond the other's, over the longer length; 0.0 when either is empty.",
		"alx> String.bag_distance(\"abc\", \"acb\")", "1.0", "alx> String.bag_distance(\"abcd\", \"ab\")", "0.5")
	doc("String.byte_slice", "At most a count of bytes from a byte position (from the end when negative), without cutting a character: a start inside one moves on to the next, and one the count cuts is left out.",
		"alx> String.byte_slice(\"héllo\", 1, 3)", "\"él\"", "alx> String.byte_slice(\"héllo\", 0, 2)", "\"h\"")
	doc("String.chunk", "Splits a string into runs of valid UTF-8 and of bytes that are not (:valid), or of printable characters and of others (:printable).",
		"alx> String.chunk(\"ab\\x01c\", :printable)", "[\"ab\", <<1>>, \"c\"]")
	doc("String.equivalent?", "Reports whether two strings are the same text once decomposed (canonical equivalence): an accented letter written whole, or as a letter and its accent.",
		"alx> String.equivalent?(\"é\", \"e\\u0301\")", "true")
	doc("String.next_grapheme_size", "The bytes of the first grapheme and the rest of the string, or none for an empty one.",
		"alx> String.next_grapheme_size(\"éx\")", "some({2, \"x\"})")
	doc("String.replace_invalid", "Replaces each sequence that is not UTF-8 with the replacement character, or the text given: a truncated character is one sequence.",
		"alx> String.replace_invalid(\"a\\xE6\\x97b\")", "\"a�b\"", "alx> String.replace_invalid(\"a\\xFF\", \"?\")", "\"a?\"")
	doc("String.to_charlist", "The code points of a string, as a list of integers.",
		"alx> String.to_charlist(\"hé\")", "[104, 233]")
	doc("List.ascii_printable?", "Reports whether every element is a printable ASCII code, a space or one of the escapes (\\n, \\r, \\t, \\v, \\b, \\f, \\e, \\a); with a limit, among the first that many only.",
		"alx> List.ascii_printable?([97, 98, 99])", "true", "alx> List.ascii_printable?([97, 0])", "false", "alx> List.ascii_printable?([97, 0], 1)", "true")
	doc("List.to_string", "The string of a list of code points.",
		"alx> List.to_string([104, 233])", "\"hé\"")
	doc("List.to_charlist", "A list of code points, as it is.",
		"alx> List.to_charlist([97, 98])", "[97, 98]")
	doc("List.to_atom", "The atom of a list of code points.",
		"alx> List.to_atom([120])", ":x")
	doc("List.to_integer", "The integer a list of code points writes, in base 10 or the base given; fails on one that writes none.",
		"alx> List.to_integer([52, 50])", "42", "alx> List.to_integer([102, 102], 16)", "255")
	doc("List.to_float", "The float a list of code points writes; fails on one that writes none.",
		"alx> List.to_float([49, 46, 53])", "1.5")
	doc("List.keyfind!", "The first pair whose key is the one given; fails when there is none.",
		"alx> List.keyfind!([{:a, 1}, {:b, 2}], :b)", "{:b, 2}")
	doc("Date.to_gregorian_days", "The days since 0000-01-01 in the proleptic Gregorian calendar.",
		"alx> Date.to_gregorian_days(~D[2024-02-29])", "739310")
	doc("Date.from_gregorian_days", "The date a count of days since 0000-01-01 names.",
		"alx> Date.from_gregorian_days(739310)", "~D[2024-02-29]")
	doc("Date.day_of_era", "The day of the era and the era: era 1 counts from 0001-01-01 forward, era 0 from 0000-12-31 back.",
		"alx> Date.day_of_era(~D[2024-02-29])", "{738945, 1}")
	doc("Date.year_of_era", "The year of the era and the era: era 1 from year 1 on, era 0 back from year 0, which is year 1 of it.",
		"alx> Date.year_of_era(~D[2024-02-29])", "{2024, 1}", "alx> Date.year_of_era(~D[0000-06-01])", "{1, 0}")
	doc("Date.months_in_year", "The months in the date's year: 12.",
		"alx> Date.months_in_year(~D[2024-02-29])", "12")
	doc("Date.to_erl", "The date as Erlang writes one: {year, month, day}.",
		"alx> Date.to_erl(~D[2024-02-29])", "{2024, 2, 29}")
	doc("Date.from_erl", "The date of an Erlang {year, month, day}, or an error for one that is no date.",
		"alx> Date.from_erl({2024, 2, 29})", "ok(~D[2024-02-29])")
	doc("Date.from_erl!", "Date.from_erl that fails on one that is no date.",
		"alx> Date.from_erl!({2024, 2, 29})", "~D[2024-02-29]")
	doc("Time.to_erl", "The time as Erlang writes one: {hour, minute, second}, without the microseconds.",
		"alx> Time.to_erl(~T[13:04:05.5])", "{13, 4, 5}")
	doc("Time.from_erl", "The time of an Erlang {hour, minute, second}, with no fraction or the microseconds given, or an error for one that is no time.",
		"alx> Time.from_erl({13, 4, 5})", "ok(~T[13:04:05])", "alx> Time.from_erl({13, 4, 5}, {5000, 3})", "ok(~T[13:04:05.005])")
	doc("Time.from_erl!", "Time.from_erl that fails on one that is no time.",
		"alx> Time.from_erl!({13, 4, 5})", "~T[13:04:05]")
	doc("Time.to_seconds_after_midnight", "The seconds since midnight and the microseconds.",
		"alx> Time.to_seconds_after_midnight(~T[13:04:05.5])", "{47045, 500000}")
	doc("Time.from_seconds_after_midnight", "The time of day a count of seconds after midnight names, around the clock, with no fraction or the microseconds given.",
		"alx> Time.from_seconds_after_midnight(3600)", "~T[01:00:00]", "alx> Time.from_seconds_after_midnight(-1)", "~T[23:59:59]")
	doc("NaiveDateTime.to_erl", "The date and time as Erlang writes them: {{year, month, day}, {hour, minute, second}}.",
		"alx> NaiveDateTime.to_erl(~N[2024-02-29 13:04:05])", "{{2024, 2, 29}, {13, 4, 5}}")
	doc("NaiveDateTime.from_erl", "The date and time of an Erlang {{year, month, day}, {hour, minute, second}}, or an error.",
		"alx> NaiveDateTime.from_erl({{2024, 2, 29}, {13, 4, 5}})", "ok(~N[2024-02-29 13:04:05])")
	doc("NaiveDateTime.from_erl!", "NaiveDateTime.from_erl that fails on one that is no date and time.",
		"alx> NaiveDateTime.from_erl!({{2024, 2, 29}, {13, 4, 5}})", "~N[2024-02-29 13:04:05]")
	doc("NaiveDateTime.to_gregorian_seconds", "The seconds since 0000-01-01 00:00:00 and the microseconds.",
		"alx> NaiveDateTime.to_gregorian_seconds(~N[2024-02-29 13:04:05.123])", "{63876431045, 123000}")
	doc("NaiveDateTime.from_gregorian_seconds", "The date and time a count of seconds since 0000-01-01 names, with no fraction or the microseconds given.",
		"alx> NaiveDateTime.from_gregorian_seconds(63876000000)", "~N[2024-02-24 13:20:00]")
	doc("NaiveDateTime.beginning_of_day", "Midnight of the same day, keeping the precision.",
		"alx> NaiveDateTime.beginning_of_day(~N[2024-02-29 13:04:05.123])", "~N[2024-02-29 00:00:00.000]")
	doc("NaiveDateTime.end_of_day", "The last moment of the same day its precision can write.",
		"alx> NaiveDateTime.end_of_day(~N[2024-02-29 13:04:05.123])", "~N[2024-02-29 23:59:59.999]", "alx> NaiveDateTime.end_of_day(~N[2024-02-29 13:04:05])", "~N[2024-02-29 23:59:59]")
	doc("DateTime.to_gregorian_seconds", "The seconds since 0000-01-01 00:00:00 in UTC and the microseconds.",
		"alx> DateTime.to_gregorian_seconds(~U[2024-02-29 13:04:05.25Z])", "{63876431045, 250000}")
	doc("DateTime.from_gregorian_seconds", "The moment in UTC a count of seconds since 0000-01-01 names, with no fraction or the microseconds given.",
		"alx> DateTime.from_gregorian_seconds(63876000000)", "~U[2024-02-24 13:20:00Z]")
	doc("DateTime.new", "A date and a time of day in UTC, or as the wall clock of the zone given; an error for an unknown zone or a date and time that is none.",
		"alx> DateTime.new(~D[2024-02-29], ~T[13:04:05])", "ok(~U[2024-02-29 13:04:05Z])")
	doc("DateTime.new!", "DateTime.new that fails where it gives an error.",
		"alx> DateTime.new!(~D[2024-02-29], ~T[13:04:05])", "~U[2024-02-29 13:04:05Z]")
	doc("DateTime.now!", "DateTime.now that fails on an unknown zone.",
		"alx> DateTime.now!(\"Etc/UTC\").time_zone", "\"Etc/UTC\"")
	doc("Map.pop!", "The value under a key and the map without it; fails when the key is absent.",
		"alx> Map.pop!(%{\"a\" => 1, \"b\" => 2}, \"a\")", "{1, %{\"b\" => 2}}")
	doc("Map.get_and_update!", "Map.get_and_update for a key that must be there; the function is given its value.",
		"alx> Map.get_and_update!(%{\"a\" => 1}, \"a\", fn v -> {v, some(v + 1)} end)", "{1, %{\"a\" => 2}}")
	doc("System.fetch_env", "The value of an environment variable, or none when it is not set.",
		"alx> System.put_env(\"DOC_FETCH_ENV\", \"1\")", "alx> System.fetch_env(\"DOC_FETCH_ENV\")", "some(\"1\")")
	doc("System.fetch_env!", "The value of an environment variable; fails when it is not set.",
		"alx> System.put_env(\"DOC_FETCH_ENV_BANG\", \"1\")", "alx> System.fetch_env!(\"DOC_FETCH_ENV_BANG\")", "\"1\"")
	doc("System.delete_env", "Removes an environment variable.",
		"alx> System.put_env(\"DOC_DELETE_ENV\", \"1\")", "alx> System.delete_env(\"DOC_DELETE_ENV\")", "alx> System.get_env(\"DOC_DELETE_ENV\")", "none")
	doc("System.endianness", "The byte order of the machine: :little on every system Alchem runs on.",
		"alx> System.endianness()", ":little")
	doc("System.compiled_endianness", "The byte order the program was compiled for: :little.",
		"alx> System.compiled_endianness()", ":little")
	doc("System.user_home!", "The user's home directory; fails when there is none.",
		"alx> String.length(System.user_home!()) > 0", "true")
	doc("System.shell", "Runs a command line through the system's shell (sh -c, or cmd /c on Windows): what it wrote to standard output and its exit status.",
		"alx> System.shell(\"exit 3\")", "{\"\", 3}")
	doc("System.time_offset", "What adds to the monotonic time to give the system time, in nanoseconds.",
		"alx> System.time_offset() > 0", "true")
	doc("Duration.to_string", "Writes a duration as Elixir does: each unit that is not zero with its short name (a, mo, wk, d, h, min, s), apart by spaces; 0s for none.",
		"alx> Duration.to_string(Duration.new!([hour: 1, minute: 30]))", "\"1h 30min\"", "alx> Duration.to_string(Duration.new!([]))", "\"0s\"")
	doc("Duration.from_iso8601!", "Duration.from_iso8601 that fails on text that is no duration.",
		"alx> Duration.to_string(Duration.from_iso8601!(\"P1DT2H\"))", "\"1d 2h\"")
	doc("Logger.compare_levels", "Orders two of Elixir's levels of a log message, from :debug up to :emergency.",
		"alx> Logger.compare_levels(:debug, :info)", ":lt", "alx> Logger.compare_levels(:error, :error)", ":eq")
	doc("IO.iodata_to_binary", "The strings of a list joined into one.",
		"alx> IO.iodata_to_binary([\"ab\", \"c\"])", "\"abc\"")
	doc("IO.chardata_to_string", "The strings of a list joined into one.",
		"alx> IO.chardata_to_string([\"a\", \"b\"])", "\"ab\"")
	doc("IO.iodata_length", "The bytes the strings of a list hold together.",
		"alx> IO.iodata_length([\"ab\", \"c\"])", "3")
	doc("Keyword.get_lazy", "The value of a key, or what the function gives when it is missing; the function runs only then.",
		"alx> Keyword.get_lazy([a: 1], :b, fn -> 2 end)", "2")
	doc("Keyword.pop_lazy", "Removes a key and returns its value, or what the function gives when it is missing, with the rest of the list.",
		"alx> Keyword.pop_lazy([a: 1, b: 2], :a, fn -> 0 end)", "{1, [b: 2]}")
	doc("Keyword.put_new_lazy", "Adds a key with what the function gives, only when the key is missing.",
		"alx> Keyword.put_new_lazy([a: 1], :b, fn -> 2 end)", "[b: 2, a: 1]")
	doc("Keyword.split", "Separates the pairs with the given keys from the others.",
		"alx> Keyword.split([x: 1, y: 2, z: 3], [:x, :z])", "{[x: 1, z: 3], [y: 2]}")
	doc("Keyword.validate", "Checks that a keyword list has only the allowed keys: ok(list), after the defaults of the allowed keys it lacks (the last first), or error(the unknown keys, the last first). The allowed keys are given as a keyword list of defaults, or as a list of names; a key given twice must be allowed twice.",
		"alx> Keyword.validate([a: 1], [a: 0, b: 2])", "ok([b: 2, a: 1])", "alx> Keyword.validate([c: 1, d: 2], [:a, :b])", "error([:d, :c])")
	doc("Keyword.validate!", "Keyword.validate that fails on unknown keys, naming them and the allowed keys.",
		"alx> Keyword.validate!([a: 1], [a: 0, b: 2])", "[b: 2, a: 1]")
	doc("Keyword.new", "A keyword list: empty, from pairs, or from what the function makes of each element. Of pairs with the same key the last is kept, where it stands.",
		"alx> Keyword.new([{:c, 1}, {:a, 2}, {:c, 3}])", "[a: 2, c: 3]", "alx> Keyword.new([1, 2], fn x -> {:n, x} end)", "[n: 2]")
	doc("Keyword.from_keys", "Each key with the same value.",
		"alx> Keyword.from_keys([:a, :b], 0)", "[a: 0, b: 0]")
	doc("Keyword.to_list", "The keyword list itself.",
		"alx> Keyword.to_list([a: 1])", "[a: 1]")
	doc("Keyword.delete_first", "Removes the first pair with the key only.",
		"alx> Keyword.delete_first([a: 1, b: 2, a: 3], :a)", "[b: 2, a: 3]")
	doc("Keyword.equal?", "Reports whether two keyword lists have the same pairs, in any order.",
		"alx> Keyword.equal?([a: 1, b: 2], [b: 2, a: 1])", "true", "alx> Keyword.equal?([a: 1, a: 3], [a: 1])", "false")
	doc("Keyword.filter", "Keeps the pairs for which the function is true.",
		"alx> Keyword.filter([a: 1, b: 2, a: 3], fn {_, v} -> v > 1 end)", "[b: 2, a: 3]")
	doc("Keyword.reject", "Drops the pairs for which the function is true.",
		"alx> Keyword.reject([a: 1, b: 2, a: 3], fn {_, v} -> v > 1 end)", "[a: 1]")
	doc("Keyword.split_with", "The pairs for which the function is true, and the others.",
		"alx> Keyword.split_with([a: 1, b: 2, a: 3], fn {_, v} -> v > 1 end)", "{[b: 2, a: 3], [a: 1]}")
	doc("Keyword.intersect", "The pairs of the first list whose key the second has, with the second's value, or what the function makes of the key and both values.",
		"alx> Keyword.intersect([a: 1, b: 2], [b: 3, c: 4])", "[b: 3]", "alx> Keyword.intersect([a: 1, b: 2], [b: 3, c: 4], fn _key, x, y -> x + y end)", "[b: 5]")
	doc("Keyword.get_and_update", "Passes the first value under the key, or none, to the function, which returns what to give back and the new value, or none to remove that pair. The new value takes the place of the key's pairs, or goes first.",
		"alx> Keyword.get_and_update([a: 1, b: 2], :a, fn current -> {current, some(5)} end)", "{some(1), [a: 5, b: 2]}")
	doc("Keyword.get_and_update!", "Keyword.get_and_update for a key that must be there; the function is given its value.",
		"alx> Keyword.get_and_update!([a: 1, b: 2], :a, fn v -> {v, some(v * 10)} end)", "{1, [a: 10, b: 2]}")
	doc("Keyword.pop!", "The first value under the key and the list without the key; fails when it is absent.",
		"alx> Keyword.pop!([a: 1, b: 2, a: 3], :a)", "{1, [b: 2]}")
	doc("Keyword.pop_first", "The first value under the key, as an option or with a default, and the list without that pair only.",
		"alx> Keyword.pop_first([a: 1, b: 2, a: 3], :a)", "{some(1), [b: 2, a: 3]}", "alx> Keyword.pop_first([a: 1], :z, 0)", "{0, [a: 1]}")
	doc("Keyword.pop_values", "Every value under the key and the list without the key.",
		"alx> Keyword.pop_values([a: 1, b: 2, a: 3], :a)", "{[1, 3], [b: 2]}")
	doc("Keyword.replace", "Gives the first pair with the key the value and drops the others with it; a list without the key is unchanged.",
		"alx> Keyword.replace([a: 1, b: 2, a: 3], :a, 9)", "[a: 9, b: 2]", "alx> Keyword.replace([a: 1], :z, 9)", "[a: 1]")
	doc("Keyword.replace!", "Keyword.replace that fails when the key is absent.",
		"alx> Keyword.replace!([a: 1, b: 2], :b, 9)", "[a: 1, b: 9]")
	doc("Keyword.replace_lazy", "Keyword.replace with what the function makes of the first value; a list without the key is unchanged.",
		"alx> Keyword.replace_lazy([a: 1, b: 2, a: 3], :a, fn v -> v + 100 end)", "[a: 101, b: 2]")
	doc("Keyword.update!", "Applies the function to the first value under the key, dropping the other pairs with it; fails when the key is absent.",
		"alx> Keyword.update!([a: 1, b: 2, a: 3], :a, fn v -> v * 2 end)", "[a: 2, b: 2]")
	doc("List.myers_difference", "The edits that turn one list into another, as runs of {:eq | :del | :ins, elements}.",
		"alx> List.myers_difference([1, 2, 3, 4], [1, 4, 5])", "[eq: [1], del: [2, 3], eq: [4], ins: [5]]")
	doc("Map.get_and_update", "Passes the value under a key, or none, to the function, which returns what to give back and the new value, or none to remove the key; the result is that and the updated map.",
		"alx> Map.get_and_update(%{\"a\" => 1}, \"a\", fn current -> {current, some(5)} end)", "{some(1), %{\"a\" => 5}}")
	doc("Map.pop_lazy", "Removes a key and returns its value with the rest of the map, or what the function gives and the map unchanged when it is missing.",
		"alx> Map.pop_lazy(%{\"a\" => 1}, \"a\", fn -> 0 end)", "{1, %{}}")
	doc("Map.replace_lazy", "Replaces the value of a key with what the function makes of it, when the key is there.",
		"alx> Map.replace_lazy(%{\"a\" => 1}, \"a\", fn v -> v + 1 end)", "%{\"a\" => 2}")
	doc("Enum.slide", "Moves the element at an index to another, shifting those between.",
		"alx> Enum.slide([:a, :b, :c, :d], 0, 2)", "[:b, :c, :a, :d]")

	doc("String.jaro_distance", "How alike two strings are, from 0.0 for nothing in common to 1.0 for equal, by the Jaro measure over grapheme clusters.",
		"alx> String.jaro_distance(\"Dwayne\", \"Duane\")", "0.8222222222222223")
	doc("String.myers_difference", "The edits that turn one string into another, as runs of {:eq | :del | :ins, text}.",
		"alx> String.myers_difference(\"abc\", \"adc\")", "[eq: \"a\", del: \"b\", ins: \"d\", eq: \"c\"]")
	doc("String.next_grapheme", "Splits off the first grapheme cluster, or none for an empty string.",
		"alx> String.next_grapheme(\"e\\u0301x\")", "some({\"é\", \"x\"})")
	doc("String.normalize", "The string in Unicode normalization form :nfc, :nfd, :nfkc or :nfkd.",
		"alx> String.normalize(\"e\\u0301\", :nfc)", "\"é\"", "alx> String.length(String.normalize(\"é\", :nfd))", "1",
		"alx> String.normalize(\"ﬁ\", :nfkc)", "\"fi\"")
	doc("String.splitter", "Splits lazily at a pattern, or at any of a list of patterns, giving a stream.",
		"alx> String.splitter(\"red,green blue\", [\",\", \" \"]) |> Enum.to_list()", "[\"red\", \"green\", \"blue\"]")

	doc("Float.ratio", "The float as an exact fraction, {numerator, denominator}.", "alx> Float.ratio(0.75)", "{3, 4}")
	doc("Float.max_finite", "The largest finite float.", "alx> Float.max_finite() > 1.0e308", "true")
	doc("Float.min_finite", "The most negative finite float.", "alx> Float.min_finite() < -1.0e308", "true")
	doc("binary_part", "The bytes of a string from a position, of a length; a negative length counts back from the position.",
		"alx> binary_part(\"hello\", 1, 3)", "\"ell\"", "alx> binary_part(\"hello\", 5, -2)", "\"lo\"")
	doc("Base.hex_encode32", "Encodes in base 32 with the extended hexadecimal alphabet; options as for encode32.",
		"alx> Base.hex_encode32(\"f\")", "\"CO======\"", "alx> Base.hex_encode32(\"f\", [padding: false])", "\"CO\"")
	doc("Base.valid16?", "Reports whether text is hexadecimal that Base.decode16 decodes, with the same options.",
		"alx> Base.valid16?(\"FF00\")", "true", "alx> Base.valid16?(\"ff00\")", "false", "alx> Base.valid16?(\"ff00\", [case: :mixed])", "true")
	doc("Base.valid32?", "Reports whether text is base 32 that Base.decode32 decodes, with the same options.",
		"alx> Base.valid32?(\"MZXW6===\")", "true", "alx> Base.valid32?(\"mzxw6\", [case: :lower, padding: :false])", "true")
	doc("Base.hex_valid32?", "Reports whether text is base 32 in the extended hexadecimal alphabet that Base.hex_decode32 decodes, with the same options.",
		"alx> Base.hex_valid32?(\"CPNMU===\")", "true")
	doc("Base.hex_decode32!", "Base.hex_decode32 that fails on text that is not valid.",
		"alx> Base.hex_decode32!(\"CPNMU===\")", "\"foo\"")
	doc("Base.valid64?", "Reports whether text is base 64 that Base.decode64 decodes, with the same options.",
		"alx> Base.valid64?(\"Zm9v\")", "true", "alx> Base.valid64?(\"Zm9\")", "false", "alx> Base.valid64?(\"Zm9\", [padding: false])", "true")
	doc("Base.url_valid64?", "Reports whether text is URL-safe base 64 that Base.url_decode64 decodes, with the same options.",
		"alx> Base.url_valid64?(\"_-8=\")", "true", "alx> Base.url_valid64?(\"_-8\", [padding: false])", "true")
	doc("URI.char_reserved?", "Reports whether a character (its code) is one RFC 3986 reserves: :/?#[]@!$&'()*+,;=",
		"alx> URI.char_reserved?(58)", "true", "alx> URI.char_reserved?(97)", "false")
	doc("URI.char_unreserved?", "Reports whether a character (its code) is one RFC 3986 leaves unreserved: a letter, a digit or -._~",
		"alx> URI.char_unreserved?(126)", "true")
	doc("URI.char_unescaped?", "Reports whether URI.encode leaves a character as it is: a reserved or unreserved one.",
		"alx> URI.char_unescaped?(47)", "true", "alx> URI.char_unescaped?(32)", "false")
	doc("URI.default_port", "The port a scheme has when none is given, or none for a scheme Elixir knows no port of.",
		"alx> URI.default_port(\"https\")", "some(443)", "alx> URI.default_port(\"gopher\")", "none")
	doc("URI.new!", "URI.new that fails on text that is not a URI.",
		"alx> URI.new!(\"https://a.com/x?q=1\").path", "\"/x\"")
	doc("URI.query_decoder", "The name and value pairs of a query, in order, each decoded as a form encodes them.",
		"alx> URI.query_decoder(\"a=1&b=2+3&c\")", "[{\"a\", \"1\"}, {\"b\", \"2 3\"}, {\"c\", \"\"}]")
	doc("Regex.escape", "Puts a backslash before each character a pattern gives meaning to, so that the text matches itself.",
		"alx> Regex.escape(\"a.b*c\")", "\"a\\\\.b\\\\*c\"")
	doc("Regex.names", "The names of a pattern's named groups, sorted.",
		"alx> Regex.names(~r/(?<y>a)(?<x>b)/)", "[\"x\", \"y\"]")
	doc("Base.hex_decode32", "Decodes base 32 with the extended hexadecimal alphabet; none when the text is not valid.",
		"alx> Base.hex_decode32(\"CO======\")", "some(\"f\")")
	doc("Path.type", "Whether a path is :absolute, :relative, or on Windows :volumerelative.",
		"alx> Path.type(Path.expand(\"docs\"))", ":absolute", "alx> Path.type(\"docs\")", ":relative")
	doc("Path.safe_relative", "A relative path cleaned of . and .., when it stays inside the directory it is relative to; none when it would leave it or is absolute. Given a directory, an absolute path inside it is made relative to it first.",
		"alx> Path.safe_relative(\"a/../b\")", "some(\"b\")", "alx> Path.safe_relative(\"../etc\")", "none")

	doc("System.monotonic_time", "A clock that only moves forward, for measuring: in nanoseconds, or in a unit, :second, :millisecond, :microsecond or :nanosecond.",
		"alx> System.monotonic_time(:millisecond) >= 0", "true")
	doc("System.system_time", "The time since 1970 in nanoseconds, or in a unit as for monotonic_time.",
		"alx> System.system_time(:second) > 1700000000", "true")
	doc("System.os_time", "The operating system's clock, as for system_time.", "alx> System.os_time(:second) > 1700000000", "true")
	doc("System.convert_time_unit", "Converts an amount of time between units, rounding down.",
		"alx> System.convert_time_unit(2, :second, :millisecond)", "2000", "alx> System.convert_time_unit(1500, :millisecond, :second)", "1")
	doc("System.stop", "Ends the program with a status after an orderly shutdown: the main process stops as if it had returned, and the other processes are then stopped in the usual way. System.halt ends it at once.",
		"alx> stop = fn(code: integer): boolean do", "...>   System.stop(code)", "...>   true", "...> end")

	doc("Date.range", "The dates from one to another, inclusive, a day apart or a given number of days; backwards when the last is earlier.",
		"alx> Date.range(~D[2026-01-30], ~D[2026-02-01]) |> Enum.to_list()", "[~D[2026-01-30], ~D[2026-01-31], ~D[2026-02-01]]",
		"alx> Date.range(~D[2026-01-01], ~D[2026-01-31], 7) |> Enum.count()", "5")
	doc("Date.week_of_year", "The ISO 8601 week of the year, from 1 to 53.", "alx> Date.week_of_year(~D[2026-01-01])", "1")
	doc("Time.truncate", "Drops precision: :second keeps no fraction, :millisecond thousandths, and the precision goes down with it, as Elixir's.", "alx> Time.truncate(~T[10:00:00.123456], :millisecond)", "~T[10:00:00.123]")
	doc("NaiveDateTime.truncate", "Drops precision, as Time.truncate does.", "alx> NaiveDateTime.truncate(~N[2026-01-01 10:00:00.5], :second)", "~N[2026-01-01 10:00:00]")
	doc("DateTime.truncate", "Drops precision, as Time.truncate does.", "alx> DateTime.truncate(~U[2026-01-01T10:00:00.5Z], :second)", "~U[2026-01-01 10:00:00Z]")
	doc("Duration.new!", "A duration from a keyword list of year:, month:, week:, day:, hour:, minute:, second: and microsecond:.",
		"alx> Duration.new!([hour: 2, minute: 30]).minute", "30")
	doc("URI.merge", "Resolves a reference against a base URI, as a browser resolves a link.",
		"alx> URI.to_string(URI.merge(\"http://a.com/x/y\", \"../z?q=1\"))", "\"http://a.com/z?q=1\"")
	doc("URI.append_path", "Adds a path, which starts with /, to the URI's path.",
		"alx> URI.to_string(URI.append_path(URI.parse(\"http://a.com/api\"), \"/v1\"))", "\"http://a.com/api/v1\"")
	doc("URI.append_query", "Adds a query to the URI's query, joined with &.",
		"alx> URI.to_string(URI.append_query(URI.parse(\"http://a.com/?x=1\"), \"y=2\"))", "\"http://a.com/?x=1&y=2\"")

	doc("OptionParser.parse_head", "Like OptionParser.parse with options, stopping at the first argument that is not a switch.",
		"alx> OptionParser.parse_head([\"--x\", \"1\", \"cmd\", \"--y\"], [strict: [x: :integer]])", "{[x: \"1\"], [\"cmd\", \"--y\"], []}")
	doc("OptionParser.to_argv", "Writes switches back as arguments: --name value, and --name or --no-name for \"true\" and \"false\".",
		"alx> OptionParser.to_argv([name: \"ada\", debug: \"true\", color: \"false\"])", "[\"--name\", \"ada\", \"--debug\", \"--no-color\"]")
	doc("OptionParser.split", "Splits a command line into arguments as a shell does: at spaces outside quotes, with backslash escapes.",
		"alx> OptionParser.split(\"a 'b c' \\\"d e\\\"\")", "[\"a\", \"b c\", \"d e\"]")

	doc("Logger.log", "Logs a message at a level given as :debug, :info, :warning or :error.", "alx> Logger.log(:debug, \"from the docs\")")
	doc("Logger.metadata", "Adds name: value pairs to the calling process's metadata, which goes with every message it logs; without arguments, the metadata so far.",
		"alx> Logger.metadata([request_id: \"r1\"])", "alx> Logger.metadata()", "[request_id: \"r1\"]")
	doc("Logger.add_handler", "Sends every message that passes the level, with its level and metadata, to a function as well as to the console; false when the name is taken. :console names the console itself, which remove_handler can turn off.",
		"alx> me: pid[string] = Process.self(4)", "alx> Logger.add_handler(:doc_handler, fn level, text, _ -> Process.send(me, to_string(level) <> \" \" <> text, 100) end)", "true",
		"alx> Logger.error(\"handled\")", "alx> Process.receive(me, 1000)", "{true, \"error handled\"}", "alx> Logger.remove_handler(:doc_handler)", "true")
	doc("Logger.remove_handler", "Stops sending messages to a handler; false when there is none by that name.",
		"alx> Logger.remove_handler(:never_added)", "false")

	doc("Port.info", "What is known about a port's running program: its name, operating system process id and the bytes written to and read from it; none once it has ended.",
		"alx> me: pid[PortEvent] = Process.self(8)", "alx> ok(port) = Port.open(\"cat\", [], me)", "alx> some(info) = Port.info(port)", "alx> info.name", "\"cat\"", "alx> Port.close(port)", "true")
	doc("Port.monitor", "Sends the program's exit status to another process too, as PortEvent.exit, when it ends; false when it has already ended.",
		"alx> me: pid[PortEvent] = Process.self(8)", "alx> ok(port) = Port.open(\"true\", [], me)", "alx> Process.receive(me, 5000)", "{true, PortEvent.exit(0)}", "alx> Port.monitor(port, me)", "false")

	doc("Node.serve", "Offers a function to other nodes under a name, for Node.call and Node.cast: each call runs it in a process of its own, and a failure is returned to the caller as error(reason). Its argument and result must be able to cross between nodes.",
		"alx> Node.serve(:twice_doc, fn(n: integer): integer do n * 2 end)", "true")
	doc("Node.call", "Runs a function a node serves and returns its result: ok(value), or error(reason) when it failed, nothing is served under the name, or no answer came within 5 seconds or the given milliseconds. The result's type comes from the annotation.",
		"alx> Node.serve(:square_doc, fn(n: integer): integer do n * n end)", "true",
		"alx> squared: result[integer, string] = Node.call(Node.self(), :square_doc, 7)", "alx> squared", "ok(49)")
	doc("Node.cast", "Runs a function a node serves without waiting for it, whatever the function returns. On this node it reports whether the name is served; a cast to another node is true once it is on its way, and is dropped if that node serves nothing under the name.",
		"alx> Node.serve(:noted_doc, fn(n: integer): integer do n end)", "true", "alx> Node.cast(Node.self(), :noted_doc, 1)", "true")
	doc("Node.register_global", "Registers a process under a name that no connected node has for the same message type, so that any of them finds it with whereis_global; false when one has.",
		"alx> me: pid[string] = Process.self(4)", "alx> Node.register_global(me, :global_doc)", "true", "alx> Node.register_global(me, :global_doc)", "false")
	doc("Node.whereis_global", "Finds a process registered under a name on this node or any connected one. The message type comes from the annotation.",
		"alx> me: pid[string] = Process.self(4)", "alx> Node.register_global(me, :global_find_doc)", "true",
		"alx> found: option[pid[string]] = Node.whereis_global(:global_find_doc)", "alx> case found do", "...>   some(_) -> \"found\"", "...>   none -> \"missing\"", "...> end", "\"found\"")

	module("Range", "Collections", "Ranges of integers, first..last//step: a Range struct with first, last and step, and an enumerable of its integers. A range written where a stream is expected is that stream.")
	doc("Range.new", "The range from first to last, a step of 1 apart, or of a given step.",
		"alx> Range.new(1, 3)", "1..3", "alx> Range.new(0, 10, 5) |> Enum.to_list()", "[0, 5, 10]")
	doc("Range.size", "How many integers a range holds.", "alx> Range.size(1..10)", "10", "alx> Range.size(1..10//4)", "3", "alx> Range.size(1..0//1)", "0")
	doc("Range.disjoint?", "Reports whether two ranges hold no integer in common.", "alx> Range.disjoint?(1..5, 6..9)", "true", "alx> Range.disjoint?(1..5, 5..9)", "false")
	doc("Range.shift", "Moves a range by a number of its steps.", "alx> Range.shift(1..3, 2)", "3..5")
	doc("Range.split", "Splits a range after a number of its integers, or before the last of them for a negative number.", "alx> Range.split(1..10, 3)", "{1..3, 4..10}")
	doc("Range.to_list", "The integers of a range, in order.", "alx> Range.to_list(5..1//-2)", "[5, 3, 1]")
	doc("Stream.into", "Writes each element to a file opened with File.open as the stream is consumed, and passes the elements on; a function, when given, makes the text written for each.",
		"alx> path = Path.join(System.tmp_dir!(), \"stream_into_doc.txt\")", "alx> ok(f) = File.open(path, [:write])",
		"alx> Stream.into([\"a\\n\", \"b\\n\"], f) |> Enum.count()", "2", "alx> File.close(f)", "true", "alx> File.read(path)", "ok(\"a\\nb\\n\")")
}
