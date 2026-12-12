#!/usr/bin/env python3
"""Regenerate harness/front-end-cases.json.xz for the front_end gate
(harness/front_end.py). Not used by normal builds.

    generate-front-end-cases.py COMPILER            the texts held, recorded again
    generate-front-end-cases.py COMPILER FILE...    texts made anew of the files
    generate-front-end-cases.py --examples

The texts are the files given, five broken copies of each, made with a
fixed seed, three copies written otherwise than the formatter writes
them, and up to four copies with a comment put before a line that the
formatter takes. For each, the SHA-256 of what alchem's lexer, parser,
formatter and lowering give for it (scripts/lexer-dump.alc,
scripts/parser-dump.alc, scripts/format-dump.alc, scripts/module-dump.alc)
and of the program its loader gives the checker (scripts/loaded-dump.alc)
is written, and what `alchem check` says of it as a file of its own, and
with --json (front_end.checked): all built by COMPILER, from the current
tree. They are alchem's own answers, of which it is the source.

The file was first recorded of the pinned Go command's lexer, parser,
formatter, lowering, loader and check; harness/front_end.py says where
alchem's answers came to part from those. A text alchem's check answers
with a failure to compile a program it took (front_end.UNEXPLAINED) is
never recorded so: it keeps the answer it had, and must be listed in
front_end.DIFFERENT with its cause, or, a text made anew, is left out."""
from pathlib import Path
import json
import lzma
import os
import hashlib
import random
import re
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'harness'))
import front_end

SIGNS = ['(', ')', '[', ']', '{', '}', 'do', 'end', ',', '=', '->', '"', '%', '@', '|', '#{', '~r/', '\\\\', ':', '!', '.']


def broken(text, rng):
    """Five broken copies of a text."""
    lines = text.split('\n')
    out = []
    for kind in range(5):
        if kind == 0 and len(lines) > 3:
            i = rng.randrange(1, len(lines) - 1)
            out.append('\n'.join(lines[:i] + lines[i + 1:]))
        elif kind == 1:
            out.append(text[:rng.randrange(len(text))])
        elif kind == 2:
            i = rng.randrange(len(text))
            out.append(text[:i] + rng.choice(SIGNS) + text[i:])
        elif kind == 3 and len(lines) > 3:
            i, j = rng.randrange(1, len(lines) - 1), rng.randrange(1, len(lines) - 1)
            swapped = lines[:]
            swapped[i], swapped[j] = swapped[j], swapped[i]
            out.append('\n'.join(swapped))
        else:
            i = rng.randrange(len(text))
            out.append(text[:i] + text[min(len(text), i + rng.randrange(1, 12)):])
    return out


def unformatted(text):
    """Three copies of a text written otherwise than the formatter writes it."""
    lines = text.split('\n')
    return ['\n'.join(line.lstrip(' ') for line in lines),
            '\n'.join(('      ' + line + '   ' if line.strip() else line) for line in lines).replace(', ', ','),
            '\n'.join(re.sub(r' (\|>|<>|\+\+|==|=|->) ', r'  \1  ', line) + ('\n' if k % 5 == 0 else '') for k, line in enumerate(lines) if line.strip())]


def answer(seen, described, old):
    """What is written of a text whose check alchem answers with seen (and
    with --json, described), where old is what was written of it before
    (None for a text made anew): alchem's answer, or the one it had where
    alchem's is a failure to compile a program it took, which is then a
    difference to list; None where there is none to keep."""
    if not any(word in seen[1] for word in front_end.UNEXPLAINED):
        return seen, described, False
    if old is None:
        return None
    return old['check'], old['described'], True


def examples():
    bare = [1, 'D/x.alc:2:3: E_COMPILE: the native compiler does not take something in Main.main/0\n']
    plain = [1, 'D/x.alc:2:3: undefined function f\n']
    old = {'check': plain, 'described': [1, '{}']}
    assert answer([0, ''], [0, ''], old) == ([0, ''], [0, ''], False)
    assert answer(plain, [1, 'j'], None) == (plain, [1, 'j'], False)
    assert answer(bare, [1, 'j'], old) == (plain, [1, '{}'], True)
    assert answer(bare, [1, 'j'], None) is None
    assert answer([1, 'E_BUNDLE: x\n'], [1, 'j'], old) == (plain, [1, '{}'], True)


