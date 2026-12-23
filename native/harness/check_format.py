"""Full formatter checks for front-end changes and scheduled builds.

Run from native with python3 harness/check_format.py build/dev/alchem.
The nightly fixtures gate already runs all the formatted Alchem programs.
"""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import argparse
import difflib
import json
import re
import runpy
import shutil
import subprocess
import tempfile
import textwrap

import formatted
import front_end
import module_shapes
import nested_forms
import random_forms

ROOT = Path(__file__).resolve().parents[1]


MAILBOX = ('assert_receive', 'refute_receive', 'assert_received', 'refute_received')


def mailbox_pattern(pattern):
    # An assertion binds the matched message to a generated local.
    if pattern['Kind'] == 'as' and re.fullmatch(r'received_\d+_\d+', pattern['Children'][-1]['Name']):
        pattern = pattern['Children'][0]
    if pattern['Kind'] == 'literal':
        return ['literal', pattern['Value']]
    if pattern['Kind'] == 'tuple':
        return ['tuple', [mailbox_pattern(p) for p in pattern.get('Children') or pattern.get('Args') or []]]
    if pattern['Kind'] in ('wildcard', 'name'):
        return ['name', pattern['Name'] or '_']
    return normalized(pattern)


def normalized(node):
    """Discard layout, keeping operators, literal values and operand order."""
    if isinstance(node, list):
        # A body that is one block in brackets, fn n -> (a = n; a) end, is
        # written as its statements, as mix format writes it.
        only = node[0] if len(node) == 1 and isinstance(node[0], dict) else {}
        held = only.get('Expr') or {}
        if only.get('Kind') == 'call' and held.get('Kind') == 'value' and held.get('Name') == 'block':
            return normalized(held['Body'])
        return [normalized(x) for x in node]
    if not isinstance(node, dict):
        return node
    kind = node.get('Kind')
    name = node.get('Name')
    expr = node.get('Expr') or {}
    # Bare calls become bracketed. The parser expands bracketed mailbox
    # assertions into receive blocks and IO.puts into output statements.
    if kind == 'output':
        return ['output', normalized(expr)]
    if kind == 'call' and expr.get('Name') == 'IO.puts' and len(expr['Args']) == 1:
        return ['output', normalized(expr['Args'][0])]
    if kind == 'call' and expr.get('Name') in MAILBOX:
        return [expr['Name'], mailbox_pattern(expr['Args'][0]), normalized(expr['Args'][1:])]
    if kind == 'receive_block' and node.get('Declared') in MAILBOX:
        pattern = node['Arms'][0]['Pattern']
        return [node['Declared'], mailbox_pattern(pattern), normalized(node.get('Then') or [])]
    out = {}
    for k, v in node.items():
        if k in ('Leading', 'Trailing', 'Spelling', 'Signed',
                 'Grouped', 'Bracketed', 'Dotted', 'Quoted', 'Output',
                 'InBrackets', 'Closed', 'Crowded', 'KeywordBody', 'Called', 'HoleText', 'ValueBelow'):
            continue
        if k == 'Name' and kind == 'wildcard':
            v = ''
        if k == 'Declared' and v == 'do:':
            v = ''
        if k == 'WrittenLiteral' and v.startswith("'''"):
            # A charlist's heredoc, moved with the code around it.
            v = textwrap.dedent(v[4:])
        out[k] = normalized(v)
    return out


def alchem_trees(alchem, compiler, base):
    builder = runpy.run_path(str(ROOT / 'scripts/build-alchem.py'))
    dump = base / 'format-tree-dump'
    builder['build_tool'](compiler, ROOT / 'scripts/format-tree-dump.alc', dump)
    paths = [path for path in formatted.corpus() if path.endswith('.alc')]
    work = formatted.laid(base, 'trees', paths)
    for check in (False, True):
        done = formatted.fmt(alchem, work, paths, None, check)
        if done.returncode:
            raise SystemExit(done.stdout + done.stderr)
    # Keep the dumps bounded even for a large source tree.
    for i in range(0, len(paths), 24):
        batch = paths[i:i + 24]
        before = [formatted.REPOSITORY / path for path in batch]
        after = [work / path for path in batch]
        trees = front_end.lines(dump, before + after)

        def program(path):
            raw = json.loads(trees[str(path)].decode('utf8', 'surrogateescape'))
            return normalized(front_end.canonical(raw[1:]))

        for source, copy in zip(before, after):
            assert program(source) == program(copy), f'formatting changed the syntax tree of {source}'
    print(f'{len(paths)} formatted Alchem programs retain their syntax trees', flush=True)


