#!/usr/bin/env python3
"""What Elixir gives for the programs of the gates ordering, lists,
nil_forms, written and corpus: the answers each gate holds the compiler to, as
harness/gaps-cases.json.xz holds those of gaps.

    record-held-cases.py GATE COMPILER            write the answers
    record-held-cases.py GATE COMPILER --check    the answers written are these
    record-held-cases.py GATE COMPILER --probe    strike the differences no longer there
    record-held-cases.py GATE --elixir            what is written as Elixir's is what Elixir gives (no compiler)
    record-held-cases.py GATE COMPILER --survey F write what differs, unlisted, to F, and no answers
    record-held-cases.py --examples               the rule of each gate's answers, tried

Each gate's recording (GATES) holds its programs (cases) and, for each, one
answer and where it is from, in the form and by the ways of
scripts/record-gaps-cases.py (its twins, its ways of asking Elixir and its
choice of the text Elixir is asked for):

- "elixir": the program is an Elixir program, as it is written or once its
  types are taken away (via says which), and the answer is the status
  Elixir ends with and what it prints on standard output. Elixir is run
  here, not by the gate.
- "alchem": the program is not one, and the answer is what this compiler
  gives, or null where it refuses the program; why it is not is kept with it
  (only).

What a program writes on standard error is the compiler's own, and is held
to what it was when recorded (stderr).

A gate runs its programs one way (RUNNERS): "compiler", the compiler given
the program and its program run, as gaps does; "alchem", `alchem run`
of the program in a directory of its own, as changed does, where the answer
of a program alchem refuses is null and its message is what it wrote; or
"corpus", the compiler given the program and its program run in a
directory of its own, whose temporary files are shown as /tmp (corpus's
examples write files there, and Elixir's System.tmp_dir is /tmp).

A recording may hold more beside its programs and answers (EXTRA): corpus
keeps each example's name, and the examples it does not run (others),
which scripts/windows-examples.py builds on Windows.

A program that is Elixir's and that the compiler answers otherwise, or
refuses, is a difference: the gate's differences file lists it with its
cause (CAUSES in the gate's harness file), and the gate holds the compiler
to what it gives now. One that is not listed stops the recording: it is
mended or listed, by hand. --probe strikes the listed ones answered as
Elixir does now.

The programs themselves are chosen by each gate's generator; what was once
recorded beside them, the pinned compiler's answers, no gate holds now.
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
sys.path.insert(0, str(ROOT / 'harness'))
import elixir_forms as forms  # noqa: E402
import threads  # noqa: E402

# gate: (its recording, its differences, the way it runs its programs).
GATES = {
    'ordering': ('harness/ordering-cases.json.xz', 'harness/ordering-differences.tsv', 'compiler'),
    'lists': ('harness/list-cases.json.xz', 'harness/list-differences.tsv', 'compiler'),
    'nil_forms': ('harness/nil-forms-cases.json.xz', 'harness/nil-forms-differences.tsv', 'compiler'),
    'written': ('harness/written-cases.json.xz', 'harness/written-differences.tsv', 'alchem'),
    'corpus': ('harness/corpus-cases.json.xz', 'harness/corpus-differences.tsv', 'corpus'),
}
RUNNERS = ('compiler', 'alchem', 'corpus')
# What a recording holds beside what held_of makes, kept as it is.
EXTRA = ('names', 'others')
# How many programs each gate runs at once: more than this costs the gate
# more of the processors for the same programs, without its time coming down
# as much.
WORKERS = {'ordering': 4, 'lists': 4, 'nil_forms': 8, 'written': 4, 'corpus': 8}
# The helper of every program of lists that sends a list to a process and
# has it sent back three ways (scripts/generate-list-cases.py), and the same
# as Elixir writes it.
ECHO = "  def echo(l: list[integer], k: integer): list[integer] do\n    parent: pid[list[integer]] = Process.self(8)\n    worker: pid[list[integer]] = Process.spawn(fn(self: pid[list[integer]]): integer do\n      {_, got} = Process.receive(self, 1000)\n      Process.send(parent, [k | got], 1000)\n      Process.send(parent, [k + 1 | got], 1000)\n      Process.send(parent, rest(got), 1000)\n      0\n    end, 8)\n    Process.send(worker, l, 1000)\n    {_, a} = Process.receive(parent, 1000)\n    {_, b} = Process.receive(parent, 1000)\n    {_, c} = Process.receive(parent, 1000)\n    Process.await(worker, 1000)\n    a ++ b ++ [0 - k | c]\n  end\n"
ELIXIR_ECHO = ('  def echo(l, k) do\n    parent = self()\n'
               '    worker = spawn(fn ->\n      receive do\n        got ->\n'
               '          send(parent, [k | got])\n          send(parent, [k + 1 | got])\n          send(parent, rest(got))\n'
               '      end\n    end)\n    send(worker, l)\n'
               '    a = receive do\n      x -> x\n    end\n    b = receive do\n      x -> x\n    end\n    c = receive do\n      x -> x\n    end\n'
               '    a ++ b ++ [0 - k | c]\n  end\n')
# A function value bound to a name, typed or not: its name.
VALUE = re.compile(r'^[ \t]*([a-z_]\w*)(?::[^=\n]*)? = fn\b', re.M)


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


gaps = load('record_gaps_cases', ROOT / 'scripts/record-gaps-cases.py')


def paths(gate):
    cases, differences, runner = GATES[gate]
    return ROOT / cases, ROOT / differences, runner


def dotted(text):
    """text with each function value bound to a name called as Elixir
    calls one, name.(x), where it is called as Alchem lets it be, name(x),
    and the module has no function of that name."""
    for name in sorted(set(VALUE.findall(text))):
        if not re.search(rf'\bdefp? {name}\b', text):
            text = re.sub(rf'(?<![\w.:]){name}\(', f'{name}.(', text)
    return text


def compiled(gate, text):
    """What the compiler is given of a program: nil_forms binds the start
    of an agent, a task or a registry as the front end would
    (elixir_forms.bound)."""
    return forms.bound(text) if gate == 'nil_forms' else text


def asked(gate, text):
    """What Elixir is given of a program: nil_forms matches the start of an
    agent, a task or a registry to {:ok, name} (elixir_forms.matched), and
    lists calls its function values with the dot (dotted) and has its
    echo, which sends a list to a process and back with the typed
    processes of the pinned language, as Elixir writes it (ELIXIR_ECHO)."""
    if gate == 'lists':
        return dotted(text).replace(ECHO, ELIXIR_ECHO)
    return forms.matched(text) if gate == 'nil_forms' else text


def answer_of(compiled, ran):
    """(answer, standard error) of a program the compiler gave and ran:
    answer None where it refused the program."""
    if compiled is None:
        return None, ''
    return [ran.returncode, ran.stdout.decode('utf8', 'replace')], ran.stderr.decode('utf8', 'replace')


def by_compiler(compiler, cases, workers):
    """[(answer, stderr)] of the programs, the compiler given each and its
    program run, as gaps runs them; answer None where it refuses one."""
    with tempfile.TemporaryDirectory(prefix='alchem-held-') as top:
        def one(item):
            number, source = item
            built = threads.run([str(compiler)], input=source.encode(), capture_output=True, env={'PATH': ''}, timeout=120)
            if built.returncode != 0:
                assert (built.returncode, built.stdout) == (65, b''), (source[:300], built.returncode, built.stderr[-300:])
                return None, ''
            assert built.stderr == b'', (source[:300], built.stderr[-300:])
            out = Path(top) / f'p{number}'
            threads.executable(out, built.stdout)
            for attempt in range(50):
                try:
                    ran = threads.run([str(out)], capture_output=True, env={'PATH': ''}, cwd=top, stdin=subprocess.DEVNULL, timeout=120)
                    break
                except OSError as error:
                    # Another thread's fork may still hold the file open for writing.
                    if error.errno != 26 or attempt == 49:
                        raise
            out.unlink()
            return answer_of(built, ran)
        with ThreadPoolExecutor(workers) as pool:
            return list(pool.map(one, enumerate(cases)))


def by_alchem(compiler, cases, workers):
    """[(answer, stderr)] of the programs, each `alchem run` in a directory
    of its own (alchem built from compiler), as changed runs them; answer
    None where alchem refuses one, and its message the stderr."""
    changed = load('record_changed_cases', ROOT / 'scripts/record-changed-cases.py')
    builder = load('build_alchem', ROOT / 'scripts/build-alchem.py')
    with tempfile.TemporaryDirectory(prefix='alchem-held-') as top:
        alchem = Path(top) / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        with ThreadPoolExecutor(workers) as pool:
            found = list(pool.map(lambda text: changed.observed(alchem, text), cases))
    return [(None if got[1] is None else got[:2], got[2]) for got in found]



def by_corpus(compiler, cases, workers):
    """[(answer, stderr)] of the programs, the compiler given each and its
    program run in an empty directory of its own whose temporary files are
    shown as /tmp (scripts/generate-corpus-cases.py, run); answer None
    where the compiler refuses one."""
    corpus = load('generate_corpus_cases', ROOT / 'scripts/generate-corpus-cases.py')
    here = ROOT / 'build/dev'
    here.mkdir(parents=True, exist_ok=True)

    def one(source):
        kind, status, out, err = corpus.run([str(compiler)], source, True, here, dict(os.environ))
        if kind == 'reject':
            assert status == 65, (source[:300], status, err[-300:])
            return None, ''
        assert kind == 'ran', (source[:300], kind)
        return [status, out], err
    with ThreadPoolExecutor(workers) as pool:
        return list(pool.map(one, cases))


def observed(gate, compiler, cases, gating=False):
    """What the gate's way of running its programs gives for each: as many
    at once as the gate runs (WORKERS) where gating, every processor's worth
    where recording."""
    runner = paths(gate)[2]
    texts = [compiled(gate, text) for text in cases]
    workers = WORKERS[gate] if gating else threads.count()
    by = {'compiler': by_compiler, 'alchem': by_alchem, 'corpus': by_corpus}[runner]
    return by(compiler, texts, workers)


def differences(gate):
    """{number: cause} of the gate's differences file."""
    listed = {}
    path = paths(gate)[1]
    for line in path.read_text().split('\n') if path.exists() else []:
        if line and not line.startswith('#'):
            number, cause = line.split('\t')
            assert number not in listed, number
            listed[number] = cause
    return listed


