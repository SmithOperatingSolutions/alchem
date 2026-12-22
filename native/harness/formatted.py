#!/usr/bin/env python3
"""alchem fmt over the repository's own programs: it never changes what a
program means, and one pass gives what --check accepts.

The programs are the .alc files and the Elixir scripts of DIRS, as they
are written there, none written for this check. Of each:

  settled   alchem fmt takes it, and alchem fmt --check then accepts what
            that wrote (so a second pass would change nothing);
  ran       for a program of tests/elixir, which has what Elixir prints
            for it recorded (harness/elixir_programs.py): formatted, it
            still prints that and ends with the same status.

settled is checked wherever the gate fixtures runs (harness/fixtures.py),
the programs formatted a part at a time by one alchem: every program in the
nightly and requested runs, and on a pull request one of the two texts of
each program of tests/elixir written once (elixir_programs.twin: NAME.exs is
NAME.alc and the call of its main), NAME.alc and NAME.exs by turns; ran of one program in STEP there and of those of ALWAYS, and of
every one in the nightly and requested runs (ALCHEM_EVERY_GATE), since a
program compiled and run takes some forty times what formatting it takes.

harness/formatted-known.tsv lists the programs that fail one of these,
each with which and why. A program not listed must pass; one listed must
still fail in the way its line says, so the list only shrinks: a program
that passes now is taken out with the change that mended it.
"""
from pathlib import Path
import os
import shutil
import subprocess

import elixir_programs

ROOT = Path(__file__).resolve().parents[1]
REPOSITORY = ROOT.parent
DIRS = ('native/tests/elixir', 'native/tests/fixtures', 'native/tests/programs', 'native/examples', 'examples', 'benchmarks/alchem')
KNOWN = ROOT / 'harness/formatted-known.tsv'
PARTS = 8
# Of the programs of tests/elixir, in the order of their names, one in STEP
# is run formatted on a pull request.
STEP = 54
# And these every time: programs whose text alchem fmt writes anew where
# a mistake of its would change what they mean (brackets it takes away
# before an operator, a sign after a call written without brackets).
ALWAYS = ('operator_groups', 'unary_chain', 'bigint_bitwise', 'bitwise_operators', 'capture_bodies',
          'bare_operators', 'negative_floats', 'tilde_text', 'one_line_module', 'word_and_operator_atoms', 'mixed_keys_more',
          'module_names', 'forms_within_forms', 'dbg_calls', 'higher_fns', 'sweep_math', 'atoms', 'supervisor_restarts')


def corpus():
    """The programs, as paths from the repository's root, in order."""
    found = [path.relative_to(REPOSITORY).as_posix() for folder in DIRS for path in (REPOSITORY / folder).rglob('*') if path.suffix in ('.alc', '.exs') and path.is_file()]
    assert len(found) > 800, len(found)
    return sorted(found)


def known():
    """{path: (kind, cause)} of harness/formatted-known.tsv: kind is
    refused (alchem fmt does not take the file), unsettled (--check does
    not accept one pass) or differs (formatted, it does not print what it
    printed)."""
    listed = {}
    for line in KNOWN.read_text().splitlines():
        if not line.strip() or line.startswith('#'):
            continue
        path, kind, cause = line.split('\t')
        assert kind in ('refused', 'unsettled', 'differs') and cause and path not in listed, line
        listed[path] = (kind, cause)
    return listed


def fmt(alchem, work, names, env, check=False):
    return subprocess.run([str(alchem), 'fmt'] + (['--check'] if check else []) + names, capture_output=True, text=True, cwd=work, env=env, timeout=900)


def laid(base, name, paths):
    """The programs copied under base/name, each at its path."""
    work = Path(base) / 'formatted' / name
    for path in paths:
        (work / path).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(REPOSITORY / path, work / path)
    return work


def once(every):
    """The programs settled is checked of (every: all of them)."""
    if every:
        return corpus()
    left = set()
    for k, path in enumerate(sorted(elixir_programs.PROGRAMS.glob('*.alc'))):
        if elixir_programs.twin(path):
            left.add(path.with_suffix('.alc' if k % 2 else '.exs').relative_to(REPOSITORY).as_posix())
    return [path for path in corpus() if path not in left]


