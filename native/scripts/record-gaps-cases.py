#!/usr/bin/env python3
"""What Elixir gives for the programs of harness/gaps.py: the answers the
gate holds the compiler to.

    record-gaps-cases.py COMPILER            write the answers
    record-gaps-cases.py COMPILER --check    the answers written are these
    record-gaps-cases.py COMPILER --probe    strike the differences the compiler no longer has
    record-gaps-cases.py --elixir            what is written as Elixir's is what Elixir gives (no compiler)
    record-gaps-cases.py --twin N            print case N as Elixir is given it

harness/gaps-cases.json.xz holds the programs (cases) and, for each, one
answer and where it is from, as harness/programs.json.xz does for the random
programs (scripts/record-program-cases.py, whose ways these are):

- "elixir": the program is an Elixir program, as it is written or once its
  types are taken away (twin; via says which), and the answer is the status
  Elixir ends with and what it prints on standard output. Elixir is run
  here, not by the gate.
- "alchem": the program is not one, and the answer is what the compiler's
  program gives, or null where the compiler refuses it. Why it is not is
  kept with it (only): it names a sum type, Elixir refuses its text, it
  calls what Elixir has not, or it is too much for Elixir (TOO_LARGE,
  LIMIT).

A program that is Elixir's and that the compiler answers otherwise, or
refuses, is a difference: harness/gaps-differences.tsv lists it with its
cause (harness/gaps.py, CAUSES), and the gate holds the compiler to what it
gives now. One that is not listed stops the recording: it is mended or
listed, by hand. --probe strikes the listed ones the compiler now answers
as Elixir does.

The twin of a program is its text with the types taken away: the types of a
def's and an fn's parameters and of what they give, a typed binding (v:
integer = 1), a struct written as a module of its own with defstruct, none
as nil (but where the program binds the name), ok(x), error(e) and some(x)
as {:ok, x}, {:error, e} and x, and Bitwise imported, whose operators the
compiler has without. A program is given to Elixir as it is written first,
and as its twin where Elixir refuses that or gives another answer than the
compiler: a typed head such as def f(x: integer) do is Elixir too, of
another meaning. A program the compiler refuses is its text as written
alone: what a typed program is refused for, its types among it, the twin no
longer says.

Elixir is given the programs many to a virtual machine, each compiled and
run in a process of its own whose output is kept apart, and its modules
taken away again; one it does not come back from is found alone.
"""
import argparse
import base64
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
import threads  # noqa: E402  executable and run: a program written and run among threads

CASES = ROOT / 'harness/gaps-cases.json.xz'
DIFFERENCES = ROOT / 'harness/gaps-differences.tsv'
# A program longer than this is not given to Elixir: its compiler takes
# from tens of seconds to minutes for the programs of the fixed limits,
# which are here for their size.
TOO_LARGE = 64000
# The seconds Elixir has for one program.
LIMIT = 60
# A program over this is not asked of Elixir again where the compiler is
# not (--elixir, which the workflow runs): the programs past it take
# Elixir's compiler seconds each.
ASKED_AGAIN = 8000
# Two schedulers that do not wait busily: a program is compiled and run on
# one, and many virtual machines run side by side.
ERL = '+S 2:2 +sbwt none +sbwtdcpu none +sbwtdio none'

