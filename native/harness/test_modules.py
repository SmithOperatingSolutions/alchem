#!/usr/bin/env python3
"""Every test of a file is run: the shapes of files ExUnit takes, against its answers.

harness/test-modules.txt holds files of tests in the shapes ExUnit takes:
several modules of tests in one file, in any order, with setup, setup_all,
describe, tags and doctests of their own, helper modules between them, one
within another, a test file that imports another; and the ways to write a
test (behind an if, of one line, in brackets, by a macro). What ExUnit does
with each (mix test --trace) is in harness/test-modules.json: the tests that
ran, those that failed, those it left out, and whether it ended well.

alchem test --trace does the same, or says that it does not: a file it does
not take is refused, with its place, and the status is 1. What it never does
is leave a test out and end well: the tests of a file's second module were not
run once, and nothing said so.

    test_modules.py ALCHEM            compare
    test_modules.py ALCHEM NAME...    these alone, with what alchem printed
    test_modules.py --record          write test-modules.json from ExUnit
    test_modules.py --elixir          test-modules.json is what ExUnit does
"""
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
SHAPES = HERE / 'test-modules.txt'
ANSWERS = HERE / 'test-modules.json'
# The shapes alchem refuses, each with its place. Any other is run as ExUnit
# runs it: a shape that was run and is refused fails here, and one of these
# that is run is taken out of the list, which only gets shorter.
REFUSED = {
    # A test written another way than test "name" do ... end.
    'one_line', 'brackets_do', 'joined_name', 'interpolated_name', 'sigil_name', 'no_body', 'do_on_next_line', 'describe_joined',
    'second_bracketed', 'two_one_line', 'tag_list',
    # Tests made when the module is compiled: by an if, a for, a macro.
    'if_around', 'for_around', 'describe_if', 'describe_for', 'macro_makes_test', 'using_makes_test', 'second_in_if',
    # A file that is not modules each on lines of its own.
    'module_one_line', 'same_line_modules', 'indented_second', 'alias_between', 'module_in_if', 'second_module_in_if', 'empty_file',
    # A test outside a module, which ExUnit refuses too.
    'outside_module', 'outside_beside',
    # main is where a program starts: a file of tests has none.
    'helper_with_main', 'test_module_with_main',
}
MIX = 'defmodule Shapes.MixProject do\n  use Mix.Project\n  def project, do: [app: :shapes, version: "0.1.0", deps: []]\nend\n'


def shapes():
    """[(name, alchem's options, mix's options, {path: text})]."""
    found = []
    for line in SHAPES.read_text().split('\n'):
        head = re.match(r'### (\S+)(.*)$', line)
        path = re.match(r'== (\S+)$', line)
        if head:
            given = dict(re.findall(r'\| (alchem|mix|as): ([^|]*?)\s*(?=\||$)', head[2]))
            files = {}
            found.append((head[1], given.get('alchem', '').split(), given.get('mix', '').split(), given.get('as', ''), files))
        elif path:
            at = path[1]
            files[at] = ''
        elif found:
            files[at] += line + '\n'
    # (The last line of the file ends the last text twice.)
    return [(name, alchem, mix, {at: written(text.rstrip('\n') + '\n' if text.strip() else '', how) for at, text in files.items()}) for name, alchem, mix, how, files in found]


def written(text, how):
    return text.replace('\n', '\r\n') if how == 'crlf' else text


def lay(files, root, ending):
    for at, text in files.items():
        if Path(at).suffix not in ('', '.ex', ending):
            continue
        if ending == '.alc':
            if at.endswith('.ex'):
                continue
            text = re.sub(r'(?m)^[ \t]*use ExUnit\.Case[^\r\n;]*(?=\r?$)', '', text).replace('iex>', 'alx>')
        path = root / 'test' / (at if Path(at).suffix else at + ending)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(text.encode())


def read(text):
    """The tests a trace names: those that ran, those that failed, and those left out."""
    ran, failed, out, module = set(), set(), set(), ''
    for line in text.split('\n'):
        head = re.match(r'([A-Z][\w.]*)(?: \[.*\])?\s*$', line)
        if head:
            module = head[1]
            continue
        for kind, name, said in re.findall(r'  \* (test|doctest) (.*?) \(([^()]*)\)', line.split('\r')[-1]):
            name = re.sub(r' \[L#\d+\].*$', '', name)
            if kind == 'doctest':
                name = 'doctest ' + name
            (out if said in ('excluded', 'skipped') else ran).add(f'{module}: {name}')
        line = re.sub(r'^(  \d+\)) doctest (.*?) \(\d+\)( \([\w.]+\))$', r'\1 test doctest \2\3', line)
        wrong = re.match(r'  \d+\) test (.*) \(([\w.]+)\)$', line)
        whole = re.match(r'  \d+\) ([A-Z][\w.]*): failure on setup_all', line)
        if wrong:
            failed.add(f'{wrong[2]}: {wrong[1]}')
        if whole:
            failed.add(f'{whole[1]}: setup_all')
    # (ExUnit numbers the doctests of a module: Shop.double/1 (1).)
    plain = lambda names: sorted({re.sub(r' \(\d+$', '', name) for name in names})
    return {'ran': plain(ran), 'failed': plain(failed), 'left out': plain(out)}