def recorded(compiler, named, old):
    """The cases of the texts named (name, text), recorded of the alchem
    and the dumps the compiler builds; old is what was written before, by
    name."""
    with tempfile.TemporaryDirectory() as d:
        base = Path(d)
        alchem = front_end.built(compiler, base, list(front_end.DUMPS) + ['loaded-dump'])
        paths = written(base, [text for _, text in named], 'texts')
        texts = [text for _, text in named]
        loads = front_end.loaded(base / 'loaded-dump', texts)
        skipped = hashlib.sha256(b'["x.alc","skipped"]\n').hexdigest()
        checks = front_end.checked(alchem, texts)
        described = front_end.checked(alchem, texts, flags=('--json',))
        tokens, trees, formats, modules = front_end.dumped(base, paths)
        held, kept, left = [], [], []
        for path, (shown, text), check, description, load in zip(paths, named, checks, described, loads):
            given = answer(check, description, old.get(shown))
            if given is None:
                left.append(shown)
                continue
            if given[2]:
                kept.append(shown)
            tree = trees[str(path)]
            held.append({'name': shown, 'text': text, 'tokens': front_end.digest(tokens[str(path)], path), 'tree': front_end.digest(tree, path),
                         'format': front_end.digest(formats[str(path)], path),
                         'module': front_end.digest(modules[str(path)], path),
                         'check': given[0], 'described': given[1], 'loaded': load, 'skipped': skipped,
                         'refused': 1 if json.loads(tree.decode('utf8', 'replace'))[1] == 'error' else 0})
    unlisted = sorted(set(kept) - set(front_end.DIFFERENT))
    assert not unlisted, ('alchem check fails to compile these, which keep the answer they had: list each in front_end.DIFFERENT with its cause', unlisted)
    for shown in left:
        print('left out, as alchem check fails to compile it:', shown)
    return held


def written(base, texts, folder):
    paths = []
    for k, text in enumerate(texts):
        path = base / folder / f'{k:05d}.alc'
        path.parent.mkdir(exist_ok=True)
        path.write_bytes(text.encode('utf8', 'surrogateescape'))
        paths.append(path)
    return paths


def made(compiler, files):
    """The texts made anew of the files: each, broken, unformatted and
    commented where alchem's formatter takes the comment."""
    rng = random.Random(7)
    named, sources = [], []
    for name in files:
        text = Path(name).read_bytes().decode('utf8', 'surrogateescape')
        if not text or len(text) > 60000:
            continue
        shown = os.path.relpath(name, ROOT)
        sources.append((shown, text))
        named.append((shown, text))
        named += [(f'{shown} (broken {k + 1})', b) for k, b in enumerate(broken(text, rng))]
        named += [(f'{shown} (unformatted {k + 1})', u) for k, u in enumerate(unformatted(text))]
    with tempfile.TemporaryDirectory() as d:
        base = Path(d)
        front_end.built(compiler, base, ['format-dump'])
        # Four copies of each source with a comment put before one of its
        # lines, at that line's indentation, of those the formatter takes:
        # where it keeps comments (#40, #42).
        candidates = []
        for shown, text in sources:
            lines = text.split('\n')
            for i in range(1, len(lines) - 1, max(1, (len(lines) - 2) // 24)):
                pad = len(lines[i]) - len(lines[i].lstrip(' '))
                candidates.append((shown, '\n'.join(lines[:i] + [' ' * pad + '# a comment here'] + lines[i:])))
        tried_paths = written(base, [text for _, text in candidates], 'candidates')
        tried = front_end.lines(base / 'format-dump', tried_paths)
        taken = {}
        for path, (shown, text) in zip(tried_paths, candidates):
            if json.loads(tried[str(path)].decode('utf8', 'replace'))[1] != 'error':
                taken.setdefault(shown, []).append(text)
    for shown, _ in sources:
        found = taken.get(shown, [])
        for k, text in enumerate(found[::max(1, len(found) // 4)][:4]):
            named.append((f'{shown} (commented {k + 1})', text))
    return named


def main(arguments):
    if arguments == ['--examples']:
        examples()
        print('generate-front-end-cases.py: examples hold')
        return
    if not arguments:
        raise SystemExit(__doc__)
    compiler, files = Path(arguments[0]).resolve(), arguments[1:]
    old = {case['name']: case for case in front_end.cases()} if front_end.CASES.exists() else {}
    named = made(compiler, files) if files else [(case['name'], case['text']) for case in front_end.cases()]
    held = recorded(compiler, named, old)
    front_end.CASES.write_bytes(lzma.compress(json.dumps(held).encode('utf8', 'surrogateescape'), preset=9))
    print(f'wrote {front_end.CASES.relative_to(ROOT)}: {len(held)} texts, {sum(c["refused"] for c in held)} refused, {front_end.CASES.stat().st_size} bytes')


if __name__ == '__main__':
    main(sys.argv[1:])