def write_differences(gate, listed):
    cases, path, _ = paths(gate)
    head = (f'# The programs of harness/{cases.name} that are Elixir programs and that the\n'
            f'# compiler answers otherwise or refuses, each with its cause (harness/{gate}.py CAUSES\n'
            f'# tells them). scripts/record-held-cases.py {gate} --probe strikes those mended.\n')
    path.write_text(head + ''.join(f'{n}\t{cause}\n' for n, cause in sorted(listed.items(), key=lambda item: (item[1], int(item[0])))))


def held_of(cases, given, written, twins, left, listed, probe=False, propose=None):
    """What a recording is to hold, from the programs (cases), what the
    compiler gives for each (given: [(answer, stderr)]) and what Elixir
    makes of each as written and as its twin; and the differences listed
    once --probe has struck the mended."""
    answers, source, only, via, stderr, refused, unlisted, mended = {}, {}, {}, {}, {}, [], [], []
    for number, text in enumerate(cases):
        n = str(number)
        got, said = given[number]
        if said:
            stderr[n] = said[-600:]
        way, found = gaps.chosen(text, got, written.get(number), twins.get(number))
        if found is not None and found[0] == 'gave':
            source[n] = 'elixir'
            answers[n] = found[1]
            if way == 'twin':
                via[n] = way
            # What Elixir fails when it runs, the compiler may refuse: no
            # difference to list.
            same = got == found[1] if got is not None else found[1][0] != 0
            if got is None and same:
                refused.append(n)
            if not same and n not in listed:
                unlisted.append((number, found[1], got, said[-300:]))
            elif same and n in listed:
                mended.append(n)
        else:
            source[n] = 'alchem'
            answers[n] = got
            only[n] = left[number] if number in left else f'too large to ask Elixir: over {gaps.TOO_LARGE} bytes' if found is None else gaps.why_only(found)
    if propose is not None:
        propose.extend(unlisted)
    elif unlisted:
        shown = '\n'.join(f'--- {n}\n{cases[n][:600]}\n  elixir: {wanted}\n  compiler: {got} {said!r}' for n, wanted, got, said in unlisted[:5])
        raise SystemExit(f'{len(unlisted)} programs are Elixir programs that the compiler answers otherwise and that the differences file does not list:\n{shown}')
    stale = [n for n in listed if source.get(n) != 'elixir']
    if mended or stale:
        if not probe:
            raise SystemExit(f'programs {(mended + stale)[:8]} are listed as differences and are answered as Elixir answers them (--probe strikes them)')
        listed = {n: cause for n, cause in listed.items() if n not in mended and n not in stale}
    differing = {n: given[int(n)][0] for n in listed}
    return {'cases': cases, 'answers': answers, 'source': source, 'only': only, 'via': via, 'stderr': stderr, 'differing': differing, 'refused': refused}, listed


