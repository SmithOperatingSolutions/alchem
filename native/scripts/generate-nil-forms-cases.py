#!/usr/bin/env python3
"""Regenerate the programs of harness/nil-forms-cases.json.xz, the nil_forms
gate's: the hand-written probes of harness/nil-forms-hand.json.xz
(spec/alchem-failures.md, "nil" and "Calls that are no statements and
values that are none"), each once. Not used by normal builds.

    generate-nil-forms-cases.py               write the programs
    record-held-cases.py nil_forms COMPILER   then record what each gives

The probes read every way a program reads the nil a receive that ran out of
time leaves for an option, a result, a sum type and the structs and tuples
that hold them (inspect, ==, case, clauses, with, for, pattern bindings, the
library's functions that take an option from a function, JSON, sending it
on), and the forms the pinned language rejected: Kernel. before what is no
function, elem and put_elem and a variant as a statement, and a call that
gives no value used as one. What each is held to is recorded by
scripts/record-held-cases.py."""
from pathlib import Path
import json
import lzma

ROOT=Path(__file__).resolve().parents[1]


def main():
    programs=list(dict.fromkeys(json.loads(lzma.decompress((ROOT/'harness/nil-forms-hand.json.xz').read_bytes()))))
    (ROOT/'harness/nil-forms-cases.json.xz').write_bytes(lzma.compress(json.dumps({'cases':programs},sort_keys=True,ensure_ascii=False).encode(),preset=9))
    print(len(programs),'programs; now scripts/record-held-cases.py nil_forms COMPILER records what each gives')


if __name__=='__main__':main()
