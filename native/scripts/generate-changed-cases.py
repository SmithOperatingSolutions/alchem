#!/usr/bin/env python3
"""Programs people wrote, changed a little: the cases of harness/changed.py,
and a search for changed programs the native compiler makes otherwise of.

    generate-changed-cases.py PINNED --write ALCHEM COUNT [--seed N]
    generate-changed-cases.py PINNED --search ALCHEM COUNT [--seed N] [--keep DIR]
                              [--tools COMPILER N]

The random programs of generate-program-cases.py are made of the library's
signatures; these are the programs and test files of tests/fixtures and
examples and the examples of the pinned compiler's syntax and library
references (the corpus of scripts/verify-darwin.py), each with one or two
changes that keep its meaning (sites()). The documentation's examples are
drawn as often as the other programs together. A program is run with `run`,
a test file with `test --seed 1`, and a time of day or a test run's length
in what they print is not compared.

parens       a bound value in parentheses: x = (f(1) + 2)
condition    the condition of an if, unless or case in parentheses
unannotated  a binding's type left out: x = [1, 2] for x: list[integer] = [1, 2]
annotated    a literal's type written: x: integer = 12
piped        a call turned into a pipe: (xs |> Enum.map(f)) for Enum.map(xs, f)
called       a pipe of one stage turned into the call: Enum.map(xs, f)
bound        the value a statement prints bound to a name first
hoisted      a lambda with its types written bound to a name first
padded       a function's body started with 600 bindings, each of the one
             before it: a block that long is compiled in windows of its
             environment (implementations/alchem/native-scope.alc)

A change is made on one line, by the text, with no parser: where it does
not keep a program a program (a type left out that the value needed, a line
in the middle of a longer expression), the pinned command refuses it. Such a
case is kept, but in a program with a require, which the native front end
does not follow to its end (spec/alchem-front-end.md): the native command
must refuse it too, with the same message at the same line and column. Any other case the pinned command does not run
to status 0 is dropped. PINNED is that command (build/dev/alchem-upstream);
a program is used when PINNED runs it, unchanged, to status 0 with the same
output twice, and ALCHEM gives that output too.

--search makes COUNT cases, runs each as PINNED and as ALCHEM make it, and
prints, shortest first, those ALCHEM answers otherwise; with --keep it
writes each to DIR. It ends with status 1 when there are any.

--tools COMPILER N makes N cases of alchem's own modules (tools/) as well,
which call what only the library may and so are built by COMPILER
(build/dev/A2) as alchem builds them: a module changed so, run through a
driver of scripts/*-dump.alc on four of the programs above, must print what
it prints unchanged (tooled()). A change the compiler refuses is counted and
not compared, as no pinned command says whether it should be.

--write makes COUNT cases and writes harness/changed-cases.json.xz: those
PINNED takes, with its status and output; the ones ALCHEM refuses are
listed in it as refused, and one ALCHEM answers otherwise ends the run.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import functools
import hashlib
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
import os
from pathlib import Path
import random
import re
import subprocess
import tempfile

import sys
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'harness'))
import threads  # executable and run: a program written and run among threads (ETXTBSY)
REPOSITORY = ROOT.parent
CASES = ROOT / 'harness/changed-cases.json.xz'
KINDS = ['parens', 'condition', 'unannotated', 'annotated', 'piped', 'called', 'bound', 'hoisted', 'padded']
# The bindings a padded body starts with.
PADDING = 600
NAME = r'[a-z_][a-zA-Z0-9_]*'
CALLEE = r'(?:[A-Z][A-Za-z0-9]*\.)+[a-z_][a-z0-9_]*[?!]?'
BINDING = re.compile(rf'^(\s+)({NAME})(: [^=\n]+?)? = (.+)$')


def plain(text):
    """text with what stands in its strings blanked, None when a string does
    not end in it or it holds something this script does not read (a sigil, a
    heredoc, a comment, a character literal)."""
    out = []
    i = 0
    while i < len(text):
        c = text[i]
        if c == '"':
            if text.startswith('"""', i):
                return None
            j = i + 1
            depth = 0
            while j < len(text) and (text[j] != '"' or depth):
                if text[j] == '\\':
                    j += 1
                elif text.startswith('#{', j):
                    depth += 1
                    j += 1
                elif text[j] == '}' and depth:
                    depth -= 1
                j += 1
            if j >= len(text):
                return None
            out.append('"' + ' ' * (j - i - 1) + '"')
            i = j + 1
            continue
        # name? is a name; ?a is a character.
        if c in '~#' or c == "'" or c == '?' and not (i and (text[i - 1].isalnum() or text[i - 1] == '_')):
            return None
        out.append(c)
        i += 1
    return ''.join(out)


