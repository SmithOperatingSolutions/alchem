# Standard library

Every function here is a builtin: no import is needed and the module names are reserved. Collection operations (`Enum.*`, `List.*`, `Map.*`) are described in the [language specification](language-spec.md) and process operations in [runtime](runtime.md).

Functions here give Elixir's values: `{:ok, value}`, `:error` or `{:error, reason}` for an expected failure, and `nil` for an absent value. Where a table writes `result[T,E]` or `option[T]`, the value may also be matched as `ok(value)` and `error(reason)`, or `some(value)` and `none`; `inspect` prints Elixir's form either way. The process-like functions `Server.await`, `Process.receive` and `Process.await` return a flag in a tuple instead.

## String

| Function | Result |
| --- | --- |
| `String.length(text)` | `integer`: number of characters; a letter and the marks on it are one |
| `String.slice(text, start, count)` | `string` of up to `count` characters from zero-based `start`; shorter or empty when the string ends first; a negative `start` counts from the end, and a negative `count` fails with Elixir's `FunctionClauseError`. `String.slice(text, first..last)` takes a range of positions |
| `String.contains?(text, part)`, `String.starts_with?(text, prefix)`, `String.ends_with?(text, suffix)` | `boolean` |
| `String.split(text, separator)` | `list[string]`, including empty pieces; at the empty separator, between the characters with an empty text at each end, as Elixir's |
| `Enum.join(parts, separator)` | `string` |
| `String.trim(text)` | `string` without leading and trailing whitespace |
| `String.upcase(text)`, `String.downcase(text)` | `string`, by Unicode case mapping: `String.upcase("straße")` is `"STRASSE"` |
| `String.reverse(text)` | `string` with its characters in reverse order |
| `String.replace(text, old, new)` | `string` with every occurrence replaced |

## Integer and Float

| Function | Result |
| --- | --- |
| `Integer.to_string(n)` | `string` |
| `Integer.parse(text)` | `{value, rest}` for the optionally signed decimal the text starts with, as Elixir's: `Integer.parse("12a")` is `{12, "a"}`; `:error` when it starts with none. A number outside 64 bits fails with `integer overflow` |
| `Float.to_string(x)` | `string` with a fractional part, such as `1.0`, in the shortest form that reads back as the same float, as Elixir's: `1.0e15`, `1.0e-5` |
| `Float.parse(text)` | `{value, rest}` or `:error`, as `Integer.parse` |
| `Float.from_integer(n)` | `float` |
| `Float.round(x)`, `Float.floor(x)`, `Float.ceil(x)` | `float`; each also takes a number of decimal places |
| `round(x)`, `trunc(x)`, `ceil(x)`, `floor(x)` | `integer`; round is half away from zero; values outside the integer range fail with `float out of integer range` |

A square root is `:math.sqrt(x)`, rounded once as C's `sqrt`; `Float.pow(x, 0.5)` is C's `pow`, which can be one unit off it in the last place.

### BigInt

An integer is 64-bit, and a result outside it fails with `integer overflow: use a BigInt operand for results outside 64-bit range`. `BigInt` is the library's type for integers of any size: `BigInt.new(n)` makes one, a name annotated `: BigInt` holds one, and an integer literal too large for 64 bits is one. With a BigInt operand the operators `+ - * div rem **`, the comparisons and the bitwise operators work at any size. A BigInt is a map key and a set member by its value, `JSON.encode!` writes it as an exact number, and `first..last` of BigInts is a `BigInt.Range`. `alchem doc BigInt` lists its functions.

```elixir
big = BigInt.new(2) ** 100
assert(BigInt.to_string(big) == "1267650600228229401496703205376")
assert(BigInt.parse("18446744073709551616 apples") == {18446744073709551616, " apples"})
assert(JSON.encode!(%{"n" => big}) == "{\"n\":1267650600228229401496703205376}")
assert(Integer.gcd(big, 96) == 32)
total: BigInt = Enum.reduce(1..25, BigInt.new(1), fn n, product -> product * n end)
assert(total == 15511210043330985984000000)
```

## File, System, Time and IO

| Function | Result |
| --- | --- |
| `File.read(path)` | `{:ok, contents}`, or `{:error, reason}` with the POSIX error as an atom, as in Elixir: `:enoent` when the file is missing, `:eisdir` for a directory, `:efbig` for a file larger than 1 GiB, and `:einval` for one that is not UTF-8, which `File.read_binary` reads |
| `File.write(path, content)`, `File.append(path, content)` | `:ok` or `{:error, reason}`; files are created with mode 0644 and written in place |
| `File.rm(path)` | `:ok` or `{:error, reason}` |
| `File.ls(directory)` | `{:ok, names}` with the entry names sorted, or `{:error, reason}` |
| `File.exists?(path)` | `boolean` |
| `System.argv()` | `list[string]`: command-line arguments after the program name |
| `System.get_env(name)` | the value, or `nil` when the variable is not set; a second argument is the value to give instead |
| `Time.now()` | `integer`: milliseconds since the Unix epoch |
| `Time.monotonic()` | `integer`: microseconds since the program started, never decreasing |
| `IO.puts(text)` | statement; writes the text and a newline to standard output |
| `IO.write(text)` | statement; writes the text without a newline |
| `IO.read_line()` | `option[string]`: the line without its line ending, or `nil` at end of input |
| `IO.read_all()` | `string`: the rest of standard input |

