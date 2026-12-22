#!/usr/bin/env python3
"""The front end of alchem (tools/alchem-lexer.alc, tools/alchem-parse.alc),
its formatter (tools/alchem-format.alc), its loader and `alchem check`, as
recorded (spec/alchem-front-end.md).

harness/front-end-cases.json.xz holds source texts and, for each, the
SHA-256 of what alchem's lexer, parser, formatter and lowering give for it
as JSON: the tokens and comments, the tree or its message, the formatted
text or its message, and the tree lowered for the checker or its message;
the program the loader gives the checker; and what `alchem check` says of
it, plain and with --json. scripts/generate-front-end-cases.py makes the
file from the alchem and dumps the current tree builds: these are alchem's
own answers. The file was first recorded of the pinned Go compiler's
lexer, parser (ParseSyntax), formatter (Format), lowering (ParseModule),
loader and check; what follows says where alchem's came to part from
those. A text alchem's check answers with a failure to compile a program
it took keeps the answer it had and is listed in DIFFERENT, below. The texts are the repository's source files as they were
when the file was made, broken copies of them (a line dropped, the text cut
short, a sign put in, two lines swapped, a few characters taken out), and
copies written otherwise than the formatter writes them (indentation taken
out, or added with spaces at the ends of lines and none after commas, or
blank lines moved and operators spaced). scripts/lexer-dump.alc,
scripts/parser-dump.alc, scripts/format-dump.alc and scripts/module-dump.alc,
built by an alchem the
compiler under test builds, must give the same bytes for every text.

Where alchem follows Elixir and the pinned compiler did not, a digest is of
what alchem gives: the formatter keeps a blank line between two statements
of a body, as Elixir's does, and keeps no blank line where none was written
between an import and the first function, the lowering names a function's clauses
(clauses:LINE:COLUMN, where an argument no clause takes fails the call),
def name do parses, and so does a call written without brackets,
f a, b, and Enum.zip, List.zip and Stream.zip of a list written out with
two to four lists are lowered to the calls that give tuples
(AlchemLower.desugar_zips); and a string, a sigil or an interpolation goes
on past a line break, as Elixir's do, and a string takes Elixir's escapes
(no \\U, and an escape Elixir does not have stands for its character).
The formatter also writes a body as mix format does: a blank line before
and after a statement of several lines, and x = case ... (or cond, if,
unless, with, try, receive, for) with the block on the line after the =;
it keeps def name do without brackets, f.(x)'s dot and :erlang.nif_error
as written, and takes alias and an fn of clauses of several parameters.
It fits lines in 98 columns as mix format does, and keeps the source's
line breaks where mix format keeps them: a list, tuple, map, struct or
bitstring one element to a line where a new line follows its opening; a
call of two or more arguments one to a line where one follows its ( or
stands between them; an fn's body below its head, an operator's right side
below it and a pipeline one stage to a line where written so; the arms of a
case, cond, receive or fn all below their heads, a blank line between
them, where one was written so or one does not fit beside its head. A line
too long breaks a pipeline one stage to a line, a call's last fn or data
after its head, its keywords below it or its arguments one to a line, a
chain of one operator filled (a <> b <> c after its first operand), a
tuple packed and a binding's value onto the line after its =. A one-line
fn stays on one line where it fits (not only within 72 columns), and
a short pipeline on one line; f.(x)'s dot is kept on any callee, for and
if keep their brackets as written, a call's ending keyword list loses its
brackets and a capture of a call or a literal is written &f(&1) (& &1
before a name). Each format digest moved so was of what main's formatter
gave, which the pinned compiler's formatter gave too.
The formatter keeps every program: each text it formats parses, formatted,
to the same program (positions, comments, a call's bare brackets and a
bracketed block that is a whole statement aside: canonical), and
formatting that again changes nothing. To keep that, 88 format digests
moved from what the pinned formatter gave, each to mix format's text:
- a doc's lines keep their trailing spaces, which are the doc's text;
- a do ... end block before an operator is written as mix format writes
  it, if c do ... end ++ rest (the parser reads it so, as Elixir does), and
  an if of do: as if(c, do: a) <> rest; where the pinned one dropped the
  brackets of (if ...) ++ rest, its text did not parse;
- a float keeps its spelling (1.0e3, 1_000.5), as do || and && and ! (of
  which Elixir's not raises for what is not a boolean), an @type
  as written, raise, reraise, refute and assert written without brackets,
  operator atoms (:>=, :+), and @impl written under the function before.
A variable named some or none is read under s0me or n0ne (the loader's
options_renamed), so that the checker's option some(v) and none are never
the program's own: the program the loader gives of 20 texts that bind such
a name (operations.alc, folds_and_tail_calls_test.alc) is recorded as
ours, each the pinned loader's but for those names.
"""
from pathlib import Path
import hashlib
import json
import lzma
import os
import re
import subprocess
import sys
import tempfile
import threads
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location