BINARY = ('||', '|||', 'or', '&&', '&&&', 'and', '==', '!=', '=~', '===', '!==', '<', '>', '<=', '>=',
          '<<<', '>>>', '|>', 'in', 'not in', '^^^', '++', '--', '<>', '..', '+', '-', '*', '/', '**')
UNARY = ('-', '!', 'not ', '~~~')
# What only binds tighter than a pipe can stand at its right, and there a
# call must.
TIGHTER = ('in', 'not in', '^^^', '++', '--', '<>', '..', '+', '-', '*', '/', '**')


def operator_cases():
    """Every pair of binary operators, in both orders, and every unary
    one before and after each: a() + b() * c(), -a() ** b()."""
    cases = [f'a() {x} b() {y} c()' for x in BINARY for y in BINARY
             if not (x == '|>' and y in TIGHTER) and (x, y) != ('not in', 'in')]
    for x in BINARY:
        for u in UNARY:
            cases.append(f'{u}a() {x} b()')
            if x != '|>':
                cases.append(f'a() {x} {u}b()')
        cases += [f'@a {x} b()', f'a.f {x} b()', f'&(&1.f {x} b())']
    cases += [f'{u}{v}a()' for u in UNARY for v in UNARY if (u, v) != ('-', '-')]
    return cases


def written(e):
    """An Alchem expression as Elixir's quoted form nests it."""
    kind, left, right, args = e['Kind'], e.get('Left'), e.get('Right'), e.get('Args') or []
    if e.get('Pipe'):
        return ['|>', written(args[0]), written({**e, 'Pipe': False, 'Args': args[1:]})]
    if kind == 'call' and e.get('Op') == '=~':
        return ['=~', *map(written, args)]
    if kind == 'in':
        inside = ['in', written(left), written(right)]
        return ['not', inside] if e.get('Op') == 'not' else inside
    if kind == 'range':
        return ['..', written(left), written(right)]
    if kind == 'capture':
        return ['&', written(left)]
    if kind in ('binary', 'unary'):
        return joined([e.get('Spelled') or e['Op'], *map(written, [left, right] if kind == 'binary' else [left])])
    assert kind in ('call', 'name', 'constant', 'field') and not args, e
    return e['Name']


def joined(tree):
    """a ++ b ++ c gives the same from the left, as Alchem holds it, and
    from the right, as Elixir does: every tree as Elixir's."""
    if tree[0] in ('++', '<>') and isinstance(tree[1], list) and tree[1][0] == tree[0]:
        op, (_, first, second), last = tree
        return joined([op, first, joined([op, second, last])])
    return tree


def operator_table(compiler, base):
    builder = runpy.run_path(str(ROOT / 'scripts/build-alchem.py'))
    dump = base / 'operators-dump'
    builder['build_tool'](compiler, ROOT / 'scripts/format-tree-dump.alc', dump)
    cases = operator_cases()
    program = base / 'operators.alc'
    program.write_text('defmodule Main do\n  @a 1\n' + ''.join(
        f'  def f{i} do\n    {case}\n  end\n' for i, case in enumerate(cases)) + 'end\n')
    raw = json.loads(front_end.lines(dump, [program])[str(program)].decode())
    ours = [written(f['Body'][0]['Expr']) for f in raw[1]['Functions']]
    (base / 'operators.txt').write_text('\n'.join(cases))
    done = subprocess.run(['elixir', ROOT / 'scripts/operator-trees.exs', base / 'operators.txt'],
                          check=True, timeout=300, capture_output=True, text=True)
    theirs = [json.loads(line) for line in done.stdout.splitlines()]
    assert len(ours) == len(theirs) == len(cases)
    different = [(c, a, e) for c, a, e in zip(cases, ours, theirs) if a != e]
    assert not different, different
    print(f'{len(cases)} pairs of operators group as Elixir groups them', flush=True)