def whole(text):
    """True when text is one expression as far as brackets and blocks tell:
    every bracket closed, every do and fn with its end."""
    seen = plain(text)
    if seen is None or not seen.strip():
        return False
    depth = 0
    for c in seen:
        depth += c in '([{'
        depth -= c in ')]}'
        if depth < 0:
            return False
    opened = len(re.findall(r'\bdo\b(?!:)', seen)) + len(re.findall(r'\bfn\b(?![(\[])', seen))
    return depth == 0 and opened == len(re.findall(r'\bend\b', seen)) and not re.search(r'(->|,|\bdo|[-+*/<>=|&.])\s*$', seen)


def parts(text):
    """text cut at the commas that stand in no bracket, block or string."""
    seen = plain(text)
    if seen is None:
        return None
    out = []
    depth = 0
    start = 0
    for i, c in enumerate(seen):
        depth += c in '([{'
        depth -= c in ')]}'
        if c == ',' and depth == 0 and whole(text[start:i]):
            out.append(text[start:i].strip())
            start = i + 1
    out.append(text[start:].strip())
    return out if all(whole(part) for part in out) else None


def simple(text):
    """True for a value a pipe may start from as it is written: a name, a
    literal, a bracketed value or a call, with no operator of its own."""
    seen = plain(text)
    if seen is None or not whole(text):
        return False
    depth = 0
    for i, c in enumerate(seen):
        depth += c in '([{'
        depth -= c in ')]}'
        if depth == 0 and c in ' -+*/<>=|&!' and i < len(seen) - 1:
            return False
    return not re.match(r'(fn|if|case|cond|unless|with|try|for|not)\b', seen) and seen[0] not in '-&%:'


def calls(text):
    """(start, the "(", the ")") of each Module.function(...) in text."""
    seen = plain(text)
    found = []
    for m in re.finditer(rf'(?<![\w.&]){CALLEE}\(', seen or ''):
        depth = 0
        for i in range(m.end() - 1, len(seen)):
            depth += seen[i] == '('
            depth -= seen[i] == ')'
            if depth == 0:
                found.append((m.start(), m.end() - 1, i))
                break
    return found


