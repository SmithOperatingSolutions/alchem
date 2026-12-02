# Elixir standard library parity

What Alchem has of Elixir's standard library, what differs because Alchem is statically typed and its macros are templates, and what is still to do. Exact signatures are in the generated [library reference](library-reference.md); behaviour is in [standard library](stdlib.md).

Status: **done** (implemented and covered by a fixture), **partial**, **todo**, or **n/a** (cannot exist in this language as designed).

## Conventions that replace dynamic Elixir

| Elixir | Alchem |
| --- | --- |
| `nil` for "absent" (`Enum.at`, `Enum.find`, `List.first`, `Map.get/2`) | `option[T]`: `some(value)` or `none` |
| `{:ok, value}` / `{:error, reason}` | `result[T,string]`; where a `result` is expected, `{:ok, value}` and `{:error, reason}` build and match it |
| `{:ok, value}` / `:error` (`Map.fetch`, `Base.decode64`) | `option[T]` |
| raising functions and `!` variants | fail the calling process with a message |
| `{:cont, acc}` / `{:halt, acc}` (`Enum.reduce_while`) | `cont(acc)` / `halt(acc)`, of type `step[T]` |
| `{:halt, acc}` vs `{[items], acc}` (`Stream.transform`, `Stream.resource`, `Stream.unfold`) | `none` to stop, `some({items, acc})` to continue |
| truthiness | booleans only; `find_value` takes a function returning `option` |
| any term is comparable and orderable | equality and ordering are checked per type; functions are neither |
| options as keyword lists and atoms (`Enum.sort(list, :desc)`) | pass a function (`Enum.sort(list, &(&1 >= &2))`) |
| protocols (`Enumerable`, `String.Chars`, `Inspect`) | built in: lists, maps, sets, ranges and streams are enumerable; `inspect` works on every type |

## Language forms