def settled(alchem, base, env, part, every=True):
    """Part part of PARTS of the programs not listed as refused or
    unsettled: formatted together by one alchem and then checked by one;
    where either fails, each alone, to name those that fail. What failed."""
    listed = known()
    paths = [path for path in once(every) if listed.get(path, ('', ''))[0] not in ('refused', 'unsettled')][part::PARTS]
    work = laid(base, f'settled-{part}', paths)
    done = fmt(alchem, work, paths, env)
    # (A program that one pass leaves as it is, --check accepts: those it
    # changed are checked.)
    changed = [path for path in paths if (work / path).read_bytes() != (REPOSITORY / path).read_bytes()]
    checked = (fmt(alchem, work, changed, env, True) if changed else subprocess.CompletedProcess([], 0, '', '')) if done.returncode == 0 else done
    if (checked.returncode, checked.stdout, checked.stderr) == (0, '', ''):
        return []
    failed = []
    alone = laid(base, f'settled-{part}-alone', paths)
    for path in paths:
        one = fmt(alchem, alone, [path], env)
        if one.returncode != 0:
            failed.append((path, 'alchem fmt refuses it', (one.stdout + one.stderr)[-300:]))
            continue
        again = fmt(alchem, alone, [path], env, True)
        if again.returncode != 0:
            failed.append((path, 'alchem fmt --check does not accept what one pass of alchem fmt wrote', (again.stdout + again.stderr)[-300:]))
    return failed or [('part %d' % part, 'failed together and not alone', (checked.stdout + checked.stderr)[-300:])]


def still(alchem, base, env):
    """The programs listed as refused or unsettled fail so still: those
    that do not."""
    failed = []
    listed = {path: kind for path, (kind, _) in known().items() if kind in ('refused', 'unsettled')}
    missing = sorted(set(listed) - set(corpus()))
    assert not missing, ('harness/formatted-known.tsv lists files that are gone', missing)
    work = laid(base, 'still', sorted(listed))
    for path, kind in sorted(listed.items()):
        one = fmt(alchem, work, [path], env)
        now = 'refused' if one.returncode != 0 else ('unsettled' if fmt(alchem, work, [path], env, True).returncode != 0 else 'settled')
        if now != kind:
            failed.append((path, f'listed as {kind} in harness/formatted-known.tsv and {now} now' + (': take it out' if now == 'settled' else ': list it so')))
    return failed


def programs(every):
    """The programs of tests/elixir run formatted: every one, or one in
    STEP of them as Alchem writes them, those of ALWAYS (as both write them, or as Elixir does where the two are one text), and those listed as differing."""
    stems = sorted(path.stem for path in elixir_programs.PROGRAMS.glob('*.alc'))
    listed = known()
    chosen = []
    for k, stem in enumerate(stems):
        for suffix in ('.alc', '.exs'):
            path = f'native/tests/elixir/{stem}{suffix}'
            kind = listed.get(path, ('', ''))[0]
            if kind in ('refused', 'unsettled') or (suffix == '.exs' and stem in elixir_programs.WRITTEN):
                continue
            if every or kind == 'differs' or (k % STEP == 0 and suffix == '.alc') or (stem in ALWAYS and (suffix == '.exs' or not elixir_programs.twin(elixir_programs.PROGRAMS / f'{stem}.alc'))):
                chosen.append(path)
    return chosen


def ran(alchem, base, env, path):
    """One program of tests/elixir formatted and run: what failed."""
    source = REPOSITORY / path
    # (No dot in the directory's name: a program in a directory named as
    # a file is, m.alc/m.alc, is not compiled as it is elsewhere.)
    work = Path(base) / 'formatted' / ('ran-' + source.name.replace('.', '-'))
    work.mkdir(parents=True)
    shutil.copy(source, work / source.name)
    if (source.parent / source.stem).is_dir():
        shutil.copytree(source.parent / source.stem, work / source.stem)
    given = source.with_suffix('.stdin').read_bytes() if source.with_suffix('.stdin').exists() else b''
    status = int(source.with_suffix('.status').read_text()) if source.with_suffix('.status').exists() else 0
    expected = source.with_suffix('.stdout').read_bytes()
    done = fmt(alchem, work, [source.name], env)
    assert done.returncode == 0, (path, done.stdout + done.stderr)
    command = [str(alchem), 'run', source.name] if source.suffix == '.alc' else [str(alchem), source.name]
    # A System.tmp_dir! of its own (harness/elixir_programs.py says why).
    made = subprocess.run(command, cwd=work, capture_output=True, timeout=300, input=given, env=dict(env if env is not None else os.environ, TMPDIR=str(work)))
    same = (made.stdout, made.returncode) == (expected, status)
    differing = known().get(path, ('', ''))[0] == 'differs'
    if differing and same:
        return [(path, 'listed as differing in harness/formatted-known.tsv, and formatted it prints what it printed: take it out')]
    if not differing and not same:
        return [(path, 'formatted, it does not print what it printed', made.stdout.decode(errors='replace')[-600:], made.returncode, made.stderr.decode(errors='replace')[-600:])]
    return []


