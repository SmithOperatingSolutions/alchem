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
   (`verify-quick.py --jobs 4`, 14 GiB a gate), which compare with answers
   recorded in `harness/`: Elixir's, or alchem's own where a program is no
   Elixir program (the corpus of the references' examples in
   `harness/corpus-cases.json.xz`, `scripts/record-held-cases.py corpus`);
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

Five gates take minutes and are reached by few changes. Each runs where a
file it reads has changed since the change left `origin/main`, and in every
nightly and requested run, a release's among them; elsewhere it is *not
needed*, which `verify-quick.py` says at its start and in its last line,
and which is neither a pass nor a skip:

| Gate | Runs where these changed |
|---|---|
| `source_capacity` | the compiler (`implementations/alchem` but the library's packed text) |
| `arm64`, from x86-64 under QEMU | the compiler; the ARM64 job runs this gate on an ARM64 machine on every pull request |
| `arm64_native_functions`, from x86-64 under QEMU | the compiler and the front end; the ARM64 job runs the whole of it, with libraries built and loaded, on every pull request |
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
which `verify-quick.py` runs before it builds anything). The time is what a
gate and all it runs take of the processors, which `verify-quick.py` prints
beside each gate's time by the clock: a job's time is that sum over its
processors, and the gates running beside a gate move its own clock far
more than they move this. `scripts/gate-seconds.json` holds it for each
gate in the pull request jobs, the median of several runs, and
`scripts/gate-budget.json` two sums
they may not pass: the gates every pull request runs, and all of them. A
new gate comes with its time; a change whose times add up to more than a
sum takes the time from another gate, and one that raises a sum against
the main branch fails. Time comes off only by measuring: a change that
removes a gate or lowers a time measures the times again too, since the
work a gate gave up may have gone to another. `gate-budget.py --refresh
LOG...` measures the times again from the logs of three or more runs,
lowers the sums to what they then add up to, and writes what they were
measured from (the budget's `measured`).

The runners are not one machine. Those of 2026-12 came at three speeds,
the slowest taking 1.7 times the fastest over the same gates, so the times
are kept at one pace and a run's are held to them at its own. A run's pace
is its A1, the current source compiled by the pinned compiler at the start
of every run, in seconds for each megabyte of source, over the budget's
(`self_build` in `scripts/gate-budget.json`, with the pinned compiler it
was measured by): no change makes A1 faster or slower but by the size of
the source. `--refresh` and `--audit` bring each job's gates to the times'
pace by the A1 its log holds. When the pin moves, the new pinned compiler's
A1 is timed beside the old one's on one machine and `seconds_per_megabyte`
multiplied by new over old; the check fails until the pin's name there is
the new one, and where the pace is slowed without the pin moving.

At its pace one run still spreads: the gates that run beside a gate move
its time, over the 62 jobs of 2026-12-10 and 11 to 1.43 times its median
(1.3 for 99 in 100), and the sum of a job's gates from 0.83 to 1.08 times.
So in the pull request jobs a run fails where a gate of a minute or more
takes half again and half a minute over its time at the run's pace (a
smaller gate twice and a minute), or the gates together a tenth and half a
minute over theirs; the failure names the gates furthest over. A smaller
rise that stays is found by the nightly audit (`gate-budget.py --audit`,
the job Gate time audit), over the last five pull request runs that ran the
gates: a gate whose median is a tenth and five seconds over its time, or
the medians of the gates a fourteenth over the sum of their times, fails
it.

A gate's time on one machine is compared between two commits by running
them in turn there (`verify-quick.py NAME...` prints each gate's seconds
of the processors). On a machine whose Python cannot start some of the
TLS servers, the suites pass those servers over and say so: the gate is
listed as skipped, which is not a pass, but it runs everything else, says
what it took of the processors and the share of the library it ran, and
holds every floor but that of TLS. The workflows' jobs start every server
and hold that floor too.

### Where a check's time goes

A gate's time is mostly `alchem check` and `alchem build` run thousands of
times, so what one check costs is what the gates cost. With `ALCHEM_TIMES`
set, `alchem` writes a mark to standard error where each phase of a check
starts and ends, and `scripts/check-phases.py` sums them over a set of
programs for one build of `alchem`, or for two side by side:

```sh
python3 scripts/build-alchem.py --compiler build/dev/A2 --output /tmp/alchem-now
python3 scripts/check-phases.py then=/tmp/alchem-then now=/tmp/alchem-now -- tests/elixir/*.alc
```