Paths are relative to the working directory of the running program. The reasons in file errors are atoms named after the POSIX errors, as Elixir's. Input limits and UTF-8 handling for `File.read`, `IO.read_line` and `IO.read_all` are specified under Program input in the [language specification](language-spec.md). File and input operations block the calling process and are not interrupted by cancellation.

The earlier names `String.contains`, `String.starts_with`, `String.ends_with`, `String.join`, `File.remove`, `File.list`, `File.exists` and `System.env` still work. A library function can be referenced as a function value, for example `Enum.map(words, &String.reverse/1)`.

## Records that outlast the program

> `DiskStore` is moving to a package and the builtin is to be dropped; it was announced for v0.4.0 and is still in the library. Add `import "github.com/SmithOperatingSolutions/alchem-packages@v0.1.0/disk_store/disk_store.alc"`: the functions and their names are the same, the store's type is `DiskStore.Store`, and files written by either are read by both. See [modules](modules.md#library-modules-that-are-moving-to-packages).

`DiskStore.open(path)` opens a table of text under text keys, kept in one file, and gives `{:ok, store}`. `DiskStore.put`, `delete` and `commit` return once the change is on the disk, so whatever was acknowledged is still there after a crash, and `commit(store, puts, deletes)` makes several changes that are kept together or not at all. `DiskStore.update(store, key, fun)` changes a key by a function of what it holds with no other write in between, which is how a counter or a balance is changed safely. Any process may use a store; when many write at once, their changes share one trip to the disk.

Keys are kept in order: `DiskStore.prefix(store, "user:")` gives every `{key, value}` whose key begins that way and `DiskStore.range(store, from, to)` those between two keys, so keys written as `kind:id` make each kind a table of its own. Reads are answered from memory, which holds every key and value; a store suits the records of a program, not data larger than memory. `DiskStore.get` gives the text or `nil`. Values of other types are kept as JSON:

```elixir
defmodule Example do
  struct User do
    name: string
    email: string
  end

  def save(store: disk_store, id: string, user: User): result[tuple[], string] do
    DiskStore.put(store, "user:" <> id, JSON.encode!(user))
  end

  def find(store: disk_store, id: string): option[User] do
    case DiskStore.get(store, "user:" <> id) do
      some(text) ->
        read: result[User, string] = JSON.decode_as(text)

        case read do
          ok(user) -> some(user)
          error(_) -> none
        end

      none ->
        none
    end
  end

  def main() do
    File.rm("users.db")
    ok(store) = DiskStore.open("users.db")
    ada = %User{name: "Ada", email: "ada@example.com"}
    assert(save(store, "1", ada) == ok({}))
    assert(find(store, "1") == some(ada))
    assert(find(store, "2") == none)
    assert(DiskStore.prefix(store, "user:") == [{"user:1", JSON.encode!(ada)}])
  end
end
```

The file is a log of changes, rewritten by itself when it has grown well past what it holds. One program opens a given file at a time.

## Enum and Stream

Every function is listed with its signatures, a description and examples in the generated [library reference](library-reference.md), which `alchem doc` prints from the command line, and [Elixir parity](elixir-parity.md) records what is missing and how the typed forms differ from Elixir's.

`Enum` functions accept any enumerable (a list, a map, a set, a range or a stream) and return finished values. A map enumerates as its `{key, value}` entries in ascending key order, and a set in ascending order. They follow Elixir's argument order, including callbacks: `Enum.reduce(items, 0, fn item, acc -> acc + item end)`.

```elixir
orders = [
  %{customer: "ada", total: 30, paid: true},
  %{customer: "bob", total: 5, paid: false},
  %{customer: "ada", total: 12, paid: true}
]

lines =
  orders
  |> Enum.filter(& &1.paid)
  |> Enum.group_by(& &1.customer, & &1.total)
  |> Enum.map(fn {customer, totals} -> "#{customer}: #{Enum.sum(totals)}" end)

assert(lines == ["ada: 42"])
```

`Stream` functions take the same enumerables and return a `stream`, which does no work until it is consumed. Because each element flows through the whole pipeline before the next is read, a pipeline over a large or infinite source uses memory for one element (or one chunk) at a time.

```elixir
File.write("access.log", "GET / 200 12\nGET /cart 500 3\nGET /pay 500 4\n")

File.stream!("access.log")
|> Stream.map(&String.trim(&1))
|> Stream.filter(&String.contains?(&1, " 500 "))
|> Stream.chunk_every(1000)
|> Enum.each(fn batch -> IO.puts("#{length(batch)} requests failed") end)
```

