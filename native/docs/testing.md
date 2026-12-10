# Testing

How to check a change to `native/` so that the answer is the one CI gives.
The gates need a real Linux x86-64 machine: emulated x86-64, as the
container is on Apple silicon, fails a third of them whatever the change
(*Emulation*).

## Before a pull request

On Linux x86-64, natively or in the development container:

```sh
bash scripts/check.sh           # everything, as a pull request's CI checks it
bash scripts/check.sh maps      # only the gates whose names match
mise run linux:check            # the same in the container
```

On a Mac with Apple silicon:

```sh
bash scripts/verify-arm64.sh            # the ARM64 compiler's gates, natively, about nine minutes
```

and the pull request's CI is the check of the x86-64 gates. `verify-arm64.sh`
leaves out `boolean_library`, `lists` and `options`, which trace a process
by its x86-64 registers. `check.sh`
stops at once on emulated x86-64 rather than report failures that are not
the change's (`ALCHEM_CHECK_EMULATED=1` runs it anyway).

`scripts/check.sh` runs what the pull request jobs *x86-64* and *Derived
files* of `.github/workflows/native.yml` run, with their settings:

1. the fixpoint from the pinned release (A1 = A2) and the gates
   (`verify-quick.py --jobs 4`, 14 GiB a gate), which compare with what the
   pinned Go command printed, recorded in `harness/` (the corpus of its
   references in `harness/corpus-cases.json.xz`): none runs it;
2. the seed (Go frontend, Rust backend) makes the compiler the pinned
   release makes, byte for byte;
3. every derived file is what its generator makes (`verify-derived.py`).

On a Linux x86-64 machine `bash scripts/check.sh` runs the same without the
container. A change to `check.sh` or to those jobs is made to both.

## What else CI runs

