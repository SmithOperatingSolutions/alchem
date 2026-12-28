#!/usr/bin/env python3
"""What of alchem's own tools the gates run, statement by statement: the
front end (the lexer, the parser, the checker, the rewriting of a script),
the formatter, the loader and the commands, tools/*.alc. The compiler they
are bundled with (implementations/alchem) is not counted here:
scripts/compiler-reach.py measures it, and harness/library_coverage.py the
library.

    tools-reach.py [--gates WORD...] [--jobs N] [--keep DIR]
                   [--missed] [--lines FILE]

A copy of the repository is made in which alchem counts its own statements
as a test's modules are counted for `alchem test --cover` (zf_cover,
spec/alchem-failures.md), and the gates are run in the copy
(scripts/verify-quick.py --every: all of them but those in LEFT_OUT, or
those whose names have one of the words given). What the copy changes:

- A program that holds a module AlchemCoverMark counts as a test program
  does, and counts the modules whose names start with Alchem, which are
  alchem's own, but the compiler's (zf_covered, zf_cover_in). alchem is
  built with that module as its entry, which calls the command's main, and
  so are the dumps the front end's gates build (scripts/*-dump.alc).
- The counts are in a file, mapped and shared (Testing.cover_start, which
  only the copy holds): every run of alchem by every gate adds to the same
  counts, however it ends, and no run writes a report of its own. The file
  is named by what the program is built of, so a program built of another
  source counts apart.
- A statement's count is found by how far it stands from the counting
  routine, which the compiler keeps in 24 bits, 16 MiB; alchem is larger,
  so the copy keeps 25 (the routine's mask and the size of what it maps,
  Testing._centries). A statement's place in the source is read from 22
  bits, 4 MiB, and alchem's source is 8 MiB: the copy reads 28
  (Testing._cline).

When the gates have run, alchem and each dump are run once more with
ALCHEM_COVER_FILE, which writes the counts as `alchem test --cover` has
them (file, line, times), and the listings are added up: a statement is its
file, its line and which of the line's it is.

The table is the share of each file's statements that ran. --missed lists
the functions none of whose statements ran, and for the others the lines
none of whose statements ran; --lines FILE keeps the listing. A gate that
fails counts what it ran until then, and is named: the copy's alchem is
slower and some gates measure time.

The counting is Linux x86-64's, as the gates run: the file is opened and
mapped with its system calls.
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from collections import defaultdict
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPOSITORY = ROOT.parent
# Gates that run no alchem, or measure its time or its memory, or run it
# for another system.
LEFT_OUT = {'tools_lint', 'arm64', 'arm64_native_functions', 'x86_to_arm64', 'arm64_floats', 'source_capacity', 'speed',
            'past_limit', 'memory_reclaim', 'collection_memory', 'ahead_pool', 'check_scaling', 'check_growth',
            'elixir_coverage', 'facts', 'fuzz', 'long_bodies'}
DUMPS = ('lexer-dump', 'parser-dump', 'format-dump', 'module-dump', 'loaded-dump', 'format-tree-dump', 'same-dump')
# The region the counts are in: 4 bytes for each byte of 32 MiB of code.
REGION = 134217736
MARK = 'AlchemCoverMark'

COVER_START = '''#: cover_start/1 needs Sys.state/0 _covered/0
  def cover_start(path: string): integer do
    s = Sys.state()
    fd = Sys.call(2, Sys.addr(path <> "\\x00"), 66, 420)
    Sys.call(77, fd, %d, 0)
    Sys.poke(s + 80, Sys.call(9, 0, %d, 3, 1, fd, 0))
    Sys.call(3, fd)
    if System.get_env("ALCHEM_COVER_FILE", "") != "" do
      Testing._covered()
      System.halt(0)
    end
    0
  end
''' % (REGION, REGION)

# scripts/build-alchem.py's build_tool in the copy: a dump is given an entry
# module that starts the counting and calls its main.
BUILD_TOOL = '''def build_tool(compiler, entry, output):
    """A program that imports alchem's own modules (tools/): a marked bundle,
    as alchem itself is. A dump counts its statements."""
    bundle = _load('alchem_bundle', ROOT / 'scripts/bundle-alchem.py')
    entry = Path(entry)
    if entry.name.endswith('-dump.alc'):
        lines = entry.read_text().split('\\n')
        module = lines[0].split()[1]
        at = lines.index('  def main() do')
        stop = lines.index('  end', at)
        lines[at] = '  def cover_main(): integer do'
        lines.insert(stop, '    0')
        inner = entry.with_name(entry.stem + '.cover.alc')
        inner.write_text('\\n'.join(lines))
        entry = entry.with_name(entry.stem + '.entry.alc')
        entry.write_text('defmodule MARK do\\n  import "' + inner.name + '"\\n  def main() do\\n    Testing.cover_start("COUNTS/' + inner.stem + '")\\n    ' + module + '.cover_main()\\n  end\\nend\\n')
    source = bundle.marked(bundle.bundle(Path(entry), limit=None))
    made = compiled(compiler, source)
    if made.returncode or made.stderr:
        raise RuntimeError(f'the compiler did not build {entry}: {made.returncode} {made.stderr.decode(errors="replace").strip()}{refused_in(compiler, source, entry)}')
    Path(output).write_bytes(made.stdout)
    Path(output).chmod(0o755)


'''


def once(path, old, new):
    """The file with the one old it holds made new."""
    text = path.read_text()
    assert text.count(old) == 1, (str(path), old[:70], text.count(old))
    path.write_text(text.replace(old, new))


def word(name):
    return 'b[' + ','.join(str(byte) for byte in name.encode()) + ']'


def counting(tree, counts):
    """native/ of the copy made to count: the compiler, the library, the
    command and the build."""
    failures = tree / 'implementations/alchem/native-failures.alc'
    once(failures, '    if test < 0 do table else if count+8 > nc_slot_limit() do table else',
         f'    mark = ny_module(source,table,{word(MARK)},Enum.concat(nc_u24(0),nc_u24(count)))\n'
         '    found = if test < 0 do mark else test end\n'
         '    if found < 0 do table else if count+8 > nc_slot_limit() do table else')
    once(failures, 'if owner == zf_entry(table,0) do b[] else if nc_ours(source,nc_meta(table,owner,0)) == 1 do b[] else',
         'if owner == zf_entry(table,0) do b[] else if zf_picked(source,nc_meta(table,owner,0)) == 0 do b[] else')
    # The library's modules (Alch<127>m) and the compiler's are not counted;
    # alchem's own are, and a program's as before.
    once(failures, '  def zf_cover_slot(table: bytes): integer do',
         f'  def zf_picked(source: bytes, pos: integer): integer do if nc_word_at(source,pos,b[65,108,99,104,127,109],0) == 1 do 0 else if nc_word_at(source,pos,{word("AlchemCompiler")},0) == 1 do 0 else 1 end end end\n'
         '  def zf_cover_slot(table: bytes): integer do')
    once(failures, '129,231,255,255,255,0', '129,231,255,255,255,1')
    once(failures, '190,8,0,0,4,186,3,0,0,0,65,186,33,64,0,0', '190,8,0,0,8,186,3,0,0,0,65,186,33,64,0,0')
    testing = tree / 'library/Testing.alc'
    once(testing, 'at = Bitwise.band(r - Testing._cu(a - 8), 16777215)', 'at = Bitwise.band(r - Testing._cu(a - 8), 33554431)')
    once(testing, 'Testing._cplace(t, Bitwise.band(word, 4194303))', 'Testing._cplace(t, Bitwise.band(word, 268435455))')
    testing.write_text(testing.read_text().rstrip('\n') + '\n' + COVER_START)
    command = tree / 'tools/alchem.alc'
    once(command, '  def main() do\n    args = System.argv()\n', '  def cover_main(): integer do\n    args = System.argv()\n')
    ending = '    System.halt(status)\n  end\nend\n'
    assert command.read_text().endswith(ending), 'tools/alchem.alc does not end in its main'
    command.write_text(command.read_text()[:-len(ending)] + '    System.halt(status)\n    0\n  end\nend\n')
    entry = (f'defmodule {MARK} do\n  import "alchem.alc"\n  import "alchem-guide.alc"\n  def main() do\n'
             f'    Testing.cover_start("{counts}/" <> AlchemGuide.build())\n    AlchemCommand.cover_main()\n  end\nend\n')
    build = tree / 'scripts/build-alchem.py'
    once(build, "        (work / 'alchem.alc').write_text((ROOT / 'tools/alchem.alc').read_text())\n",
         "        (work / 'alchem.alc').write_text((ROOT / 'tools/alchem.alc').read_text())\n"
         f"        (work / 'cover.alc').write_text({entry!r})\n")
    once(build, "            text = bundle.bundle(Path('alchem.alc'), limit=None)\n", "            text = bundle.bundle(Path('cover.alc'), limit=None)\n")
    once(build, "        names = {here + '/alchem.alc': 'tools/alchem.alc',", "        names = {here + '/cover.alc': 'tools/cover.alc', here + '/alchem.alc': 'tools/alchem.alc',")
    text = build.read_text()
    first, last = text.index('def build_tool(compiler, entry, output):'), text.index('def build_bundler(compiler, output):')
    build.write_text(text[:first] + BUILD_TOOL.replace('MARK', MARK).replace('COUNTS', str(counts)) + text[last:])
    made = subprocess.run([sys.executable, str(tree / 'scripts/generate-prelude.py')], capture_output=True, text=True, timeout=600)
    assert made.returncode == 0, made.stdout + made.stderr


def copy(base):
    """The repository in base, its native/ counting: (native/ of the copy,
    where the counts are kept)."""
    counts = base / 'counts'
    counts.mkdir()
    shutil.copytree(REPOSITORY, base / 'alchem', symlinks=True, ignore=shutil.ignore_patterns('.git', 'build', '.cache', '__pycache__'))
    tree = base / 'alchem/native'
    counting(tree, counts)
    return tree, counts


def built(tree, base):
    """The copy's compiler, and its alchem and dumps: {name: program}."""
    made = subprocess.run([sys.executable, str(tree / 'scripts/verify-quick.py'), '--build-only'], capture_output=True, text=True, timeout=3600)
    assert made.returncode == 0, made.stdout + made.stderr
    spec = spec_from_file_location('counting_build_alchem', tree / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    programs = {'alchem': base / 'alchem-counting'}
    builder.build(tree / 'build/dev/A2', programs['alchem'], False)
    for name in DUMPS:
        programs[name] = base / (name + '-counting')
        builder.build_tool(tree / 'build/dev/A2', tree / 'scripts' / (name + '.alc'), programs[name])
    return programs


def gates(tree, words):
    """The gates to run: every one but LEFT_OUT, or those a word names."""
    listed = subprocess.run([sys.executable, str(tree / 'scripts/verify-quick.py'), '--list'], capture_output=True, text=True, timeout=600)
    assert listed.returncode == 0, listed.stdout + listed.stderr
    names = [line.split()[0] for line in listed.stdout.split('\n') if line.strip()]
    return [name for name in names if (any(w in name for w in words) if words else name not in LEFT_OUT)]


def ran(tree, names, jobs):
    """The gates run in the copy: those that failed."""
    env = {**os.environ, 'ALCHEM_GATE_SECONDS': os.environ.get('ALCHEM_GATE_SECONDS', '40000')}
    done = subprocess.run([sys.executable, str(tree / 'scripts/verify-quick.py'), '--every', '--jobs', str(jobs), *names], capture_output=True, text=True, env=env)
    return sorted(set(re.findall(r'FAIL ([a-z_0-9]+)', done.stdout + done.stderr)))


def listing(program, file):
    """The counts of a program, as it writes them: [(file, line, times)]."""
    done = subprocess.run([str(program)], capture_output=True, env={'PATH': '', 'ALCHEM_COVER_FILE': str(file)}, timeout=3600)
    assert done.returncode == 0 and file.exists(), (str(program), done.returncode, done.stderr[-2000:])
    return [(name, int(line), int(times)) for name, line, times in (row.split('\t') for row in file.read_text().split('\n') if row)]


def shown(name):
    """A file as the table names it: tools/alchem-typing.alc, whatever the
    path a dump's bundle has it by."""
    parts = name.split('/')
    return 'tools/' + parts[-1] if parts[-1].startswith('alchem') and parts[-1].endswith('.alc') else name


def added(listings):
    """Several programs' counts as one: {(file, line, which of the line's): times}."""
    total = defaultdict(int)
    for rows in listings:
        seen = defaultdict(int)
        for name, line, times in rows:
            seen[name, line] += 1
            total[shown(name), line, seen[name, line]] += times
    return total


DEF = re.compile(r'  defp? ([a-z_][A-Za-z0-9_]*[?!]?)')


def spans(numbers):
    parts = []
    for n in sorted(set(numbers)):
        if parts and parts[-1][1] == n - 1:
            parts[-1][1] = n
        else:
            parts.append([n, n])
    return ', '.join(str(a) if a == b else f'{a}-{b}' for a, b in parts)


def by_function(text, statements):
    """{(first line, name): [(line, times)]} of a tool's source and its
    statements: a function is from its def to the next."""
    starts = [(number, m[1]) for number, m in ((number, DEF.match(line)) for number, line in enumerate(text.split('\n'), 1)) if m]
    held, at = defaultdict(list), 0
    for line, times in sorted(statements):
        while at + 1 < len(starts) and starts[at + 1][0] <= line:
            at += 1
        if starts and starts[at][0] <= line:
            held[starts[at]].append((line, times))
    return held


def report(total, missed):
    """The table, and with missed what did not run."""
    files = defaultdict(list)
    for (name, line, _), times in total.items():
        if name.startswith('tools/alchem') and not name.endswith('-data.alc'):
            files[name].append((line, times))
    out = [f'{"statements":>10} {"run":>8} {"share":>7}  file']
    rows = sorted(((name, len(sts), sum(1 for _, t in sts if t > 0)) for name, sts in files.items()), key=lambda r: r[2] - r[1])
    for name, every, run in rows:
        out.append(f'{every:>10} {run:>8} {100 * run / every:>6.1f}%  {name}')
    every, run = sum(r[1] for r in rows), sum(r[2] for r in rows)
    out.append(f'{every:>10} {run:>8} {100 * run / max(every, 1):>6.1f}%  all')
    if missed:
        for name, _, _ in rows:
            path = ROOT / name
            if not path.exists():
                continue
            never, partly = [], []
            for (first, function), sts in sorted(by_function(path.read_text(), files[name]).items()):
                lines = defaultdict(list)
                for line, times in sts:
                    lines[line].append(times)
                unrun = [line for line, times in lines.items() if not any(times)]
                if not any(t for _, t in sts):
                    never.append(f'  {function} ({first}), {len(sts)} statements')
                elif unrun:
                    partly.append(f'  {function} ({first}): {spans(unrun)}')
            if never or partly:
                out.append('')
                out.append(f'{name}: {len(never)} functions never run, {len(partly)} with lines never run')
                out.extend(never + partly)
    return '\n'.join(out)


def examples():
    """The adding up and the report say what they should."""
    assert shown('/tmp/x/tools/alchem-typing.alc') == 'tools/alchem-typing.alc' and shown('tools/alchem.alc') == 'tools/alchem.alc'
    assert shown('implementations/alchem/native-*.alc') == 'implementations/alchem/native-*.alc'
    # Two statements of a line are two; two programs' counts are added.
    total = added([[('tools/alchem-x.alc', 3, 1), ('tools/alchem-x.alc', 3, 0), ('tools/alchem-x.alc', 5, 0)],
                   [('/b/tools/alchem-x.alc', 3, 0), ('/b/tools/alchem-x.alc', 3, 2), ('/b/tools/alchem-x.alc', 5, 0)]])
    assert total == {('tools/alchem-x.alc', 3, 1): 1, ('tools/alchem-x.alc', 3, 2): 2, ('tools/alchem-x.alc', 5, 1): 0}
    assert spans([4, 1, 2, 2, 7]) == '1-2, 4, 7'
    text = 'defmodule T do\n  def f(x) do\n    x\n  end\n  defp g?(x) do\n    x\n    x\n  end\nend'
    assert dict(by_function(text, [(3, 1), (6, 0), (7, 0)])) == {(2, 'f'): [(3, 1)], (5, 'g?'): [(6, 0), (7, 0)]}
    assert report(total, False).split('\n')[1:] == ['         3        2   66.7%  tools/alchem-x.alc', '         3        2   66.7%  all']
    assert word('Ab') == 'b[65,98]'


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--gates', nargs='*', default=[], metavar='WORD', help='only the gates whose names have one of the words')
    parser.add_argument('--jobs', type=int, default=3, help='gates run at once (3)')
    parser.add_argument('--keep', type=Path, help='the directory the copy and the counts are made in, kept; it must not exist')
    parser.add_argument('--missed', action='store_true', help='list the functions and lines that did not run')
    parser.add_argument('--lines', type=Path, help='keep the listing, file, line and times of every statement')
    args = parser.parse_args()
    examples()
    if args.keep:
        args.keep.mkdir(parents=True)
    with tempfile.TemporaryDirectory(prefix='alchem-tools-reach-') as temporary:
        base = (args.keep or Path(temporary)).resolve()
        tree, counts = copy(base)
        programs = built(tree, base)
        names = gates(tree, args.gates)
        print(f'{len(names)} gates run with the counting alchem', flush=True)
        failed = ran(tree, names, args.jobs)
        total = added([listing(program, base / (name + '.listing')) for name, program in programs.items()])
    if failed:
        print('gates that failed, counted until they did: ' + ' '.join(failed))
    if args.lines:
        args.lines.write_text(''.join(f'{name}\t{line}\t{times}\n' for (name, line, _), times in sorted(total.items())))
    print(report(total, args.missed))


if __name__ == '__main__':
    main()