| Form | Status | Notes |
| --- | --- | --- |
| `fn x, y -> ... end` | done | parameter and result types are inferred from where the function is passed; parameters may be patterns |
| `&(&1 + 1)`, `& &1.name`, `&String.length(&1)` | done | |
| `&Module.function/arity`, overloads by arity | done | `&area/2` names one arity; `&area` works when there is only one. Functions of one name and different arities are different functions |
| `first..last`, `first..last//step` | done | a range is a lazy `stream[integer]` |
| maps | done | `%{key => value}` of one key type and one value type; with atom keys, `%{name: value}`, `map.name`, `%{map \| name: value}` (and `%{map \| key => value}`) and `%{name: pattern}` (in the native compiler) | a map holds one type of value, so Elixir's maps of mixed values are structs; `map.name` and `%{map \| ...}` fail without Elixir's `KeyError` text |
| `x in enumerable`, `x not in enumerable` | done | |
| `[head \| tail]` to build a list | done | `[a, b \| rest]` puts elements in front of a list |
| `++`, `--`, `<>`, `**` | done | |
| `&&`, `\|\|`, `!` | done | spellings of `and`, `or`, `not`; operands must be booleans |
| `cond do ... end` | done | usable as a statement or a value |
| `raise`, `defexception`, `throw` | done | `raise("message")`, `raise(%Exception{...})` for an exception declared with `defexception` (a struct with a `message: string` field), and `throw(value)` | `raise Module, keyword` forms, `reraise` with a stack, `exit/1`; runtime failures are messages, not `ArithmeticError` and the like |
| names ending in `?` and `!` | done | |
| `with` | done | without `else`, a non-matching `error` or `none` becomes the result |
| `for` comprehensions | done | generators, filters, pattern skipping, and one of `into:`, `uniq:` or `reduce:`; an empty `reduce:` value needs a type annotation |
| `try`/`rescue`/`catch`/`else`/`after` | done | rescue arms match `e in Exception`, `%Exception{...}` or the message; catch arms take a thrown value of one type; else arms match the body's value | `rescue e ->` binds the message, not an exception; `catch kind, value` |
| sigils | done | `~r`, `~w`, `~s`, `~S`, `~c`, `~D`, `~T`, `~N`, `~U`, and any other letter through a `sigil_x(text, modifiers)` function; lower-case text sigils interpolate. `~c` is a list of code points, since there are no charlists |
| `=~` | done | |
| `#` comments | done | kept by the formatter |
| `unless` | done | statement or value, with an optional `else` |
| atoms | done | `:name`, and any text as `:"a b"` (in the native compiler; no `#{...}` in it), of type `atom`. A module's name written as a value, `Counter`, `Foo.Bar` or `__MODULE__`, is its atom, `:"Elixir.Counter"`, in expressions and patterns (in the native compiler); any atom fits that type, so use a sum type where the compiler should check the alternatives |
| `@type`, `@typep`, `@opaque` | partial | a union of atoms and tuples that start with an atom, `@type request :: :read \| {:add, integer}`, is a sum type: where it is expected, `:read` and `{:add, 5}` build its values, they match as patterns, a `case` must cover them, and `inspect` writes them as Elixir does. A union may list other types too, `@type wait :: non_neg_integer \| :infinity` or `atom \| String.t() \| {:shutdown, reason}`: a value of such a type is one of the union's where it is expected, a `case` picks it out with `n when is_integer(n)` or a literal, and `inspect` writes it alone (in the native compiler). Any other single type makes the name stand for it. Annotations may write `integer()`, `String.t()`, `list(t)` and a declared `request()` | parameters (`@type pair(t)`), `@spec`; a tagged value becomes the union only where the type is expected, so an unannotated `x = {:add, 5}` stays a tuple |
| keyword lists | done | `[name: value]` is a `list[tuple[atom, T]]`; values share one type; a call may end with them unbracketed, `f(x, name: value)` |
| heredocs | done | escapes and interpolation as in a string, `~S"""` for literal text, and sigil heredocs | |
| charlists, bitstring syntax | n/a | `~c` gives code points |
| protocols | done | `defprotocol` and `defimpl`, resolved when the program is compiled from the type of the first argument; no dispatch on a type variable, no `@derive`, no `Any` fallback |
| macros, `use` | partial | template macros: `defmacro` with `quote` and `unquote`, `do` blocks, hygiene, and `use` adding functions through `__using__`. A macro substitutes its arguments; it cannot inspect them, compute while compiling, or define types |
| behaviours | n/a | a protocol covers the common use |
| guards with `is_integer/1` and friends | partial | `is_integer`, `is_binary`, `is_atom`, `is_float` and `is_boolean` pick a value of that type out of a union that lists it, `n when is_integer(n) ->` (in the native compiler) | elsewhere types are static, so a test is not needed |
| multi-clause anonymous functions | done | clauses on the lines after `fn`; one argument, so match a tuple for several |
| default arguments (`\\`) | done | trailing parameters; the value is a constant, filled in at each call |
| module attributes as constants (`@name value`) | done | built from literals, operators and earlier constants; visible in the whole module, defined once; not readable from other modules |
| HTML templates | done | `~h` interpolates with escaping into a `Markup` value, as a HEEx template escapes; no component syntax or compile-time HTML validation |

## Modules

