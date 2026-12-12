#!/usr/bin/env python3
"""Written programs give what Elixir gives.

harness/written-cases.json.xz holds programs the native compiler once
refused or got wrong, found by random search and reduced
(scripts/generate-written-cases.py adds them), and for each one answer and
where it is from (scripts/record-held-cases.py written records them; Elixir
is not run here):

- a program that is an Elixir program, as it is written or once its types
  are taken away, is held to the status Elixir ends with and what it prints
  (source "elixir");
- one that is not (it calls what Elixir has not, or Elixir refuses its
  text) is held to what `alchem run` gave when it was recorded, or to being
  refused, and why it is no Elixir program is kept with it. OWN is the most
  there may be of them.

What a program writes on standard error is alchem's own, and is held to what
it was when recorded.

A program that is Elixir's and that alchem answers otherwise, or refuses, is
listed in harness/written-differences.tsv with its cause, one of CAUSES. It
is held to what alchem gives now; one that comes to give Elixir's answer is
struck from the list (record-held-cases.py written --probe), and LISTED, the
most that may be listed, comes down with it. The list only gets shorter.
"""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
# The most programs that may be listed as differing from Elixir, and the
# most that may be held to alchem's own answer.
LISTED = 5
OWN = 90
# Why a listed program differs: wrong (a value Elixir does not give, or one
# where Elixir fails: to mend), refused (Elixir gives a value and alchem
# refuses the program: to mend), message (both fail, and alchem says
# something else: to mend) or documented (a spec or docs/elixir-parity.md
# records it).
CAUSES = {
    'ansi-unknown': ('wrong', 'IO.ANSI.format([{:x_y, "a"}], false) of a name that is no ANSI sequence gives ""; Elixir gives the data back, [[], {:x_y, "a"}]'),
    'pad-empty': ('wrong', 'String.pad_leading and pad_trailing with "" to pad with give the text; Elixir raises ArgumentError'),
    'not-elixir-rescued': ('documented', 'the program calls JSON.decode_as, which Elixir has not, inside a try whose rescue takes the UndefinedFunctionError, so Elixir gives the rescue\'s value: no Elixir program, though Elixir runs it'),
}


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def verify(compiler):
    recorder = load('record_held_cases', ROOT / 'scripts/record-held-cases.py')
    recorder.examples()
    print('written: ' + recorder.verify('written', compiler, LISTED, OWN, CAUSES))


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