def recorded(gate, compiler, probe=False, propose=None, every=False):
    """What the gate's recording is to hold, and the differences listed."""
    path = paths(gate)[0]
    now = json.loads(lzma.decompress(path.read_bytes()))
    cases = now['cases']
    left = {} if every else gaps.not_finished(now)
    given = observed(gate, compiler, cases)
    written, twins = gaps.elixir_given([asked(gate, text) for text in cases], left, {n for n, (got, _) in enumerate(given) if got is None})
    held, listed = held_of(cases, given, written, twins, left, differences(gate), probe, propose)
    held.update({key: now[key] for key in EXTRA if key in now})
    return held, listed


def elixir_alone(gate):
    """What the recording holds as Elixir's is what Elixir gives, and what
    it holds as no Elixir program is none: those that are not so. The
    compiler is not asked, nor Elixir for a program it did not finish or
    one over ASKED_AGAIN (but in lists, whose every program is larger, and
    which Elixir runs in seconds)."""
    held = json.loads(lzma.decompress(paths(gate)[0].read_bytes()))
    largest = gaps.TOO_LARGE if gate == 'lists' else gaps.ASKED_AGAIN
    left = set(gaps.not_finished(held)) | {n for n, source in enumerate(held['cases']) if len(source) > largest}
    refused = {int(n) for n in held['refused']} | {int(n) for n, answer in {**held['answers'], **held['differing']}.items() if answer is None}
    written, twins = gaps.elixir_given([asked(gate, text) for text in held['cases']], left, refused)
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


