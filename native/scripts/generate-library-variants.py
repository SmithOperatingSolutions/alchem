#!/usr/bin/env python3
"""Writes the test modules of the library's functions over the kinds of
collection each takes: a map (enum_map_variants_test.alc) and a stream,
with the forms of a few other modules (enum_stream_variants_test.alc).

A library function has a form for each kind of collection it takes; the
suites must run each (harness/library_coverage.py). The cases are in
scripts/library-variants.tsv: the module, the describe, an expression and
what Elixir gives for it. A test is a describe's assertions, that the
expression equals that value.

Usage, from native/:

    scripts/generate-library-variants.py            write the modules
    scripts/generate-library-variants.py --check    fail where a module on
                                                    disk is not what would be written
    scripts/generate-library-variants.py --twins DIR
        write each module as an ExUnit file into DIR; `elixir DIR/NAME.exs`
        must pass, which shows the modules assert what Elixir gives
    scripts/generate-library-variants.py --expect
        ask Elixir again for each expression's value and write the table

A case is added as a line of the table, its value filled by --expect,
never by editing a module.
"""
import argparse
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TABLE = ROOT / 'scripts/library-variants.tsv'
MODULES = {'map': ('EnumMapVariantsTest', 'tests/fixtures/enum_map_variants_test.alc'),
           'stream': ('EnumStreamVariantsTest', 'tests/fixtures/enum_stream_variants_test.alc')}
HELPERS = ['  def m(), do: %{1 => 10, 2 => 20, 3 => 30}',
           '  def s(), do: Stream.map([3, 1, 2], fn x -> x end)']


def rows():
    out = []
    for line in TABLE.read_text().splitlines():
        if line.startswith('#') or not line.strip():
            continue
        out.append(line.split('\t'))
    return out


def module(key, table, ex=False):
    name, _ = MODULES[key]
    lines = ['# Written by scripts/generate-library-variants.py from scripts/library-variants.tsv.'] if not ex else ['ExUnit.start()']
    lines += [f'defmodule {name} do']
    lines += ['  use ExUnit.Case'] if ex else ['  @moduletag area: "Library forms"']
    lines += [''] + HELPERS
    groups = {}
    for m, d, e, want in table:
        if m == key:
            groups.setdefault(d, []).append((e, want))
    for d, cases in groups.items():
        lines += ['', f'  test "{d}" do']
        for e, want in cases:
            lines.append(f'    assert {e} == {want}' if ex else f'    assert(({e}) == {want})')
        lines.append('  end')
    lines.append('end')
    return '\n'.join(lines) + '\n'


def expect(table):
    """Each expression's value as Elixir inspects it."""
    prog = ['defmodule V do'] + HELPERS + ['  def run() do']
    for i, (_, _, e, _) in enumerate(table):
        prog.append(f'    IO.puts("{i}\\t" <> inspect(({e}), limit: :infinity, printable_limit: :infinity, charlists: :as_lists))')
    prog += ['  end', 'end', 'V.run()']
    with tempfile.TemporaryDirectory() as top:
        path = Path(top) / 'expect.exs'
        path.write_text('\n'.join(prog) + '\n')
        run = subprocess.run(['elixir', str(path)], capture_output=True, text=True, check=True)
    got = dict(line.split('\t', 1) for line in run.stdout.splitlines())
    return [[m, d, e, got[str(i)]] for i, (m, d, e, _) in enumerate(table)]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--twins')
    parser.add_argument('--expect', action='store_true')
    args = parser.parse_args()
    table = rows()
    if args.expect:
        table = expect(table)
        head = TABLE.read_text().splitlines()[0]
        TABLE.write_text(head + '\n' + ''.join('\t'.join(r) + '\n' for r in table))
    stale = []
    for key, (name, path) in MODULES.items():
        text = module(key, table)
        if args.check:
            if (ROOT / path).read_text() != text:
                stale.append(path)
        else:
            (ROOT / path).write_text(text)
        if args.twins:
            Path(args.twins).mkdir(parents=True, exist_ok=True)
            (Path(args.twins) / (Path(path).stem + '.exs')).write_text(module(key, table, ex=True))
    if stale:
        sys.exit('not what scripts/generate-library-variants.py writes: ' + ', '.join(stale))


if __name__ == '__main__':
    main()
