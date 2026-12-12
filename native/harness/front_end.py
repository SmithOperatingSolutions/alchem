#!/usr/bin/env python3
"""The front end of alchem (tools/alchem-lexer.alc, tools/alchem-parse.alc)
and its formatter (tools/alchem-format.alc) against the pinned compiler's
lexer, parser and formatter (spec/alchem-front-end.md).

harness/front-end-cases.json.xz holds source texts and, for each, the
SHA-256 of what the pinned lexer, parser and formatter give for it as
JSON: the tokens and comments, the tree ParseSyntax gives or its message,
the text Format gives or its message, and the tree ParseModule lowers for
the checker or its message (scripts/generate-front-end-cases.py
makes the file). The texts are the repository's source files as they were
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
from elixir_forms import started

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
# front end does not explain (spec/alchem-commands.md).
UNEXPLAINED = ('E_COMPILE: ', 'E_BUNDLE: ')
# extern is out of the language (#89): of a text that has one, check says
# so, whatever the pinned compiler, which still takes it, says of the text.
EXTERN = 'extern is no longer in the language: '


# A module's name written as a value is its atom, as in Elixir
# (AlchemTyping.module_atom): where the pinned checker said such a name is
# undefined, check takes it and goes on to what follows.
# [] or %{} nothing types, which Elixir takes: taken, or refused for what
# follows.
EMPTY = re.compile(r': empty (list|map) requires an expected (list|map) type\n$')
MODULE_ATOM = re.compile(r':\d+:\d+: undefined binding [A-Z]\w*(?:\.[A-Z]\w*)*\n$')


def quiet(seen, text, pinned=None):
    """What check may say that is not the pinned compiler's word: nothing,
    its own message, that an extern the text has is gone, what follows a
    module's name the pinned checker did not take, anything of a text
    that calls a function whose result follows Elixir where the pinned
    one's did not (elixir_forms.started), or of one whose refusal was a
    value read from a call that gives nothing, Elixir's :ok (VOIDED), or a
    string or sigil Elixir reads otherwise (STRUNG), or a condition, !, &&
    or || of a value that is not a boolean (TRUTHY), or that length is of a
    map or a tuple (SIZED), or that what ends in IO.puts is asked for the
    empty tuple (ASKED)."""
    return (seen[0] == 0 or any(word in seen[1] for word in UNEXPLAINED) or (EXTERN in seen[1] and 'extern ' in text)
            or (pinned is not None and pinned[0] != 0 and bool(MODULE_ATOM.search(pinned[1]))) or started(text)
            or (pinned is not None and pinned[0] != 0 and bool(EMPTY.search(pinned[1])))
            or (pinned is not None and pinned[0] != 0 and RESCUED in seen[1])
            or (pinned is not None and pinned[0] != 0 and pinned[1].endswith(STATEMENT))
            or (pinned is not None and pinned[0] != 0 and bool(MIXED.search(pinned[1])))
            or (pinned is not None and pinned[0] != 0 and bool(VOIDED.search(pinned[1])))
            or (pinned is not None and pinned[0] != 0 and bool(SIGILED.search(pinned[1])))
            or (pinned is not None and pinned[0] != 0 and bool(STRUNG.search(pinned[1])))
            or (pinned is not None and pinned[0] != 0 and bool(TRUTHY.search(pinned[1])))
            or bool(SIZED.search(seen[1])) or bool(ASKED.search(seen[1])))
# A for or a function that ends in IO.puts, which gives Elixir's :ok,
# where the empty tuple is asked of it, which the pinned compiler made it
# give: refused with its place and the type to write, whatever the pinned
# compiler says of the text.
ASKED = re.compile(r"^[^\n]*:\d+:\d+: this (for|function) ends in what gives :ok, as Elixir's does, and [^\n]* asks for the empty tuple: write atom for what it gives[^\n]*\n$")
# length of a map or a tuple, which the pinned compiler counted and Elixir
# raises ArgumentError for: refused with its place and the size to write,
# whatever the pinned compiler says of the text.
SIZED = re.compile(r"^[^\n]*:\d+:\d+: length requires a list, found (map|tuple)\[[^\n]*: a (map|tuple)'s size is (map|tuple)_size\((map|tuple)\)\n$")
# A condition, !, && or || of a value that is not a boolean, which Elixir
# takes as true unless nil or false: taken, or the text refused for what
# follows.
TRUTHY = re.compile(r': (if requires boolean condition|unary not requires boolean|boolean operator requires booleans)\n$')
# A ~c that interpolates and ~W, which Elixir takes: taken, or the text
# refused for what follows.
# A string or a sigil with a line break, or an escape Elixir reads as its
# character, which Elixir takes: taken, or the text refused for what
# follows (an unterminated string is said where it starts).
STRUNG = re.compile(r': (unsupported syntax: )?(newline in (string|sigil)|invalid string: invalid syntax|invalid escape [^\n]*)\n$')
SIGILED = re.compile(r': (~c does not interpolate|unknown sigil ~W: [^\n]*)\n$')
# A call of no value whose value is read, IO.puts(text) among them, which is
# Elixir's :ok: taken, or the text refused for what follows.
VOIDED = re.compile(r'(: \S+ returns no value|: IO\.puts/1 is undefined; IO\.puts takes 2 arguments)\n$')
# Arms of an if, case or with that give plain values of several types,
# which Elixir takes: taken, or the text refused for what follows.
MIXED = re.compile(r': expected (string|integer|float|boolean|atom), found (string|integer|float|boolean|atom)\n$')
# An expression written as a statement, which Elixir takes: taken, or the
# text refused for what follows.
STATEMENT = ': expected binding or function call\n'
# A rescue arm's name that the arm gives on is Elixir's RuntimeError, where
# the pinned checker's is the message: said of where it is used so.
RESCUED = 'RuntimeError.RuntimeError'
# How many of the texts the pinned compiler refuses check explains as it
# does, at the least: the count may only grow.
# (Ten fewer since File's results are Elixir's: a text that used one as a
# result of a text reason is refused for that first. Two fewer since an
# expression is a statement, as in Elixir: the pinned compiler refused a
# value written as one, which check takes. One fewer since a call of a
# name ending in ? or ! on a value parses, x.contains?(y), as in Elixir.
# One fewer since IO.puts(text) where its value is read is Elixir's :ok.
# Thirty-six fewer since a string or sigil goes on past a line break and
# takes Elixir's escapes: the pinned compiler's newline in string, and
# its invalid escapes, are taken or said otherwise (STRUNG). One fewer since
# !, if, && and || take any value as Elixir's do: a broken text's ! of an
# integer is taken, and the text refused for what follows (TRUTHY). Two
# fewer since length takes a list alone: a broken text that takes the
# length of a tuple is refused for that first (SIZED).)
EXPLAINED = 1952
# And of the probes, how many check answers as the pinned command does.
# Four the pinned command refused compare an integer with a string in a
# test's assert, which Elixir takes (false), as check now does. Twelve it
# refused for a [] nothing types, which Elixir takes, are taken, or refused
# for what follows. Two bind a rescue arm's name the arm gives on, Elixir's
# RuntimeError now, and are refused for that where it is used as text. Two
# write a value as a statement, which Elixir takes, and are refused for
# what follows it.
# Four name a version's pre-release, which holds a number as an integer, as
# Elixir's: check says the type it has now. Three give plain values of
# several types from the arms of a with, which Elixir takes, and are
# refused for what follows. Six give an integer from a try's body and a
# string from its rescue or catch, which Elixir takes (#351): taken, or
# refused for what follows.
# Two write a ~c that interpolates or a ~W, which Elixir takes.
PROBED = 392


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
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-front-end-') as top:
        base = Path(top)
        alchem = base / 'alchem'
        # alchem first (its build changes the working directory, which a
        # bundle names files by), then the dumps at once: the four of the
        # texts' part, the loader's for the check's (part: 'texts', 'check'
        # or, with none, both).
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        tools = [name for name in ('lexer-dump', 'parser-dump', 'format-dump', 'module-dump') if part != 'check'] + (['loaded-dump'] if part != 'texts' else [])
        with ThreadPoolExecutor(5) as pool:
            for done in [pool.submit(builder.build_tool, compiler, ROOT / 'scripts' / (name + '.alc'), base / name) for name in tools]:
                done.result()
        if part != 'check':
            paths = []
            for k, case in enumerate(held):
                path = base / 'texts' / f'{k:05d}.alc'
                path.parent.mkdir(exist_ok=True)
                path.write_bytes(case['text'].encode('utf8', 'surrogateescape'))
                paths.append(path)
            # Each dump over a share of the texts, all at once: a dump's lines are
            # by file name, so the shares join.
            shares = max(1, threads.count())
            with ThreadPoolExecutor(threads.count()) as pool:
                runs = {name: [pool.submit(lines, base / name, paths[i::shares]) for i in range(shares)] for name in ('lexer-dump', 'parser-dump', 'format-dump', 'module-dump')}
                tokens, trees, formats, modules = ({k: v for run in runs[name] for k, v in run.result().items()} for name in ('lexer-dump', 'parser-dump', 'format-dump', 'module-dump'))
            refused = 0
            for path, case in zip(paths, held):
                assert digest(tokens.get(str(path), b''), path) == case['tokens'], ('tokens', case['name'])
                assert digest(trees.get(str(path), b''), path) == case['tree'], ('tree', case['name'])
                assert digest(formats.get(str(path), b''), path) == case['format'], ('format', case['name'])
                assert digest(modules.get(str(path), b''), path) == case['module'], ('module', case['name'])
                refused += case['refused']
            # The formatter keeps every program: what it writes parses to the
            # same program (canonical), and formatting that again changes nothing.
            again = []
            for path in paths:
                text = formatted_text(formats.get(str(path)))
                if text is not None:
                    once = base / 'formatted' / path.name
                    once.parent.mkdir(exist_ok=True)
                    once.write_text(text, encoding='utf8', errors='surrogateescape')
                    again.append((path, once))
            twice = [once for _, once in again]
            with ThreadPoolExecutor(threads.count()) as pool:
                runs = {name: [pool.submit(lines, base / name, twice[i::shares]) for i in range(shares)] for name in ('parser-dump', 'format-dump')}
                trees2, formats2 = ({k: v for run in runs[name] for k, v in run.result().items()} for name in ('parser-dump', 'format-dump'))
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
        if part != 'texts':
            # The program the loader gives the checker, for every text the
            # loader is followed to its end for here: the pinned one, byte for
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
            # check: the pinned message for every text the pinned compiler
            # refuses, and with --json its diagnostic, or none where the front
            # end does not reach the reason.
            explained = 0
            for case, seen, described in zip(refusing, seen_refusing, seen_described):
                if seen == case['check']:
                    explained += 1
                    assert described == case['described'], ('check --json', case['name'], described, case['described'])
                else:
                    assert quiet(seen, case['text'], case['check']), ('check', case['name'], seen, case['check'])
            assert explained >= EXPLAINED, f'check explains {explained} of the {len(refusing)} refused texts, fewer than {EXPLAINED}'
            # And no text the pinned compiler accepts is refused with a reason.
            for case, seen in zip(accepting, seen_accepting):
                assert quiet(seen, case['text']), ('check of an accepted text', case['name'], seen)
            # The probes: the pinned answer, or none.
            answered = 0
            for probe, seen in zip(probes, seen_probes):
                if seen == probe['check']:
                    answered += 1
                else:
                    assert quiet(seen, probe['text'], probe['check']), ('check of a probe', probe['text'], seen, probe['check'])
            assert answered >= PROBED, f'check answers {answered} of the {len(probes)} probes as the pinned command does, fewer than {PROBED}'
    if part != 'check':
        print(f'PASS front_end: {len(held)} texts lexed, parsed, formatted and lowered as the pinned compiler lexes, parses, formats and lowers them, byte for byte; the {kept} it formats keep their program when formatted and do not change when formatted again; {refused} of them refused with its message')
    if part != 'texts':
        print(f'PASS front_end, check: of {len(held)} texts, {followed} loaded as its loader loads them; check gives the pinned message and --json diagnostic for {explained} of the {len(refusing)} texts the pinned compiler refuses, and no other message, and refuses none of the {len(accepting)} it accepts; {answered} of {len(probes)} probes of the walk over function bodies answered as the pinned command answers them; of the refused texts {len(sampled) + len(untold)} checked without --json too, the others told from their diagnostic')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