PRELUDE = r'''Code.compiler_options(ignore_module_conflict: true)

defmodule AlchemTwin do
  defmacro ok(x), do: quote(do: {:ok, unquote(x)})
  defmacro error(x), do: quote(do: {:error, unquote(x)})
  defmacro some(x), do: x
end

defmodule Recorder do
  # A program is compiled and run in a process of its own, which what it
  # prints goes to; its modules are taken away after it, so that no later
  # program finds them.
  def run(n, text, main, limit) do
    {:ok, io} = StringIO.open("")
    parent = self()

    {pid, ref} =
      spawn_monitor(fn ->
        Process.group_leader(self(), io)
        send(parent, {:answer, answer(text, main)})
      end)

    said =
      receive do
        {:answer, said} ->
          said

        {:DOWN, ^ref, _, _, reason} ->
          "refused " <> Base.encode64(one_line(Kernel.inspect(reason)))
      after
        limit * 1000 ->
          Process.exit(pid, :kill)
          "slow -"
      end

    Process.demonitor(ref, [:flush])
    {_, out} = StringIO.contents(io)
    IO.puts("#{n} " <> said <> " " <> Base.encode64(out))
  end

  defp answer(text, main) do
    case made(text) do
      {:refused, said} ->
        "refused " <> Base.encode64(said)

      {:ok, modules} ->
        status =
          try do
            if main != "", do: apply(Module.concat([main]), :main, [])
            "gave 0"
          rescue
            e in UndefinedFunctionError -> "undefined " <> Base.encode64(one_line(Exception.message(e)))
            _ -> "gave 1"
          catch
            _, _ -> "gave 1"
          end

        for {module, _} <- modules do
          :code.purge(module)
          :code.delete(module)
        end

        status
    end
  end

  # What Elixir's compiler says of a text it refuses is its first error,
  # which names the function it has not; the exception says only that
  # there were errors.
  defp made(text) do
    {made, diagnostics} =
      Code.with_diagnostics(fn ->
        try do
          {:ok, Code.compile_string(text, "m.exs")}
        rescue
          e -> {:refused, e}
        end
      end)

    case {made, Enum.find(diagnostics, &(&1.severity == :error))} do
      {{:refused, e}, nil} -> {:refused, Kernel.inspect(e.__struct__) <> " " <> one_line(Exception.message(e))}
      {{:refused, e}, error} -> {:refused, Kernel.inspect(e.__struct__) <> " " <> one_line(error.message)}
      {made, _} -> made
    end
  end

  defp one_line(text), do: text |> String.split("\n") |> hd()
end
'''

OPEN, CLOSE = '([{', ')]}'
HEAD = re.compile(r'\b(defp?|fn)(?=[ (])')
NAMED = re.compile(r' [a-z_]\w*[?!]?\(')
TYPE = re.compile(r'[A-Za-z_][\w.]*')
TYPED = re.compile(r': (?=[A-Za-z_])')
STRUCT = re.compile(r'^([ \t]*)struct (\w+) do\n(.*?)^\1end\n', re.M | re.S)
SUM = re.compile(r'^\s*type \w+', re.M)
SOME_ARM = re.compile(r'^(\s*)some\(([a-z_]\w*)\) ->', re.M)
NONE = re.compile(r'(?<![\w.:"@])none(?![\w?!(:"])')
# none as a name of the program's own: bound, or a parameter.
NONE_BOUND = re.compile(r'(?<![\w.:"@])none(?: =(?!=)|: [a-z])')
# The bitwise operators, which Elixir has by an import.
BITWISE = re.compile(r'&&&|\|\|\||\^\^\^|~~~|<<<|>>>')
MODULE = re.compile(r'^(\s*defmodule [\w.]+ do)[ \t]*$', re.M)
MAIN = re.compile(r'^defmodule ([\w.]+) do(.*?)(?=^defmodule |\Z)', re.M | re.S)


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def masked(text):
    """text with what is not code (strings but for what they interpolate,
    heredocs, sigils, comments, characters written ?c) written over with
    U+0001, so that a place in it is the same place in text."""
    out, i, n = list(text), 0, len(text)

    def blank(start, end):
        for k in range(start, min(end, n)):
            if out[k] != '\n':
                out[k] = '\x01'

    def string(i, quote):
        j = i + len(quote)
        start = i
        while j < n and not text.startswith(quote, j):
            if text[j] == '\\':
                j += 2
            elif text.startswith('#{', j):
                blank(start, j + 2)
                j = code(j + 2, '}')
                start = j - 1
            else:
                j += 1
        blank(start, j + len(quote))
        return j + len(quote)

    def code(i, until):
        depth = 0
        while i < n:
            c = text[i]
            if until and depth == 0 and c == until:
                return i + 1
            if c == '{':
                depth += 1
            elif c == '}':
                depth -= 1
            if c == '#':
                j = text.find('\n', i)
                j = n if j < 0 else j
                blank(i, j)
                i = j
            elif text.startswith('"""', i):
                i = string(i, '"""')
            elif c == '"':
                i = string(i, '"')
            elif c == '?' and i + 1 < n and not (text[i - 1:i].isalnum() or text[i - 1:i] in (')', ']', '_')):
                end = i + (3 if text[i + 1] == '\\' else 2)
                blank(i, end)
                i = end
            elif c == '~' and i + 2 < n and text[i + 1].isalpha() and text[i + 2] in '([{<"/|\'':
                close = {'(': ')', '[': ']', '{': '}', '<': '>'}.get(text[i + 2], text[i + 2])
                j = i + 3
                while j < n and text[j] != close:
                    j += 2 if text[j] == '\\' else 1
                blank(i, j + 1)
                i = j + 1
            else:
                i += 1
        return i

    code(0, None)
    return ''.join(out)


