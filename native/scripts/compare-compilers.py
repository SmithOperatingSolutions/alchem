#!/usr/bin/env python3
"""What a change to the compiler does to the programs it compiles.

    compare-compilers.py BASE NEW

BASE and NEW are two builds of the compiler (build/dev/A2 of the tree before
a change, kept under another name, and of the tree with it). Every program
of a corpus is compiled by both, and the two results are compared byte for
byte. A program that both take, and whose bytes differ, is then run as each
made it: the status, the output and the errors are to be the same. A program
that differs from itself when the one made by BASE is run twice (a property
with random values, a clock) is counted apart and not compared.

Only the programs whose bytes differ are run: a program of the same bytes
behaves the same. FULL=1 in the environment runs every program both take,
which is the check to make after a change to this script, or when the two
compilers are suspected of sharing a fault that only shows in what a
program does.

The corpus is build/compare/corpus, made on the first run and kept: the
programs the gates compiled (build/gate-sources, which a run of
verify-quick.py leaves), 1,600 made by fuzz-compiler.py, and examples/. It
is some eleven thousand programs; delete the directory to make it again.

It ends with status 1 when a program behaves differently, or one that BASE
takes is refused by NEW; programs NEW takes and BASE refuses are listed and
are no failure.
"""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import importlib.util
import json
import lzma
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CORPUS = ROOT / 'build/compare/corpus'


def corpus():
    if not CORPUS.exists():
        kept = sorted((ROOT / 'build/gate-sources').glob('*.json.xz'))
        assert kept, 'build/gate-sources is empty: run scripts/verify-quick.py first'
        texts = set()
        for path in kept:
            for text in json.loads(lzma.decompress(path.read_bytes())):
                data = text.encode('latin-1')
                if len(data) <= 1 << 20:
                    texts.add(data)
        spec = importlib.util.spec_from_file_location('fuzz', ROOT / 'scripts/fuzz-compiler.py')
        fuzz = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(fuzz)
        for _, _, text, _ in fuzz.cases('diff', 1600, {'made'}):
            texts.add(text)
        for path in (ROOT / 'examples').glob('*.alc'):
            texts.add(path.read_bytes())
        CORPUS.mkdir(parents=True)
        for number, text in enumerate(sorted(texts, key=lambda t: hashlib.sha256(t).hexdigest())):
            (CORPUS / f'{number:05}.alc').write_bytes(text)
    return sorted(CORPUS.glob('*.alc'))


def compiled(compiler, path):
    result = subprocess.run([str(compiler)], input=path.read_bytes(), capture_output=True, env={'PATH': ''})
    return result.returncode, result.stdout, result.stderr


def ran(image, top, tag):
    work = Path(top) / tag
    shutil.rmtree(work, ignore_errors=True)
    work.mkdir(parents=True)
    program = work / 'program'
    program.write_bytes(image)
    program.chmod(0o700)
    try:
        result = subprocess.run([str(program)], capture_output=True, timeout=30, stdin=subprocess.DEVNULL, cwd=work)
        return result.returncode, result.stdout, result.stderr
    except subprocess.TimeoutExpired:
        return ('timeout',)
    finally:
        shutil.rmtree(work, ignore_errors=True)


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    base, new = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
    files = corpus()
    with ThreadPoolExecutor(4) as pool:
        before = list(pool.map(lambda path: compiled(base, path), files))
        after = list(pool.map(lambda path: compiled(new, path), files))
    differ = [index for index in range(len(files)) if before[index] != after[index]]
    lost = [files[index].name for index in differ if before[index][0] == 0 and after[index][0] != 0]
    gained = [files[index].name for index in differ if before[index][0] != 0 and after[index][0] == 0]
    print(f'{len(files)} programs: {len(differ)} compile to other bytes, {len(lost)} taken by BASE alone, {len(gained)} by NEW alone')
    both = [index for index in (range(len(files)) if os.environ.get('FULL') else differ) if before[index][0] == 0 and after[index][0] == 0 and before[index][1] and after[index][1]]
    with tempfile.TemporaryDirectory(prefix='alchem-compare-') as top:
        def behaves(index):
            name = files[index].name
            first = ran(before[index][1], top, name + '.a')
            if first == ran(after[index][1], top, name + '.b'):
                return name, 'same'
            return name, 'unsteady' if ran(before[index][1], top, name + '.c') != first else 'different'
        with ThreadPoolExecutor(4) as pool:
            found = list(pool.map(behaves, both))
    different = [name for name, how in found if how == 'different']
    unsteady = [name for name, how in found if how == 'unsteady']
    print(f'{len(both)} run as both made them: {len(different)} behave differently, {len(unsteady)} differ from themselves run twice')
    for label, names in (('behaves differently', different), ('taken by BASE alone', lost), ('taken by NEW alone', gained), ('unsteady', unsteady)):
        for name in names:
            print(f'{label}: build/compare/corpus/{name}')
    raise SystemExit(1 if different or lost else 0)


if __name__ == '__main__':
    main()