def sites(kind, line):
    """Every text the change may make of the line."""
    bound = BINDING.match(line)
    if kind == 'parens':
        return [f'{bound[1]}{bound[2]}{bound[3] or ""} = ({bound[4]})'] if bound and whole(bound[4]) else []
    if kind == 'condition':
        m = re.match(r'^(\s+)(if|unless|case) (.+) do$', line)
        return [f'{m[1]}{m[2]} ({m[3]}) do'] if m and whole(m[3]) and not m[3].startswith('(') else []
    if kind == 'unannotated':
        return [f'{bound[1]}{bound[2]} = {bound[4]}'] if bound and bound[3] and whole(bound[4]) else []
    if kind == 'annotated':
        if not bound or bound[3]:
            return []
        value = bound[4]
        kinds = [('integer', r'-?\d+'), ('float', r'-?\d+\.\d+'), ('boolean', r'true|false'), ('string', r'"[^"#\\]*"')]
        return [f'{bound[1]}{bound[2]}: {name} = {value}' for name, shape in kinds if re.fullmatch(shape, value)]
    if kind == 'piped':
        out = []
        seen = plain(line)
        for start, opened, closed in calls(line):
            given = parts(line[opened + 1:closed])
            if not given or not given[0] or not simple(given[0]) or re.search(r'\|>\s*$', seen[:start]) or re.search(r'\bdef[a-z]*\s+$', seen[:start]):
                continue
            out.append(f'{line[:start]}({given[0]} |> {line[start:opened]}({", ".join(given[1:])})){line[closed + 1:]}')
        return out
    if kind == 'called':
        m = re.match(rf'^(\s+)(?:({NAME}(?:: [^=\n]+?)?) = )?(.+?) \|> ({CALLEE})\((.*)\)$', line)
        inside = plain(m[5]) if m else None
        if not m or not simple(m[3]) or inside is None or '|>' in inside or m[5].strip() and parts(m[5]) is None:
            return []
        given = [m[3]] + ([m[5]] if m[5].strip() else [])
        return [f'{m[1]}{m[2] + " = " if m[2] else ""}{m[4]}({", ".join(given)})']
    if kind == 'bound':
        m = re.match(r'^(\s+)(IO\.puts|IO\.inspect|assert)\((.+)\)$', line)
        given = parts(m[3]) if m else None
        return [f'{m[1]}changed_1 = {m[3]}\n{m[1]}{m[2]}(changed_1)'] if given and len(given) == 1 and not re.fullmatch(NAME, m[3]) else []
    if kind == 'hoisted':
        seen = plain(line)
        indent = re.match(r'\s*', line)[0]
        if seen is None or not indent or BINDING.match(line) and re.match(r'fn\(', BINDING.match(line)[4]):
            return []
        out = []
        for m in re.finditer(r'\bfn\(', seen):
            depth = 0
            for word in re.finditer(r'\bdo\b(?!:)|\bfn\b(?![(\[])|\bend\b', seen[m.start():]):
                depth += -1 if word[0] == 'end' else 1
                if depth == 0:
                    stop = m.start() + word.end()
                    if re.match(r'fn\([^()]*\): .+ do ', seen[m.start():stop]):
                        out.append(f'{indent}changed_1 = {line[m.start():stop]}\n{line[:m.start()]}changed_1{line[stop:]}')
                    break
        return out
    if kind == 'padded':
        m = re.match(r'^(\s*)(def|defp|test) .* do$', line)
        seen = plain(line)
        if not m or seen is None or seen.count('(') != seen.count(')'):
            return []
        indent = m[1] + '  '
        return [line + ''.join(f'\n{indent}padding_{k} = ' + ('1' if k == 1 else f'padding_{k - 1} + 1') for k in range(1, PADDING + 1))]
    raise ValueError(kind)


# A program that listens or connects says what the network and the clock
# let it: a server under load answers late, and the case fails for no change.
NETWORK = re.compile(r'\b(HTTP|TCP|UDP|WebSocket|Node|TLS)\.')


def documented():
    """The examples of the pinned compiler's syntax and library references,
    each a program as the corpus of scripts/verify-darwin.py runs it
    (scripts/upstream-examples.py): (name, text)."""
    spec = spec_from_file_location('upstream_examples', ROOT / 'scripts/upstream-examples.py')
    examples = module_from_spec(spec)
    spec.loader.exec_module(examples)
    return [(f'docs/{name}', text) for name, text in examples.cases() if '/'.join(name.split('/')[:2]) not in examples.DROPPED]


@functools.cache
def sources():
    """The programs of one file that import nothing and open no connection:
    (name, text)."""
    found = []
    for folder in ('tests/fixtures', 'examples', 'native/examples'):
        for path in sorted((REPOSITORY / folder).glob('*.alc')):
            found.append((f'{folder}/{path.name}', path.read_text(errors='replace')))
    return [(name, text) for name, text in found + documented()
            if 'import "' not in text and ('def main(' in text) != tested(text) and len(text) < 60000 and not NETWORK.search(text)]


