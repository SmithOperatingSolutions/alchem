#!/usr/bin/env python3
"""alchem check and alchem fmt of 32,000 functions against 4,000: the time
grows as the file does, and the memory stays under 4 GiB
(harness/check_scaling.py, growth). Run where the front end or the compiler
changed, and in the nightly and requested runs (scripts/verify-quick.py,
WHEN): it takes minutes, and only those change what it measures."""
from pathlib import Path
import sys
import check_scaling


def verify(compiler):
    check_scaling.growth(compiler)


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