def checked(gate, listed_most, own_most, causes):
    """The gate's recording and differences, as they must hold together:
    every program one answer with its source, every one that is no Elixir
    program its reason, and every listed difference an Elixir program with
    the compiler's own answer, which is not Elixir's."""
    held = json.loads(lzma.decompress(paths(gate)[0].read_bytes()))
    differing = differences(gate)
    numbers = {str(n) for n in range(len(held['cases']))}
    assert numbers == set(held['answers']) == set(held['source']), 'a program without one answer and one source'
    assert set(held['source'].values()) <= {'elixir', 'alchem'}, set(held['source'].values())
    assert set(held['only']) == {n for n, source in held['source'].items() if source == 'alchem'}, 'a program that is no Elixir program without its reason'
    assert len(held['only']) <= own_most, f"{len(held['only'])} programs are held to the compiler's own answer, and OWN is {own_most}: a program that is Elixir's is held to Elixir"
    assert all(held['source'][n] == 'elixir' for n in held['via']) and set(held['via'].values()) <= {'twin'}
    assert set(differing.values()) <= set(causes), sorted(set(differing.values()) - set(causes))
    assert all(kind in ('wrong', 'refused', 'message', 'documented') for kind, _ in causes.values())
    assert len(differing) <= listed_most, (len(differing), listed_most)
    assert set(differing) == set(held['differing']), 'the differences listed are not those recorded'
    assert all(held['source'][n] == 'elixir' and held['differing'][n] != held['answers'][n] for n in differing), 'a difference listed that is none'
    assert all(held['source'][n] == 'elixir' and held['answers'][n][0] != 0 for n in held['refused']), 'a program refused where Elixir gives a value, and not listed'
    assert all(held['answers'][n] is not None for n in numbers if held['source'][n] == 'elixir')
    assert set(held['stderr']) <= numbers
    return held, differing