ROOT = Path(__file__).resolve().parents[1]
CASES = Path(__file__).resolve().parent / 'front-end-cases.json.xz'
# Programs written for what the checker's walk follows, with what the
# pinned `check` says of each (scripts/generate-front-end-probes.py).
PROBES = Path(__file__).resolve().parent / 'front-end-probes.json'


def cases():
    return json.loads(lzma.decompress(CASES.read_bytes()))


def lines(program, paths):
    """What a dump gives for each file, by the file's name."""
    out = subprocess.run([str(program)] + [str(p) for p in paths], capture_output=True, timeout=1800, check=True).stdout
    found = {}
    for line in out.split(b'\n'):
        if line.startswith(b'["'):
            found[json.loads(line.decode('utf8', 'replace'))[0]] = line
    return found


def digest(line, path):
    """The SHA-256 of a dump's line with the file's name taken out."""
    return hashlib.sha256(line.replace(json.dumps(str(path)).encode(), b'"FILE"', 1)).hexdigest()


# Of the formatted texts, one in SECOND is formatted again on a pull request.
SECOND = 4
DUMPS = ('lexer-dump', 'parser-dump', 'format-dump', 'module-dump')


def built(compiler, base, tools, *, command=True):
    """alchem and the dumps of tools (of DUMPS and loaded-dump), built by
    the compiler in base: alchem first, its build changing the working
    directory, which a bundle names files by, then the dumps at once."""
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    if command:
        builder.build(compiler, base / 'alchem', builder.platform_of(compiler).startswith('darwin/'))
    with ThreadPoolExecutor(5) as pool:
        for done in [pool.submit(builder.build_tool, compiler, ROOT / 'scripts' / (name + '.alc'), base / name) for name in tools]:
            done.result()
    return base / 'alchem' if command else None


def dumped(base, paths, names=DUMPS):
    """What each dump of names, built in base, gives for each path, by the
    path's name: each dump over a share of the texts, all at once."""
    shares = max(1, threads.count())
    with ThreadPoolExecutor(threads.count()) as pool:
        runs = {name: [pool.submit(lines, base / name, paths[i::shares]) for i in range(shares)] for name in names}
        return [{k: v for run in runs[name] for k, v in run.result().items()} for name in names]


def loaded(command, texts, pinned=False):
    """The program the loader gives the checker for each text as the file
    x.alc of a directory of its own (scripts/loaded-dump.alc, or the pinned
    loader of scripts/pinned-loaded.py), with the directory as D."""
    environment = dict(os.environ, GOTOOLCHAIN='local', GOPROXY='off', GOFLAGS='-mod=mod') if pinned else {'PATH': '/usr/bin:/bin', 'HOME': os.environ.get('HOME', '/')}
    with tempfile.TemporaryDirectory(prefix='alchem-loaded-') as top:
        def one(k):
            directory = Path(top).resolve() / f'{k:05d}' / 'x'
            directory.mkdir(parents=True)
            (directory / 'x.alc').write_bytes(texts[k].encode('utf8', 'surrogateescape'))
            run = subprocess.run([str(command), 'x.alc'], cwd=directory, capture_output=True, env=environment, timeout=600)
            said = run.stdout.replace(str(directory).encode(), b'D').replace(str(directory.parent).encode(), b'P')
            return hashlib.sha256(said.replace(str(Path(top).resolve()).encode(), b'T')).hexdigest()
        with ThreadPoolExecutor(threads.count()) as pool:
            return list(pool.map(one, range(len(texts))))


# Of the texts check refuses, every SAMPLE-th is checked without --json as
# well as with it (the others' plain message is told from their diagnostic).
SAMPLE = 16


