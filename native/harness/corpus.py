#!/usr/bin/env python3
"""The corpus: every example of the pinned compiler's syntax and library
references, built by the native compiler, prints what the pinned compiler
printed for it, or where Alchem follows Elixir what Elixir prints
(scripts/elixir_departures.py, agrees).

What the pinned compiler printed is recorded in harness/corpus-cases.json.xz
by scripts/generate-corpus-cases.py, which alone needs Go and the module
cache: this gate needs neither. The macOS runners compare their compiler's
programs with the same record (scripts/verify-darwin.py, corpus)."""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]


def load(path, name):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def verify(compiler):
    examples = load(ROOT / 'scripts/upstream-examples.py', 'upstream_examples')
    departures = load(ROOT / 'scripts/elixir_departures.py', 'elixir_departures')
    recorder = load(ROOT / 'scripts/generate-corpus-cases.py', 'generate_corpus_cases')
    held = recorder.recorded()
    here = ROOT / 'build/dev'
    here.mkdir(parents=True, exist_ok=True)
    cases = recorder.chosen(held['cases'], examples, departures)
    counted, refused, failures = recorder.compared(cases, compiler, here, examples.env, departures)
    assert not failures, f'{len(failures)} of {counted} examples differ:\n' + '\n'.join(failures[:20])
    assert counted > 800, f'only {counted} examples compared'
    print(f'PASS corpus: {counted} examples print what the pinned compiler ({held["version"]}) printed, or Elixir where Alchem follows it; {refused} it refused standalone')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