The phases are the bundle, the check (each file read and parsed, the
library's tables, each walk of the type checker), the rewriting and the
compiler. A phase that takes more than before, or runs more times, is
where a change put its time.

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
  `record-program-cases.py ALCHEM` records what Elixir gives for the random
  programs of the `programs` gate: a case that is an Elixir program once
  its types are taken away is held to Elixir's answer, one that is not (it
  names a sum type or a function Elixir has not) to what `alchem` gave when
  it was recorded, and a case `alchem` answers otherwise than Elixir is
  listed with its cause in `harness/programs-differences.tsv`, which only
  gets shorter (`--probe` strikes the cases that are mended, `--check`
  says whether the recording is what Elixir and `alchem` give now, and
  `--twin N` prints case N as Elixir runs it). The gate does not run
  Elixir; `--elixir`, which CI runs, needs no `alchem`: it asks Elixir
  again for every case and says whether what the recording holds as
  Elixir's is what Elixir gives, and whether what it holds as no Elixir
  program is none.
  `record-changed-cases.py ALCHEM` does the same for the changed programs
  of the `changed` gate, whole programs given to Elixir as `gaps`' are
  (below), through `alchem run`. A test file is no Elixir program here
  (ExUnit's runner prints otherwise than `alchem test`) and is held to the
  line that counts its tests and failures and to the names of the tests
  that fail. `OWN` and `LISTED` in `harness/changed.py` and
  `harness/changed-differences.tsv` are as `gaps`' are; `--elixir`, which
  CI runs, needs no `alchem`.
  `record-gaps-cases.py COMPILER` does the same for the programs of the
  `gaps` gate, which are whole programs: each is given to Elixir as it is
  written and, where that is no Elixir program, as its twin, with the types
  of its heads, bindings and structs taken away. A program neither way
  Elixir's (it names a sum type, calls what Elixir has not, is refused by
  the compiler for its types, is over 64,000 bytes or is one Elixir does
  not finish in a minute) is held to what the compiler gave when it was
  recorded, and `OWN` in `harness/gaps.py` is the most there may be of
  them. `harness/gaps-differences.tsv` lists the programs the compiler
  answers otherwise than Elixir, or refuses, and only gets shorter.
  `--elixir`, which CI runs, needs no compiler: it asks Elixir again for
  the programs of 8,000 bytes or fewer and says whether the recording is
  what it gives; `--all` asks Elixir again for the programs it did not
  finish, a minute each.
  The `gaps` gate gives a program to the compiler alone, not to `alchem`,
  and three of the listed causes are of that way of running, not of what a
  program run by `alchem` gives: the compiler alone writes an inspected
  value on one line, where `alchem` lays it out at 80 columns as Elixir
  does; refuses a `case` of numbers with no arm for the rest, which
  `alchem` compiles; and has a function that ends in `IO.puts` give `{}`
  where the program's types ask it for the empty tuple, which `alchem`
  refuses with the type to write (or, of a type variable, gives `:ok`
  for, as Elixir does).
  `record-held-cases.py GATE COMPILER` does the same for the programs of
  `ordering`, `lists`, `nil_forms` and `written`, by `gaps`' twins and ways
  of asking Elixir, each recording beside its gate
  (`harness/ordering-cases.json.xz`, `list-cases`, `nil-forms-cases`,
  `written-cases`) with its own list of differences
  (`harness/GATE-differences.tsv`) and its own `OWN` and `LISTED` in the
  gate's file. `ordering`, `lists` and `nil_forms` give their programs to
  the compiler alone, as `gaps` does, and `written` to `alchem run`. Elixir
  is given `lists`' programs with their function values called with the
  dot and their echo (a list sent to a process and back) as Elixir writes
  it, and `nil_forms`' with the start of an agent, a task or a registry
  matched to `{:ok, name}`, where the compiler is given it bound as the
  front end binds it. `--elixir`, which CI runs, needs no compiler, and asks
  Elixir again for every program of `lists`, whose programs are all over
  8,000 bytes. `generate-grapheme-cases.py COMPILER` records where Elixir's
  `String.graphemes` ends each grapheme of the texts of `graphemes` and
  `string_graphemes`, lists in `harness/grapheme-differences.tsv` the texts
  the compiler ends otherwise, and holds those to the compiler's ends;
  `--elixir` needs no compiler. CI runs each of these checks on a pull
  request only where it changes what the check reads
  (`.github/scripts/elixir-recordings.py`), and every one of them on main.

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

`alchem fmt` is held to the repository's own programs by the gate
`fixtures` (`harness/formatted.py`): every `.alc` file and Elixir script
of `tests/elixir`, `tests/fixtures`, `tests/programs`, the examples and
the benchmarks is formatted, and `alchem fmt --check` must accept what
one pass wrote; a program of `tests/elixir`, formatted, must still print
what Elixir prints for it, one in 54 of them on a pull request and every
one in the nightly and requested runs. `harness/formatted-known.tsv`
lists the programs that fail one of these, each with which and why; a
program listed must still fail so, so the list only shrinks.

How much of the library the suites run is measured by the gate `suites`
(`harness/library_coverage.py`), which holds the
measure where Go's coverage gate held the Go compiler's. It builds `alchem`
from a copy of the library in which every function but Sys's starts by
writing its number, once per program, to the file `ALCHEM_LIBRARY_COVER`
names; runs the test files of `tests/fixtures`, the programs of
`tests/programs` and the tests of `examples/kv` with it, once (the run
that checks them is the run that counts; the nightly and requested runs
run the test files with `alchem` as it is released too), and the programs
of `tests/elixir` (as Alchem and as Elixir writes them), which that run
also compares with what Elixir prints for them
(`harness/elixir_programs.py`), and the programs of `nodes`, `tls` and
`native_functions`, which reach what no test file can (other nodes, TLS
with other implementations, libraries of C) and are run there, once, with
a compiler built from the same copy, in place of gates of their own; and
counts the functions that ran. A
function is the library's unit here, one `#:` entry: a function counts
once one of its clauses has run. The functions the suites cannot run on
Linux (Windows' own, and the DNS resolver, which needs a name server) are
listed by name with the reason in `UNREACHABLE` and left out of the count;
the gate fails where the library holds one no more. Its `FLOOR` and each
module's floor in `MODULE_FLOORS` (in tenths of a percent) only move up:
below one the gate fails, naming the module and the functions of it that
did not run, and a floor lowered or dropped against where the change left
main fails too. On its own it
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
  `changed` holds 260 such cases (`harness/changed-cases.json.xz`: 112 of
  them test files, and requires at least 100 test files and 10 refusals
  among them), each held to Elixir's answer or, where it is no Elixir
  program, to `alchem`'s own (`record-changed-cases.py`, below).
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
