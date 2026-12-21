# Alchem development

Read and follow [CLAUDE.md](CLAUDE.md) before starting work anywhere in this
repository. Its rules apply to all contributors working through this file,
including the classification of differences from Elixir, attribution rules,
and CI runner restrictions.

Follow [CONTRIBUTING.md](CONTRIBUTING.md) and the
[engineering rules](README.md#engineering-rules) for each change.

- Start with a real program and define the expected behaviour. For a bug,
  write a failing regression test before making the smallest fix.
- For behaviour shared with Elixir, add the paired programs in
  `native/tests/elixir` and record Elixir's output with
  `native/scripts/generate-elixir-programs.py`.
- Apply the [formatter standard](native/docs/testing.md#formatter-checks) to
  parsing and formatting changes. Test the original and formatted program.
- Apply the [documentation standard](native/docs/testing.md#documentation-checks)
  to any change of behaviour, help text or pages. Run the program a
  sentence describes before writing the sentence.
- Run the relevant checks in [the testing guide](native/docs/testing.md).
  Report which checks passed, failed, or were skipped.
