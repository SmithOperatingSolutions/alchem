# Developer commands and build options

Flags precede entry paths. `alchem <command> --help` describes that command.

```sh
alchem check examples/system/main.alc
alchem check --json examples/system/main.alc
alchem check examples/system
alchem fmt --check examples/system
alchem fmt examples/system
alchem build -o system examples/system/main.alc
alchem build --json examples/system/main.alc
alchem test --timeout 10s examples/testing
```

The entry of `check`, `build` and `run` is one `.alc` file, of the project or of a package (`host/owner/repo@v1.2.3/lib/name.alc`, see [modules](modules.md#running-a-file-of-a-package)). `alchem check` of a directory checks every `.alc` file under it but those in `.git` and `artifacts`, as `alchem fmt` finds them, and says each thing wrong once, in the file it is in, though every file that imports that one is refused for it. `build` and `run` make one program and name the file to give instead (`app is a directory: build takes the file of the program, as in alchem build app/main.alc`). Every module of a file is checked, whether the program names it or not. `alchem build` builds for the system it runs on: `--target` takes that system's `os/arch` alone, as an installed compiler for each system is released. `alchem check` reports compile errors without building, so its entry may also be a library: a module without `main` that other files import. `alchem build` and `alchem run` need a `main` (`missing main/0`). `alchem run` passes an interrupt or a request to terminate on to the program it started and waits for it, so ending `alchem run` ends the program; one that has not gone five seconds later is killed.

`alchem fmt` rewrites files into one layout: two-space indentation, and long collections split one item per line. Every declaration of a module and every comment stays where it was written, a `use` before `@moduledoc` as well as after it, with one blank line where there is one or more, and one beside a declaration of several lines. Strings and sigils written as heredocs (`"""`, `~S"""`, `~s"""` and other sigil letters) stay heredocs, their lines indented to the code around them; whatever follows a heredoc in the same expression stays on the line of its closing quotes. A one-line sigil keeps the delimiters it was written with.

Its layout is `mix format`'s. It fits lines in 98 columns, keeps the line breaks `mix format` keeps (lists, maps, tuples, structs and calls written one element to a line, an fn's body, operators, pipelines, the arms of a block), and keeps `for(...)` and `if(...)` brackets, `f.(x)` and `&f(&1)` as Elixir writes them. It keeps what it reads as written: `||` and `&&`, a number's spelling (`1_000`, `0x1F`, `1.0e3`), `raise`, `reraise`, `refute` and `assert` without brackets, operator atoms (`:>=`), an `@type` as written, `@impl` under the function before, and a doc's text to the last space. A `do ... end` block before an operator is written as `mix format` writes it (`if c do ... end ++ rest`). Formatting never changes a program, and formatting its output again changes nothing; the `front_end` gate holds both over its corpus. A `do:` whose value is a block of many lines goes on a line of its own with the block below it in brackets, and an `if` as a keyword's value takes its brackets (`do: if(x, do: 1, else: 2)`), as `mix format` writes them.

## Help built into the command

The compiler documents itself from the same tables it compiles with, so help cannot describe something the installed compiler lacks:

```sh
alchem agent-guide                 # overview: commands, syntax topics, library modules
alchem syntax                      # list syntax topics
alchem syntax with                 # rules and a working example for one construct
alchem doc                         # list library modules
alchem doc --group network         # one group's modules, what each is for, and examples
alchem doc Enum                    # a module's functions, one line each
alchem doc Enum.chunk_every        # signatures and examples
alchem doc --search chunk          # search functions, modules and topics
alchem doc lib/cart.alc            # the @moduledoc and @doc text of a file
```

`--json` gives structured output for `agent-guide`, `syntax` and `doc`, `syntax --all` prints every topic and `doc --all Module` every function in full. Every example of the library reference is run by the `elixir_parity` gate (`native/harness/elixir_parity.py`) and compared with what Elixir prints for it.

`alchem agent-install <agent>` writes a short instruction file that tells a coding agent what Alchem is and to run `alchem agent-guide`; the file holds no reference material, so it does not go stale. Agents: `claude`, `cursor`, `windsurf`, `cline`, `copilot` and `agents` (`AGENTS.md`); `--list` shows the path each uses. `--scope user` installs for every project where the agent supports it, `--dir` chooses the directory, and `--force` replaces a file that has been edited. `AGENTS.md` and the Copilot instructions belong to the project, so only a marked block inside them is written and refreshed.

`alchem docs` writes the generated reference files: [library reference](library-reference.md), [syntax reference](syntax-reference.md), [command reference](cli-reference.md) and [agent guide](agent-guide.md). `alchem docs --check` exits 1 and names the files that are out of date; the native compiler's `commands` gate runs it on `docs/`, so adding a library function, a syntax topic or a command option without regenerating fails CI.

Where the documentation lives:

| What | Where | Enforced by |
| --- | --- | --- |
| Library function descriptions and examples | `functions` and `examples` in `native/spec/guide.json` | every function must have one; every example runs |
| Library module descriptions and grouping | `modules` in `native/spec/guide.json` | every function's module must be listed |
| Syntax topics | `topics` in `native/spec/guide.json` | every example runs |
| Commands and options | `commands` in `native/spec/guide.json` | the `commands` gate holds what each command prints |

`native/scripts/generate-guide-data.py` writes `native/tools/alchem-guide-data.alc` from that file, the tables `alchem` is built with.

## Creating and running a project

`alchem new my_app` creates `my_app/` with `main.alc`, a library module in `lib/my_app.alc` whose documentation examples are doctests, a test in `test/my_app_test.alc`, a `.gitignore` and a README. `alchem run main.alc -- arguments` builds the program and runs it, passing input, output and the exit status through; the `--` may be left out. Of the build options it takes `--locked`.

```sh
alchem new my_app
cd my_app
alchem run main.alc -- Ada
alchem test test
```

## Scripts

A program whose first line is `#!/usr/bin/env alchem` runs as a script: `chmod +x hello.alc`, then `./hello.alc Ada`. The system runs `alchem hello.alc Ada` for that line, and `alchem FILE arguments` runs the file as `alchem run` does, with every argument after the file the program's own, `-h` and `--` too. The file may have any name, `hello` as well as `hello.alc`; the files it imports end in `.alc`. A script is a program like any other: it has its module and `main`, and `run`, `build`, `test`, `fmt` and the language server take it as it is, keeping the `#!` line as written. On Windows, where a file has no `#!` line to be run by, `alchem hello.alc Ada` runs it the same way.

`alchem run` and `alchem FILE` keep each program they build in the cache (`~/Library/Caches/alchem` on macOS, `$XDG_CACHE_HOME/alchem` or `~/.cache/alchem` on Linux, `%LocalAppData%\alchem` on Windows, or `$ALCHEM_CACHE`), named by a digest of the program with everything it imports, the alchem that built it and its target. A program run again unchanged starts without being compiled again, in a few milliseconds where building takes a few tenths of a second. One program is kept for each file, the last one built.

## Ending a program

On Linux and macOS `alchem run` and `alchem FILE` become the program they built: there is one process, and its number, exit status, signals, terminal and standard input are the program's own. So `timeout`, a service manager, a container or an editor that starts `alchem run` and ends it ends the program, and a program that a signal ends gives the status of one (143 in a shell for SIGTERM).

`alchem test` and `alchem alx` go on after a program, so they stand between it and whoever ends them. A signal that ends them (SIGHUP, SIGINT, SIGQUIT, SIGTERM) is passed on to the program and to what it started. They wait for these to end, for ten seconds at most, kill what is left, and then end by the same signal themselves. When `alchem` is ended by SIGKILL, which it never sees, the program gets SIGTERM and the same ten seconds.

On Windows a program cannot take another's place, so `alchem run` stays beside it and ends as it does. Ctrl+C and Ctrl+Break reach both, and `alchem` waits for what the program makes of them. When `alchem` is ended from outside (`TerminateProcess`, the Task Manager), Windows ends the program and what it started with it.

`alchem` puts its temporary files away in each case, SIGKILL included. The exception is Windows: ended from outside, or by Ctrl+C while it compiles, it can leave a folder `alchem-...` in `%TEMP%`.

A program that `alchem run` has become is ended as the built program would be: what it started itself goes on, unless it was started so as to end with it. In a container whose first process it is, Linux does not let SIGTERM end a program that does not handle it, whatever it was built with; `docker run --init` puts a small one first.

## The interactive shell

`alchem alx`, the Alchem Language Executor, reads Alchem a line or a block at a time and prints what each input printed and then its value. A line that leaves a `do`, `fn`, bracket or string open continues on the next. `def`, `struct`, `type`, `defexception` and `import` lines are kept as definitions for the inputs after them; `h Enum.map` shows documentation, `:reset` forgets everything and `:quit` or ctrl-D leaves.

```text
alx(1)> x = 10
10
alx(2)> def double(n: integer): integer do
...(2)>   n * 2
...(2)> end
:ok
alx(3)> Enum.map([1, x], fn n -> double(n) end)
[2, 20]
```

Alchem is compiled, so each input is compiled and run as a program together with the definitions and statements accepted before it, which takes a few tenths of a second. Earlier statements run again each time, but only the new input's output is shown; their effects on files, the network or processes repeat. An input that fails to compile or fails while running is reported and forgotten.

## Editors

`alchem lsp` is a language server over standard input and output. It checks a file as it is edited, including unsaved changes and the files it imports, and offers hover documentation for library and project functions, completion after `Module.`, go to definition across imported files, document symbols, and formatting with `alchem fmt`'s rules.

Neovim:

```lua
vim.filetype.add({ extension = { alc = "alchem" } })
vim.api.nvim_create_autocmd("FileType", {
  pattern = "alchem",
  callback = function()
    vim.lsp.start({ name = "alchem", cmd = { "alchem", "lsp" }, root_dir = vim.fs.root(0, { ".git" }) })
  end,
})
```

Helix, in `languages.toml`:

```toml
[[language]]
name = "alchem"
scope = "source.alchem"
file-types = ["alc"]
language-servers = ["alchem"]

[language-server.alchem]
command = "alchem"
args = ["lsp"]
```

Other editors start it the same way: the command is `alchem lsp` and the files are `*.alc`.

## Checking, formatting and building

`check` resolves imports and checks every reachable function without running source. Positioned compile errors include the defining file, one-based line/column and a message. `--json` on build/check writes a structured diagnostic object to stderr (`file`, `line`, `column`, `message`); non-source errors may have no position. Syntax/import chains and semantic errors remain available as human-readable errors without that flag.

`fmt` accepts multiple files/directories, recursively finds `.alc` files, and skips `.git`/`artifacts`. An Elixir script named by its path, `alchem fmt script.exs`, is formatted too; a directory's `.exs` files are left alone. It parses all input before writing any file, so a syntax error leaves the batch untouched. Each file is replaced through a same-directory temporary file with its existing permissions. Symlinks/nonregular files are rejected (`formatter requires a regular file`). `--check` names the out-of-date files, writes nothing and exits 1. Canonical formatting is deterministic and idempotent across the implemented grammar, with two-space indentation. Operators get parentheses only where precedence needs them (`a - (b - c)`, `(a + b) * c`), and a `case`, `rescue` or `fn` arm that is one short expression stays on the line of its pattern. Formatting never changes what a program means: before anything is written, what would be written is read again, and where its program is not the one that was read, for this compiler or for Elixir, the file is left as it is, with the place and exit status 1 (`3:5: left as it is: written anew this would mean something else, a fault of alchem fmt`). So is one of which a comment would be lost, or a name, or whose names would stand in another order (`6:3: left as it is: written anew this would be gone or stand elsewhere, a fault of alchem fmt`). That reading takes about as long as the formatting itself, and only for a file that formatting changes. A form without brackets that stands within another is written with them, `if c, do: if(d, do: a), else: b`, and a block in them where a call without brackets takes it, `if c, do: (case n do ... end)`, as `mix format` writes both. Every form stays the one it was written as, though the compiler reads some of them as others: `text =~ pattern`, `match?(pattern, value)`, `~w(a b)` as a pattern, `value |> assert()`. What stands on a line after a name that Elixir would give it to, and this compiler reads as the next statement (`m.f x`), is not written as two: `3:9: expected a new line or ; before "x"`, and the file is left as it is. Call and index targets are never wrapped: statements have no terminator, so an added leading parenthesis would attach to the preceding statement. Pipes and imports are retained. Formatting does not require imports to exist or type-check. Comments and documentation attributes are kept.

Build options:

| Option | Default/meaning |
| --- | --- |
| `-o path` | Explicit executable path; otherwise the entry's name without `.alc`, in the current directory, with `.exe` on Windows |
| `--target os/arch` | The system to build for; `alchem` builds for the system it runs on alone, and names it when another is asked (`the self-hosted compiler builds linux/amd64 alone, not windows/amd64`) |
| `--locked` | Fail instead of updating `alchem.lock` |
| `--json` | Structured compile diagnostics on stderr, for `build` and `check` |


Source limits: grammar nesting (expressions, patterns, types and blocks) at most 256 levels (`nesting exceeds 256 levels`), and a single operator or postfix chain at most 1024 operations (`expression chains more than 1024 operations`). Exceeding a limit is a compile diagnostic.

`test --timeout` sets the deadline of one test, or of one output fixture (default 30 seconds).


## No toolchain to install

`alchem` compiles programs itself: it needs no other compiler and downloads no toolchain. Compiled programs are self-contained native executables: running one needs neither Alchem nor anything else installed.

`check`, `build` and `run` accept `--locked`, which fails instead of updating `alchem.lock`; see [modules](modules.md).

## Tests

`alchem test path...` runs `*_test.alc` files with `--seed`, `--only`, `--tag`, `--exclude`, `--trace`, `--max-failures`, `--timeout`, `--receive-timeout`, `--jobs`, `--cover`, `--cover-functions` and `--cover-min`; see [testing Alchem programs](unit-testing.md). A directory that holds no test files is run as output fixtures.