def told(described):
    """The plain message alchem check gives where alchem check --json gave
    described: each diagnostic as file:line:column: message on a line of its
    own; None where described is not lines of such diagnostics."""
    lines = []
    for line in described.splitlines():
        if not line.strip():
            continue
        try:
            j = json.loads(line)
        except ValueError:
            return None
        if not isinstance(j, dict) or set(j) != {'file', 'line', 'column', 'message'} or not all(isinstance(j[k], int) and j[k] > 0 for k in ('line', 'column')):
            return None
        lines.append(f"{j['file']}:{j['line']}:{j['column']}: {j['message']}\n")
    return ''.join(lines) if lines else None


def checked(command, texts, pinned=False, flags=()):
    """What `check` says of each text as the file x.alc of a directory of
    its own: the status and the standard error, with the directory as D,
    the one above it as P and the one above that as T.
    The pinned command is given the Go toolchain, kept from the network."""
    environment = dict(os.environ, GOTOOLCHAIN='local', GOPROXY='off', GOFLAGS='-mod=mod') if pinned else {'PATH': '/usr/bin:/bin', 'HOME': os.environ.get('HOME', '/')}
    with tempfile.TemporaryDirectory(prefix='alchem-check-') as top:
        def one(k):
            directory = Path(top).resolve() / f'{k:05d}' / 'x'
            directory.mkdir(parents=True)
            (directory / 'x.alc').write_bytes(texts[k].encode('utf8', 'surrogateescape'))
            run = subprocess.run([str(command), 'check', *flags, 'x.alc'], cwd=directory, capture_output=True, env=environment, timeout=600)
            said = run.stderr.decode('utf8', 'replace').replace(str(directory), 'D').replace(str(directory.parent), 'P')
            return [run.returncode, said.replace(str(Path(top).resolve()), 'T').replace(top, 'T')]
        with ThreadPoolExecutor(threads.count()) as pool:
            return list(pool.map(one, range(len(texts))))


# What is said of a program the native compiler or bundler refuses that the
# front end does not explain (spec/alchem-commands.md): never an answer
# recorded (scripts/generate-front-end-cases.py, answer).
UNEXPLAINED = ('E_COMPILE: ', 'E_BUNDLE: ')
# The texts whose check alchem answers with a failure to compile a program
# it took: each keeps the answer it had, and is held to fail so still,
# until it is mended and struck. By name, with the cause.
DIFFERENT = {
}
# The same of the probes, by probe_key.
PROBES_DIFFERENT = {
}
# How many the two lists may hold, at the most: the count may only come down.
LISTED = 0


def probe_key(text):
    """A probe's name in PROBES_DIFFERENT: the start of its text's SHA-256."""
    return hashlib.sha256(text.encode('utf8', 'surrogateescape')).hexdigest()[:16]


def unexplained(seen):
    return any(word in seen[1] for word in UNEXPLAINED)


def held_to(seen, recorded, cause):
    """What is wrong of an answer of check: seen against the recorded one,
    or, of a text listed with cause, that it no longer fails to compile as
    it did (mended, so to be struck, or changed)."""
    if cause is None:
        return None if seen == recorded else ('check', seen, recorded)
    if seen == recorded:
        return ('listed as failing to compile, and answered as recorded: strike it', cause)
    return None if unexplained(seen) else ('listed as failing to compile, and answered otherwise', cause, seen, recorded)


def examples():
    bare = [1, 'D/x.alc:2:3: E_COMPILE: the native compiler does not take something in Main.main/0\n']
    plain = [1, 'D/x.alc:2:3: undefined function f\n']
    assert held_to(plain, plain, None) is None
    assert held_to([0, ''], plain, None) == ('check', [0, ''], plain)
    assert held_to(bare, [0, ''], 'why') is None
    assert held_to([0, ''], [0, ''], 'why')[0].endswith('strike it')
    assert held_to(plain, [0, ''], 'why')[0] == 'listed as failing to compile, and answered otherwise'
    assert len(probe_key('x')) == 16



# A parse tree as its program, for the formatter's checks: positions and
# comments left out, a call written without brackets as one with them
# (Op "bare", which mix format also brackets), and a statement that only
# holds a bracketed block, (if ... end) as an else branch, as that block
# (Elixir's tree has no brackets either). Nothing else is forgiven.
CANON_BLOCKS = ('if', 'case', 'cond', 'with', 'try', 'receive', 'for')