| CI job | When | Locally |
|---|---|---|
| ARM64 | pull requests | CI runs `verify-quick.py arm64` on an ARM64 runner; on a Mac, `bash scripts/verify-arm64.sh` runs the ARM64 compiler's gates in a native ARM64 container |
| macOS ARM64, 4 parts | pull requests | `python3 scripts/verify-darwin.py build/dev/alchem-compiler-macos` on a Mac, after building it ([README](../README.md#macos-arm64)) |
| Windows x64 | pull requests | on Windows only ([spec/windows.md](../spec/windows.md)) |
| Gates without Go or Rust | pull requests | the quick gates with no `go`, `cargo` or `rustc` on the path and no `build/dev/alchem-upstream` (below) |
| Complete suite | nightly, on request | `mise run linux:verify` (`verify-local.sh --with-source`) |
| Fuzzing | nightly, on request; the gate `fuzz` on pull requests | `fuzz-compiler.py build/dev/A2 COUNT --seed S` (`.github/workflows/search.yml`) |
| Random search | nightly, on request | `generate-program-cases.py build/dev/alchem-upstream --search build/dev/alchem COUNT --seed S` and `generate-changed-cases.py` with the same arguments (`.github/workflows/search.yml`; [Searches](#searches-against-the-pinned-compiler)) |

A pull request whose inputs passed these jobs before is not checked again
(`.github/scripts/native-verified.sh`).

## Gates run where their files changed

Four gates take minutes and are reached by few changes. Each runs where a
file it reads has changed since the change left `origin/main`, and in every
nightly and requested run, a release's among them; elsewhere it is *not
needed*, which `verify-quick.py` says at its start and in its last line,
and which is neither a pass nor a skip:

| Gate | Runs where these changed |
|---|---|
| `source_capacity` | the compiler (`implementations/alchem` but the library's packed text) |
| `arm64`, from x86-64 under QEMU | the compiler; the ARM64 job runs this gate on an ARM64 machine on every pull request |
| `check_growth` (32,000 functions against 4,000) | the compiler and the front end (`tools/`) |
| `front_end` (lexer, parser, formatter and lowering over 3,004 texts) | the compiler, the front end, the library and the programs that dump them |

and each where its own module of `harness/`, a module that imports or a
file of `harness/` or `scripts/` those name changed. The table is `WHEN`
in `verify-quick.py`; `--every` runs them all, `--since REF` measures the
change from another commit, and a gate asked for by name runs. Where git
cannot say what changed, every gate runs. `scripts/gates-covered.py`
requires that no gate is lost so: that each of these has files that exist,
that the jobs run them all nightly and on request, and that the first part
of `front_end` names every file its programs import.

## The time the gates take

The gates' time is a budget that only goes down (`scripts/gate-budget.py`,
which `verify-quick.py` runs before it builds anything).
`scripts/gate-seconds.json` holds each gate's seconds in the pull request
jobs, the median of several runs, and `scripts/gate-budget.json` two sums
they may not pass: the gates every pull request runs, and all of them. A
new gate comes with its time; a change whose times add up to more than a
sum takes the time from another gate, and one that raises a sum against
the main branch fails. In those jobs a gate that takes far more than its
time (twice and a minute, or the gates together a third and a minute:
runners differ by a fifth) fails the run. `gate-budget.py --refresh LOG...`
measures the times again from the logs of three or more runs and lowers
the sums to what they then add up to.

## Against Elixir

What the language gains now that the Go reference is frozen is tested
against Elixir itself. Each program of `tests/elixir` is written twice,
`NAME.alc` as Alchem writes it and `NAME.exs` as Elixir does, and
`NAME.stdout` (with `NAME.status` when it is not 0) is what Elixir printed.
The gate `elixir_programs` runs each `.alc` and requires the same output and
status; it needs no Elixir. A program whose modules are in files of their
own (an Alchem file holds one) imports them from the directory `NAME`, and
a library function only the native compiler has is tested here rather than
in its module's test file (`module_tests`, `ELSEWHERE`). `scripts/generate-elixir-programs.py` records
the answers, and the *Elixir's answers* job checks with `--check` that they
are what Elixir prints. A new behaviour comes with a program here, and its
`.exs`, before its code.

Where the native compiler now writes a value as Elixir does and the frozen
reference did not (`%{a: 1}` for its `%{:a => 1}`, `nil` for `:nil`), the
gates that hold the reference's output compare with it rewritten by
`harness/elixir_forms.py`, and the few answers no rule can rewrite are
written in the gate as Elixir gives them.

Where a function's result now follows Elixir's and the reference's did not
(`{:ok, agent}` from `Agent.start`, `{:ok, value}`, `{:exit, reason}` or
`nil` from `Task.yield`: `elixir_forms.STARTED`), the tests that call it
are this compiler's alone: `tests/fixtures` (the test files) and
`tests/programs` (programs with the output they give beside them, run by
`alchem test` as a directory of programs), which the gate `fixtures` runs;
the Go compiler's shared `../tests/fixtures` has moved into them and into
`tests/elixir`. A text of a gate that holds the
reference's word for such a call departs from it (`started`), and a program
written for the reference binds the start to what it gives beside `:ok`
(`bound`, `matched`).

## Without Go or Rust

The quick gates need neither Go nor Rust. What the pinned Go compiler said
is recorded in files the gates read (`harness/*-cases.json.xz` and the
others `scripts/verify-derived.py` lists as recorded), and made again by
their generators, which do need it, when the reference moves:
`harness/grapheme-cases.json.xz`, for one, holds where the pinned runtime
ends each grapheme of the texts of `graphemes` and `string_graphemes`
(`scripts/generate-grapheme-cases.py`). The library's namespaces and the
builtins named without an arity, which `facts` holds the compiler's copies
to, are written by hand in `spec/library-facts.json`, as the checker's
tables are in `spec/check-data.tsv`: both were taken from the pinned
compiler, and what the language gains is added there. `tls` compares with its frozen
results, and also with the pinned programs where the pinned command is at
hand. The job *Gates without Go or Rust* runs them on a runner whose path
holds no `go`, `cargo` or `rustc` and where the pinned command was never
built, and with no module cache, so that a gate that comes to need Go
fails there (#152). Only the
seed (`--seed`) and the complete suite's backend differentials take Go and
Rust.

## One build directory per machine

In the container `native/build` is `native/build/container-amd64` (or
`container-arm64`) of the host (`scripts/linux-container.sh`). A compiler,
the pinned command or anything else built for one machine is never found
by another, and the host's own `native/build` holds only what the host
built. To start from nothing, remove that one directory.

What persists between runs, and so can make two runs differ:

- `build/dev`: the compiler stages and the pinned Go command, made again
  when the source or the pin changes;
- `build/alchem`: `alchem` programs, kept by the bytes of the compiler and
  the source that made them;
- the container's volume `alchem-native-cache-ARCH`: Go's and Rust's build
  caches and `$HOME` (with `alchem run`'s program cache,
  `~/.cache/alchem/programs`).

## Memory and time

A runaway program can take the whole machine. Everything the gates run goes
through `scripts/limited` (`ALCHEM_MEMORY`, `ALCHEM_SECONDS`): a systemd
user scope on Linux, `scripts/bounded.py` on macOS, which has no other
ceiling. Run a compiler or a compiled program by hand the same way:

```sh
ALCHEM_MEMORY=4G ALCHEM_SECONDS=300 scripts/limited build/dev/A2 < program.alc > program
```

In the container `ALCHEM_CONTAINER_MEMORY` caps everything at once
(`verify-arm64.sh` sets 12g).

## What a local run does not do twice

A local run skips work whose inputs have not changed since it was last
done here. What it remembers is kept in untracked files under `build/`, so
a fresh checkout, CI's among them, does everything:

- **The compiler.** `verify-quick.py` keeps A1 and A2 when A0 and the
  compiler's source are those of the last build where A1 = A2
  (`build/dev/A2.key`); `--fresh` builds them all the same.
  `build-alchem.py` already keeps each alchem by the bytes of its compiler
  and source (`build/alchem`).
- **Derived files.** `verify-derived.py` skips a generator of Python whose
  inputs (the copied tree but its own files, the linked toolchains by name,
  size and time, the Python) and outputs are those it last made
  (`build/derived.json`). Generators of Go always run.
- **Elixir's answers.** `generate-elixir-programs.py` runs its programs side
  by side and, without `--check`, only those whose `.exs`, `.stdin`,
  recorded answer or Elixir changed (`build/elixir-programs.json`);
  `generate-elixir-cases.py` takes an example recorded by the same Elixir
  from the recording, which is keyed by the example's text. `--all` runs
  everything; `--check`, which CI runs, always does.

Inside a gate, cases that are programs of their own are built and run side
by side, in a pool of `harness/threads.py`'s size, and checked in the
order the gate writes them, so a failure reads as it did when they ran one
after another. `verify-quick.py` sets `ALCHEM_GATE_THREADS` to twice the
gate's share of the processors; a gate run alone takes every processor.

`verify-quick.py --affected` runs only the gates a change since
`origin/main` can reach, as a shortcut while working: a module of
`harness/` reaches the gates that import it, at any depth, and a file of
`harness/` or a folder of `tests/` the gates that name it. A change to the
compiler, the library, the tools or anything else reaches every gate, and
then all are run. A pull request runs them all, but for the four [run
where their files changed](#gates-run-where-their-files-changed).

## Emulation

On Apple silicon the x86-64 container runs under Rosetta. The compiler
builds there and reaches its fixpoint, and most gates pass, but about thirty
fail whatever the change: ptrace fails (EIO), strace's fault injection does
nothing, a program under an address-space limit stops Rosetta itself
("Could not mmap data for the VMTracker slab allocator"), and some floats
print with a digit more. `verify-arm64.sh` runs at the machine's own speed
and checks the ARM64 compiler. A skip is not a pass: when a gate cannot run
where you are, CI is the check.

## Flakes

A check that passes and fails on the same input is a defect, not bad luck.
Run it again with the same seed and the same `--jobs` until the rate is
known (`--repeat` where the script has it), and fix the cause.

## Coverage

`alchem test -cover` reports the lines of the code under test that ran;
`-cover-functions` adds, for each file, how many functions ran and those
none of whose lines ran (`spec/alchem-testing-gen.md`). The aim is to
reach every function with a test, so that the native compiler needs no
other implementation to be trusted.

How much of the library the suites run is measured by the gate `fixtures`
(`harness/library_coverage.py`), which holds the
measure where Go's coverage gate held the Go compiler's. It builds `alchem`
from a copy of the library in which every function but Sys's starts by
writing its number, once per program, to the file `ALCHEM_LIBRARY_COVER`
names; runs the test files of `tests/fixtures`, the programs of
`tests/programs` and the tests of `examples/kv` with it, once (the run
that checks them is the run that counts; the nightly and requested runs
run the test files with `alchem` as it is released too), and the programs
of `tests/elixir` (as Alchem and as Elixir writes them); and counts the
functions that ran. A function is the library's unit here, one `#:` entry:
a function counts once one of its clauses has run. Its `FLOOR` (in tenths
of a percent) only moves up: below it the gate fails. On its own it
measures with a run of the suites of its own; `--table` prints the share of
each module and `--missed` the functions of each that did not run:

```sh
python3 harness/library_coverage.py build/dev/A2 --missed
```

The compiler itself is one module of more than 1 MiB, which `alchem test`
does not take; `scripts/compiler-reach.py` builds the test that compiles
programs with it and prints the same report, file by file of
`implementations/alchem`:

```sh
bash scripts/linux-container.sh python3 scripts/compiler-reach.py build/dev/A2 --gates --jobs 4 --keep build/work/reach
python3 scripts/compiler-reach.py build/dev/A2 --search build/dev/alchem-upstream 2000 1   # the random search's cases
```

`--gates` runs the gates with a compiler that keeps every text it is given
and counts all of them (`--gates maps sets` only the gates so named): those
of `verify-quick.py`, `core_modules` and `core_tools` of the complete
suite, and with `--seed FRONTEND BACKEND` the gates that take the seed's
two as well. A text of more than 1 MiB, the compiler's own source and the
commands bundled with it, is left out and counted. The test asks what the
`alchem` command asks of the compiler: the program, why it is refused when
it is, and of one program in ten whether it would be taken.

The code for ARM64, macOS and Windows is reached only by a compiler for
them. `--others N` builds the test for each of the five systems and gives
the four others one program in N: the first table is Linux x86-64 alone,
the second every system together, and the functions listed are those that
no system ran.

On a Mac the gates that emulation fails stop early and count only what
they compiled until then: the figure to go by is that of a Linux x86-64
machine, which `.github/workflows/reach.yml` gives once a week and on
request (`--others 4`, with the seed's gates), as the job's summary and an
artifact.

What the gates did not reach of what a program can reach has programs of
its own in `harness/reached.py` (the gate `reached`), each with what the
pinned command prints for it. The report still lists functions that
compiling a program does not run, for four reasons:

- the ARM64 instruction encoders the compiler itself does not use
  (`a_eor`, `a_ret`, `a_csel` and others of `native-arm64.alc`):
  `harness/arm64.py` calls each and compares its words with the
  assembler's;
- the arithmetic and the SHA-256 written by steps for the seed's
  frontend, in whose place every other build has `native-fast.alc` and
  `native-sha.alc` (`nc_quot256`, the `sh_` functions of
  `native-macho.alc`, the decoder of `native-x86arm.alc`): the seed's
  build runs the arithmetic, and CI holds the compiler it makes to the one
  the pinned release makes. No check runs the SHA-256 by steps;
- forms of x86-64 code the translator to ARM64 has and the compiler does
  not write (`xa_carry_op`, `xa_add_image`): `harness/x86_to_arm64.py`
  translates instructions of its own;
- four for which no program was found: the lookups in a table that has no
  index yet (`nc_find_range`, `nd_find_range`, `ny_module_plain`) and
  where a quoted part of a regular expression with a byte that is no
  UTF-8 ends (`rx_qe`: such a source is refused before it).

## Searches against the pinned compiler

Two searches hold the native compiler to the pinned one beyond the cases
the gates keep, every night in `.github/workflows/search.yml` with the date
as the seed:

- `scripts/generate-program-cases.py PINNED --search ALCHEM COUNT --seed S`
  makes random cases from the library's signatures and the forms of the
  language, a hundred to a program. A case the pinned compiler takes must
  print the same under both. A case its `check` refuses is checked again
  alone by both, and the native compiler must refuse it with the same
  status and say the same: the same message at the same line and column.
- `scripts/generate-changed-cases.py PINNED --search ALCHEM COUNT --seed S`
  changes the programs and test files of `tests/fixtures` and `examples`
  and the examples of the pinned compiler's syntax and library references
  (the corpus of `verify-darwin.py`) a little (a value in parentheses, a
  call turned into a pipe, a type left out, a body begun with 600
  bindings, which is compiled in windows of its environment). The
  documentation's examples are drawn as often as the other programs
  together. A program is run with `run` and a test file with `test --seed 1`,
  each in a directory of its own that is also its `TMPDIR`; the time of
  day of a Logger line and the length of a test run are not compared. A
  change the pinned compiler refuses is kept, and the native compiler must
  refuse it with the same message; not in a program with a `require`,
  which the native front end does not follow to its end
  ([spec/alchem-front-end.md](../spec/alchem-front-end.md)). The gate
  `changed` holds 576 such cases (`harness/changed-cases.json.xz`: 322 of
  them test files, 59 refused), and requires at least 100 test files and
  30 refusals among them.
- With `--tools COMPILER N` it changes alchem's own modules (`tools/`) so as
  well. They call what only the library may, so no pinned command builds
  them: COMPILER does, as alchem is built, and a driver of
  `scripts/*-dump.alc` built with the changed module must print what it
  prints unchanged of four of those programs. A change the compiler
  refuses is counted, not compared.

`--keep DIR` writes every case that differs. A difference is mended in the
compiler, with a test of `tests/fixtures` that shows it.

## Fuzzing

`scripts/fuzz-compiler.py COMPILER COUNT --seed S` asks of the compiler
what no other compiler is needed to judge. A program of the gates with a
few small changes, which is mostly no program any more, must be taken
(status 0, an executable) or refused (status 65, nothing): any other
status, a signal, more than two minutes or more than 2 GiB is a failure.
A program made with what it prints (thousands of bindings, long sums,
nested conditions, many functions and clauses, long lists) must be taken,
twice alike, and print that. The cases of a seed are the same every time;
`--keep DIR` writes those that fail, a changed one made smaller first.

The gate `fuzz` runs 2,250 cases of one seed and the texts of
`harness/fuzz-cases.json`, each of which once ended the compiler. Every
night `.github/workflows/search.yml` runs 500,000 with the date as the
seed. A case that fails is mended in the compiler and its text added to
`fuzz-cases.json`.

The compiler ends with status 72 and says nothing when it writes a
position that is -1 into a record. `scripts/compiler-where.py` says where:

```sh
python3 scripts/compiler-where.py build/dev/A2 build/fuzz/000123.alc --built build/work/where
```

It builds, in a few seconds, the compiler that is traced (its source with a
function `native_traced`: `spec/alchem-failures.md`, "Bytes"), gives it the
text, and prints the reason and the functions that led there, each with its
file and line in `implementations/alchem`. The nightly job does so for
every case that failed and keeps what it printed with the cases.