def verify(gate, compiler, listed_most, own_most, causes):
    """The gate's programs give what is recorded: Elixir's answer, or the
    compiler's own where a program is none of Elixir's, or, where listed,
    what the compiler gives now. A summary of the counts."""
    held, differing = checked(gate, listed_most, own_most, causes)
    wanted = {**held['answers'], **held['differing'], **{n: None for n in held['refused']}}
    gave = observed(gate, compiler, held['cases'], gating=True)
    mended = [n for n in differing if gave[int(n)][0] == held['answers'][n]]
    assert not mended, f'programs {mended[:8]} are listed as differing from Elixir and give its answers now: scripts/record-held-cases.py {gate} --probe strikes them (and LISTED comes down)'
    found = [(n, held['cases'][n][-300:], f"{held['source'][str(n)]}: {wanted[str(n)]}" + (f' (listed: {differing[str(n)]})' if str(n) in differing else ''), got, said[-300:])
             for n, (got, said) in enumerate(gave) if got != wanted[str(n)] or said[-600:] != held['stderr'].get(str(n), '')]
    assert not found, (len(found), found[:4])
    total = len(held['cases'])
    elixir = sum(source == 'elixir' for source in held['source'].values())
    kinds = {kind: sum(causes[cause][0] == kind for cause in differing.values()) for kind in ('wrong', 'refused', 'message', 'documented')}
    return (f"{total} programs; {elixir - len(differing)} give what Elixir gives ({sum(n not in differing for n in held['via'])} of them by their twins, and {len(held['refused'])} refused, where Elixir fails), "
            f"{total - elixir} that are no Elixir programs what the compiler gave when recorded ({sum(answer is None for answer in held['answers'].values())} of them refused), "
            f"and {len(differing)} are listed as differing from Elixir: {kinds['wrong']} wrong values, {kinds['refused']} refused, {kinds['message']} failures of another text, {kinds['documented']} documented")


