# Alchem

**Elixir's syntax and library, compiled to native binaries, with types checked at compile time, inferred where they can be and written where they can't.**

Alchem is experimental. A typical Elixir program compiles as it is written; where a program is only valid because Elixir is dynamic, the compiler says what type to write rather than guessing ([what it takes of Elixir](docs/elixir-parity.md)).

Alchem explores expressive functional syntax, message-passing concurrency and OTP-inspired supervision. Its compiler is written in Alchem and makes executables itself, with no other toolchain ([native/](native/README.md)); it is checked against Elixir's answers. It is not Elixir or a BEAM implementation.

**Status:** Experimental working compiler. Supports typed functions and closures, collections, immutable values, arithmetic/booleans, conditionals and guarded pattern matching, list operations and maps, pipes, output, assertions, multi-file modules, typed processes with bounded mailboxes, supervision trees, pin patterns, `List`/`Map`/`String` operations, integer conversion, a clock, and formatting/diagnostic tooling.

## Install

On macOS or Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/SmithOperatingSolutions/alchem/main/install.sh | sh
```

On Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/SmithOperatingSolutions/alchem/main/install.ps1 | iex
```

The scripts install the latest release, after checking it against the release's checksums, into `~/.local/bin` or `%LOCALAPPDATA%\Programs\alchem`; `ALCHEM_VERSION` and `ALCHEM_INSTALL_DIR` choose another release or place.

A release is for Linux on x64 and ARM64, macOS on Apple silicon and Windows on x64 (on ARM64 the x64 program is installed, which Windows runs). The installed `alchem` compiles programs itself, with no other toolchain. The releases up to v0.3.11 are of an earlier implementation with an earlier form of the language, which also ran on macOS on Intel; `ALCHEM_VERSION=v0.3.11` installs the last of them. `extern` is out of the language ([what replaces it](docs/interop.md)).

With Homebrew, this repository is a tap:

```bash
brew tap smithoperatingsolutions/alchem https://github.com/SmithOperatingSolutions/alchem
brew install alchem
```

With Scoop:

```powershell
scoop install https://raw.githubusercontent.com/SmithOperatingSolutions/alchem/main/bucket/alchem.json
```