def changed(rng, text, typed=False):
    """text with one change, or two; None when no line of it takes the first
    change drawn. typed: no type is left out of an empty list or map, which
    needs it (the program is refused)."""
    for _ in range(1 + (rng.random() < 0.3)):
        lines = text.split('\n')
        heredoc = False
        places = {}
        for number, line in enumerate(lines):
            if line.count('"""') % 2:
                heredoc = not heredoc
                continue
            if not heredoc and line.startswith('  ') and 'changed_1' not in line and 'padding_' not in line:
                # A body is padded from the line that opens it, if it has a
                # statement and is not padded already; the other changes
                # are made to the lines of a body.
                padding = number + 1 < len(lines) and not re.match(r'\s*(end\b|padding_|$)', lines[number + 1])
                for kind in KINDS:
                    if not padding if kind == 'padded' else not line.startswith('    '):
                        continue
                    places.setdefault(kind, []).extend((number, made) for made in sites(kind, line)
                                                       if not (typed and kind == 'unannotated' and re.search(r'= (\[\]|%\{\})$', made)))
        # A change is drawn first, among those the program has a line for,
        # so that the rare ones are made as often as the common.
        kinds = [kind for kind in KINDS if places.get(kind)]
        if not kinds:
            return None
        number, made = rng.choice(places[rng.choice(kinds)])
        text = '\n'.join(lines[:number] + [made] + lines[number + 1:])
    return text


def tested(text):
    """True for a test file: tests and no main."""
    return 'def main(' not in text and re.search(r'^\s*test "', text, re.M) is not None


# A program the native front end does not follow to its end: macros and
# uses it expands (tools/alchem-macros.alc), a require it does not follow.
EXPANDED = re.compile(r'^\s*require ', re.M)


# What a run prints that is not the same twice: the time of day of a
# Logger line, and how long a test run took.
CLOCK = [(re.compile(r'\b\d\d:\d\d:\d\d\.\d{3}\b'), 'HH:MM:SS.mmm'), (re.compile(r'Finished in [0-9.]+ seconds'), 'Finished in N seconds')]


def ran(tool, text, timeout=300):
    """(status, what it printed) of the program as tool runs it, or of the
    test file as tool tests it with seed 1: for one that does not end with
    status 0, what the tool said."""
    with tempfile.TemporaryDirectory(prefix='alchem-changed-') as top:
        top = str(Path(top).resolve())
        path = Path(top) / ('m_test.alc' if tested(text) else 'm.alc')
        path.write_text(text)
        verb = ['test', '--seed', '1'] if tested(text) else ['run']
        # Its own directory for temporary files (System.tmp_dir!), so that
        # cases of one test file run at once do not write the same files.
        try:
            run = subprocess.run([str(tool), *verb, str(path)], capture_output=True, text=True, errors='replace', timeout=timeout, cwd=top, stdin=subprocess.DEVNULL,
                                 env=dict(os.environ, TMPDIR=top))
        except subprocess.TimeoutExpired:
            return 124, 'timed out'
        out = run.stdout if run.returncode == 0 else (run.stdout + run.stderr).replace(str(path), path.name).replace(top, 'TMP')
        # The times and lengths of a run are made the same before the last
        # 600 characters are kept, so that a longer one does not move them.
        for pattern, fixed in CLOCK:
            out = pattern.sub(fixed, out)
        return run.returncode, out if run.returncode == 0 else out[-600:]


def refused(status, out):
    """True when the command refused the text: status 1, and for a test file
    that it did not compile, for a program the place of what it refuses with
    no trace of a run after it (a run that fails has its trace)."""
    if status != 1:
        return False
    return 'did not compile' in out or re.match(r'm\.alc:\d+:\d+: ', out) is not None and '\n  at ' not in out


def steady(pinned, alchem):
    """The programs to change: those both run to the same output, twice."""
    def one(source):
        first = ran(pinned, source[1])
        return source if first[0] == 0 and ran(pinned, source[1]) == first and ran(alchem, source[1]) == first else None
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        return [source for source in pool.map(one, sources()) if source]