def canonical(o):
    if isinstance(o, dict):
        expr = o.get('Expr')
        if o.get('Kind') == 'call' and isinstance(expr, dict) and expr.get('Kind') == 'value' and len(expr.get('Body') or []) == 1 and not o.get('Pattern') and not o.get('Name'):
            inner = expr['Body'][0]
            if isinstance(inner, dict) and inner.get('Kind') in CANON_BLOCKS:
                return canonical(inner)
        out = {}
        for k, v in o.items():
            if k in ('Comments', 'Closing', 'Notes') or k.endswith('Line') or k.endswith('Column'):
                continue
            out[k] = canonical('' if k == 'Op' and v in ('keywords', 'bare') else v)
        return out
    if isinstance(o, list):
        return [canonical(v) for v in o]
    if isinstance(o, str):
        return re.sub(r'\$\d+_\d+', '$P', o)
    return o


def program(line):
    """The canonical program of a parser-dump line, None for a refusal."""
    if not line:
        return None
    j = json.loads(line.decode('utf8', 'surrogateescape'))
    return None if len(j) < 2 or j[1] == 'error' else json.dumps(canonical(j[1:]), sort_keys=True)


def formatted_text(line):
    """The text of a format-dump line, None for a refusal."""
    if not line:
        return None
    j = json.loads(line.decode('utf8', 'surrogateescape'))
    return j[1] if len(j) == 2 and isinstance(j[1], str) else None


# Texts whose formatting may still change their program or not settle on
# a second pass, with why. Only ever shrinks.
UNKEPT = {}


