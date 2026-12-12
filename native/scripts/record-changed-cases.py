#!/usr/bin/env python3
"""What Elixir gives for the changed programs of harness/changed.py: the
answers the gate holds alchem to.

    record-changed-cases.py ALCHEM            write the answers
    record-changed-cases.py ALCHEM --check    the answers written are these
    record-changed-cases.py ALCHEM --probe    strike the differences alchem no longer has
    record-changed-cases.py --elixir          what is written as Elixir's is what Elixir gives (no alchem)

harness/changed-cases.json.xz holds the changed programs and test files
(cases) and, for each, one answer and where it is from, as
harness/gaps-cases.json.xz does (scripts/record-gaps-cases.py, whose
twins, ways of asking Elixir and choice of text these are):

- "elixir": the case is an Elixir program, as it is written or once its
  types are taken away (via says which), and the answer is the status
  Elixir ends with and what it prints on standard output. Elixir is run
  here, not by the gate.
- "alchem": the case is not one, and the answer is what `alchem run` gives,
  or null where alchem refuses it; why it is not is kept with it (only). A
  test file is one: ExUnit's runner prints otherwise than alchem's, and a
  test file is held to the line that counts its tests and failures and to
  the names of the tests that fail, as `alchem test --seed 1` gives them.

What a program writes on standard error (a refusal's message and place, a
failure's message and trace) is alchem's own, and is held to what it was
when recorded (stderr), its last 600 characters.

A program that is Elixir's and that alchem answers otherwise, or refuses,
is a difference: harness/changed-differences.tsv lists it with its cause
(harness/changed.py, CAUSES), and the gate holds alchem to what it gives
now. One that is not listed stops the recording: it is mended or listed,
by hand. --probe strikes the listed ones alchem now answers as Elixir does.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/changed-cases.json.xz'
DIFFERENCES = ROOT / 'harness/changed-differences.tsv'
# What a run prints that is not the same twice: the time of day of a
# Logger line, and how long a test run took.
CLOCK = [(re.compile(r'\b\d\d:\d\d:\d\d\.\d{3}\b'), 'HH:MM:SS.mmm'), (re.compile(r'Finished in [0-9.]+ seconds'), 'Finished in N seconds')]
# The line of a test run that counts its tests, and a test that failed.
COUNTED = re.compile(r'^\d+ tests?, \d+ failures?.*$', re.M)
FAILED = re.compile(r'^\s+\d+\) (test .*) \(([\w.]+)\)$', re.M)
# A test file that does not compile: what alchem says of it is its answer.
UNCOMPILED = 'did not compile'


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


gaps = load('record_gaps_cases', ROOT / 'scripts/record-gaps-cases.py')


def tested(text):
    """True for a test file: tests and no main."""
    return 'def main(' not in text and re.search(r'^\s*test "', text, re.M) is not None


def fixed(text, path, top):
    """text with the case's path and directory written as they are
    everywhere, and the times of a run as they are every time."""
    text = text.replace(str(path), path.name).replace(top, 'TMP')
    for pattern, said in CLOCK:
        text = pattern.sub(said, text)
    return text


def counted(out):
    """What a test run is held to: the line that counts its tests and
    failures, and the tests that failed with their modules, in order."""
    line = COUNTED.findall(out)
    failed = sorted(f'{name} ({module})' for name, module in FAILED.findall(out))
    return '\n'.join(line[-1:] + failed)


def observed(alchem, text, timeout=300):
    """What alchem gives for a case, as the gate compares it.

    A program: [status, standard output, the last 600 characters of
    standard error], or None for the answer where alchem refuses it (the
    message is then the third). A test file: [status, what it is held to
    (counted), ''], or, where it does not compile, [status, None, what
    alchem says]."""
    with tempfile.TemporaryDirectory(prefix='alchem-changed-') as top:
        top = str(Path(top).resolve())
        test = tested(text)
        path = Path(top) / ('m_test.alc' if test else 'm.alc')
        path.write_text(text)
        verb = ['test', '--seed', '1'] if test else ['run']
        # Its own directory for temporary files (System.tmp_dir!), so that
        # cases of one test file run at once do not write the same files.
        try:
            run = subprocess.run([str(alchem), *verb, str(path)], capture_output=True, text=True, errors='replace', timeout=timeout, cwd=top,
                                 stdin=subprocess.DEVNULL, env=dict(os.environ, TMPDIR=top))
        except subprocess.TimeoutExpired:
            return [124, None, 'timed out']
        out, err = fixed(run.stdout, path, top), fixed(run.stderr, path, top)[-600:]
        if test:
            said = out + err
            if UNCOMPILED in said:
                return [run.returncode, None, said[-600:]]
            return [run.returncode, counted(out), '']
        # A refusal: status 1, and the place of what is refused with no
        # trace of a run after it (a run that fails has its trace).
        if run.returncode == 1 and re.match(r'm\.alc:\d+:\d+: ', err) and '\n  at ' not in err:
            return [run.returncode, None, err]
        return [run.returncode, out, err]


def alchem_answers(alchem, cases):
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        return list(pool.map(lambda text: observed(alchem, text), cases))


def differences():
    """{number: cause} of harness/changed-differences.tsv."""
    listed = {}
    for line in DIFFERENCES.read_text().split('\n') if DIFFERENCES.exists() else []:
        if line and not line.startswith('#'):
            number, cause = line.split('\t')
            listed[number] = cause
    return listed


def write_differences(listed):
    head = '# The cases of harness/changed-cases.json.xz that are Elixir programs and that alchem\n# answers otherwise or refuses, each with its cause (harness/changed.py CAUSES tells\n# them). scripts/record-changed-cases.py --probe strikes those alchem mends.\n'
    DIFFERENCES.write_text(head + ''.join(f'{n}\t{cause}\n' for n, cause in sorted(listed.items(), key=lambda item: (item[1], int(item[0])))))


def asked(cases, left=()):
    """The cases Elixir is not given: test files, those over TOO_LARGE and
    those of left."""
    return {n for n, text in enumerate(cases) if tested(text)} | set(left)


def recorded(alchem, probe=False, propose=None, every=False):
    """What changed-cases.json.xz is to hold, and the differences listed."""
    now = json.loads(lzma.decompress(CASES.read_bytes()))
    cases = now['cases']
    left = {} if every else gaps.not_finished(now)
    given = alchem_answers(alchem, cases)
    refusing = {n for n, got in enumerate(given) if got[1] is None and not tested(cases[n])}
    written, twins = gaps.elixir_given(cases, asked(cases, left), refusing)
    listed = differences()
    answers, source, only, via, stderr, refused, unlisted, mended = {}, {}, {}, {}, {}, [], [], []
    for number, text in enumerate(cases):
        n = str(number)
        got = given[number]
        if got[2]:
            stderr[n] = got[2]
        if tested(text):
            source[n] = 'alchem'
            answers[n] = got[:2]
            only[n] = 'a test file: held to its counts and the tests that fail'
            continue
        plain = got[:2] if got[1] is not None else None
        way, found = gaps.chosen(text, plain, written.get(number), twins.get(number))
        if found is not None and found[0] == 'gave':
            source[n] = 'elixir'
            answers[n] = found[1]
            if way == 'twin':
                via[n] = way
            # What Elixir fails when it runs, alchem may refuse: no
            # difference to list.
            same = plain == found[1] if plain is not None else found[1][0] != 0
            if plain is None and same:
                refused.append(n)
            if not same and n not in listed:
                unlisted.append((number, found[1], plain, got[2]))
            elif same and n in listed:
                mended.append(n)
        else:
            source[n] = 'alchem'
            answers[n] = plain
            only[n] = left[number] if number in left else f'too large to ask Elixir: over {gaps.TOO_LARGE} bytes' if found is None else gaps.why_only(found)
    if propose is not None:
        propose.extend(unlisted)
    elif unlisted:
        shown = '\n'.join(f'--- {n}\n{cases[n][:600]}\n  elixir: {wanted}\n  alchem: {got} {said[-300:]!r}' for n, wanted, got, said in unlisted[:5])
        raise SystemExit(f'{len(unlisted)} cases are Elixir programs that alchem answers otherwise and that harness/changed-differences.tsv does not list:\n{shown}')
    stale = [n for n in listed if source.get(n) != 'elixir']
    if mended or stale:
        if not probe:
            raise SystemExit(f'cases {(mended + stale)[:8]} are listed as differences and alchem answers them as Elixir does (--probe strikes them)')
        listed = {n: cause for n, cause in listed.items() if n not in mended and n not in stale}
    differing = {n: (given[int(n)][:2] if given[int(n)][1] is not None else None) for n in listed}
    return {'cases': cases, 'answers': answers, 'source': source, 'only': only, 'via': via, 'stderr': stderr, 'differing': differing, 'refused': refused}, listed


def elixir_alone():
    """What the file holds as Elixir's is what Elixir gives, and what it
    holds as no Elixir program is none: those that are not so. alchem is
    not asked, nor Elixir for a test file, a case it did not finish or one
    over ASKED_AGAIN."""
    held = json.loads(lzma.decompress(CASES.read_bytes()))
    left = set(gaps.not_finished(held)) | {n for n, text in enumerate(held['cases']) if len(text) > gaps.ASKED_AGAIN}
    refused = {int(n) for n in held['refused']} | {int(n) for n, answer in {**held['answers'], **held['differing']}.items() if answer is None}
    written, twins = gaps.elixir_given(held['cases'], asked(held['cases'], left), refused)
    wrong = []
    for number in sorted(written):
        n = str(number)
        first, second = written[number], twins.get(number)
        if held['source'][n] == 'elixir':
            found = second if held['via'].get(n) == 'twin' else first
            if found is None or found[0] != 'gave' or found[1] != held['answers'][n]:
                wrong.append((number, 'Elixir gives', found))
        elif first[0] == 'gave' or (held['answers'][n] is not None and second is not None and second[0] == 'gave'):
            wrong.append((number, 'an Elixir program after all', first, second))
    return held, len(written), wrong


def examples():
    """What a test run is held to: harness/changed.py runs these with the
    gate."""
    out = ('..\n\n  1) test b takes two (T)\n     m_test.alc:3\n     m_test.alc:4:5: assertion failed\n\n'
           '  2) test a takes one (T)\n     m_test.alc:7\n\nFinished in N seconds\n4 tests, 2 failures\n\nRandomized with seed 1\n')
    assert counted(out) == '4 tests, 2 failures\ntest a takes one (T)\ntest b takes two (T)', counted(out)
    assert counted('.\n\nFinished in N seconds\n1 test, 0 failures\n') == '1 test, 0 failures'
    assert tested('defmodule T do\n  use ExUnit.Case\n  test "a" do\n    assert 1 == 1\n  end\nend\n')
    assert not tested('defmodule M do\n  def main() do\n    IO.puts("test \\"a\\"")\n  end\nend\n')
    assert asked(['defmodule T do\n  test "a" do\n  end\nend\n', 'defmodule M do\n  def main() do\n  end\nend\n'], {1: 'slow'}) == {0, 1}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('alchem', type=Path, nargs='?')
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--probe', action='store_true')
    parser.add_argument('--elixir', action='store_true')
    parser.add_argument('--all', action='store_true', help='ask Elixir again for the cases it did not finish')
    parser.add_argument('--examples', action='store_true')
    parser.add_argument('--survey', type=Path, help='write what differs, unlisted, to this file, and no answers')
    args = parser.parse_args()
    if args.examples:
        examples()
        print('record-changed-cases: what a test run is held to, and which cases Elixir is asked')
        return 0
    version = load('record_program_cases', ROOT / 'scripts/record-program-cases.py')
    version.elixir_version()
    if args.elixir:
        held, asked_again, wrong = elixir_alone()
        if wrong:
            raise SystemExit(f'harness/changed-cases.json.xz is not what Elixir {version.ELIXIR} gives for {len(wrong)} cases: {wrong[:4]}')
        print(f'changed-cases.json.xz holds what Elixir {version.ELIXIR} gives: {asked_again} of its {len(held["cases"])} cases asked again (those that are no test files, of {gaps.ASKED_AGAIN} bytes or fewer, that Elixir finishes); {sum(s == "elixir" for s in held["source"].values())} are held to Elixir, {len(held["via"])} of them by their twins, and {len(held["only"])} are none of its own')
        return 0
    if args.alchem is None:
        parser.error('ALCHEM is needed')
    if args.survey:
        unlisted = []
        held, listed = recorded(args.alchem.resolve(), probe=True, propose=unlisted, every=args.all)
        args.survey.write_text(json.dumps({'unlisted': unlisted, 'only': held['only'], 'source': held['source'], 'via': held['via']}, ensure_ascii=False))
        print(f'{len(unlisted)} unlisted differences; {sum(s == "elixir" for s in held["source"].values())} of {len(held["source"])} cases are Elixir programs, {len(held["via"])} by their twins')
        return 0
    held, listed = recorded(args.alchem.resolve(), probe=args.probe, every=args.all)
    said = f'{sum(s == "elixir" for s in held["source"].values())} cases ({len(held["via"])} by their twins) and what alchem gives for {len(held["only"])} that are no Elixir programs; {len(listed)} differences are listed'
    if args.check:
        now = json.loads(lzma.decompress(CASES.read_bytes()))
        if now != json.loads(json.dumps(held)):
            differ = {k: [n for n in held[k] if now.get(k, {}).get(n) != held[k][n]][:4] if isinstance(held[k], dict) else '' for k in held if now.get(k) != held[k]}
            raise SystemExit(f'harness/changed-cases.json.xz is not what Elixir {version.ELIXIR} and this alchem give: {differ} differ')
        print(f'changed-cases.json.xz holds what Elixir {version.ELIXIR} gives for {said}')
        return 0
    CASES.write_bytes(gaps.pack(held))
    write_differences(listed)
    print(f'wrote {CASES.name}: what Elixir {version.ELIXIR} gives for {said}')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