def closing(text, at):
    """Where the bracket opened at at is closed, or -1."""
    depth = 0
    for i in range(at, len(text)):
        if text[i] in OPEN:
            depth += 1
        elif text[i] in CLOSE:
            depth -= 1
            if depth == 0:
                return i
    return -1


def type_end(text, at):
    """Where the type written from at ends: a name and what it holds in
    square brackets."""
    m = TYPE.match(text, at)
    if not m:
        return at
    return closing(text, m.end()) + 1 if text[m.end():m.end() + 1] == '[' else m.end()


def parameters(code, start, end, edits):
    """The edits that take the types from the parameters written in
    code[start:end]: x: integer is x, and x: integer = 1 is x \\\\ 1."""
    depth, at = 0, start
    for i in range(start, end + 1):
        c = code[i] if i < end else ','
        if c in OPEN:
            depth += 1
        elif c in CLOSE:
            depth -= 1
        elif c == ',' and depth == 0:
            m = re.compile(r'\s*[a-z_]\w*(: )(?=[A-Za-z_])').match(code, at, i)
            if m:
                stop = type_end(code, m.end())
                default = re.compile(r'\s*=\s*').match(code, stop, i)
                edits.append((m.start(1), default.end() if default else stop, ' \\\\ ' if default else ''))
            at = i + 1


def untyped(source):
    """source with the types of its heads and bindings taken away, none as
    nil and an arm of some(v) as one of v that is not nil."""
    code = masked(source)
    edits, at = [], 0
    for m in HEAD.finditer(code):
        if m.start() < at:
            continue
        if m.group(1) == 'fn':
            # fn(x: integer): integer do ... end is fn x -> ... end.
            if code[m.end():m.end() + 1] != '(':
                continue
            close = closing(code, m.end())
            if close < 0:
                continue
            end = close + 1
            typed = TYPED.match(code, end)
            if typed:
                end = type_end(code, typed.end())
            does = re.compile(r'\s+do\b').match(code, end)
            if not does:
                continue
            edits.append((m.end(), m.end() + 1, ' '))
            parameters(code, m.end() + 1, close, edits)
            edits.append((close, does.end(), ' ->'))
            at = does.end()
            continue
        name = NAMED.match(code, m.end())
        if not name:
            continue
        close = closing(code, name.end() - 1)
        if close < 0:
            continue
        parameters(code, name.end(), close, edits)
        typed = TYPED.match(code, close + 1)
        if typed:
            edits.append((close + 1, type_end(code, typed.end()), ''))
        at = close + 1
    # v: integer = 1, at the start of a line.
    for m in re.compile(r'^\s*[a-z_]\w*(: )(?=[A-Za-z_])', re.M).finditer(code):
        stop = type_end(code, m.end())
        if code.startswith(' = ', stop) and not any(a <= m.start(1) < b for a, b, _ in edits):
            edits.append((m.start(1), stop, ''))
    for m in SOME_ARM.finditer(code):
        edits.append((m.start(), m.end(), f'{m.group(1)}{m.group(2)} when {m.group(2)} != nil ->'))
    if not NONE_BOUND.search(code):
        for m in NONE.finditer(code):
            edits.append((m.start(), m.end(), 'nil'))
    out, at = [], 0
    for start, end, text in sorted(edits):
        if start < at:
            continue
        out.append(source[at:start] + text)
        at = end
    return ''.join(out) + source[at:]