| Module | Status | Have | Missing |
| --- | --- | --- | --- |
| Enum | done | 70 functions in 87 arities, on lists, maps, sets, ranges and streams, `into/3`, `slide`, `zip/1`, `zip_with/2`, `chunk_every/4`, `sort` and `sort_by` with `:asc`/`:desc`, `min`/`max`/`min_by`/`max_by` with a sorter, `with_index` with a function, `slice/2` with a range | |
| Stream | done | all lazy functions, including `chunk_every`, `chunk_by`, `resource`, `transform`, `unfold`, `iterate`, `cycle`, `interval`, `timer`, `zip/1`, `into` a file opened with `File.open` | |
| File (lazy) | done | `File.stream!(path)` by line and `File.stream!(path, bytes)` by chunk; `IO.stream()` for standard input | modes and encodings |
| Range | done | as syntax, `Range` structs with `first`, `last` and `step`, `Range.new`, `size`, `disjoint?`, `shift`, `split`, `to_list`, and slicing with `Enum.slice` and `String.slice` | |
| List | done | `first`, `last`, `flatten/1`, `foldl`, `foldr`, `delete`, `delete_at`, `duplicate`, `insert_at`, `replace_at`, `update_at`, `pop_at`, `starts_with?`, `ends_with?`, plus the earlier `reverse`, `take`, `drop`, `contains`, `sort`, `range`, `zip`, `myers_difference`, `zip/1`, `keyfind`, `keymember?`, `keydelete`, `keyreplace`, `keystore`, `keytake` and `keysort` on lists of pairs keyed by the first element (no position argument, since the types of a tuple's elements differ), and for lists of code points `ascii_printable?`, `to_string`, `to_charlist`, `to_atom`, `to_integer`, `to_float`; `keyfind!` | keyword-list functions (`keyfind` and so on) are n/a; `improper?`, `to_tuple` and `wrap` are left out (a type says what they answer), and `to_existing_atom` (no table of existing atoms) |
| Map | done | `get`, `get_lazy`, `fetch`, `fetch!`, `has_key?`, `put`, `put_new`, `put_new_lazy`, `drop`, `take`, `new`, `from_keys`, `to_list`, `filter`, `reject`, `split`, `split_with`, `update`, `update!`, `replace`, `replace!`, `pop`, `merge/2,3`, `intersect`, `equal?`, `keys`, `values`, `delete`, `get_and_update`, `pop_lazy`, `replace_lazy`, `pop!`, `get_and_update!` | `from_struct` is n/a: a map has one value type; the deprecated `map` and `size` are left out, and `from_struct`, whose values have no one type |
| MapSet | done | every function; the type is `set[T]`, elements and map keys of any type of integers, floats, strings, booleans, atoms and tuples of them | lists and structs as keys |
| Keyword | done | every function but `keyword?` (a type says it) and the deprecated `map` and `size`; `to_map` is Alchem's own | `fetch`, `pop`, `pop_first/2` and `get_and_update` give an option; `validate` takes a list of names or one of defaults, not both mixed |
| Tuple | n/a | | tuples are fixed-shape; use `tuple[0]` and patterns |
| String | done | `length`, `slice/3`, `at`, `first`, `last`, `capitalize`, `upcase`, `downcase`, `reverse`, `codepoints`, `graphemes`, `contains?`, `starts_with?` and `ends_with?` with a pattern or a list of them, `duplicate`, `pad_leading`, `pad_trailing`, `split/1,2`, `split_at`, `join`, `trim` and its leading/trailing forms, `replace` and its prefix/suffix/leading/trailing forms, `to_integer/1,2`, `to_float`, `valid?`, `printable?`, `count`, `next_codepoint`, `match?`, grapheme clusters for `length`, `slice`, `at`, `reverse` and `graphemes`, `next_grapheme`, `normalize`, `jaro_distance`, `myers_difference`, `splitter`, case modes `:ascii`, `:greek` and `:turkic`, and regular expressions in `replace` and `split`, `slice/2` with a range, `split/3` with `parts:` or `trim:`, `bag_distance`, `byte_slice`, `chunk`, `equivalent?`, `next_grapheme_size`, `replace_invalid`, `to_charlist` | the deprecated `ljust`, `rjust`, `lstrip`, `rstrip`, `strip`, `to_char_list` and `valid_character?` are left out, and `to_existing_atom` |
| Integer | done | `to_string/1,2`, `parse/1,2`, `digits`, `undigits`, `pow`, `gcd`, `extended_gcd`, `mod`, `floor_div`, `ceil_div`, `is_even`, `is_odd` | |
| Float | partial | `round/1,2`, `floor/1,2`, `ceil/1,2`, `pow`, `parse`, `to_string`, `from_integer`, `ratio`, `min_finite`, `max_finite` | `:math` has no module; `Float.pow(x, 0.5)` is a square root |
| Kernel | partial | `abs`, `min`, `max`, `div`, `rem`, `round`, `trunc`, `ceil`, `floor`, `hd`, `tl`, `length`, `map_size`, `byte_size`, `to_string`, `inspect`, `then`, `tap`, `raise`, `elem` and `put_elem` with a literal index, `binary_part` | `send`/`spawn`/`self` are `Process.*`; `apply` and `function_exported?` are n/a without dynamic calls |
| Function | partial | `identity` | `capture`, `info` are n/a |
| Bitwise | done | `band`, `bor`, `bxor`, `bnot`, `bsl`, `bsr`, the operators `&&&`, `|||`, `^^^`, `<<<`, `>>>` and `~~~` | |
| Base | done | 16, 32 and 64, URL-safe 64, with `decode` and `decode!`, `hex_encode32`/`hex_decode32`/`hex_decode32!`, the `valid?` functions, `case:` and `padding:` options, a case given refusing the other, as Elixir's | |
| Path | partial | `join/1,2`, `basename/1,2`, `dirname`, `extname`, `rootname/1,2`, `expand`, `absname`, `split`, `relative_to`, `wildcard`, `type`, `safe_relative` | |
| File | done | every function, `!` forms included: `cd`, `chown`, `chgrp`, `copy/2,3`, `read_link`, `write_stat`; `rm_rf` gives the paths it removed and `rmdir` refuses a file, as Elixir's | `stat` and `write_stat` hold size, type, access, mtime and mode; errors are text, not atoms; a path from `cp_r` uses the system's separator, one from `rm_rf` `/` as Elixir's |
| IO | partial | `puts` (also to `:stdio` or `:stderr`), `write`, `inspect`, `warn`, `gets`, `read_line`, `read_all`, `stream`, `read` and `binread` from standard input or a file, `write` and `puts` to a file, and `IO.ANSI`; every `IO.ANSI` escape, the fonts, frames and their offs included; `iodata_to_binary`, `iodata_length` and `chardata_to_string` over a list of strings | |
| System | partial | `argv`, `get_env/1,2`, `put_env`, `cwd!`, `user_home`, `tmp_dir`, `find_executable`, `cmd/2`, `halt`, `pid`, `cmd/3` with `cd:`, `env:` and `stderr_to_stdout:`, `monotonic_time`, `system_time` and `os_time` with units, `convert_time_unit`, `stop`, `fetch_env`, `fetch_env!`, `delete_env`, `user_home!`, `endianness`, `compiled_endianness`, `shell`, `time_offset` | not yet `unique_integer`, `schedulers`, `at_exit`, `trap_signal`; the deprecated `cwd`, `get_pid` and `stacktrace` and the BEAM's `otp_release`, `no_halt` and `restart` are left out |
| Regex | partial | `compile`, `compile!`, `match?`, `run`, `scan`, `replace`, `split`, `source`, `named_captures`, `escape`, `names`, the `~r` sigil with `i`, `m`, `s`, `u`, `x` and `U` | syntax is RE2, so no backreferences or lookaround |
| Task | done | `async` (linked to the caller), `start`, `start_link`, `await/1,2`, `await_many/1,2`, `yield`, `shutdown`, `async_stream/2,3`, and `Task.Supervisor` with `start_link`, `async`, `async_nolink`, `start_child`, `children` and `terminate_child`; in the native compiler `{Task, fun}` is a supervisor's child (`child_spec`) | `start_link` gives the task, where Elixir gives `{:ok, pid}`; `completed`, `ignore`, `yield_many`, `Task.Supervisor.async_stream` |
| Agent | done | `start_link` and `start`, with `name:`, `get`, `update` and `get_and_update` with an optional timeout, `cast`, `stop`, `whereis`; the functions that take an agent also take its name; in the native compiler `{Agent, fun}` is a supervisor's child (`child_spec`) | `start_link` gives the agent, where Elixir gives `{:ok, pid}` |
| GenServer | partial | `use GenServer` with `init`, `handle_call`, `handle_cast`, `handle_info`, `handle_continue` and `terminate` returning Elixir's tuples (`{:reply, r, s}`, `{:noreply, s}`, `{:stop, reason, s}`, `{:continue, c}` and the rest); `start_link` (linked once `init` succeeds) and `start` with `name:`, `call/2,3`, `cast`, `reply` from the server or another process, `stop/1,3`, `whereis`, `send` and `Process.send_after` to a server, `self()` in its module, and `@impl`. The callbacks' parameter types give the server its types, so `call` is checked against `handle_call`'s request and returns its reply type. The typed `Server` module remains, with supervised restart, `Server.monitor` and `Server.mailbox` | `multi_call`, `abcast`, and `{:via, ...}` and `{:global, ...}` names; the native compiler gives `child_spec/1` to a module that defines `start_link/1`, so `{Module, arg}` is a supervisor's child, and gives `{:error, {:already_started, pid}}` for a name taken, takes reasons that are atoms, strings or `{:shutdown, reason}` (`GenServer.reason`), and timeouts and `:hibernate` in results, with `handle_info(:timeout, state)` when one ends, where the Go compiler gives `{:error, :already_started}` and takes atoms; neither writes the error report Elixir's Logger writes for a server that stops with another reason |
| Supervisor | partial | in the native compiler, Elixir's: `Supervisor.start_link(children, options)` with `strategy` (`:one_for_one`, `:one_for_all`, `:rest_for_one`), `max_restarts`, `max_seconds` and `name`; `use Supervisor` with `init` returning `Supervisor.init(children, options)` and `Supervisor.start_link(Module, arg, options)`; children written `{Module, arg}` or `Module` (its `child_spec/1`), with `:permanent`, `:transient` and `:temporary` restarts; `Supervisor.child_spec/2`, `which_children`, `count_children`, `start_child`, `terminate_child`, `restart_child`, `delete_child` and `stop/1,2,3`, by the supervisor or its name, with Elixir's results. The classic typed `Supervisor.start` over `{name, policy, function}` remains, in both compilers | child specs written as maps (`%{id: ..., start: {M, :f, [args]}}`), `Supervisor.start_link/3` options beyond `name`, `auto_shutdown`'s effect and `:restarting`; a child spec is written `%Supervisor.child_spec{...}` by `inspect`, where Elixir writes a map; a child that fails to start gives `{:error, {:shutdown, :failed_to_start_child}}` without its id and reason; a child's process is a `pid[tuple[]]`, which `==` does not compare with the module's `server`; a supervisor that gives up ends with `:shutdown`, which does not take linked processes with it; the Go compiler has only the classic supervisor |
| Process | done | the typed runtime, `Process.send_after` to a pid or a name and `cancel_timer`, `Process.register` and `whereis`; in the native compiler processes compare with `==` and are written `#PID<0.N.0>`, as Elixir's pids | the Go compiler compares processes only through `Process.id` and writes `#PID<>` |
| DynamicSupervisor | done | in the native compiler, Elixir's: `use DynamicSupervisor` with `init` returning `DynamicSupervisor.init(options)`, `start_link(options)` and `start_link(Module, arg, options)` with `strategy`, `max_children`, `max_restarts`, `max_seconds` and `name`; `start_child(supervisor, {Module, arg})`, `terminate_child(supervisor, pid)`, `which_children` (`{:undefined, pid, type, modules}`), `count_children` (a map) and `stop`, by the supervisor or its name, with Elixir's results. The classic forms remain: `start_link` with integer options, `start_child` given a function, `start_server`, and `which_children` and `count_children` of process ids and a number | `extra_arguments`; the Go compiler has only the classic forms |
| Registry | done | `start_link` with `keys: :unique` or `:duplicate` and `partitions:`, `register`, `unregister`, `unregister_match`, `lookup` (values), `entries` (`{process id, value}`, what Elixir's `lookup` returns), `match`, `count_match`, `values`, `dispatch`, `select` (with a function for the match specification), `update_value`, `keys`, `count`, `put_meta` and `meta`; entries go away when their process ends | |
| JSON | done | `encode!`, `decode`, `decode!` over the builtin `JSON` type, `encode`/`encode!` of any value, structs included, and `pretty: true` | |
| ExUnit | done | `test`, nested `describe`, `setup`, `setup_all`, typed context, `@tag`, `@describetag` and `@moduletag` with names and values, `timeout:` and `skip:`, `--tag` and `--exclude` by name or `name:value`, property testing with `check all` and the `Gen` generators (StreamData's), with shrinking, doctests, `assert`, `refute`, `assert_raise`, `assert_in_delta`, `flunk`, `assert_receive`, `refute_receive`, `assert_received`, `refute_received` with patterns, `capture_io`, `on_exit`, `--seed`, `--only`, `--trace`, `--max-failures`, `--cover` | |
| Date, Time, NaiveDateTime, DateTime | done | construction, ISO 8601 in and out, sigils, `add`, `diff`, `compare`, `before?`, `after?`, conversions, `shift`, time zones for `DateTime` (`shift_zone`, `now`, `from_naive`), and the `Date` calendar queries, `compare` returning `:lt`, `:eq` or `:gt`, `truncate`, `add` and `diff` with units, `Date.range`, week functions with `starting_on`, `week_of_year`; values print as `~D[...]` and its kin, Gregorian days and seconds, `day_of_era`, `year_of_era`, `months_in_year`, seconds after midnight, `beginning_of_day`, `end_of_day`, the Erlang tuples (`to_erl`, `from_erl`), `DateTime.new`, `new!`, `now!` and `from_naive!/2`; a year below zero written in four digits after its sign | only the ISO calendar, so no `convert`; no `NaiveDateTime.local_now`; a `~D` sigil takes no year below zero |
| Calendar, Duration | done | `Calendar.strftime`; `Duration` built per unit (`Duration.months(1)`), `add`, `subtract`, `negate`, `multiply`, ISO 8601 in and out; `shift` on all four types, `Duration.new!` from keywords; `Duration.to_string` and `from_iso8601!` | non-Gregorian calendars |
| URI | done | `parse`, `new`, `to_string` over the `URI` struct; `encode`, `decode`, the `www_form` pair, `encode_query`, `decode_query`, `merge`, `append_path`, `append_query`, `new!`, `default_port`, `query_decoder` (a list), the `char_reserved?`, `char_unreserved?` and `char_unescaped?` classes | |
| Version | partial | `parse` to a tuple, `compare`, `match?` with `==`, `!=`, `>`, `>=`, `<`, `<=`, `~>`, `and`, `or`, the `Version` struct with `parse!` and `to_string`, `Version.Requirement` with `parse_requirement`, `match?` with `allow_pre:` | |
| OptionParser | partial | `parse/2,3` with typed switches (`boolean`, `string`, `integer`, `float`, `count`), `--no-` forms and one-letter aliases; values are returned as text, Elixir's `parse` and `parse_head` with `strict:`, `switches:` and `aliases:` and the types `:keep` and `:count`, `to_argv`, `split` | |
| Logger | partial | `debug`, `info`, `warning`, `error` to standard error; `configure(level)`, `level()`, `ALCHEM_LOG_LEVEL`, per-process `metadata`, `format:` and `metadata:` configuration, handlers with `add_handler` and `remove_handler`, lazy messages, `log`; `compare_levels` over all eight of Elixir's levels | not yet the levels `notice`, `critical`, `alert` and `emergency` as functions, nor per-module levels |
| Port | partial | `open`, `command`, `close`, `os_pid`; output arrives a line at a time as `PortEvent.data`, then `PortEvent.exit`, `mode: :binary`, `packet:`, `stderr:`, `Port.info`, `Port.monitor` | |
| Node | partial | `start`, `connect`, `list`, `disconnect`, `monitor`, `self`, and `whereis` with `Process.register`; messages are copied between nodes, with encoders generated per type, over TLS 1.3 with a shared cookie, which `encrypted: false` turns off, `Node.serve`, `Node.call` and `Node.cast` (remote calls), `register_global`/`whereis_global`, `connect` with `reconnect: true` or a number of attempts, `monitor_nodes` for `nodeup` and `nodedown` events, and links to processes of other nodes | a function cannot be sent to run on another node; serve it there and call it |
| `:gen_tcp` and `:gen_udp` as `TCP` and `UDP` | done | `listen` and `connect` with options, `accept`, `send`, `recv`, `recv_line`, `setopts` with `active:` (`true`, `:once`, `false` or a count; data arrives as `TCP.Event` messages) and `packet:` (`:raw`, `:line`, or a 1, 2 or 4 byte length header), `shutdown`, `close`, `controlling_process`, `address`, `peer`; `UDP.open`, `send`, `recv`, `setopts` with `active:` (`UDP.Event` messages); a socket closes when its owning process ends | |
| HTTP, beyond the standard library | done | `HTTP.get`, `post`, `request` (with a timeout or options: `ca_file:`, `insecure:`, `stream:`) and `stream`, `HTTP.serve` running each request in its own process, with timeouts, keep-alive and size limits, `HTTP.serve_tls`, `HTTP.chunked` responses and `HTTP.read`, `HTTP.match` and `HTTP.route` for path patterns, over the `HTTP.Request` and `HTTP.Response` structs | |
| StringIO, Application, Config | n/a | | |
| Access, Atom, Code, Macro, Module, Protocol, Record, Exception | n/a | | |

## Elixir is the reference

Where Alchem and Elixir share an expression, Alchem gives what Elixir gives. The `elixir_parity` gate (`native/harness/elixir_parity.py`) holds every example of the [library reference](library-reference.md) that Elixir runs to what Elixir prints for it, recorded by `native/scripts/generate-elixir-cases.py`; an example that differs by design names its reason in this document, among the conventions and the deliberate differences below.

Where the pinned Go compiler and Elixir disagreed, Alchem now follows Elixir (#220):

- `inspect` of a string writes it as Elixir does: `\e` for escape, `\d` for delete, `\#{` for the start of an interpolation, `\uXXXX` (upper case) for the invisible characters Elixir names, and every other printable character as it is. A string `String.printable?` refuses (another control character, or bytes that are not UTF-8) is written as its bytes, `<<97, 0, 255>>`.
- `inspect` of an atom writes it as Elixir does (in the native compiler): `nil`, `true` and `false` alone, a module's atom `:"Elixir.Foo.Bar"` as `Foo.Bar`, an identifier or an operator after a colon (`:ok`, `:foo?`, `:+`), and any other atom quoted, `:"a b"`. A map whose keys are all atoms is written as a keyword list is, `%{a: 1, "a b": 2}`, and a list or map with a module's atom as a key uses `{Foo, 1}` and `=>`. Bytes beyond ASCII count as letters, where Elixir follows Unicode's identifier rules. The Go compiler writes `:nil`, `:a b` and `%{:a => 1}`.
- `inspect` of a UTC `DateTime` writes a space between the date and the time, `~U[2026-01-06 00:00:01Z]`. The sigil still reads both forms.
- `Enum.chunk_every` and `Stream.chunk_every` with a step keep the elements behind the last full chunk as a shorter last chunk, `[[5, 6, 7], [6, 7, 8], [7, 8]]`, even when they repeat the overlap of the chunk before.
- A string takes Elixir's escapes `\a`, `\b`, `\d`, `\f` and `\v`.
- `<<104, 105>>` builds a string of the bytes written: an integer segment gives its low byte (`<<300, -1>>` is `<<44, 255>>`), and a string segment, a literal or one written `value::binary`, joins as it is. So what `inspect` writes of a string that is not printable reads back as source (#227).
- `inspect` stops where Elixir's does: 200 elements of collections, one budget for the whole value that nested collections spend too, then `...`; 4,096 characters of a string, then `" <> ...`; a string written as bytes spends the limit by its length. `inspect(value, [limit: n, printable_limit: n])` and `IO.inspect` set them, `:infinity` lifts them, and `IO.inspect(value, [label: "name"])` writes `name: ` before the value (#223).
- `Time`, `NaiveDateTime` and `DateTime` hold their microseconds as Elixir does, `{value, precision}`, the precision being how many of the six digits are written: a sigil or ISO 8601 text gives the digits it writes, `Time.new/4` and the clocks six, `Time.new/3` and `DateTime.from_unix` none. `add` keeps the finer of the value's and the unit's, `truncate` the coarser, and `inspect`, `to_string` and `%f` write that many digits, so `Time.truncate(~T[10:00:00.123456], :millisecond)` is `~T[10:00:00.123]`. JSON writes the microsecond as `[value, precision]` (#229).

What is still different, to be done:

- A binary is built but not matched: `<<a, rest::binary>> = text` and binary patterns in `case` arms and parameters are not taken yet, and a segment is an integer or a string, without sizes or other types (`::16`, `::utf8`).
- A `Duration` holds its microseconds as an integer, without the precision Elixir keeps beside them.

What the library says of a value it refuses (`invalid date: "..."`, `malformed URI "..."` and the like) is Alchem's own message and keeps Go's quoting of the value.

## Next

The numbered list this section used to hold is done. What remains is in the "Missing" column above; the larger pieces are the `Version` and `Duration` conveniences.

The library runtime is not a separate cached Go package, and does not need to be: it is tree-shaken per program, and measured builds take 0.24 s with no library, 0.25 s with `Enum` and 0.33 s with five modules.

## What cannot be done

- **Macros that compute.** An Elixir macro is code that runs inside the compiler. Alchem compiles ahead of time through Go and has nothing to run such code in, so its macros are templates: they substitute their arguments into quoted code. That covers control-flow forms, wrappers and `use`; it does not cover a macro that inspects its arguments or generates code from data. Those would need macros compiled to helper programs that the compiler runs, which is not built.
- **Hex packages.** A Hex package is Elixir or Erlang source or bytecode for the BEAM. Alchem programs do not run on the BEAM and cannot load it. Alchem modules are imported from a repository with `import "host/owner/repo@version/file.alc"`, and Go packages are called through `extern`.

An earlier version of these notes also listed distribution here. It is built: see Node above.

## Deliberate differences

- `Float.to_string`, interpolation and `Float.round`, `floor` and `ceil` with a precision give Elixir's results, checked against Elixir on 6,000 generated values.
- A default argument is a constant filled in where the function is called, not a second function with fewer parameters.
- `URI.decode` and `URI.decode_www_form` return a `result` instead of raising.
- Between nodes a process is found by a registered name and a message type, and a send returns once the message is written. There is no transparent remote spawn.
- `DateTime.to_string` in a zone other than UTC writes the offset, the abbreviation and the zone name, as Elixir does; the zone database is Go's, built into the program.
- `DateTime.from_naive` in a gap or an overlap of a zone's clock picks one time instead of returning the ambiguity.
- `OptionParser.parse` returns every value as text, because a map has one value type.
- A keyword list holds one type of value, so `inspect`'s options are all integers or all `:infinity`, and `IO.inspect`'s `label:` stands alone: `[limit: :infinity, printable_limit: 10]` and `[label: "x", limit: 2]` do not type.
- A function returns one type: `Process.sleep` gives `0`, and `Task.shutdown` and `Node.disconnect` a boolean, where Elixir gives `:ok`, `nil` or `:ignored`.
- `JSON.decode` gives a `JSON` value (`JSON.object(...)`, `JSON.null`), which `JSON.decode_as` turns into a type of the program; Elixir gives maps, lists and `nil`.
- `IO.ANSI.format` gives a string, where Elixir gives chardata (nested lists of strings and tuples).
- `System.monotonic_time` counts from a start of its own, as Elixir's does; Alchem's is not below zero, while the BEAM's monotonic clock may start below zero.
- `Task.async_stream` yields the values themselves, not `{:ok, value}`: its tasks are linked to the caller, so a failure ends the caller and every value that arrives is a success.
- `DynamicSupervisor` has no `extra_arguments`: a child is a function, which captures what it needs.
- `TCP.Event` and `UDP.Event` messages carry the data but not the socket, which Elixir's `{:tcp, socket, data}` includes: give each socket its own receiving process, or a `Server.mailbox` whose conversion tags it. There is no `binary:` option, since text is always a binary.
- `Registry.lookup` returns the values; `Registry.entries` returns `{process id, value}` pairs as Elixir's `lookup` does, since a pid's type depends on its messages.
