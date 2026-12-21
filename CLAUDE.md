# Guidance for Claude

## What Alchem is

Elixir's syntax and library, compiled to native binaries, with types checked at compile time, inferred where they can be and written where they can't.

Sort every place it parts from Elixir into one of three, and say which:

- **Should be inferred.** The program has one plain type the checker does not find. Fix the checker.
- **Write a type.** The program is valid only because Elixir is dynamic. Give an error that says what to annotate; do not add an inference rule for it.
- **A documented difference.** It depends on Elixir's virtual machine. Record it in `docs/elixir-parity.md`.

Real programs drive the work. Do not invent batches of programs to hunt for gaps, and when a gap resists a few attempts, propose moving it to "write a type".

## Formatter correctness

Follow the [formatter checks](native/docs/testing.md#formatter-checks). A
formatted program must remain valid, keep its meaning and settle in one pass.
Test the original spelling independently and cover flat and wrapped layouts.

## Documentation correctness

Follow the [documentation checks](native/docs/testing.md#documentation-checks). A
change to behaviour changes its explanation in the same pull request. Every
example runs, the help names what the command takes, and a statement comes
with the program that shows it.

## Zero attribution

Nothing produced in this repository may identify an AI assistant as its author or source.

- Commits are authored and committed as ccsrvs@gmail.com, the repository owner's identity.
- Commit messages contain only the subject and a description of the change: no `Co-Authored-By` lines, session links or other trailers.
- Pull request titles and descriptions, issue text, review comments and replies carry no "Generated with" footers, session links or tool names.
- Code, comments, documentation and generated files do not mention the assistant or the tooling used to write them.

## CI runners

- Workflows run only on GitHub's standard hosted runners, which are free for
  this public repository. No larger runners (billed even here) and no
  self-hosted runners.
- `.github/scripts/standard-runners.py` lists the allowed labels and fails
  the `test` gate on any other. Add a label only after checking GitHub's
  runner reference lists it as standard for public repositories.
