# Contributing

Thank you for helping with Alchem. Issues and pull requests are welcome.

## Before you start

For a bug, open an issue with the program, the command, what you expected and what happened, and the output of `alchem version`. For a larger change, such as new syntax or a new library module, open an issue first so the design can be agreed before the work.

[docs/architecture.md](docs/architecture.md) explains how the compiler is put together, [docs/roadmap.md](docs/roadmap.md) is the record of what was done, and [docs/elixir-parity.md](docs/elixir-parity.md) lists what is left. [AGENTS.md](AGENTS.md) is the short form of this page for coding agents.

## Development

You need Linux on x86-64 (or the development container, `mise run linux:shell`, from any host) and the tools `mise.toml` pins (`mise install`). The compiler is built from its pinned release and checked by the gates:

```bash
cd native && python3 scripts/verify-quick.py
```

[native/docs/testing.md](native/docs/testing.md) says which check to run where.

The reference pages under `docs/` are written by `alchem docs` from `native/spec/guide.json`, and its `commands` gate checks
them:

```bash
cd native && python3 scripts/verify-quick.py --build-only && python3 scripts/build-alchem.py --compiler build/dev/A2 --output build/dev/alchem
native/build/dev/alchem docs --check
```

```bash
native/build/dev/alchem test native/tests/fixtures
```

## Pull requests

- Each change comes with tests. Language and library behaviour goes in `native/tests/elixir`: the program as Alchem writes it (`NAME.alc`), as Elixir writes it (`NAME.exs`), and what Elixir prints (`NAME.stdout`, recorded by `native/scripts/generate-elixir-programs.py`). What Elixir has no form for goes in `native/tests/programs` or `native/tests/fixtures`.
- Library functions carry a description and examples (`alx>` lines), and the documentation checks run the examples and compare each value shown. Their documentation is in `native/spec/guide.json` and their signatures in `native/spec/check-data.tsv`; after changing them, run `python3 native/scripts/generate-guide-data.py` and `python3 native/scripts/generate-check-data.py`, rebuild `native/build/dev/alchem`, and run `native/build/dev/alchem docs` to regenerate the reference pages.
- Write documentation and examples in your own words. `alchem run tools/provenance/provenance.alc --elixir <checkout>` checks that nothing is copied from Elixir's documentation; see [docs/provenance.md](docs/provenance.md).
- For formatter changes, follow the [formatter checks](native/docs/testing.md#formatter-checks). Reproduce the failure with a real program. Test the compiler on the original spelling independently of the formatted version. Use the parser's precedence and associativity rules, and preserve operator spelling and grouping through line breaks.
- For documentation, follow the [documentation checks](native/docs/testing.md#documentation-checks). A change to behaviour updates the help, the `alchem syntax` topic, the `alchem doc` entry and the pages that describe it, in the same pull request. Every example must run, and a new or reworded sentence of a syntax topic or an `alchem doc` description comes with a claim in `native/spec/doc-claims.json`: the sentence and the program that shows it. Mark a block `elixir refused` or `elixir fragment` only where it cannot run.
- Keep one topic per pull request, and describe what changed and why.

## License

By contributing, you agree that your contributions are licensed under the [Apache License, Version 2.0](LICENSE), as the rest of the project is.