def no_twin(source):
    """Why a program has no twin, or None: it names a sum type, which
    Elixir has none of."""
    return 'a sum type' if SUM.search(masked(source)) else None


def twin(source):
    """The Elixir text of a program: the program itself where it writes no
    types, and None where it has no twin (no_twin)."""
    if no_twin(source):
        return None
    structs = []

    def struct(m):
        fields = []
        for line in m.group(3).split('\n'):
            field = re.match(r'\s*(\w+): (.*)$', line)
            if field:
                default = re.match(r'\s*=\s*(.*)$', field.group(2)[type_end(field.group(2), 0):])
                fields.append(f'{field.group(1)}: {default.group(1) if default else "nil"}')
        structs.append(f'defmodule {m.group(2)} do\n  defstruct [{", ".join(fields)}]\nend\n')
        return ''

    text = untyped(STRUCT.sub(struct, source))
    if text == source and not BITWISE.search(masked(source)):
        return source
    return ''.join(structs) + MODULE.sub(r'\1\n  import AlchemTwin\n  import Bitwise', text)


def main_of(source):
    """The module whose main Elixir is to call: the last that defines one."""
    found = ''
    for module in MAIN.finditer(source):
        if re.search(r'^\s+def main\(\)', module.group(2), re.M):
            found = module.group(1)
    return found


def elixir_script(texts):
    """The script that prints, for each of [(number, text)], its number and
    what Elixir makes of it."""
    out = [PRELUDE]
    for number, text in texts:
        out.append(f'Recorder.run({number}, {json.dumps(text, ensure_ascii=False)}, "{main_of(text)}", {LIMIT})'.replace('#{', '\\#{'))
    return '\n'.join(out) + '\n'


def elixir_answers(texts):
    """{number: ('gave', [status, output]) | ('refused' | 'undefined' |
    'slow', why)} of [(number, text)]. A program Elixir does not come back
    from (it ends the virtual machine) is found alone, and is refused."""
    if not texts:
        return {}
    with tempfile.TemporaryDirectory(prefix='alchem-record-gaps-') as top:
        path = Path(top) / 'cases.exs'
        path.write_text(elixir_script(texts))
        try:
            run = subprocess.run(['bash', '-c', f'ulimit -v 16000000; exec elixir --erl "{ERL}" "$0"', str(path)], capture_output=True, text=True, errors='replace', timeout=(LIMIT + 5) * len(texts) + 60, cwd=top, stdin=subprocess.DEVNULL)
            out = run.stdout
        except subprocess.TimeoutExpired:
            out = ''
    found = {}
    for line in out.split('\n'):
        m = re.match(r'(\d+) (gave|refused|undefined|slow) (\S+) (\S*)$', line)
        if m and m.group(2) == 'gave':
            found[int(m.group(1))] = ('gave', [int(m.group(3)), base64.b64decode(m.group(4)).decode('utf8', 'replace')])
        elif m and m.group(2) == 'slow':
            found[int(m.group(1))] = ('slow', f'Elixir does not finish it in {LIMIT} seconds')
        elif m:
            found[int(m.group(1))] = (m.group(2), base64.b64decode(m.group(3)).decode('utf8', 'replace'))
    if all(number in found for number, _ in texts):
        return found
    if len(texts) == 1:
        return {texts[0][0]: ('refused', 'Elixir does not come back from it')}
    half = len(texts) // 2
    return {**elixir_answers(texts[:half]), **elixir_answers(texts[half:])}


