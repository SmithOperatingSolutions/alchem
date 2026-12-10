#!/usr/bin/env python3
"""The suites of harness/fixtures.py, a gate of their own: the test files
of tests/fixtures, the programs of tests/programs and the tests of
examples/kv, run once, with the alchem whose library counts the functions
run, and the programs of tests/elixir run with it for what they call, as are the
programs of the gates nodes, tls and native_functions (library_coverage.gates);
the share of the library's functions that ran is held to its floor
(harness/library_coverage.py). In the nightly and requested runs the test
files are run with alchem as it is released as well."""
from pathlib import Path
import sys
import fixtures


def verify(compiler):
    fixtures.verify(compiler, 'suites')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