```output
2 requests failed
```

- **Chunking.** `chunk_every(enumerable, count)` yields lists of `count` elements with a shorter last chunk; `chunk_every(enumerable, count, step)` starts a chunk every `step` elements, so chunks overlap when `step < count` and skip elements when it is larger. `chunk_by(enumerable, fun)` starts a new chunk whenever the function's result changes.
- **Lazy input.** `File.stream!(path)` yields lines, each with its line ending, and `File.stream!(path, bytes)` yields chunks of that many bytes, which may end inside a multi-byte character. The file is opened when consumption starts and closed when it ends, including when the consumer stops early or a failure cuts it short. A file that cannot be opened fails at that point, not when the stream is built. `IO.stream()` yields the lines of standard input.
- **Sources.** `Stream.iterate`, `repeatedly`, `cycle`, `unfold`, `from_index`, `interval`, `timer` and `resource` produce streams; the first five can be infinite, and a process consuming one can still be stopped.
- **Steering callbacks.** `Enum.reduce_while` callbacks return `{:cont, acc}` or `{:halt, acc}`, also written `cont(acc)` and `halt(acc)`. A `Stream.unfold` callback returns `{value, next}`, or `nil` to stop; a `Stream.transform` or `Stream.resource` callback returns `{items, next}`, or `{:halt, next}` to stop. Alchem's own `some({value, next})`, `some({items, next})` and `none` are taken too.
- **Negative counts.** `take` and `drop` with a negative count work from the end, which needs the whole source and so never finishes on an infinite stream.
- **Ordering and equality.** `sort`, `min`, `max` and their `_by` forms need integers, floats, strings, booleans, atoms, or tuples and lists of them; a date or time is sorted with its module, as below. `uniq`, `dedup`, `member?`, `frequencies` and `group_by` need equality or key types as the reference notes. `Enum.sort/2` and `sort_by/3` take a function saying whether its first argument may come before its second.
- **Empty input.** `Enum.min`, `max`, `reduce/2` and `random` fail on an empty enumerable with `empty error`, and `fetch!` with `out of bounds error`, as Elixir raises.
- **Random functions.** `Enum.random`, `shuffle` and `take_random` draw from a source that is seeded afresh in each run, or from the number in `ALCHEM_SEED` where it is set: a run then draws the same values each time. `alchem test --seed` sets it, and each test draws the values of the seed and its own name, whichever tests run beside it.

## Other modules

- **Kernel functions** are called without a module: `abs`, `min`, `max`, `div`, `rem`, `round`, `trunc`, `ceil`, `floor`, `hd`, `tl`, `to_string`, `inspect`, `then`, `tap`, `map_size`, `byte_size`. A function of the same name defined in a program takes precedence. `Kernel.name` always means the builtin, so a module that defines its own `div` can still divide with `Kernel.div(n, 2)`.
- **`inspect(value)`** renders any value as source would write it, `%Point{x: 1, y: 2}` or `[1, nil]` (an option prints as its value or `nil`); `IO.inspect(value)` prints that and returns the value.
- **`MapSet`** provides sets of values that can be compared: integers, floats, strings, booleans, atoms and tuples of them.
- **`Regex`** uses RE2 syntax: there are no backreferences or lookaround, and matching takes time linear in the input. Replacement text may use `\\1` for a capture group.
- **`Task`** runs a function in its own process: `Task.async(fn -> work() end)` then `Task.await(task)`. Awaiting a task that failed, or that takes longer than the deadline (5 seconds by default), fails the caller; `Task.yield` reports the same outcomes as `{:ok, value}`, `{:exit, reason}` or `nil` instead. `Task.async_stream(enumerable, fun)` runs up to one task per processor at a time and yields each result as `{:ok, value}` in input order. `Task.async` links the task to its caller: a task that fails takes the caller with it, unless the caller traps exits. `Task.start` starts a task that is not linked, and `Task.start_link` one that is. `Task.Supervisor.start_link()` starts a supervisor for tasks: `Task.Supervisor.async` runs a linked task under it and `async_nolink` one whose failure is seen only through `Task.yield` or `Task.await`.
- **`Agent`** holds a state in a process: `{:ok, agent} = Agent.start_link(fn -> initial end)`, then `get`, `update`, `get_and_update` and `cast` with functions that run inside the agent, one at a time. `get`, `update` and `get_and_update` take a timeout in milliseconds as a last argument. `Agent.start_link(fn -> 0 end, [name: :counter])` registers the agent, and each of these functions also takes the name: `Agent.get(:counter, fn(n: integer): integer do n end)`.
- **`JSON`** converts between text and the builtin `JSON` type, whose constructors are `JSON.null`, `JSON.boolean(b)`, `JSON.integer(n)`, `JSON.float(x)`, `JSON.string(s)`, `JSON.list(items)` and `JSON.object(fields)`. Objects are written with their keys in order. `JSON.encode!(value)` also writes any value: a struct as an object by field name, a variant as its name or `{"name": [fields]}`, lists and sets as arrays, a map as an object, `nil` as null. A tuple is refused, as Elixir's `JSON` raises for one. `JSON.decode_as` reads that back as the type its result is annotated with, from text or from a `JSON` value, so a struct needs no reader written by hand: `item: result[Item, string] = JSON.decode_as(text)`, which is `{:ok, item}` or `{:error, message}`. A field that is an option may be left out, members the struct has no field for are passed over, and JSON that does not fit gives an error that says where, such as `items[2].price: expected an integer, found a string`. A generic function may read one of its own type variables, `found: result[p, string] = JSON.decode_as(text)`, which is read as the type the function is called with, so a library can carry its caller's type through text.
- **`System.cmd(program, arguments)`** runs a program and returns `{output, exit_status}`; **`System.halt(status)`** ends the program at once.
- **`System.memory()`** is a map of the program's memory in bytes: `in_use` (what its values occupy, with garbage not yet collected), `held` (what it has from the operating system and has not handed back), `idle` (the free part of `held`) and `stacks`, with `collections`, the number of collections so far. **`System.collect_garbage()`** runs a collection, after which `in_use` counts only what the program still refers to: a figure that keeps rising then is a leak, and `held` far above `in_use` is an idle heap. **`Process.count()`** is how many processes are running.
- **`Float.round(x)`** returns a float, as in Elixir; `round(x)` and `trunc(x)` return integers.