def exunit(shape):
    _, _, options, files = shape
    with tempfile.TemporaryDirectory(prefix='alchem-shapes-') as top:
        root = Path(top)
        lay(files, root, '.exs')
        (root / 'lib').mkdir(exist_ok=True)
        (root / 'mix.exs').write_text(MIX)
        (root / 'test/test_helper.exs').write_text('ExUnit.start(colors: [enabled: false])\n')
        run = subprocess.run(['mix', 'test', '--trace'] + options, cwd=root, capture_output=True, text=True, timeout=300, env=dict(os.environ, MIX_ENV='test'))
        said = run.stdout + run.stderr
        return dict(read(said), well=run.returncode == 0, refused='Compilation error in file' in said)


def alchem_runs(alchem, shape, temporary):
    _, options, _, files = shape
    with tempfile.TemporaryDirectory(prefix='alchem-shapes-', dir=temporary) as top:
        root = Path(top)
        lay(files, root, '.alc')
        run = subprocess.run([str(alchem), 'test', '--trace'] + options + ['test'], cwd=root, capture_output=True, timeout=300, env={'PATH': '/usr/bin:/bin', 'TMPDIR': str(temporary)})
        return run.returncode, (run.stdout + run.stderr).decode('utf8', 'replace')


def wrong(name, answer, status, said):
    """What is wrong with what alchem said, "" for nothing."""
    seen = read(said)
    refused = re.search(r'did not compile:\n  (.*)\n', said)
    if refused and name not in REFUSED:
        return f'refused, where ExUnit {"refuses it too" if answer["refused"] else "runs it"}: {refused[1]}'
    if name in REFUSED and not refused and 'stopped before finishing its tests' not in said:
        return 'is run now: take it out of REFUSED'
    if refused:
        if status != 1:
            return f'refused, and the status is {status}'
        return '' if re.search(r'_test\.alc:\d+:\d+: \S', refused[1]) else f'refused with no place: {refused[1]}'
    if 'stopped before finishing its tests' in said:
        return f'its tests were not run, and no place says why: {said}'
    if answer['refused']:
        # (Two tests of one name, which ExUnit refuses, are both run here.)
        return ''
    counted = re.search(r'\n(\d+) tests?, \d+ failures?', said)
    if not counted or int(counted[1]) != len(seen['ran']):
        return f'counted {counted and counted[1]} tests, and {len(seen["ran"])} are named: {said}'
    if seen['ran'] != answer['ran'] or seen['failed'] != answer['failed']:
        missed = sorted(set(answer['ran']) - set(seen['ran']))
        return f'{"not run, and not said: " + ", ".join(missed) if missed else "not as ExUnit"}; ran {seen["ran"]}, failed {seen["failed"]}, where ExUnit ran {answer["ran"]}, failed {answer["failed"]}'
    # (With --max-failures the tests not reached are counted too.)
    out = sum(int(n) for n in re.findall(r'(\d+) excluded', said))
    if 'skipped' not in said and out != len(answer['left out']):
        return f'{out} left out, where ExUnit left out {answer["left out"]}'
    if (status == 0) != answer['well']:
        return f'status {status}, where ExUnit ended {"well" if answer["well"] else "with a failure"}'
    return ''


def verify(alchem, temporary=None, only=()):
    temporary = temporary or tempfile.gettempdir()
    held = json.loads(ANSWERS.read_text())
    given = shapes()
    assert [name for name, _, _, _ in given] == list(held), 'harness/test-modules.json is not of these files: run harness/test_modules.py --record'
    given = [shape for shape in given if not only or shape[0] in only]
    with ThreadPoolExecutor(4) as pool:
        runs = list(pool.map(lambda shape: alchem_runs(alchem, shape, temporary), given))
    if only:
        for (name, _, _, _), (status, said) in zip(given, runs):
            print(f'--- {name}: status {status}\n{said}')
    problems = [(shape[0], wrong(shape[0], held[shape[0]], status, said)) for shape, (status, said) in zip(given, runs)]
    problems = [f'{name}: {why}' for name, why in problems if why]
    assert not problems, '\n' + '\n'.join(problems)
    refused = sum(1 for _, said in runs if 'did not compile:' in said)
    return f'{len(given) - refused} shapes of test files run as ExUnit runs them, and {refused} are refused with their place'



def answers():
    with ThreadPoolExecutor(6) as pool:
        given = shapes()
        return dict(zip([shape[0] for shape in given], pool.map(exunit, given)))


if __name__ == '__main__':
    if sys.argv[1] == '--record':
        ANSWERS.write_text(json.dumps(answers(), indent=1, ensure_ascii=False) + '\n')
        print(f'wrote {ANSWERS.name}: {len(shapes())} shapes')
    elif sys.argv[1] == '--elixir':
        held, seen = json.loads(ANSWERS.read_text()), answers()
        assert held == seen, {name: (held.get(name), seen.get(name)) for name in seen if held.get(name) != seen[name]}
        print(f'{len(held)} shapes of test files are run by ExUnit as recorded')
    else:
        print('PASS test_modules: ' + verify(Path(sys.argv[1]).resolve(), only=sys.argv[2:]))