def elixir_scripts(alchem, base):
    original = ROOT / 'tests/elixir'
    copies = base / 'scripts'
    copies.mkdir()
    scripts = sorted(original.glob('*.exs'))
    assert scripts
    for script in scripts:
        shutil.copy(script, copies)
        given = script.with_suffix('.stdin')
        if given.exists():
            shutil.copy(given, copies)
    names = [s.name for s in scripts]
    for check in (False, True):
        done = formatted.fmt(alchem, copies, names, None, check)
        if done.returncode:
            raise SystemExit(done.stdout + done.stderr)
    subprocess.run(['elixir', ROOT / 'scripts/format-trees.exs', original, copies],
                   check=True, timeout=300)
    recorder = runpy.run_path(str(ROOT / 'scripts/generate-elixir-programs.py'))

    def compare(script):
        if script.read_bytes() == (copies / script.name).read_bytes():
            return None
        actual = recorder['answer']('elixir', copies / script.name)
        # Compare on the same host. The independent Elixir recording
        # job checks the originals against the pinned Linux results.
        expected = recorder['answer']('elixir', script)
        if actual != expected:
            return (script.name, recorder['differs'](expected, actual))

    with ThreadPoolExecutor(4) as pool:
        errors = [failure for failure in pool.map(compare, scripts) if failure]
    assert not errors, errors
    print(f'{len(scripts)} formatted scripts retain their Elixir trees, output and exit status', flush=True)


# How many of the forms within forms alchem fmt writes as mix format does,
# to the byte: only ever grows. Of the others the layout alone differs.
NESTED_AS_MIX = 4139
# How many of the programs of random_forms.py stand beside them.
RANDOM_FORMS = 600


# Functions with what Elixir has no word for, and their text: an fn with
# types, whose do and fn end at one end, within calls too long for a line.
TYPED = '''defmodule W do
  def one(e: string, n: integer): string do
    if n > 1 do
      packed(
        Enum.map(parts(e, "Args"), fn a ->
          from_column(
            2 * n + 1,
            fn(m: integer): string do
              expr(a, m)
            end
          )
        end),
        2 * n + 1
      )
    else
      ""
    end
  end

  def two(funs: list[string], own: map[string, string], names: string): list[string] do
    {names,
     Enum.uniq(
       Enum.flat_map(funs, fn fun ->
         unguessed_shapes(names, fun, Map.get(own, text(fun, "Name"), none_strings()))
       end)
     )}
  end
end
'''


def typed_functions(alchem, base):
    """TYPED stays as it is, and is what its functions on one line each are
    written as."""
    lines = [' '.join(line.split()) for line in TYPED.splitlines()]
    path = base / 'typed.alc'
    # (A body on one line has no comma or bracket at its line's end.)
    long = re.sub(r'\( ', '(', re.sub(r' \)', ')', ' '.join(lines).replace(' def two', '\n def two')))
    for text in (long + '\n', TYPED):
        path.write_text(text)
        done = subprocess.run([str(alchem), 'fmt', str(path)], capture_output=True, text=True, timeout=60)
        assert done.returncode == 0 and path.read_text() == TYPED, (done, path.read_text())


