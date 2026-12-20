#!/usr/bin/env python3
"""Every file made from other files is what its generator makes of them today.

    verify-derived.py          compare; a difference, or a generator that
                               fails, is reported and ends with status 1
    verify-derived.py --write  regenerate the files that differ
    verify-derived.py NAME...  only the generators named

Each generator runs in a copy of the tree as it is, so one is never hidden
by another's output and nothing here is changed (but with --write). The
machine code depends on the assembler and on the C compiler (the Windows
layer), so this runs where they are the pinned ones, in the container, which
scripts/linux-container.sh starts:

    scripts/linux-container.sh python3 scripts/verify-derived.py

Every script named generate-* must be in GENERATORS or in RECORDED, which
says why its output is not made again here, and every file that says it is
generated must be one a generator here writes: a new one cannot be left out.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
HELD = ('implementations', 'library', 'tools', 'spec')
COPIED = HELD + ('scripts',)
LINKED = ('.cache', 'build/arm64-tools')


def python(name, *arguments):
    return lambda root: [sys.executable, str(root / f'scripts/generate-{name}.py'), *arguments]


# name: (the command in a tree, the files it writes). One that writes no
# file checks what is written by hand.
GENERATORS = {
    'check-data': (python('check-data'), ['tools/alchem-check-data.alc']),
    'case-runtime': (python('case-runtime'), ['implementations/alchem/native-case-data.alc']),
    'collection-runtime': (python('collection-runtime'), ['implementations/alchem/native-collection-data.alc']),
    'crypto-runtime': (python('crypto-runtime'), ['implementations/alchem/native-crypto-data.alc']),
    'file-read-runtime': (python('file-read-runtime'), ['implementations/alchem/native-file-data.alc']),
    'float-runtime': (python('float-runtime'), ['implementations/alchem/native-float-data.alc']),
    'grapheme-runtime': (python('grapheme-runtime'), ['implementations/alchem/native-grapheme-data.alc']),
    'library-runtime': (python('library-runtime'), ['implementations/alchem/native-library-data.alc']),
    'marked-fragments': (python('marked-fragments'), ['implementations/alchem/native-marked-data.alc']),
    'memory-runtime': (python('memory-runtime'), ['implementations/alchem/native-memory-data.alc', 'implementations/alchem/native-memory-data-arm64.alc']),
    'memory-runtime-darwin': (python('memory-runtime', '--darwin'), ['implementations/alchem/native-memory-data-darwin.alc']),
    'parse-runtime': (python('parse-runtime'), ['implementations/alchem/native-parse-data.alc']),
    'prelude': (python('prelude'), ['implementations/alchem/native-prelude-data.alc', 'tools/alchem-library-places.alc']),
    'process-runtime': (python('process-runtime'), []),
    'regex-data': (python('regex-data'), ['implementations/alchem/native-regex-data.alc']),
    'sort-runtime': (python('sort-runtime'), ['implementations/alchem/native-sort-data.alc']),
    'tls-runtime': (python('tls-runtime'), ['implementations/alchem/native-tls-data.alc']),
    'trace-runtime': (python('trace-runtime'), ['implementations/alchem/native-trace-data.alc']),
    'windows-runtime': (python('windows-runtime'), ['implementations/alchem/native-windows-data.alc']),
    'arm64-runtimes': (python('arm64-runtimes'), ['implementations/alchem/native-runtimes-arm64.alc']),
    'nif-code': (python('nif-code'), ['implementations/alchem/native-system.alc', 'library/Kernel.alc']),
    'guide-data': (python('guide-data'), ['tools/alchem-guide-data.alc']),
}
# Files made once from the tables of the reference compiler this repository
# held until it was removed, kept as data: nothing here makes them again.
KEPT = {
    'spec/case-ranges.json': 'the case mappings of its Unicode 17.0.0 tables',
    'spec/errno-messages.json': 'the text of each errno, as its runtime wrote it',
    'spec/print-ranges.json': 'the printable characters of its Unicode 17.0.0 tables',
    'spec/regex-tables.json': 'the character classes of its regular expressions',
    'tools/alchem-print-data.alc': 'what its printer wrote for each kind of value',
    'library/String.alc': 'the tables of String.normalize at its end (Unicode 17.0.0)',
    'implementations/alchem/native-enumerable-data.alc': 'which parameters of its library took any enumerable',
    'library/Date.alc': 'the time zone database between its BEGIN and END lines (lib/time/zoneinfo.zip of its Go toolchain, 1.27.4)',
}
# What a pinned program said once, held as a gate's expectations: made again
# by hand when the reference moves, and compared with every build meanwhile.
RECORDED = {
    'elixir-programs': 'harness/elixir_programs.py (what Elixir prints for the programs of tests/elixir; the Elixir job checks it)',
    'nil-uses': 'spec/nil-uses.tsv (what Elixir does with nil given as each argument of its library\'s functions, which generate-check-data.py packs for the checker; the Elixir job checks it, generate-nil-uses.py --check)',
    'elixir-cases': 'harness/elixir_parity.py (what Elixir prints for the library reference\'s examples; the Elixir job checks it)',
    'changed-cases': 'harness/changed.py (programs of tests/fixtures and examples, changed at random; scripts/record-changed-cases.py then records what Elixir gives for them, and the Elixir job checks that)',
    'case-special': 'spec/case-special.json (Unicode\'s special casing, as the Python that runs it has it; Elixir\'s agrees, harness/string_case.py)',
    'commands-windows': 'harness/commands.py --record-windows ALCHEM.EXE (what alchem.exe printed and wrote in each scene on Windows)',
    'windows-reference': 'scripts/windows-examples.py reference --held (what the native Windows programs printed that print otherwise than on Linux, written by reference --record in the Windows job while the pinned compiler\'s Windows programs still printed the same)',
    'command-cases': 'harness/commands.py (what alchem\'s command line says, recorded from the alchem the current tree builds)',
    'corpus-cases': 'harness/corpus.py and scripts/verify-darwin.py (what Elixir gives for the examples of the references; scripts/record-held-cases.py corpus)',
    'front-end-cases': 'harness/front_end.py (what alchem\'s lexer, parser, formatter, lowering, loader and check give, recorded from the current tree)',
    'front-end-probes': 'harness/front_end.py (what alchem check says, recorded from the current tree)',
    'gaps-cases': 'harness/gaps.py (the programs it adds to; scripts/record-gaps-cases.py then records what Elixir gives for them, and the Elixir job checks that)',
    'type-matrices': 'tests/fixtures/type_*matrix*_test.alc, written from scripts/type-matrices.tsv (what Elixir gives for each cell; harness/fixtures.py checks the modules are as written)',
    'library-variants': 'tests/fixtures/enum_map_variants_test.alc and enum_stream_variants_test.alc, written from scripts/library-variants.tsv (what Elixir gives for each expression; harness/fixtures.py checks the modules are as written)',
    'bigint-tests': 'tests/fixtures/bigint_values_test.alc and tests/elixir/bigint_random, written from scripts/bigint-tests.tsv (what Elixir gives for each operation on its integers; harness/fixtures.py checks the files are as written, and the Elixir job that the table is what Elixir gives, generate-bigint-tests.py --check --elixir)',
    'grapheme-cases': 'harness/graphemes.py and harness/string_graphemes.py (where Elixir ends each grapheme of their texts; the Elixir job checks it)',
    'atom-ranges': 'spec/atom-ranges.json (the identifiers of Elixir\'s tokenizer and Erlang\'s normalization data, read from the Elixir that runs it: made again by hand when the reference moves; tests/elixir/atom_quoting holds what Elixir writes for them)',
    'grapheme-ranges': 'spec/grapheme-ranges.json (the grapheme classes of Unicode\'s own data files, which are not kept here; their digests are)',
    'list-cases': 'harness/lists.py (random programs; scripts/record-held-cases.py then records what Elixir gives for them, and the Elixir job checks that)',
    'nil-forms-cases': 'harness/nil_forms.py (the hand-written probes of nil-forms-hand.json.xz; scripts/record-held-cases.py then records what Elixir gives for them, and the Elixir job checks that)',
    'ordering-cases': 'harness/ordering.py (programs written by the generator; scripts/record-held-cases.py then records what Elixir gives for them, and the Elixir job checks that)',
    'program-library': 'scripts/generate-program-cases.py (the library\'s signatures its random cases are made from, as the pinned command listed them, kept so the search against Elixir needs no other compiler)',
    'program-cases': 'harness/programs.py (random programs; scripts/record-program-cases.py then records what Elixir gives for them)',
    'string-cases': 'harness/string_graphemes.py (what Elixir gives for its String.reverse, capitalize and padding calls; scripts/record-string-cases.py, and the Elixir job checks it)',
    'test-driver-cases': 'harness/test_driver.py (what alchem prints: the command line\'s own text, recorded from the alchem the current tree builds)',
    'written-cases': 'harness/written.py (programs found by random search and reduced; scripts/record-held-cases.py then records what Elixir gives for them, and the Elixir job checks that)',
}


def unlisted():
    """What the tables above leave out."""
    wrong = []
    for path in sorted((ROOT / 'scripts').glob('generate-*')):
        name = path.stem[len('generate-'):]
        if name not in GENERATORS and name not in RECORDED:
            wrong.append(f'scripts/{path.name} is in neither GENERATORS nor RECORDED')
    written = {path for _, outputs in GENERATORS.values() for path in outputs}
    for folder in HELD:
        for path in sorted((ROOT / folder).rglob('*.alc')):
            name = str(path.relative_to(ROOT))
            says = re.search(r'^\s*#.*\bgenerated (by|from|Unicode)\b', path.read_text(), re.M | re.I)
            if says and name not in written and name not in KEPT:
                wrong.append(f'{name} says it is generated, and no generator here writes it')
    return wrong


def copy_of_tree(top):
    root = Path(top) / 'native'
    root.mkdir()
    for name in COPIED:
        shutil.copytree(ROOT / name, root / name, ignore=shutil.ignore_patterns('__pycache__'))
    for name in LINKED:
        if (ROOT / name).exists():
            (root / name).parent.mkdir(parents=True, exist_ok=True)
            (root / name).symlink_to(ROOT / name)
    return root


def files(root):
    return {path.relative_to(root): path.read_bytes() for folder in HELD for path in (root / folder).rglob('*') if path.is_file() and '__pycache__' not in path.parts}


CACHE = ROOT / 'build/derived.json'


def inputs(name, outputs):
    """A digest of all a generator of Python can read: the copied tree but its
    own files, what the linked directories hold (by name, size and time),
    and this Python. A generator of Go is never skipped: its toolchain is
    not named here."""
    h = hashlib.sha256(f'{name}\0{sys.version}\0'.encode())
    for folder in COPIED:
        for path in sorted((ROOT / folder).rglob('*')):
            if path.is_file() and '__pycache__' not in path.parts and str(path.relative_to(ROOT)) not in outputs:
                h.update(str(path.relative_to(ROOT)).encode() + b'\0' + path.read_bytes() + b'\0')
    for folder in LINKED:
        for path in sorted((ROOT / folder).rglob('*')) if (ROOT / folder).exists() else []:
            if path.is_file():
                s = path.stat()
                h.update(f'{path.relative_to(ROOT)}\0{s.st_size}\0{s.st_mtime_ns}\0'.encode())
    return h.hexdigest()


def written(outputs):
    h = hashlib.sha256()
    for path in outputs:
        h.update(path.encode() + b'\0' + ((ROOT / path).read_bytes() if (ROOT / path).exists() else b'-') + b'\0')
    return h.hexdigest()


def made(name):
    """({file: bytes} that the generator writes otherwise than the tree has
    it, what it says when it fails). A generator whose inputs and
    outputs are what they were when it last made exactly these outputs here
    (build/derived.json, untracked) is not run again: it would make them
    once more."""
    command, outputs = GENERATORS[name]
    try:
        held = json.loads(CACHE.read_text())
    except (OSError, ValueError):
        held = {}
    key = inputs(name, outputs)
    if held.get(name) == [key, written(outputs)]:
        return {}, ''
    changed, said = made_now(name)
    if not said:
        after = dict(held)
        # The outputs as the generator makes them: written or already so.
        h = hashlib.sha256()
        for path in outputs:
            data = changed.get(Path(path), (ROOT / path).read_bytes() if (ROOT / path).exists() else None)
            h.update(path.encode() + b'\0' + (data if data is not None else b'-') + b'\0')
        after[name] = [key, h.hexdigest()]
        CACHE.parent.mkdir(parents=True, exist_ok=True)
        CACHE.write_text(json.dumps(after, sort_keys=True))
    return changed, said


def made_now(name):
    command, outputs = GENERATORS[name]
    with tempfile.TemporaryDirectory(prefix='alchem-derived-') as top:
        root = copy_of_tree(top)
        before = files(root)
        arguments = command(root)
        run = subprocess.run(arguments, cwd=root, capture_output=True, timeout=1800)
        if run.returncode:
            return {}, (run.stderr or run.stdout).decode(errors='replace').strip()[-1500:] or f'status {run.returncode}'
        after = files(root)
        changed = {path: data for path, data in after.items() if before.get(path) != data}
        stray = sorted(str(path) for path in changed if str(path) not in outputs)
        return changed, f'it also writes {", ".join(stray)}' if stray else ''


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--write', action='store_true')
    parser.add_argument('names', nargs='*', metavar='NAME')
    args = parser.parse_args()
    unknown = [name for name in args.names if name not in GENERATORS]
    if unknown:
        parser.error(f'no generator {", ".join(unknown)}')
    failed = unlisted()
    for problem in failed:
        print(f'FAIL {problem}')
    for name in args.names or GENERATORS:
        changed, said = made(name)
        if said:
            failed.append(name)
            print(f'FAIL {name}: {said}', flush=True)
        elif changed and args.write:
            for path, data in changed.items():
                (ROOT / path).write_bytes(data)
            print(f'wrote {name}: {", ".join(map(str, changed))}', flush=True)
        elif changed:
            failed.append(name)
            print(f'FAIL {name}: {", ".join(map(str, changed))} is not what it makes', flush=True)
        else:
            print(f'PASS {name}', flush=True)
    if failed:
        print(f'{len(failed)} derived files or generators are not as they should be (scripts/verify-derived.py --write in the container regenerates files)')
    return 1 if failed else 0


if __name__ == '__main__':
    raise SystemExit(main())