def cases(pinned, programs, count, seed):
    """[(number, the program it is of, text, the pinned status and output)]
    for the cases the pinned command runs to status 0 or refuses."""
    groups = [group for group in ([p for p in programs if p[0].startswith('docs/')], [p for p in programs if not p[0].startswith('docs/')]) if group]
    def one(number):
        rng = random.Random(f'{seed}/{number}')
        # The documentation's examples, most of them a line or two, are as
        # likely as the programs written in full, not five times as likely.
        name, text = rng.choice(rng.choice(groups))
        made = changed(rng, text)
        if made is None or made == text:
            return None
        status, out = ran(pinned, made)
        # The native front end does not follow a program with a require to
        # its end (spec/alchem-front-end.md): there the compiler alone
        # refuses, and what it refuses is not held to the pinned messages.
        kept = status == 0 or refused(status, out) and not EXPANDED.search(made)
        return (number, name, made, status, out) if kept else None
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        return [case for case in pool.map(one, range(count)) if case]


# alchem's own modules (tools/) call what only the library may (nc_ours),
# which neither command takes: they are built as alchem builds them, a
# marked bundle given to the compiler, and run through the programs that
# show what they make of a source (scripts/*-dump.alc).
DRIVERS = ['lexer', 'parser', 'format', 'module', 'loaded', 'typing']
IMPORTED = re.compile(r'^\s*import "([^"]+\.alc)"', re.M)


def imported(path):
    """The files of tools/ path imports, itself and those they import."""
    found = []
    def visit(at):
        if at not in found:
            found.append(at)
            for target in IMPORTED.findall(at.read_text()):
                visit((at.parent / target).resolve())
    visit(path.resolve())
    return [at for at in found if at.parent == ROOT / 'tools']


def built(compiler, top, driver):
    """(status, the program or what the compiler said) of the driver as the
    files of top/tools make it."""
    spec = spec_from_file_location('bundle_alchem', ROOT / 'scripts/bundle-alchem.py')
    bundler = module_from_spec(spec)
    spec.loader.exec_module(bundler)
    made = subprocess.run([str(compiler)], input=bundler.marked(bundler.bundle(Path(top) / 'scripts' / f'{driver}-dump.alc', limit=None)),
                          capture_output=True, timeout=300)
    if made.returncode:
        return made.returncode, (made.stdout + made.stderr).decode(errors='replace')[-600:]
    program = Path(top) / driver
    threads.executable(program, made.stdout)
    return 0, program


def shown(program, inputs):
    """(status, a hash of what it printed) of the driver given inputs."""
    with tempfile.TemporaryDirectory(prefix='alchem-changed-') as top:
        try:
            run = threads.run([str(program), *map(str, inputs)], capture_output=True, timeout=300, cwd=top, stdin=subprocess.DEVNULL, env=dict(os.environ, TMPDIR=top))
        except subprocess.TimeoutExpired:
            return 124, 'timed out'
        return run.returncode, hashlib.sha256(run.stdout).hexdigest()


def laid_out(top, changes=None):
    """top/scripts holds the drivers and top/tools the modules of tools/,
    with the texts of changes ({path: text}) in place of theirs."""
    (Path(top) / 'scripts').mkdir()
    (Path(top) / 'tools').mkdir()
    for driver in DRIVERS:
        name = f'{driver}-dump.alc'
        (Path(top) / 'scripts' / name).write_text((ROOT / 'scripts' / name).read_text())
    for path in (ROOT / 'tools').glob('*.alc'):
        (Path(top) / 'tools' / path.name).write_text((changes or {}).get(path, path.read_text()))