def examples():
    """The choice of each program's answer, tried: the gates run these."""
    assert set(GATES) == set(WORKERS) == {'ordering', 'lists', 'nil_forms', 'written', 'corpus'} and all(runner in RUNNERS for _, _, runner in GATES.values())
    gave, other, refused = ('gave', [0, 'a\n']), ('gave', [1, '']), ('refused', 'CompileError m.exs:3: undefined function struct/2')
    cases = ['x', 'y', 'z', 'w', 'v']
    given = [([0, 'a\n'], ''), (None, 'm.alc:1:1: refused'), ([0, 'b\n'], 'warned'), ([1, ''], ''), ([0, 'a\n'], '')]
    written = {0: gave, 1: other, 2: gave, 3: refused, 4: gave}
    held, listed = held_of(cases, given, written, {}, {}, {'2': 'cause'})
    # Elixir's answer where it gives one; the compiler refusing what Elixir
    # fails is no difference; a listed one holds what the compiler gives
    # now; one Elixir refuses is the compiler's own, with why.
    assert held['source'] == {'0': 'elixir', '1': 'elixir', '2': 'elixir', '3': 'alchem', '4': 'elixir'} and held['refused'] == ['1'], held
    assert held['differing'] == {'2': [0, 'b\n']} and held['only'] == {'3': 'not in Elixir: struct/2'} and held['answers']['3'] == [1, ''], held
    assert held['stderr'] == {'1': 'm.alc:1:1: refused', '2': 'warned'} and listed == {'2': 'cause'}, held
    # A difference not listed stops the recording; --probe strikes a mended one.
    unlisted = []
    held_of(cases, given, {**written, 4: ('gave', [0, 'd\n'])}, {}, {}, {'2': 'cause'}, propose=unlisted)
    assert [n for n, *_ in unlisted] == [4], unlisted
    _, struck = held_of(cases, [*given[:2], ([0, 'a\n'], ''), *given[3:]], written, {}, {}, {'2': 'cause'}, probe=True)
    assert struck == {}, struck
    # A function value called by its name alone is called with the dot,
    # but where a function of the module has the name.
    plain = 'defmodule M do\n  def g(x), do: x\n  def main() do\n    f: fn[integer, integer] = fn x -> x end\n    g = fn x -> x end\n    IO.inspect(f(1) + g(2) + f.(3))\n  end\nend\n'
    assert dotted(plain) == plain.replace('f(1)', 'f.(1)'), dotted(plain)
    assert asked('lists', 'defmodule Main do\n' + ECHO + 'end\n') == 'defmodule Main do\n' + ELIXIR_ECHO + 'end\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('gate', nargs='?', choices=sorted(GATES))
    parser.add_argument('compiler', type=Path, nargs='?')
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--probe', action='store_true')
    parser.add_argument('--elixir', action='store_true')
    parser.add_argument('--all', action='store_true', help='ask Elixir again for the programs it did not finish')
    parser.add_argument('--examples', action='store_true')
    parser.add_argument('--survey', type=Path, help='write what differs, unlisted, to this file, and no answers')
    args = parser.parse_args()
    if args.examples:
        examples()
        print('record-held-cases: which answer each program is held to, and when a difference stops a recording')
        return 0
    if args.gate is None:
        parser.error('GATE is needed')
    path = paths(args.gate)[0]
    version = load('record_program_cases', ROOT / 'scripts/record-program-cases.py')
    version.elixir_version()
    if args.elixir:
        held, asked, wrong = elixir_alone(args.gate)
        if wrong:
            raise SystemExit(f'harness/{path.name} is not what Elixir {version.ELIXIR} gives for {len(wrong)} programs: {wrong[:4]}')
        print(f'{path.name} holds what Elixir {version.ELIXIR} gives: {asked} of its {len(held["cases"])} programs asked again (those Elixir finishes, of {gaps.TOO_LARGE if args.gate == "lists" else gaps.ASKED_AGAIN} bytes or fewer); {sum(s == "elixir" for s in held["source"].values())} are held to Elixir, {len(held["via"])} of them by their twins, and {len(held["only"])} are none of its own')
        return 0
    if args.compiler is None:
        parser.error('COMPILER is needed')
    if args.survey:
        unlisted = []
        held, listed = recorded(args.gate, args.compiler.resolve(), probe=True, propose=unlisted, every=args.all)
        args.survey.write_text(json.dumps({'unlisted': unlisted, 'only': held['only'], 'source': held['source'], 'via': held['via']}, ensure_ascii=False))
        print(f'{len(unlisted)} unlisted differences; {sum(s == "elixir" for s in held["source"].values())} of {len(held["source"])} programs are Elixir programs, {len(held["via"])} by their twins')
        return 0
    held, listed = recorded(args.gate, args.compiler.resolve(), probe=args.probe, every=args.all)
    said = f'{sum(s == "elixir" for s in held["source"].values())} programs ({len(held["via"])} by their twins) and what the compiler gives for {len(held["only"])} that are no Elixir programs; {len(listed)} differences are listed'
    if args.check:
        now = json.loads(lzma.decompress(path.read_bytes()))
        if now != json.loads(json.dumps(held)):
            differ = {k: [n for n in held[k] if now.get(k, {}).get(n) != held[k][n]][:4] if isinstance(held[k], dict) else '' for k in held if now.get(k) != held[k]}
            raise SystemExit(f'harness/{path.name} is not what Elixir {version.ELIXIR} and this compiler give: {differ} differ')
        print(f'{path.name} holds what Elixir {version.ELIXIR} gives for {said}')
        return 0
    path.write_bytes(gaps.pack(held))
    write_differences(args.gate, listed)
    print(f'wrote {path.name}: what Elixir {version.ELIXIR} gives for {said}')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