Or download the archive for your platform from [Releases](https://github.com/SmithOperatingSolutions/alchem/releases), unpack it, and put `alchem` on your `PATH`.

`alchem` compiles programs to native executables itself: nothing else needs installing, and a compiled program runs on its own.

## Hello World

```elixir
defmodule Hello do
  def main() do
    IO.puts("Hello from Alchem!")
  end
end
```

```output
Hello from Alchem!
```

Run `alchem build examples/hello.alc`, then execute `./hello` (Windows: `hello.exe`). Run the test files of a directory with `alchem test DIR` (`native/build/dev/alchem test native/tests/fixtures` runs the compiler's own).

## Expressions and functions

```elixir
defmodule Example do
  def double(value: integer): integer do
    return value * 2
  end
  def main() do
    count = double(2 + 3)
    ready = count > 0 and not false
    if ready do
      assert(count == 10)
      IO.puts("ready")
    end
  end
end
```

Arithmetic uses checked signed 64-bit integers. Overflow and division by zero fail at runtime; the library type `BigInt` holds integers past 64 bits. See the [language specification](docs/language-spec.md) for precedence, scopes, explicit return types and limitations.

## Collections and patterns

```elixir
defmodule Data do
  def total(xs: list[integer]): integer do
    case xs do
      [] -> return 0
      [head | tail] -> return head + total(tail)
    end
  end
  def main() do
    {label,items} = {"ready",[1,2,3]}
    assert(items |> total() == 6)
    assert(hd(items) == 1)
    label |> IO.puts()
  end
end
```

Build the example with `alchem build examples/collections.alc`, then run `./collections`. A list has one element type (`[1, 2.5]` is a list of numbers); tuples have fixed typed positions. A list is not indexed with `[ ]`: `Enum.at(list, index)` reads a position. Equality compares nested collections structurally. Known runtime failures report Alchem source locations, for example `program.alc:12:8: division by zero`.

## Collection operations and maps

`Enum.map`, `Enum.filter` and `Enum.reduce` accept typed function references such as `&double`. `[value | list]`, `Enum.concat` and `Map.put` return new values without mutating their inputs. Maps use `%{"key" => value}` and `map[K,V]` types; `case` arms can add `when` guards.

Try `alchem build examples/operations.alc`, then run `./operations`. The example combines an `Enum.map`/`Enum.filter`/`Enum.reduce` pipeline with an immutable map update and guarded matching. See the specification for callback signatures, map lookup behavior and allocation costs.

## Inline callbacks

```elixir
factor = 3
values = [1,2] |> Enum.map(fn(n: integer): integer do
  return n*factor
end)
assert(values == [3,6])
```

Anonymous functions capture existing immutable bindings and can be returned or stored as values. Try `alchem build examples/closures.alc`, then run `./closures`.

## Map snapshots

`Map.keys`, `Map.values` and `Map.entries` return lists sorted by key, so maps can feed existing collection pipelines reproducibly. `Map.delete` returns a new map and preserves the original.

Try `alchem build examples/map_traversal.alc`, then run `./map_traversal`.

## Clauses, types and generics

```elixir
defmodule Bank do
  struct Account do
    owner: string
    balance: integer
  end

  type Command do
    deposit(amount: integer)
    withdraw(amount: integer)
  end

  def run(account: Account, Command.deposit(amount): Command): result[Account, string] do
    ok(%Account{account | balance: account.balance + amount})
  end
  def run(account, Command.withdraw(amount)) when amount > account.balance do
    error("insufficient funds")
  end
  def run(account, Command.withdraw(amount)) do
    ok(%Account{account | balance: account.balance - amount})
  end

  def main() do
    account = %Account{owner: "ada", balance: 10}
    case run(account, Command.withdraw(50)) do
      ok(updated) -> IO.puts("balance #{updated.balance}")
      error(reason) -> IO.puts("#{account.owner}: #{reason}")
    end
  end
end
```

The last expression of a body is its value. Functions can be written as pattern-matching clauses with guards, checked for exhaustiveness. Structs, sum types, `option`/`result`, floats, string interpolation and generic functions and types (`def fold(xs: list[a], acc: b, f: fn[b, a, b]): b`) are covered in the [language specification](docs/language-spec.md).

## Standard library

Strings, numbers, files, environment, time and the typed request/reply `Server` are in the [standard library](docs/stdlib.md). Modules can keep functions private with `defp` and import versioned remote packages; see [modules](docs/modules.md).

## Enum, Stream and tests

```elixir
File.write!("access.log", "GET /\n\nGET /about\n")

File.stream!("access.log")
|> Stream.map(&String.trim(&1))
|> Stream.reject(&(&1 == ""))
|> Stream.chunk_every(1000)
|> Enum.each(fn batch -> IO.puts("#{Enum.count(batch)} lines") end)

orders = [%{customer: "ada", total: 5}, %{customer: "bo", total: 7}, %{customer: "ada", total: 3}]
totals = orders |> Enum.group_by(& &1.customer, & &1.total) |> Enum.map(fn {name, amounts} -> {name, Enum.sum(amounts)} end)
assert(totals == [{"ada", 8}, {"bo", 7}])
```

```output
2 lines
```

`Enum` works on lists, maps, sets, ranges and streams; `Stream` is lazy, so the file above is read a thousand lines at a time. Anonymous functions and `&` captures take their types from where they are used. The library also has `Map`, `MapSet`, `String`, `Regex`, `Task`, `Agent`, `JSON` and more: see the [standard library](docs/stdlib.md), the generated [reference](docs/library-reference.md) and the [Elixir parity](docs/elixir-parity.md) notes.

The language also has `try`/`rescue`, `with`, `for` comprehensions, sigils such as `~r/\d+/` and `~D[2026-01-05]`, dates and times, and `#` comments.

Tests are `test "..." do ... end` blocks in `*_test.alc` files, with nested `describe`, `setup` blocks that pass a typed context, tags, doctests, repeatable seeds and line coverage: `alchem test --cover examples/testing`. See [testing Alchem programs](docs/unit-testing.md).

## Built-in documentation

The compiler documents itself: `alchem syntax <topic>` explains a construct with a working example, `alchem doc <Module>` and `alchem doc <Module.function>` show library functions with examples, and `alchem doc file.alc` prints a file's own `@moduledoc` and `@doc` text. `alchem agent-guide` is the overview for coding agents, and `alchem agent-install <agent>` installs a short instruction file pointing an agent at it. The reference pages under `docs/` ([library](docs/library-reference.md), [syntax](docs/syntax-reference.md), [commands](docs/cli-reference.md)) are written by `alchem docs` from the same source, and every example in them is run by the tests. See [developer tooling](docs/tooling.md).

## Multi-file supervised programs

`examples/system` imports a typed echo worker, sends immutable messages through a bounded mailbox, and shuts down its supervisor tree:

```sh
alchem check examples/system/main.alc
alchem fmt --check examples/system
alchem build -o system examples/system/main.alc
./system
```

See [modules](docs/modules.md), [processes and fault tolerance](docs/runtime.md), and [developer tooling](docs/tooling.md) for complete APIs and explicit ownership/lifecycle contracts. `alchem build` takes `-o` for the output file and `--locked` to keep `alchem.lock` as it is, and `alchem check --json` gives structured diagnostics; each release builds programs for the system it runs on. Processes share one address space; cancellation is cooperative and does not imply BEAM isolation.

## Architecture

`.alc` source → lexer → parser → type checker → native code generation → native executable, with the runtime written into each executable.

The compiler and the `alchem` command are written in Alchem (`native/`). The compiler builds itself from its previous release (`native/pinned-compiler.json`), and makes executables for Linux (x86-64 and ARM64), macOS (ARM64) and Windows (x86-64).

## Roadmap

All six original milestones are complete:

1. **M1: Hello World:** command line, lexer, parser, semantic checks, codegen, build, end-to-end tests.
2. **M2: Language:** modules, functions, immutable bindings, pipes, pattern matching, collections and diagnostics.
3. **M3: Concurrency:** processes, process IDs, independent mailboxes, spawn/send/receive, ownership semantics.
4. **M4: Fault tolerance:** actors, supervision, monitors, links, restart policies and graceful shutdown.
5. **M5: Cross-platform:** Linux on x86-64 and ARM64, macOS on ARM64 and Windows on x86-64, each built and run natively in CI.
6. **M6: Benchmarks:** process creation, throughput, memory, startup, binary size and restart latency, measured beside equivalent Elixir programs.

Since then: Elixir's library and test files, `nil` and Elixir's truthiness, exceptions as structs, `BigInt`, releases with install scripts, and the compiler rewritten in Alchem, building itself. What is left of Elixir is listed in [Elixir parity](docs/elixir-parity.md). See the [roadmap](docs/roadmap.md) for the record and [benchmarks](docs/benchmarks.md) for the measurements of the first implementation.

## Platform validation

CI builds the compiler from its pinned release and runs its gates on Linux (x86-64 and ARM64), macOS and Windows, holding programs to Elixir's answers. See [testing](native/docs/testing.md).

## Engineering rules

Define behavior and acceptance criteria; write failing tests first; implement the smallest change; run unit, integration and regression tests; review correctness, security and performance before committing. Document limitations and avoid claiming BEAM-equivalent isolation: processes share one address space and cannot recover from all fatal runtime failures.

A formatter change must preserve validity and meaning and settle in one pass. Check the parsed structure and run formatted programs against their expected output and exit status. Cover both flat and multiline layouts. See the [formatter checks](native/docs/testing.md#formatter-checks).

Documentation must say what `alchem` does. A change to behaviour updates its explanation in the same pull request; every example is run, the help is checked against the commands and flags `alchem` takes, and a statement of the syntax topics comes with the program that shows it. See the [documentation checks](native/docs/testing.md#documentation-checks).

See [architecture](docs/architecture.md), [language specification](docs/language-spec.md), and [roadmap](docs/roadmap.md).

## License

Alchem is licensed under the [Apache License, Version 2.0](LICENSE). It is inspired by Elixir but is not affiliated with it; see [provenance](docs/provenance.md).

See [contributing](CONTRIBUTING.md) to help, and [security](SECURITY.md) to report a vulnerability.