## Dates and times

`Date`, `Time`, `NaiveDateTime` and `DateTime` are builtin structs, so their fields can be read and matched: `date.year`, `%Date{month: 12}`. They are written with the `~D`, `~T`, `~N` and `~U` sigils or built with `new`, which gives `{:ok, value}` and rejects impossible values such as 29 February in a common year with `{:error, :invalid_date}`.

```elixir
due = Date.add(~D[2026-11-10], 30)
assert(due == ~D[2026-12-10])
assert(Date.after?(~D[2026-12-11], due))
assert(Date.new(2025, 2, 29) == {:error, :invalid_date})
assert(DateTime.to_iso8601(~U[2026-01-05T13:04:05Z]) == "2026-01-05T13:04:05Z")
assert(DateTime.from_iso8601("2026-01-05T13:04:05+02:00") == {:ok, ~U[2026-01-05T11:04:05Z], 7200})
assert(Enum.sort([~D[2026-01-05], ~D[2026-01-01]], Date) == [~D[2026-01-01], ~D[2026-01-05]])
```

- **Fields.** `Date` has `year`, `month`, `day`; `Time` has `hour`, `minute`, `second`, `microsecond`; `NaiveDateTime` has all seven; `DateTime` adds `time_zone` and `utc_offset`.
- **Time zones.** A `DateTime` written with `~U` or read from text is in UTC. `DateTime.from_iso8601` accepts text with any offset, converts it to UTC and returns the offset in seconds beside it: `{:ok, datetime, 7200}`.
- **Arithmetic.** `Date.add` and `Date.diff` count days; the others count seconds. `Time.add` wraps around midnight.
- **Comparing.** `compare` returns `:lt`, `:eq` or `:gt`, as Elixir's; `before?` and `after?` return booleans. To sort, name the module: `Enum.sort(dates, Date)`, or `Enum.sort(dates, {:desc, Date})` for the latest first.
- **Text.** `to_iso8601` and `from_iso8601` use ISO 8601; `to_string` writes a space between date and time. Fractions of a second are written only when present.
- **Microseconds** are Elixir's value-and-precision pair: `~T[13:04:05.250].microsecond` is `{250000, 3}`.
- `Time.now()` and `Time.monotonic()` are the earlier clock functions, in milliseconds and microseconds; `Time.utc_now()` is the time of day.

`Calendar.strftime(value, format)` formats any of the four types with `%`-directives (`alchem doc Calendar.strftime` lists them).

A `Duration` is an amount per unit, built with `Duration.months(1)`, `Duration.days(10)` and their siblings and combined with `Duration.add`. `shift(value, duration)` on each of the four types moves it: years and months on the calendar, keeping the day or the last day the new month has.

A `DateTime` may be in any zone of the zone database, which is built into programs that use it, so they behave the same on a system without one. `DateTime.shift_zone(value, "Europe/Paris")` gives `{:ok, datetime}`, the same moment on that zone's wall clock, with `time_zone` and `utc_offset` set; `DateTime.now(zone)` and `DateTime.from_naive(naive, zone)` build one the same way. Comparison, difference, `add` and Unix time work on the moment. Not available: `Duration` arithmetic between two values (`diff` returns seconds or days) and non-Gregorian calendars.