def elixir_all(texts, size=64):
    """elixir_answers of every one of [(number, text)], many virtual
    machines side by side."""
    parts = [texts[i:i + size] for i in range(0, len(texts), size)]
    with ThreadPoolExecutor(max(1, (os.cpu_count() or 4) // 2)) as pool:
        return {n: found for part in pool.map(elixir_answers, parts) for n, found in part.items()}


def compiler_answers(compiler, cases):
    """[[status, standard output, standard error] | None] of the programs:
    what the compiler's program gives, as the gate runs it, or None for
    one the compiler refuses."""
    with tempfile.TemporaryDirectory(prefix='alchem-record-gaps-') as top:
        def one(item):
            number, source = item
            built = threads.run([str(compiler)], input=source.encode(), capture_output=True, env={'PATH': ''}, timeout=120)
            if built.returncode != 0:
                assert (built.returncode, built.stdout) == (65, b''), (source[:200], built.returncode)
                return None
            out = Path(top) / f'p{number}'
            threads.executable(out, built.stdout)
            ran = threads.run([str(out)], capture_output=True, env={'PATH': ''}, cwd=top, stdin=subprocess.DEVNULL, timeout=120)
            out.unlink()
            return [ran.returncode, ran.stdout.decode('utf8', 'replace'), ran.stderr.decode('utf8', 'replace')]
        with ThreadPoolExecutor(8) as pool:
            return list(pool.map(one, enumerate(cases)))


def why_only(found):
    """Why a program is not an Elixir program, from what Elixir said of
    it."""
    kind, said = found
    if kind == 'slow' or said in ('a sum type', 'Elixir does not come back from it'):
        return said
    if kind == 'undefined':
        m = re.search(r'function (\S+) is undefined', said)
        return 'not in Elixir: ' + (m.group(1) if m else said[:80])
    m = re.search(r'undefined function (\w+[?!]?/\d+)', said)
    if m:
        return 'not in Elixir: ' + m.group(1)
    return 'Elixir refuses it: ' + said[:120]


def elixir_given(cases, left=(), refused=()):
    """What Elixir makes of each program as it is written and as its twin:
    ({number: found}, {number: found}), the twins of those alone whose
    twin is another text. A program over TOO_LARGE is given neither way,
    nor is one of left; one of refused, which the compiler refuses, is
    given as it is written alone (chosen)."""
    asked = [(n, source) for n, source in enumerate(cases) if len(source) <= TOO_LARGE and n not in left]
    twins = [(n, twin(source)) for n, source in asked if n not in refused]
    sources = dict(asked)
    return elixir_all(asked), elixir_all([(n, text) for n, text in twins if text is not None and text != sources[n]])


def chosen(source, given, first, second):
    """(via, found) of a program: which text Elixir's answer is of, as it
    is written or its twin, and that answer; found is None for a program
    that was not asked (over TOO_LARGE, or left). first and second are what
    Elixir makes of the two (second None where the twin is the same text,
    or there is none), and given what the compiler's program gives, None
    where the compiler refuses it.

    The text as written is the one where Elixir's answer for it is the
    compiler's, or the twin gives none. A program the compiler refuses is
    its text as written alone: what a typed program is refused for, its
    types among it, the twin no longer says."""
    if first is None:
        return 'written', None
    if given is None:
        second = None
    if first[0] == 'gave' and (second is None or second[0] != 'gave' or given[:2] == first[1]):
        return 'written', first
    if second is not None and second[0] == 'gave':
        return 'twin', second
    if no_twin(source):
        return 'written', ('refused', no_twin(source))
    return 'written', second if second is not None else first


def differences():
    """{number: cause} of harness/gaps-differences.tsv."""
    listed = {}
    for line in DIFFERENCES.read_text().split('\n') if DIFFERENCES.exists() else []:
        if line and not line.startswith('#'):
            number, cause = line.split('\t')
            listed[number] = cause
    return listed


def write_differences(listed):
    head = '# The programs of harness/gaps-cases.json.xz that are Elixir programs and that the\n# compiler answers otherwise or refuses, each with its cause (harness/gaps.py CAUSES\n# tells them). scripts/record-gaps-cases.py --probe strikes those the compiler mends.\n'
    DIFFERENCES.write_text(head + ''.join(f'{n}\t{cause}\n' for n, cause in sorted(listed.items(), key=lambda item: (item[1], int(item[0])))))


def not_finished(held):
    """The numbers of the programs the file holds as ones Elixir does not
    finish, or come back from."""
    return {int(n): why for n, why in held.get('only', {}).items() if 'does not finish' in why or 'does not come back' in why}


def recorded(compiler, probe=False, propose=None, every=False):
    """What gaps-cases.json.xz is to hold, and the differences listed. A
    program the file holds as one Elixir does not finish is not asked of
    it again, but with every: each takes its whole LIMIT."""
    now = json.loads(lzma.decompress(CASES.read_bytes()))
    cases = now['cases']
    left = {} if every else not_finished(now)
    given = compiler_answers(compiler, cases)
    written, twins = elixir_given(cases, left, {n for n, got in enumerate(given) if got is None})
    listed = differences()
    answers, source, only, via, stderr, refused, unlisted, mended = {}, {}, {}, {}, {}, [], [], []
    for number, text in enumerate(cases):
        n = str(number)
        got = given[number]
        if got is not None and got[2]:
            stderr[n] = got[2]
        way, found = chosen(text, got, written.get(number), twins.get(number))
        if found is not None and found[0] == 'gave':
            source[n] = 'elixir'
            answers[n] = found[1]
            if way == 'twin':
                via[n] = way
            # What Elixir fails when it runs, the compiler may refuse: no
            # difference to list.
            same = got[:2] == found[1] if got is not None else found[1][0] != 0
            if got is None and same:
                refused.append(n)
            if not same and n not in listed:
                unlisted.append((number, found[1], got[:2] if got is not None else None))
            elif same and n in listed:
                mended.append(n)
        else:
            source[n] = 'alchem'
            answers[n] = got[:2] if got is not None else None
            only[n] = left[number] if number in left else f'too large to ask Elixir: over {TOO_LARGE} bytes' if found is None else why_only(found)
    if propose is not None:
        propose.extend(unlisted)
    elif unlisted:
        shown = '\n'.join(f'--- {n}\n{cases[n][:600]}\n  elixir: {wanted}\n  compiler: {got}' for n, wanted, got in unlisted[:5])
        raise SystemExit(f'{len(unlisted)} programs are Elixir programs that the compiler answers otherwise and that harness/gaps-differences.tsv does not list:\n{shown}')
    stale = [n for n in listed if source.get(n) != 'elixir']
    if mended or stale:
        if not probe:
            raise SystemExit(f'programs {(mended + stale)[:8]} are listed as differences and the compiler answers them as Elixir does (--probe strikes them)')
        listed = {n: cause for n, cause in listed.items() if n not in mended and n not in stale}
    differing = {n: (given[int(n)][:2] if given[int(n)] is not None else None) for n in listed}
    return {'cases': cases, 'answers': answers, 'source': source, 'only': only, 'via': via, 'stderr': stderr, 'differing': differing, 'refused': refused}, listed


def elixir_alone():
    """What the file holds as Elixir's is what Elixir gives, and what it
    holds as no Elixir program is none: those that are not so. The compiler
    is not asked, nor Elixir for a program it did not finish or one over
    ASKED_AGAIN."""
    held = json.loads(lzma.decompress(CASES.read_bytes()))
    left = set(not_finished(held)) | {n for n, source in enumerate(held['cases']) if len(source) > ASKED_AGAIN}
    refused = {int(n) for n in held['refused']} | {int(n) for n, answer in {**held['answers'], **held['differing']}.items() if answer is None}
    written, twins = elixir_given(held['cases'], left, refused)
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


def pack(held):
    return lzma.compress(json.dumps(held, sort_keys=True, ensure_ascii=False).encode(), preset=9)


def examples():
    """The twin, the text chosen and the reasons, tried: harness/gaps.py
    runs these with the gate."""
    typed = ('defmodule Main do\n  struct Op do\n    name: string\n    run: fn[integer, integer] = fn x -> x end\n  end\n'
             '  def inc(x: integer, by: integer = 1): integer do x + by end\n'
             '  def pick(r: result[tuple[integer, string], string]): option[integer] do\n    case r do\n      ok(t) -> some(elem(t, 0))\n      error(_) -> none\n    end\n  end\n'
             '  def main() do\n    v: tuple[integer, fn[integer, integer]] = {1, (fn(x: integer): integer do x + 1 end)}\n'
             '    case pick(ok({2, "b"})) do\n      some(n) -> IO.inspect(n)\n      none -> IO.puts("none: def f(x: integer): integer do")\n    end\n    # v: integer = none\n'
             '    IO.inspect(%Op{name: "#{inc(1)}"}.name)\n  end\nend\n')
    assert twin(typed) == ('defmodule Op do\n  defstruct [name: nil, run: fn x -> x end]\nend\n'
                           'defmodule Main do\n  import AlchemTwin\n  import Bitwise\n'
                           '  def inc(x, by \\\\ 1) do x + by end\n'
                           '  def pick(r) do\n    case r do\n      ok(t) -> some(elem(t, 0))\n      error(_) -> nil\n    end\n  end\n'
                           '  def main() do\n    v = {1, (fn x -> x + 1 end)}\n'
                           '    case pick(ok({2, "b"})) do\n      n when n != nil -> IO.inspect(n)\n      nil -> IO.puts("none: def f(x: integer): integer do")\n    end\n    # v: integer = none\n'
                           '    IO.inspect(%Op{name: "#{inc(1)}"}.name)\n  end\nend\n'), twin(typed)
    plain = 'defmodule M do\n  def main() do\n    m = %{a: 1, none: 2}\n    IO.inspect(m.none)\n    f = fn(x) -> x end\n    IO.inspect(f.(?n))\n  end\nend\n'
    assert twin(plain) == plain, twin(plain)
    assert twin('defmodule M do\n  def main() do\n    IO.inspect(5 &&& 3)\n  end\nend\n') == 'defmodule M do\n  import AlchemTwin\n  import Bitwise\n  def main() do\n    IO.inspect(5 &&& 3)\n  end\nend\n'
    assert twin('defmodule M do\n  type T do\n    a\n  end\nend\n') is None and no_twin('defmodule M do\n  type T do\n    a\n  end\nend\n') == 'a sum type'
    assert main_of('defmodule A do\n  def main() do 1 end\nend\ndefmodule B do\n  def f() do 1 end\nend\n') == 'A'
    # A text Elixir takes as it is written, of the compiler's answer, is
    # held as written; one it takes with another answer is held by its twin
    # where the twin gives the compiler's; one neither gives is no Elixir
    # program, and one over TOO_LARGE is not asked.
    gave, other, refused = ('gave', [0, 'a\n']), ('gave', [1, '']), ('refused', 'SyntaxError m.exs:1')
    assert chosen('x', [0, 'a\n', ''], gave, None) == ('written', gave)
    assert chosen('x', [0, 'a\n', ''], gave, other) == ('written', gave)
    assert chosen('x', [0, 'a\n', ''], other, gave) == ('twin', gave)
    assert chosen('x', [0, 'b\n', ''], other, gave) == ('twin', gave)
    assert chosen('x', [0, 'a\n', ''], refused, gave) == ('twin', gave)
    assert chosen('x', [0, 'a\n', ''], refused, None) == ('written', refused)
    assert chosen('x', [0, 'a\n', ''], refused, refused) == ('written', refused)
    # What the compiler refuses is its text as written alone.
    assert chosen('x', None, gave, other) == ('written', gave)
    assert chosen('x', None, refused, gave) == ('written', refused)
    assert chosen('defmodule M do\n  type T do\n    a\n  end\nend\n', [0, 'a\n', ''], refused, None) == ('written', ('refused', 'a sum type'))
    assert chosen('x', [0, 'a\n', ''], None, None) == ('written', None)
    # none is nil, but where the program binds the name.
    bound = 'defmodule T do\n  def f(none: integer): integer do none + 1 end\n  def main() do\n    none = 2\n    IO.inspect(none + f(none))\n  end\nend\n'
    assert twin(bound) == 'defmodule T do\n  import AlchemTwin\n  import Bitwise\n  def f(none) do none + 1 end\n  def main() do\n    none = 2\n    IO.inspect(none + f(none))\n  end\nend\n', twin(bound)
    assert no_twin('defmodule M do\n  def main() do\n    IO.puts("""\n    type T do\n    """)\n  end\nend\n') is None
    assert why_only(('refused', 'a sum type')) == 'a sum type'
    assert why_only(('undefined', 'function Bytes.new/1 is undefined (module Bytes is not available)')) == 'not in Elixir: Bytes.new/1'
    assert why_only(('refused', 'CompileError m.exs:3: undefined function struct/2')) == 'not in Elixir: struct/2'


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('compiler', type=Path, nargs='?')
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--probe', action='store_true')
    parser.add_argument('--elixir', action='store_true')
    parser.add_argument('--all', action='store_true', help='ask Elixir again for the programs it did not finish')
    parser.add_argument('--examples', action='store_true')
    parser.add_argument('--twin', type=int)
    parser.add_argument('--survey', type=Path, help='write what differs, unlisted, to this file, and no answers')
    args = parser.parse_args()
    if args.examples:
        examples()
        print('record-gaps-cases: the twin of a typed program, the text Elixir is asked for, and why a program is none of its own')
        return 0
    if args.twin is not None:
        text = twin(json.loads(lzma.decompress(CASES.read_bytes()))['cases'][args.twin])
        print(text if text is not None else '# names a sum type: no Elixir program')
        return 0
    version = load('record_program_cases', ROOT / 'scripts/record-program-cases.py')
    version.elixir_version()
    if args.elixir:
        held, asked, wrong = elixir_alone()
        if wrong:
            raise SystemExit(f'harness/gaps-cases.json.xz is not what Elixir {version.ELIXIR} gives for {len(wrong)} programs: {wrong[:4]}')
        print(f'gaps-cases.json.xz holds what Elixir {version.ELIXIR} gives: {asked} of its {len(held["cases"])} programs asked again (those of {ASKED_AGAIN} bytes or fewer that Elixir finishes); {sum(s == "elixir" for s in held["source"].values())} are held to Elixir, {len(held["via"])} of them by their twins, and {len(held["only"])} are none of its own')
        return 0
    if args.compiler is None:
        parser.error('COMPILER is needed')
    if args.survey:
        unlisted = []
        held, listed = recorded(args.compiler.resolve(), probe=True, propose=unlisted, every=args.all)
        args.survey.write_text(json.dumps({'unlisted': unlisted, 'only': held['only'], 'source': held['source'], 'via': held['via']}, ensure_ascii=False))
        print(f'{len(unlisted)} unlisted differences; {sum(s == "elixir" for s in held["source"].values())} of {len(held["source"])} programs are Elixir programs, {len(held["via"])} by their twins')
        return 0
    held, listed = recorded(args.compiler.resolve(), probe=args.probe, every=args.all)
    said = f'{sum(s == "elixir" for s in held["source"].values())} programs ({len(held["via"])} by their twins) and what the compiler gives for {len(held["only"])} that are no Elixir programs; {len(listed)} differences are listed'
    if args.check:
        now = json.loads(lzma.decompress(CASES.read_bytes()))
        if now != json.loads(json.dumps(held)):
            differ = {k: [n for n in held[k] if now.get(k, {}).get(n) != held[k][n]][:4] if isinstance(held[k], dict) else '' for k in held if now.get(k) != held[k]}
            raise SystemExit(f'harness/gaps-cases.json.xz is not what Elixir {version.ELIXIR} and this compiler give: {differ} differ')
        print(f'gaps-cases.json.xz holds what Elixir {version.ELIXIR} gives for {said}')
        return 0
    CASES.write_bytes(pack(held))
    write_differences(listed)
    print(f'wrote {CASES.name}: what Elixir {version.ELIXIR} gives for {said}')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
