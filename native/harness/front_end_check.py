#!/usr/bin/env python3
"""The second part of harness/front_end.py: the loader and alchem check
over its texts and probes, against the pinned command's answers. A gate of
its own, run on every pull request: it takes the whole of alchem, the
checker with it, where the first part (the gate front_end: the lexer,
parser, formatter and lowering) runs where those, the library or the
compiler changed (scripts/verify-quick.py, WHEN)."""
from pathlib import Path
import sys
import front_end


def verify(compiler):
    front_end.verify(compiler, 'check')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