def shapes(alchem, base):
    """Whole modules as mix format writes them stay as they are, to the byte,
    in a script and in a .alc file."""
    for name in ('given', 'made'):
        (base / 'shapes' / name).mkdir(parents=True)
    texts = module_shapes.cases()
    for case, text in texts.items():
        for path in (base / 'shapes/given' / f'{case}.exs', base / 'shapes/made' / f'{case}.exs', base / 'shapes' / f'{case}.alc'):
            path.write_text(text)
    paths = [base / 'shapes/made' / f'{case}.exs' for case in texts] + [base / 'shapes' / f'{case}.alc' for case in texts]
    for path in paths:
        done = subprocess.run([str(alchem), 'fmt', str(path)], capture_output=True, text=True, timeout=60)
        text = texts[path.stem]
        assert done.returncode == 0 and path.read_text() == text, (path.name, done, ''.join(difflib.unified_diff(text.splitlines(True), path.read_text().splitlines(True))))
    said = subprocess.run(['elixir', ROOT / 'scripts/nested-forms.exs', base / 'shapes/given', base / 'shapes/made'], check=True, capture_output=True, text=True, timeout=600).stdout
    assert sorted(said.split('\n')) == sorted([f'{case} mix' for case in texts] + ['']), said
    print(f'{len(texts)} modules stay as mix format writes them, declarations and comments in their order', flush=True)


# How many of the repository's scripts alchem fmt writes as mix format does,
# to the byte: only ever grows.
SCRIPTS_AS_MIX = 562


def scripts_as_mix(alchem, base):
    """Each script of the repository, formatted, against what mix format makes
    of it: what is written as mix format writes it stays so."""
    listed = subprocess.run(['git', 'ls-files', '*.exs'], cwd=formatted.REPOSITORY, check=True, capture_output=True, text=True).stdout.split()
    folders = {name: base / 'as_mix' / name for name in ('given', 'made')}
    for name, folder in folders.items():
        folder.mkdir(parents=True)
        for path in listed:
            shutil.copy(formatted.REPOSITORY / path, folder / path.replace('/', '__'))

    def format_one(path):
        done = subprocess.run([str(alchem), 'fmt', str(path)], capture_output=True, text=True, timeout=60)
        if done.returncode:
            path.write_text('refused')

    with ThreadPoolExecutor(4) as pool:
        list(pool.map(format_one, sorted(folders['made'].iterdir())))
    said = subprocess.run(['elixir', ROOT / 'scripts/nested-forms.exs', folders['given'], folders['made']], check=True, capture_output=True, text=True, timeout=600).stdout
    told = dict(line.split() for line in said.splitlines())
    others = sorted(case for case, one in told.items() if one != 'mix')
    assert len(told) == len(listed) and len(told) - len(others) >= SCRIPTS_AS_MIX, (len(told) - len(others), others)
    print(f'{len(told) - len(others)} of {len(told)} scripts are written as mix format writes them', flush=True)


