# Architecture

The compiler, its library and the `alchem` command are written in Alchem and
compile a program straight to an executable, with no other compiler, no
assembler and no linker in the path. The compiler is built by the release
of itself that `native/pinned-compiler.json` names.

The map of its parts, how it is built and how it is checked is
[native/docs/architecture.md](../native/docs/architecture.md); each part
has a file in `native/spec/` that says exactly what it does.