def script_spacing(alchem, base, env):
    """A blank line between modules and before the call, as mix format prints them."""
    path = 'native/tests/elixir/bearings.exs'
    init = 'native/tests/elixir/init_only.exs'
    calendar = 'native/tests/elixir/calendar.exs'
    bound = 'native/tests/elixir/bound_results.exs'
    spellings = {
        'assertions_in_programs': 'may call.\n  import ExUnit.Assertions',
        'unary_chain': '~~~(~~~a), ~~~(~~~a), ~~~(~~~a)',
        'atom_truthiness': '!!x',
        'operator_groups': '{-(-a), ~~~(~~~a), -(~~~a), ~~~(-a), ~~~(-1)}',
        'bitwise_operators': '(1 <<< 2) |> bor(1)',
        'capture_bodies': '&((&1 * 2) |> ap2(4)',
        'child_maps': 'Supervisor.start_child(sup, %{\n           id: :later',
        'comment_after_if': """# a comment on the if's line\n    if n > 0""",
        'conversion_edges': 'for s <- [\n          "42",',
        'fetched_arms': 'found =\n      with ',
        'flatten_levels': 'List.flatten(x)\n\n  @type item',
        'float_pow': '2_973_813_180.218462',
        'math_bits': '), limit: :infinity)',
        'rescued_values': 'IO.inspect([\n      try do',
        'specs_heads': 'def size(:large), do: 10\n\n  @spec',
        'streams': 'end, max_concurrency: 3, timeout: 1000)',
        'string_escapes': '"first\nsecond #{n + 1}\nthird"',
        'sweep_matrix': 'for row <- a,\n        do:\n          for(',
        'tagged_unions': '@typep shade ::\n           :light',
        'enum': '7 not in numbers',
        'called_expressions': 'IO.inspect(if(c, do: f, else: g).(1))',
        'patterns_held': 'def first(a: x), do: x',
        'sigil_patterns': '~w(one two) -> :words',
        'with_keyword_operators': 'else: (_ -> :err)',
        'sweep_results': '&match?({:ok, _}, &1)',
        'wrapped_heads': 'def joined(\n        first,',
        'keyword_bodies': 'def twice(n),\n    do: n * 2',
        'guarded_forms': '@derive JSON.Encoder\n  defstruct',
        'sweep_rename': 'scores = [\n      %Score',
        'sweep_bank': 'balance: 0\n  def open(',
        'keyword_blocks': '(case x do',
        'with_guards': 'def short(x), do: with(n when n > 1 <- x, do: n + 1)',
        'sweep_users': 'do:\n      users\n      |> Enum.group_by',
        'bitwise_shifts': '1 <<< (by - 1)',
        'atoms': 'IO.inspect({true, [x: false]})',
        'atom_quoting': r'"esc\e"',
        'quoted_fields': 'keywords.else + keywords.when + keywords."a-b"',
        'one_line_module': 'def main(), do: IO.puts("one line")',
        'negative_floats': 'IO.inspect(-2.0e1)',
        'collections': '"piped" |> IO.puts()',
        'number_brackets': '1..(x + 2)',
        'literals': '0755, 1_000.5, -0x10',
    }
    scripts = [path, init, calendar, bound] + [f'native/tests/elixir/{stem}.exs' for stem in spellings]
    work = laid(base, 'spacing', scripts)
    original = (work / init).read_text()
    (work / init).write_text('\n\n' + original)
    wanted = (work / path).read_text().replace('end\ndefmodule', 'end\n\ndefmodule').replace('end\nMain.main()', 'end\n\nMain.main()')
    run = fmt(alchem, work, scripts, env)
    for stem, spelling in spellings.items():
        source = f'native/tests/elixir/{stem}.exs'
        if spelling not in (work / source).read_text():
            return [(source, spelling)]
    if 'Time.new(1, 2, 3, 500_000)' not in (work / calendar).read_text():
        return [(calendar, 'decimal digit groups')]
    if 'match?({:ok, _}, r)' not in (work / bound).read_text():
        return [(bound, 'match? written as a case')]
    if 'with {:ok, a} <- sign(x), {:ok, b} <- sign(y) do' not in (work / bound).read_text():
        return [(bound, 'short with clauses')]
    if (work / init).read_text() != original.replace('use GenServer\n', 'use GenServer\n\n'):
        return [(init, 'space before the first function')]
    return [] if not run.returncode and (work / path).read_text() == wanted else [(path, 'script spacing')]


def jobs(alchem, base, env, every):
    """What the gate fixtures runs side by side: each gives what failed."""
    made = [(lambda part=part: settled(alchem, base, env, part, every)) for part in range(PARTS)]
    made.append(lambda: still(alchem, base, env))
    made.append(lambda: script_spacing(alchem, base, env))
    made += [(lambda path=path: ran(alchem, base, env, path)) for path in programs(every)]
    return made


def said(every):
    listed = known()
    kinds = [kind for kind, _ in listed.values()]
    return (f'alchem fmt: {len(once(every)) - kinds.count("refused") - kinds.count("unsettled")} programs formatted in one pass that --check accepts '
            f'({kinds.count("refused")} listed as refused, {kinds.count("unsettled")} as unsettled), {len(programs(every)) - kinds.count("differs")} of tests/elixir print what Elixir prints once formatted '
            f'({kinds.count("differs")} listed as differing)')
