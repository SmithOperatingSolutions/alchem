#!/usr/bin/env python3
"""The corpus: the examples of the syntax and library references give what
Elixir gives.

harness/corpus-cases.json.xz holds the examples (their names beside them),
and for each one answer and where it is from (scripts/record-held-cases.py
corpus records them; Elixir is not run here):

- an example that is an Elixir program, as it is written or once its types
  are taken away, is held to the status Elixir ends with and what it prints
  (source "elixir");
- one that is not (it calls what Elixir has not, or Elixir refuses its
  text) is held to what the compiler gave when it was recorded, or to being
  refused, and why it is no Elixir program is kept with it. OWN is the most
  there may be of them.

Each is built by the compiler alone and run in an empty directory of its
own, whose temporary files are shown as /tmp. The macOS runners hold their
compiler's programs to the same answers (scripts/verify-darwin.py, corpus),
and the Windows compiler is given the same examples
(scripts/windows-examples.py).

An example that is Elixir's and that the compiler answers otherwise, or
refuses, is listed in harness/corpus-differences.tsv with its cause, one of
CAUSES. It is held to what the compiler gives now; one that comes to give
Elixir's answer is struck from the list (record-held-cases.py corpus
--probe), and LISTED, the most that may be listed, comes down with it. The
list only gets shorter.
"""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
# The most examples that may be listed as differing from Elixir, and the
# most that may be held to the compiler's own answer.
LISTED = 39
OWN = 278
# Why a listed example differs: wrong (a value Elixir does not give, or one
# where Elixir fails: to mend), refused (Elixir gives a value and the
# compiler refuses the example: to mend), message (both fail, and the
# compiler says something else: to mend) or documented (a spec or
# docs/elixir-parity.md records it).
CAUSES = {
    'compiler-alone': ('documented', 'the compiler alone gives the typed library\'s value (an option or a result unwrapped, the message of a rescued exception, length of a map); alchem run gives Elixir\'s answer'),
    'pinned-form': ('documented', 'written in the pinned language\'s form of the library (some/none for what a callback gives, a typed pid with its mailbox size, a node named by text, OptionParser\'s types as a map, a function given the list of a match\'s groups), which Elixir\'s library does not take: Elixir fails'),
    'time-zones': ('documented', 'Alchem holds a time zone database; Elixir has none of its own (Calendar.UTCOnlyTimeZoneDatabase) and fails'),
    'monotonic-origin': ('documented', 'the virtual machine\'s monotonic time starts at an arbitrary point, below zero here; Alchem\'s starts at zero'),
    'stream-inspect': ('documented', 'URI.query_decoder gives a list where Elixir gives a stream, whose inspect is a function'),
    'ansi-chardata': ('documented', 'IO.ANSI.format gives a string where Elixir gives chardata (docs/elixir-parity.md)'),
}


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def verify(compiler):
    recorder = load('record_held_cases', ROOT / 'scripts/record-held-cases.py')
    recorder.examples()
    print('PASS corpus: ' + recorder.verify('corpus', compiler, LISTED, OWN, CAUSES))


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