def verify(compiler, part=None):
    held = cases()
    with tempfile.TemporaryDirectory(prefix='alchem-front-end-') as top:
        base = Path(top)
        # The standalone dump tools read the texts. Only check needs the CLI.
        tools = list(DUMPS) if part != 'check' else []
        if part != 'texts':
            tools.append('loaded-dump')
        alchem = built(compiler, base, tools, command=part != 'texts')
        if part != 'check':
            if part == 'texts':
                assert not (base / 'alchem').exists(), 'the text dumps never run the command'
            paths = []
            for k, case in enumerate(held):
                path = base / 'texts' / f'{k:05d}.alc'
                path.parent.mkdir(exist_ok=True)
                path.write_bytes(case['text'].encode('utf8', 'surrogateescape'))
                paths.append(path)
            tokens, trees, formats, modules = dumped(base, paths)
            refused = 0
            for path, case in zip(paths, held):
                assert digest(tokens.get(str(path), b''), path) == case['tokens'], ('tokens', case['name'])
                assert digest(trees.get(str(path), b''), path) == case['tree'], ('tree', case['name'])
                assert digest(formats.get(str(path), b''), path) == case['format'], ('format', case['name'])
                assert digest(modules.get(str(path), b''), path) == case['module'], ('module', case['name'])
                refused += case['refused']
            # The formatter keeps every program: what it writes parses to the
            # same program (canonical), and formatting that again changes nothing.
            # Several spellings can give exactly the same bytes. Parse and
            # format those bytes once more, comparing every original tree
            # separately. Both dumps depend only on the file contents.
            again = []
            by_text = {}
            for path in paths:
                text = formatted_text(formats.get(str(path)))
                if text is not None:
                    if text not in by_text:
                        once = base / 'formatted' / path.name
                        once.parent.mkdir(exist_ok=True)
                        once.write_text(text, encoding='utf8', errors='surrogateescape')
                        by_text[text] = once
                    again.append((path, by_text[text]))
            # Every distinct result needs one independent second pass: all of
            # them in the nightly and requested runs, and one in SECOND on a
            # pull request, where the job "Formatter round trips"
            # (harness/check_format.py) formats every program twice.
            distinct = list(by_text.values())
            assert len(distinct) == len({path.read_bytes() for path in distinct})
            twice = distinct if os.environ.get('ALCHEM_EVERY_GATE') else distinct[::SECOND]
            looked_at = set(twice)
            again = [(path, once) for path, once in again if once in looked_at]
            trees2, formats2 = dumped(base, twice, ('parser-dump', 'format-dump'))
            unkept = []
            for path, once in again:
                if path.name in UNKEPT:
                    continue
                if program(trees.get(str(path))) != program(trees2.get(str(once))):
                    unkept.append(('program', path.name))
                elif formatted_text(formats2.get(str(once))) != once.read_text(encoding='utf8', errors='surrogateescape'):
                    unkept.append(('second format', path.name))
            assert not unkept, ('formatting changes these programs or does not settle', unkept[:20], len(unkept))
            kept = len(again)
            print(f'{kept} formatted inputs, {len(twice)} distinct second passes')
        if part != 'texts':
            # The program the loader gives the checker, for every text the
            # loader is followed to its end for here: the recorded one, byte for
            # byte.
            followed = 0
            # The loader and the four sweeps of check run at once; each is checked
            # in the order written here.
            refusing = [case for case in held if case['check'][0] != 0]
            accepting = [case for case in held if case['check'][0] == 0]
            probes = json.loads(PROBES.read_text())
            texts = [case['text'] for case in refusing]
            # A refused text's plain message is its --json diagnostic written
            # as a line (told): the refused texts are checked once, with
            # --json, and every SAMPLE-th of them, and any whose diagnostic is
            # not such a line, without it as well, where the two must agree.
            sampled = list(range(0, len(texts), SAMPLE))
            with ThreadPoolExecutor(5) as pool:
                sweeps = [pool.submit(loaded, base / 'loaded-dump', [case['text'] for case in held]),
                          pool.submit(checked, alchem, [texts[k] for k in sampled]), pool.submit(checked, alchem, texts, flags=('--json',)),
                          pool.submit(checked, alchem, [case['text'] for case in accepting]),
                          pool.submit(checked, alchem, [probe['text'] for probe in probes])]
                seen_loaded, seen_sampled, seen_described, seen_accepting, seen_probes = (sweep.result() for sweep in sweeps)
            seen_refusing = [None if told(described[1]) is None else [described[0], told(described[1])] for described in seen_described]
            for k, seen in zip(sampled, seen_sampled):
                if seen_refusing[k] is not None:
                    assert seen == seen_refusing[k], ('check and check --json differ', refusing[k]['name'], seen, seen_described[k])
                seen_refusing[k] = seen
            untold = [k for k, seen in enumerate(seen_refusing) if seen is None]
            for k, seen in zip(untold, checked(alchem, [texts[k] for k in untold])):
                seen_refusing[k] = seen
            for case, seen in zip(held, seen_loaded):
                if seen != case['skipped']:
                    assert seen == case['loaded'], ('loaded', case['name'])
                    followed += 1
            # check: the recorded answer for every text, and with --json the
            # recorded diagnostic of a refused one, but for those listed as
            # failing to compile (DIFFERENT), which must fail so still.
            examples()
            spec = spec_from_file_location('generate_front_end_cases', ROOT / 'scripts/generate-front-end-cases.py')
            recorder = module_from_spec(spec)
            spec.loader.exec_module(recorder)
            recorder.examples()
            assert set(DIFFERENT) <= {case['name'] for case in held}, ('listed and not held', sorted(set(DIFFERENT) - {case['name'] for case in held}))
            assert set(PROBES_DIFFERENT) <= {probe_key(probe['text']) for probe in probes}, 'a listed probe is not held'
            assert len(DIFFERENT) + len(PROBES_DIFFERENT) <= LISTED, f'{len(DIFFERENT) + len(PROBES_DIFFERENT)} texts listed as failing to compile, more than {LISTED}'
            wrong = []
            for case, seen, described in zip(refusing, seen_refusing, seen_described):
                found = held_to(seen, case['check'], DIFFERENT.get(case['name']))
                if found is None and case['name'] not in DIFFERENT and described != case['described']:
                    found = ('check --json', described, case['described'])
                if found is not None:
                    wrong.append((case['name'],) + found)
            for case, seen in zip(accepting, seen_accepting):
                found = held_to(seen, case['check'], DIFFERENT.get(case['name']))
                if found is not None:
                    wrong.append((case['name'],) + found)
            for probe, seen in zip(probes, seen_probes):
                found = held_to(seen, probe['check'], PROBES_DIFFERENT.get(probe_key(probe['text'])))
                if found is not None:
                    wrong.append((probe['text'],) + found)
            assert not wrong, (len(wrong), wrong[:5])
    if part != 'check':
        print(f'PASS front_end: {len(held)} texts lexed, parsed, formatted and lowered as recorded, byte for byte; the {kept} it formats keep their program when formatted and do not change when formatted again')
    if part != 'texts':
        print(f'PASS front_end, check: of {len(held)} texts, {followed} loaded as recorded; check gives the recorded answer for each, and the recorded --json diagnostic for the {len(refusing)} it refuses, and the recorded answer for each of the {len(probes)} probes of the walk over function bodies, but for {len(DIFFERENT) + len(PROBES_DIFFERENT)} listed as failing to compile; of the refused texts {len(sampled) + len(untold)} checked without --json too, the others told from their diagnostic')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
