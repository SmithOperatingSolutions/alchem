# Testing

## Regression testing standards

Every change to the compiler, runtime or tooling meets these before it merges:

1. **A failing test first.** A defect fix adds a test that fails on the old code and names the behaviour it protects. A feature adds tests for its acceptance criteria.
2. **Positive and negative coverage.** New syntax or operations get type-check tests for accepted and rejected programs, with the expected diagnostic text.
3. **Exact runtime diagnostics.** Anything that can fail at runtime has a case in the `failures` or `exceptions` gate (`native/harness/failures.py`, `exceptions.py`) asserting the file, line, column and message.
4. **An executable fixture.** User-visible language behaviour is exercised end to end by a program with exact expected output: in `native/tests/elixir`, written twice (`NAME.alc` and `NAME.exs`) with the output Elixir gives, or in `native/tests/programs` where Elixir has no form for it. Fixtures are also the formatter's round-trip corpus, so every new form is automatically checked for idempotent, program-preserving formatting.
5. **Bounds are tested at the bound.** Each limit (source size, nesting, chains, modules, call depth, range size, memory budget) has a test that crosses it and asserts the diagnostic or failure.
6. **The whole suite, not the touched part.** The gates (`native/scripts/verify-quick.py`) pass, and the Native compiler workflow is green on Linux, Windows and macOS before merge.
7. **No weakened tests.** A test is never skipped, loosened or deleted to make a change pass; if behaviour changes on purpose, the test and the specification change together in the same commit.
8. **Measurements are reproducible.** Performance claims come with the environment recorded, and budgets are enforced by gates (`native/scripts/gate-budget.py`) rather than by prose.

## Current executable tests

The gates of `native/` run the programs of `native/tests` (Elixir-compared programs in `native/tests/elixir`, test modules in `native/tests/fixtures`) and the gates' own programs; [native/docs/testing.md](../native/docs/testing.md) lists them and says how to run them.

## Executable fixture contract

`alchem test <directory>` discovers `.alc` files in sorted order. Ordinary programs require a matching `.stdout` file; test modules (`*_test.alc`) are run as tests. An optional `.exitcode` file declares the expected nonnegative exit status (default zero).

Each executable runs with its temporary build directory as cwd, a 30-second execution deadline, and at most 1 MiB retained per output stream. Exceeding either stream limit fails the fixture. A failed build leaves an existing destination file unchanged. Temporary cwd isolates relative files; this is not a security sandbox.

Stdout and stderr are captured independently. An optional `.stderr` file checks stderr exactly. Successful fixtures without this file require empty stderr. Expected failing assertion fixtures without it must contain `assertion failed` on stderr; a failure gives its Alchem location. Ordinary `.stdout` checks never include stderr.

Assertions accept typed boolean expressions, including comparisons, bindings and function calls. `test` blocks go in `*_test.alc` files; see [testing Alchem programs](unit-testing.md).

## What the gates check

The compiler is built by its pinned previous release and must build itself again byte for byte; then the gates of `native/scripts/verify-quick.py` run. Most hold the compiler to Elixir's answers: the programs of `native/tests/elixir` and the generated programs of `programs`, `gaps`, `changed`, `written`, `ordering`, `lists`, `nil_forms`, `corpus` and `graphemes` are recorded from Elixir, and each place Alchem differs is listed with its cause in a list that only shrinks. What is Alchem's own (the command line's text, refusals, the formatter) is held to what `alchem` gives. Coverage has floors that only rise: the library's functions run by the suites, and the compiler's functions the gates reach (checked weekly). [native/docs/testing.md](../native/docs/testing.md) lists every gate, the CI jobs that run them on Linux, macOS and Windows, and how to run them locally.