`URI.parse` splits an address into a `URI` struct and `URI.to_string` writes one back. `Version.match?(version, requirement)` tests a requirement such as `"~> 2.1"` or `">= 1.0.0 and < 2.0.0"`. `Logger.debug`, `info`, `warning` and `error` write leveled lines to standard output, each after an empty line as Elixir's console writes them, filtered by `Logger.configure(level: :warning)` or the `ALCHEM_LOG_LEVEL` variable. `OptionParser.parse(arguments, strict: [name: :string, verbose: :boolean])` reads typed command-line switches, as Elixir's: `{switches, arguments, invalid}`. `Version` and `OptionParser` are moving to packages and the builtins are to be dropped (announced for v0.4.0, still in the library): import `version/version.alc` or `option_parser/option_parser.alc` from `github.com/SmithOperatingSolutions/alchem-packages@v0.2.0`, which have the same functions. See [modules](modules.md#library-modules-that-are-moving-to-packages).

## Server

A server is a process that owns a state and answers typed requests one at a time, in arrival order. It is the request/reply pattern over the process runtime.

```elixir
type Request do
  add(amount: integer)
  read
end

def handle(total: integer, request: Request): tuple[integer, integer] do
  case request do
    Request.add(amount) -> {total + amount, total + amount}
    Request.read -> {total, total}
  end
end

def main() do
  counter = Server.start(0, &handle)
  assert(Server.call(counter, Request.add(5), 1000) == ok(5))
end
```

| Function | Result and behaviour |
| --- | --- |
| `Server.start(state, handler)` | `server[Request,Reply]`; the handler is `fn[State,Request,tuple[State,Reply]]` and returns the next state and the reply |
| `Server.start_supervised(state, handler, max_restarts, window_ms)` | `server[Request,Reply]` that is restarted after a handler failure |
| `Server.restarts(server)` | `integer`: how many times a supervised server has been restarted; 0 otherwise |
| `Server.call(server, request, milliseconds)` | `result[Reply,string]`; `error("timeout")`, `error("server is not running")`, or `error("server stopped: reason")` when the server ends before answering |
| `Server.cast(server, request)` | `boolean`; queues the request without waiting; false when the server has stopped or its queue is full |
| `Server.stop(server)` | `boolean`; requests shutdown |
| `Server.alive(server)` | `boolean` |
| `Server.await(server, milliseconds)` | `tuple[boolean,string]`: whether it terminated, and the exit reason |

Requests and replies must be sendable (no functions). A call that times out is not withdrawn: the server still handles the request and discards the reply. A handler failure stops the server; the caller whose request failed, and later callers, receive an error instead of failing themselves. Timeouts follow the runtime convention: negative waits indefinitely, zero polls. A server queues at most 1024 requests, and callers wait for space within their deadline. A server cannot call itself.

A supervised server runs as the only child of its own one-for-one supervisor. When its handler fails, the caller of that request receives `error("server stopped: reason")`, and the server is started again **with its initial state**; requests queued for the failed instance are lost. Calls made during the restart wait for the replacement within their deadline. After more than `max_restarts` failures within `window_ms` the supervisor gives up and the server stays down: calls return `error("server is not running")` and `Server.alive` is false. `Server.stop` and `Server.await` act on the supervisor. A supervised server started by a supervised worker is part of that worker's tree and stops with it.

`Supervisor.server(name, policy, state, handler)` makes a server a named child of a user `Supervisor`, so servers of different state, request and reply types share one supervision tree. Each such child starts its server and registers it under `name`, and `Supervisor.start` returns only once every server child is registered, so `Server.whereis(name)` finds it at once. A server that fails makes its child fail: the supervisor's strategy and the child's policy (`"permanent"`, `"transient"` or `"temporary"`) decide what restarts, and a restarted server begins from its initial state under the same name. Stopping the supervisor stops its servers. Server children have the mailbox type `tuple[]`, so a worker beside them is written `fn(self: pid[tuple[]]): integer do ... end`.

```elixir
defmodule Example do
  def account(balance: integer, amount: integer): tuple[integer, integer] do
    {balance + amount, balance + amount}
  end

  def session(users: list[string], user: string): tuple[list[string], integer] do
    {[user | users], length(users) + 1}
  end

  def main() do
    tree =
      Supervisor.start(
        "one_for_one",
        3,
        5000,
        [
          Supervisor.server(:accounts, "permanent", 0, &account/2),
          Supervisor.server(:sessions, "permanent", ["root"], &session/2)
        ],
        1
      )

    accounts: option[server[integer, integer]] = Server.whereis(:accounts)

    case accounts do
      some(server) -> assert(Server.call(server, 5, 1000) == ok(5))
      none -> flunk("accounts is not registered")
    end

    assert(Supervisor.stop(tree, 1000))
  end
end
```

Servers are started by the process that calls `Server.start` or `Server.start_supervised` and are stopped with the runtime at exit.

### Timers, names and exits

A handler sees only its server's request type, so what Elixir delivers to `handle_info` arrives here as a request, and there is a request for continued work too:

- `Server.self()` is the running server, annotated with its types: `me: server[Request, integer] = Server.self()`.
- `Server.send_after(server, request, ms)` casts a request later; a handler schedules periodic work for itself with `Server.send_after(Server.self(), Request.tick, 1000)`. `Process.send_after(pid, message, ms)` does the same for a process mailbox, and `Process.cancel_timer(reference)` cancels either and gives the milliseconds it had left, or `false` when it is over, as `Process.read_timer(reference)` does without cancelling it.
- `Server.monitor(server, pid, fn reason -> Request.down(reason) end)` queues a request when the process ends. The function runs inside the server.
- `Server.register(server, :name)` names a server and `Server.whereis(:name)` finds it, as `option[server[Request, Reply]]`; names are shared with `Process.register`, and a supervised server keeps its name across restarts.
- `Server.mailbox(server, fn message -> Request.event(message) end)` gives the server a `pid[Message]` that any process, port or socket can send to; each message becomes a request, made inside the server, as `handle_info` receives it in Elixir. The mailbox ends with the server and outlives a supervised server's restarts.
- `Server.continue(request)`, called in a handler, handles a request of the server's own as soon as the current one is answered and before any request already waiting, as `handle_continue` does. Replies to continued requests go nowhere.
- `Process.send_after(:name, message, ms)` sends to whatever is registered under the name when the time comes: a process whose messages are of the message's type, or a server whose requests are, as a cast. When nothing fitting holds the name, the message is dropped.

## Registry and DynamicSupervisor

`Registry.start_link(keys: :unique, name: Names)` or `keys: :duplicate` starts a registry and gives `{:ok, registry}`; the other functions take the name in its place, and `partitions: 8` spreads the keys over partitions with a lock each. A process registers itself under a key with a value; `Registry.lookup` lists the `{pid, value}` entries of living processes under a key, and an entry goes away when its process ends. `match`, `count_match` and `unregister_match` take a test of the value, `select` a test of key, pid and value, `dispatch` hands a key's entries to a function, `update_value` changes the caller's own value, and `put_meta` and `meta` keep values for the registry as a whole.

```elixir
{:ok, _} = Registry.start_link(keys: :duplicate, name: Rooms, partitions: 8)
{:ok, _} = Registry.register(Rooms, "lobby", 1)
{:ok, _} = Registry.register(Rooms, "lobby", 5)
assert(Registry.lookup(Rooms, "lobby") == [{self(), 1}, {self(), 5}])
assert(Registry.count_match(Rooms, "lobby", fn value -> value > 2 end) == 1)
assert(Registry.put_meta(Rooms, :topic, "news") == :ok)
assert(Registry.meta(Rooms, :topic) == {:ok, "news"})
```

`DynamicSupervisor.start_link()` starts a supervisor with no children, which gives up after more than 3 restarts in 5 seconds unless `[max_restarts: n, max_seconds: s]` says otherwise; `max_children: n` limits how many children it runs at once, and `start_child` then returns `{:error, "max_children"}`. `start_child(supervisor, worker)` starts a process of any message type and returns `{:ok, pid}`; the child is restarted whenever it ends (`:permanent`, the default), when it fails (`:transient`), or never (`:temporary`). `start_server(supervisor, state, handler)` starts a server that restarts itself and stops with the supervisor. `terminate_child`, `which_children`, `count_children`, `restarts`, `stop` and `alive` manage it.

## TCP and HTTP

`TCP` opens connections in passive mode: a process calls `TCP.recv`, `TCP.recv_line` or `TCP.accept` with a wait in milliseconds and gets `{:error, "timeout"}` or `{:error, "closed"}` when nothing comes. `TCP.recv(socket, count, ms)` reads that many bytes, or with 0 whatever has arrived, and `TCP.recv_line` a line without its ending. A process waiting without a deadline still stops when it is asked to. A socket belongs to the process that opened it and is closed when that process ends; `TCP.controlling_process(socket, pid)` hands it to another.

`TCP.setopts(socket, [active: :once])` makes a socket active: what arrives is sent to its controlling process, whose messages must be `TCP.Event`, as `TCP.Event.data(text)`, followed by `TCP.Event.closed` or `TCP.Event.error(reason)` at the end. `active: true` sends everything, a number sends that many packets, and `active: false` goes back to passive reads. `packet: :line` cuts the stream into lines and `packet: 4` (or 1 or 2) into packets with a length header, which `TCP.send` adds; `TCP.listen(address, [packet: :line])` gives options that are atoms to every socket it accepts. `UDP.open(address)` opens a datagram socket, read with `UDP.recv` or, made active, as `UDP.Event.datagram(from, text)` messages.

```elixir
ok(listener) = TCP.listen("127.0.0.1:0")
address = TCP.address(listener)

caller =
  Task.async(fn ->
    ok(socket) = TCP.connect(address, 2000)
    TCP.send(socket, "hello\n")
    TCP.recv_line(socket, 2000)
  end)

ok(client) = TCP.accept(listener, -1)
ok(line) = TCP.recv_line(client, 5000)
TCP.send(client, String.upcase(line) <> "\n")
assert(Task.await(caller) == ok("HELLO"))
```

`HTTP.serve(address, handler, [idle_timeout: 5000, max_body_bytes: 1000000])` tunes timeouts, keep-alive and sizes; `HTTP.serve_tls(address, handler, [certfile: path, keyfile: path])` serves HTTPS. `HTTP.route(request, routes)` dispatches on `{method, "/users/:id", handler}` routes, whose handlers take the request and a map of the path's parameters, answering 404 and 405 itself. `HTTP.chunked(status, headers, stream)` sends a body as it is made, and `HTTP.stream` receives one as a stream of chunks. `compress: 1` among the options of `HTTP.serve` sends bodies of 1 KB or more with gzip to clients that accept it; streamed bodies, images and other media, and responses the handler encoded itself go as they are.

`HTTP.serve(address, handler)` answers each request by running the handler, `fn[HTTP.Request, HTTP.Response]`, in a process of its own, so a slow or failing request holds up no other; a handler that fails answers 500. `HTTP.Request` has `method`, `path`, `query`, `headers` (lower-case names, including `host`) and `body`; `HTTP.Response` has `status`, `headers` and `body`, and `HTTP.text` and `HTTP.json` build common ones. The client functions, `HTTP.get`, `HTTP.post` and `HTTP.request`, return `{:ok, response}` for a response with any status and `{:error, reason}` when there was none.

```elixir
defmodule Example do
  def handle(request: HTTP.Request): HTTP.Response do
    case request.path do
      "/health" -> HTTP.text(200, "ok")
      "/fail" -> raise "broken"
      _ -> HTTP.text(404, "not found")
    end
  end

  def status(address: string, path: string): integer do
    ok(response) = HTTP.get("http://" <> address <> path)
    response.status
  end

  def main() do
    ok(server) = HTTP.serve("127.0.0.1:0", &handle/1)
    address = HTTP.address(server)
    assert(status(address, "/health") == 200)
    assert(status(address, "/fail") == 500)
    assert(status(address, "/other") == 404)
    assert(HTTP.stop(server))
  end
end
```

A program that only serves ends `main` with `HTTP.await(server, -1)`.

`TCP.connect_tls(address, ms)` connects and makes the TLS handshake; the socket is then used like any other. It takes `[ca_file: path]`, `[insecure: "true"]` and `[server_name: name]`.

`HTTP.take_over(request)`, called by a handler, gives it the connection of its request as a TCP socket, for a protocol that begins as HTTP and goes on as something else. The server writes nothing more to the connection and the handler's response is not sent. This is what a WebSocket package is built on.

## WebSockets and cryptography

> `WebSocket` is moving to a package and the builtin is to be dropped (announced for v0.4.0, still in the library). Add `import "github.com/SmithOperatingSolutions/alchem-packages@v0.2.0/websocket/websocket.alc"`: the functions and their names are the same and the socket's type is `WebSocket.Socket`. See [modules](modules.md#library-modules-that-are-moving-to-packages) for the three ways it differs.

A handler of `HTTP.serve` turns its request into a WebSocket with `WebSocket.upgrade(request)`; a request that is not a handshake gives `{:error, reason}`, and the handler answers it as usual. The response a handler returns after upgrading is not sent. `WebSocket.connect("ws://host:port/path", ms)` opens one from the client side, and `wss://` uses TLS with the same `ca_file:` and `insecure:` options as `HTTP.request`. A fourth argument is a list of headers to send with the handshake, as `HTTP.request` takes them: `WebSocket.connect(address, 2000, [origin: origin], [{"cookie", "session=..."}])`.

Messages are text or binary. `WebSocket.recv(ws, ms)` gives the next `WebSocket.Event`: `text(text)`, `binary(data)`, `closed(code, reason)` when the other end closes, or `error(reason)` when the connection fails or breaks the protocol, which closes it with the matching code. Pings are answered and the closing handshake completed without the program's help. Like a TCP socket, a WebSocket belongs to the process that made it and closes, with code 1001, when that process ends; `WebSocket.controlling_process` hands it on, and `WebSocket.setopts(ws, [active: :true])` (the atom, written with its colon) sends its events to that process as messages. Incoming messages are limited to 16 MB unless `WebSocket.upgrade(request, [max_message_bytes: n])` says otherwise.

```elixir
def handle(request: HTTP.Request): HTTP.Response do
  case WebSocket.upgrade(request) do
    ok(ws) ->
      echo(ws)
      HTTP.text(200, "")
    error(reason) -> HTTP.text(400, reason)
  end
end

def echo(ws: websocket): integer do
  case WebSocket.recv(ws, -1) do
    ok(WebSocket.Event.text(text)) ->
      WebSocket.send(ws, text)
      echo(ws)
    _ -> 0
  end
end
```

`WebSocket.upgrade(request, [compress: true])` accepts permessage-deflate (RFC 7692) from a client that offers it, as every browser does, and `WebSocket.connect(address, ms, [compress: "true"])` offers it; `WebSocket.compressed?(ws)` tells whether the two agreed. Messages of 256 bytes or more are then compressed, each on its own, so a connection holds no compressor between messages, and the limit of `max_message_bytes:` applies to what a message expands to. HTML that repeats itself, such as a long list sent whole, goes in a tenth of its size or less.

> `Crypto.hash_password` and `Crypto.verify_password` are moving to a package and are to be dropped (announced for v0.4.0, still in the library). Import `github.com/SmithOperatingSolutions/alchem-packages@v0.1.0/password/password.alc` and call `Password.hash` and `Password.verify`, which read and write the same stored text. `Crypto.pbkdf2` stays.

`Crypto.hash_password(password)` gives what to store in place of a password, and `Crypto.verify_password(password, stored)` checks one against it. The stored text, `$pbkdf2-sha256$i=600000$salt$key`, carries its random salt and its count of iterations, so the count can be raised later without losing the passwords already stored. `Crypto.pbkdf2(:sha256, password, salt, iterations, length)` is the function underneath, for deriving keys. A plain `Crypto.hash` is too fast to protect a password.

`Crypto.strong_rand_bytes(n)` reads the operating system's secure random source, `Crypto.hash(:sha256, data)` and `Crypto.hmac(:sha256, key, data)` give raw digests (`Base.encode16` or `Base.encode64` make them printable), and `Crypto.secure_compare(a, b)` compares signatures and tokens in time that does not depend on where they differ.

`Crypto.crc32(data)` is the CRC-32 checksum zip, gzip and PNG use, for catching accidental damage.

## Bytes

`Binary` works on the bytes of a string as numbers, for file formats, protocols and checksums. `Binary.at(data, index)` is the byte at a position, `Binary.to_list(data)` all of them, and `Binary.from_list(bytes)` the string of some. `Binary.encode(n, size, :big)` writes a number in 1, 2, 4 or 8 bytes (`:little` puts the lowest byte first) and `Binary.decode(data, index, size, :big)` reads one. A position outside the string, a byte outside 0 to 255 and a number that does not fit fail the process.

`File.sync(path)` or `File.sync(file)` returns once a file's contents are on the disk, and `File.sync(directory)` once the names in it are.

## HTML templates

`~h"<li>#{name}</li>"` and `~h"""` heredocs build `Markup`: the template's own text is kept, and every interpolated string is escaped, so text from users cannot become markup. A `Markup` value interpolated into another template goes in unchanged, a list of them is joined, and numbers and atoms are written as text. `Markup.to_string` gives the HTML, `Markup.raw` marks trusted text as markup, and `Markup.escape` escapes a string. `Markup.parts(markup)` takes markup apart for libraries that render pages: `template` names the `~h` that made it, `fixed` is the template's own text in the pieces around its values, and `values` are the values in order, each `Markup.Value.text` (already escaped), `Markup.Value.markup` (a template inside it) or `Markup.Value.list`. A library can send the fixed text of a template once and afterwards only the values that changed. How markup was made is no part of its value: it compares, prints and encodes by its text alone, and markup that has crossed to another node has nothing fixed.

```elixir
defmodule Example do
  def item(name: string): Markup do
    ~h"<li>#{name}</li>"
  end

  def page(names: list[string]): Markup do
    ~h"""
    <h1>#{length(names)} names</h1>
    <ul>#{Enum.map(names, &item/1)}</ul>
    """
  end

  def main() do
    html = Markup.to_string(page(["ada", "<script>"]))
    assert(html == "<h1>2 names</h1>\n<ul><li>ada</li><li>&lt;script&gt;</li></ul>\n")
  end
end
```

## Atoms, keyword lists and ports

`Atom.to_string` and `String.to_atom` convert between an atom and its name. The `Keyword` module works on keyword lists, `[name: value]`: `get`, `fetch`, `put`, `delete`, `merge`, `keys`, `values`, `update`, `pop`, `take`, `drop`, `get_values` and `to_map`.

`Port.open(program, arguments, owner)` runs an external program and gives `{:ok, port}`. Each line it writes arrives in the owner's mailbox as `PortEvent.data(text)`, followed by `PortEvent.exit(status)` when it ends; `Port.command(port, text)` writes to its standard input and `Port.close(port)` closes it. The program is ended when its owner ends, however that happens, and when the Alchem program exits, including when it is interrupted or asked to terminate (SIGINT, SIGTERM); `Port.kill(port)` ends it on request. Ending a program asks it to stop first, with an interrupt, and kills it half a second later if it is still there, so a program that runs others, as `alchem run` does, can take them down with it.