def nested(alchem, compiler, base):
    """Each form within each other: formatted, Elixir reads the same program,
    a second pass changes nothing, and what Elixir would read otherwise
    without its brackets alchem fmt would not have written."""
    folders = {name: base / 'nested' / name for name in ('given', 'made', 'typed', 'bare')}
    texts, bare = nested_forms.cases() | random_forms.cases(RANDOM_FORMS), nested_forms.cases(False)
    for name, folder in folders.items():
        folder.mkdir(parents=True)
        for case, text in (bare if name == 'bare' else texts).items():
            (folder / f'{case}.{"alc" if name == "typed" else "exs"}').write_text(text)
    for name in ('made', 'typed'):
        names = sorted(path.name for path in folders[name].iterdir())
        for check in (False, True):
            done = subprocess.run([str(alchem), 'fmt'] + (['--check'] if check else []) + names, cwd=folders[name], capture_output=True, text=True, timeout=600)
            assert done.returncode == 0, (name, check, (done.stdout + done.stderr)[-2000:])
        for path in list(folders[name].glob('*.alc')):
            path.rename(path.with_suffix('.exs'))

    def read(folder):
        said = subprocess.run(['elixir', ROOT / 'scripts/nested-forms.exs', folders['given'], folders[folder]], check=True, capture_output=True, text=True, timeout=600)
        return dict(line.split() for line in said.stdout.splitlines())

    for name in ('made', 'typed'):
        wrong = sorted(case for case, said in read(name).items() if said not in ('mix', 'same'))
        assert not wrong, (name, len(wrong), wrong[:40])
    as_mix = sum(1 for said in read('made').values() if said == 'mix')
    assert as_mix >= NESTED_AS_MIX, as_mix
    for number, statement in enumerate(nested_forms.UNTAKEN):
        path = base / f'untaken-{number}.exs'
        path.write_text(nested_forms.alone(statement))
        done = subprocess.run([str(alchem), 'fmt', path.name], cwd=base, capture_output=True, text=True, timeout=60)
        assert done.returncode == 1 and 'expected a new line or ; before' in done.stdout + done.stderr, (statement, done)
        assert path.read_text() == nested_forms.alone(statement), statement
    ordered = base / 'ordered'
    for number, text in enumerate(nested_forms.ORDERED):
        for name in ('given', 'made'):
            (ordered / name).mkdir(parents=True, exist_ok=True)
            (ordered / name / f'{number}.exs').write_text(text)
        done = subprocess.run([str(alchem), 'fmt', str(ordered / 'made' / f'{number}.exs')], capture_output=True, text=True, timeout=60)
        made = (ordered / 'made' / f'{number}.exs').read_text()
        assert done.returncode == 0 or (made == text and ': expected ' not in done.stdout + done.stderr), (text, done)
        assert re.findall('# .*', made) == re.findall('# .*', text), (text, made)
        # A .alc file has its declarations in groups, and loses none.
        path = ordered / f'{number}.alc'
        path.write_text(text)
        done = subprocess.run([str(alchem), 'fmt', str(path)], capture_output=True, text=True, timeout=60)
        assert done.returncode == 0 or path.read_text() == text, (text, done)
        names = [sorted(re.findall(r'[@:"]?\b(?!do\b|end\b)\w+', one)) for one in (text, path.read_text())]
        assert names[0] == names[1], (text, path.read_text())
    said = subprocess.run(['elixir', ROOT / 'scripts/nested-forms.exs', ordered / 'given', ordered / 'made'], check=True, capture_output=True, text=True, timeout=600).stdout
    assert 'apart' not in said and 'refused' not in said, said
    # The guard of alchem fmt (tools/alchem-same.alc), asked of each case
    # with the brackets of its inner form taken away.
    builder = runpy.run_path(str(ROOT / 'scripts/build-alchem.py'))
    dump = base / 'same-dump'
    builder['build_tool'](compiler, ROOT / 'scripts/same-dump.alc', dump)
    done = subprocess.run([str(dump), str(folders['given']), str(folders['bare'])], check=True, capture_output=True, text=True, timeout=600)
    guarded = dict(line.split() for line in done.stdout.splitlines())
    told = read('bare')
    missed = sorted(case for case, said in told.items() if said in ('apart', 'refused') and guarded[case] == 'same')
    assert not missed, ('alchem fmt would write these, which Elixir reads otherwise', len(missed), missed[:40])
    caught = sum(1 for said in told.values() if said in ('apart', 'refused'))
    print(f'{len(texts)} forms within forms formatted keep their Elixir trees, {as_mix} as mix format writes them; the {caught} that lose theirs without brackets would not be written', flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('alchem', type=Path)
    parser.add_argument('--compiler', type=Path, default=Path('build/dev/A2'))
    parser.add_argument('--trees-and-elixir', action='store_true')
    args = parser.parse_args()
    alchem = args.alchem.resolve()
    with tempfile.TemporaryDirectory(prefix='alchem-format-') as d:
        base = Path(d)
        operator_table(args.compiler.resolve(), base)
        elixir_scripts(alchem, base)
        alchem_trees(alchem, args.compiler.resolve(), base)
        typed_functions(alchem, base)
        shapes(alchem, base)
        scripts_as_mix(alchem, base)
        nested(alchem, args.compiler.resolve(), base)
        if not args.trees_and_elixir:
            paths = formatted.programs(True)
            with ThreadPoolExecutor(4) as pool:
                errors = [failure for result in pool.map(
                    lambda path: formatted.ran(alchem, base, None, path), paths)
                          for failure in result]
            assert not errors, errors
            print(f'{len(paths)} formatted programs checked against recorded answers with Alchem')


if __name__ == '__main__':
    main()