def tooled(compiler, count, seed, keep=None):
    """Changed modules of tools/, built by the compiler: a driver built with
    one must print what it prints built with none, for a few of the programs
    of sources() (a hash of it). There is no pinned command to say what a
    change it refuses should have been, so a refusal is counted and not
    compared; any other end of the compiler is a difference. Returns the
    differences: (number, driver, the module changed, what was found)."""
    written = sorted(path for folder in ('tests/fixtures', 'examples', 'native/examples') for path in (REPOSITORY / folder).glob('*.alc'))
    with tempfile.TemporaryDirectory(prefix='alchem-tools-') as unchanged:
        laid_out(unchanged)
        programs = {driver: built(compiler, unchanged, driver) for driver in DRIVERS}
        broken = {driver: made for driver, made in programs.items() if made[0]}
        if broken:
            raise SystemExit(f'the unchanged drivers are not built: {broken}')

        def one(number):
            rng = random.Random(f'{seed}/tools/{number}')
            driver = rng.choice(DRIVERS)
            modules = imported(ROOT / 'scripts' / f'{driver}-dump.alc')
            rng.shuffle(modules)
            for module in modules:
                made = changed(rng, module.read_text(), typed=True)
                if made is not None and made != module.read_text():
                    break
            else:
                return number, driver, None, 'unchanged'
            inputs = rng.sample(written, 4)
            with tempfile.TemporaryDirectory(prefix='alchem-tools-') as top:
                laid_out(top, {module: made})
                status, program = built(compiler, top, driver)
                if status == 65 and 'E_COMPILE' in program:
                    return number, driver, module, 'refused'
                if status:
                    found = f'the compiler ended with status {status}: {program}'
                else:
                    wanted, got = shown(programs[driver][1], inputs), shown(program, inputs)
                    found = None if got == wanted else f'{driver} of {[str(i.relative_to(REPOSITORY)) for i in inputs]} gives {got}, unchanged {wanted}'
                if found and keep:
                    kept = keep / f'{seed}-tools-{number}'
                    kept.mkdir(parents=True, exist_ok=True)
                    (kept / module.name).write_text(made)
                    (kept / 'found.txt').write_text(f'{driver}-dump.alc with tools/{module.name} changed: {found}\n')
                return number, driver, module, found
        with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
            results = list(pool.map(one, range(count)))
    refusals = sum(result[3] == 'refused' for result in results)
    found = [result for result in results if result[3] not in (None, 'refused', 'unchanged')]
    print(f'tools: {sum(result[3] != "unchanged" for result in results)} of {count} cases change a module, {refusals} of them refused by the compiler; {len(found)} differ')
    for number, driver, module, said in found:
        print(f'--- tools {number} ({driver}-dump.alc, tools/{module.name})')
        print('  ', said[-400:])
    return found


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('pinned', type=Path)
    parser.add_argument('--write', nargs=2, metavar=('ALCHEM', 'COUNT'))
    parser.add_argument('--search', nargs=2, metavar=('ALCHEM', 'COUNT'))
    parser.add_argument('--seed', default='1')
    parser.add_argument('--keep', type=Path)
    parser.add_argument('--tools', nargs=2, metavar=('COMPILER', 'COUNT'))
    args = parser.parse_args()
    pinned = args.pinned.resolve()
    alchem, count = Path((args.search or args.write)[0]).resolve(), int((args.search or args.write)[1])
    programs = steady(pinned, alchem)
    made = cases(pinned, programs, count, args.seed)
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        given = list(pool.map(lambda case: ran(alchem, case[2]), made))
    found = [(case, got) for case, got in zip(made, given) if got != (case[3], case[4])]
    print(f'{len(programs)} of {len(sources())} programs are changed ({sum(tested(p[1]) for p in programs)} of them test files); {len(made)} of {count} cases are kept, '
          f'{sum(case[3] != 0 for case in made)} of them refused by the pinned command; {len(found)} differ')
    if args.search:
        for (number, name, text, status, out), got in sorted(found, key=lambda item: len(item[0][2])):
            print(f'--- {number} ({name})')
            print('  native:', got[0], got[1].strip()[-300:])
            if args.keep:
                args.keep.mkdir(parents=True, exist_ok=True)
                (args.keep / f'{args.seed}-{number}.alc').write_text(text)
        if args.tools:
            found += tooled(Path(args.tools[0]).resolve(), int(args.tools[1]), args.seed, args.keep)
        return 1 if found else 0
    wrong = [item for item in found if 'E_COMPILE' not in item[1][1]]
    if wrong:
        raise SystemExit(f'{len(wrong)} cases are answered otherwise than the pinned command answers them: {str(wrong[0])[-1500:]}')
    refused = [index for index, (case, got) in enumerate(zip(made, given)) if got != (case[3], case[4])]
    CASES.write_bytes(lzma.compress(json.dumps({'cases': [[case[2], case[3], case[4]] for case in made], 'refused': refused}).encode(), preset=9))
    print(f'wrote {CASES.name}: {len(made)} cases, {len(refused)} of them refused')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
