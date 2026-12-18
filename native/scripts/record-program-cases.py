#!/usr/bin/env python3
"""What Elixir gives for the random programs of harness/programs.py: the
answers the gate holds alchem to.

    record-program-cases.py ALCHEM            write the answers
    record-program-cases.py ALCHEM --check    the answers written are these
    record-program-cases.py ALCHEM --probe    strike the differences alchem no longer has
    record-program-cases.py ALCHEM --probe-held   strike matches against the held Elixir answers
    record-program-cases.py --elixir          what is written as Elixir's is what Elixir gives (no alchem)
    record-program-cases.py --twin N          print case N as Elixir runs it

harness/programs.json.xz holds the cases (scripts/generate-program-cases.py
made them) and, for each, one answer and where it is from:

- "elixir": the case is an Elixir program once its types are taken away
  (twin), and the answer is what Elixir prints for it. Elixir is run here,
  not by the gate.
- "alchem": the case is not one, and the answer is what alchem prints. Why
  it is not is kept with it (only): it names a sum type (Shape), which
  Elixir has none of, or a function Elixir's library has not, or Elixir
  refuses its text.

A case alchem refuses when it compiles is kept with what `check` says of it
(refused), and is no difference where Elixir fails when it runs the case:
what a typed program is refused for, Elixir raises for.

A case that is an Elixir program and that alchem answers otherwise is a
difference: harness/programs-differences.tsv lists it with its cause, and
the gate holds alchem to the answer it gives now and names Elixir's. The
causes are told in harness/programs.py (CAUSES), each a wrong value still to
mend or a difference docs/elixir-parity.md records. A case that is not
listed and differs stops the recording: it is mended or listed, by hand.
--probe strikes the listed cases alchem now answers as Elixir does.

The twin of a case is its text with the types taken away: a typed binding
(v1: integer = 1) and a typed fn (fn(v: integer): integer do v end) written
without them, some(v) and none in a case written as the value and nil, and
the functions of the cases' module (generate-program-cases.py's PRELUDE)
written in Elixir, where ok(x) is {:ok, x}, error(e) is {:error, e} and
some(x) is x. The struct P is a module of its own, so that inspect names it
as alchem does, and inspect writes a map or a set in the order of its keys
(custom_options: [sort_maps: true], and MapSet's Inspect written again to
sort): the order Elixir writes atoms in is
that in which its virtual machine made them, and differs from run to run.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/programs.json.xz'
DIFFERENCES = ROOT / 'harness/programs-differences.tsv'
ELIXIR = '1.20'
REFUSED = 'refused: '

PRELUDE = r'''Code.compiler_options(ignore_module_conflict: true)

# A set is written in the order of its elements, as a map is below.
defimpl Inspect, for: MapSet do
  import Inspect.Algebra

  def inspect(map_set, %Inspect.Opts{} = opts) do
    list = Enum.sort(MapSet.to_list(map_set))

    case Inspect.List.inspect(list, %Inspect.Opts{opts | charlists: :as_lists}) do
      {doc, %Inspect.Opts{} = inner} -> {concat(["MapSet.new(", doc, ")"]), %Inspect.Opts{inner | charlists: opts.charlists}}
      doc -> concat(["MapSet.new(", doc, ")"])
    end
  end
end

defmodule P do
  defstruct [:x, name: "p", tags: []]
end

defmodule Cases do
  defmacro ok(x), do: quote(do: {:ok, unquote(x)})
  defmacro error(x), do: quote(do: {:error, unquote(x)})
  defmacro some(x), do: x

  # Only a fetch, possibly passed through tap, has a tag to unwrap.
  defmacro fetch_option(expr) do
    if fetched?(expr), do: quote(do: Cases.unfetch(unquote(expr))), else: expr
  end

  defp fetched?({:|>, _, [left, {:tap, _, [_]}]}), do: fetched?(left)
  defp fetched?({{:., _, [{:__aliases__, _, [name]}, :fetch]}, _, [_, _]}), do: name in [:Enum, :Map, :Keyword]
  defp fetched?(_), do: false

  def unfetch({:ok, value}), do: value
  def unfetch(:error), do: nil

  def fact(0), do: 1
  def fact(n), do: if(n < 0, do: 0 - n, else: n * fact(n - 1))
  def pair(a, b), do: {b, a}
  def apply_to(x, f), do: f.(x)
  def opt(n), do: if(n > 0, do: n, else: nil)
  def res(n), do: if(n > 0, do: {:ok, n}, else: {:error, "bad " <> to_string(n)})
  def twice(n, by \\ 2), do: n * by
  def a ^^^ b, do: Bitwise.bxor(a, b)

  # Maps and sets are written in the order of their keys: the order Elixir
  # writes atoms in is that in which its virtual machine made them, which
  # is no property of the program (docs/elixir-parity.md).
  def inspect(value), do: Kernel.inspect(value, custom_options: [sort_maps: true])
end

defmodule Recorder do
  import Kernel, except: [inspect: 1]
  import Cases
  import Bitwise, only: [&&&: 2, |||: 2]

  # A case is compiled alone: one Elixir refuses does not take the others
  # with it. What it gives is told from why it could not be run.
  # During a search only, replay a differing case with checked arithmetic
  # inside each reduction. A rescue can hide an overflow from the output.
  def bounded(op, xs) do
    Enum.reduce(xs, if(op == :sum, do: 0, else: 1), fn x, acc ->
      v = if op == :sum, do: acc + x, else: acc * x
      if is_integer(v) and v not in -9223372036854775808..9223372036854775807 do
        Process.put(:overflow, true)
        raise ArithmeticError
      end
      v
    end)
  end

  # The shell's virtual memory limit is not enforced on every host.
  # Isolate each evaluation so one oversized list cannot take its batch
  # with it. A missing answer for a case held to Elixir still fails CI.
  def run(n, text, replay, kinds, words \\ 16777216) do
    limit = %{size: words, kill: true, error_logger: false}
    {pid, ref} = :erlang.spawn_opt(fn -> evaluate(n, text, replay, kinds) end,
      [:monitor, {:max_heap_size, limit}])
    receive do
      {:DOWN, ^ref, :process, ^pid, :normal} -> :ok
      {:DOWN, ^ref, :process, ^pid, :killed} -> IO.puts("#{n} refused Elixir heap limit")
      {:DOWN, ^ref, :process, ^pid, reason} -> exit(reason)
    end
  end

  defp evaluate(n, text, replay, kinds) do
    Process.delete(:overflow)
    made =
      try do
        case undefined(Code.string_to_quoted!(text)) do
          nil ->
            {f, _} = if replay do
              tree = Code.string_to_quoted!(text)
              checked = Macro.postwalk(tree, fn
                {{:., _, [{:__aliases__, _, [:Enum]}, op]}, _, [xs]} when op in [:sum, :product] ->
                  quote do: Recorder.bounded(unquote(op), unquote(xs))
                node -> node
              end)
              Code.eval_quoted(quote(do: fn -> unquote(checked) end), [], __ENV__)
            else
              Code.eval_string("fn -> (\n" <> text <> "\n) end", [], __ENV__)
            end
            {:ok, f}

          name ->
            {:undefined, name}
        end
      rescue
        e -> {:refused, e}
      end

    answer =
      case made do
        {:refused, e} ->
          "refused " <> Kernel.inspect(e.__struct__) <> " " <> one_line(Exception.message(e))

        {:undefined, name} ->
          "undefined function " <> name <> " is undefined"

        {:ok, f} ->
          try do
            {:gave, f.()}
          rescue
            e in UndefinedFunctionError -> {:undefined, Exception.message(e)}
            e ->
              name = if kinds, do: Kernel.inspect(e.__struct__) <> ": ", else: ""
              {:gave, "failed: " <> name <> Exception.message(e)}
          catch
            kind, value -> {:caught, Kernel.inspect({kind, value})}
          end
          |> case do
            {:gave, text} when is_binary(text) -> "gave " <> Kernel.inspect(text)
            {:gave, other} -> "refused value " <> one_line(Kernel.inspect(other))
            {:undefined, said} -> "undefined " <> one_line(said)
            {:caught, said} -> "refused caught " <> one_line(said)
          end
      end

    if replay and !Process.get(:overflow) do
      IO.puts("#{n} refused no overflow")
    else
      IO.puts("#{n} " <> answer)
    end
  end

  defp one_line(text), do: text |> String.split("\n") |> hd()

  # The first function of a module the text calls that Elixir has not,
  # Module.name/arity, or nil: a call that is rescued where it stands would
  # pass for an answer.
  defp undefined(quoted) do
    {_, found} =
      Macro.prewalk(quoted, nil, fn
        {:|>, _, [left, right]}, found ->
          {Macro.pipe(left, right, 0), found}

        {{:., _, [{:__aliases__, _, parts}, name]}, _, args} = call, nil when is_atom(name) and is_list(args) ->
          module = Module.concat(parts)
          arity = length(args)

          if Code.ensure_loaded?(module) and (function_exported?(module, name, arity) or macro_exported?(module, name, arity)) do
            {call, nil}
          else
            {call, Kernel.inspect(module) <> "." <> Atom.to_string(name) <> "/" <> Integer.to_string(arity)}
          end

        other, found ->
          {other, found}
      end)

    found
  end
end
'''

TYPED_BINDING = re.compile(r'^(v\d+): [A-Za-z][A-Za-z\[\],]* = ')
TYPED_FN = re.compile(r'fn\(((?:v\d+: [A-Za-z][A-Za-z\[\],]*?(?:, )?)*)\): [A-Za-z][A-Za-z\[\],]* do ')
SOME_ARM = re.compile(r'^(\s*)some\((v\d+)\) ->', re.M)
NONE = re.compile(r'(?<![\w.:"])none(?![\w?!(:"])')
# What no Elixir program holds: a value of a sum type.
SUM = re.compile(r'\bShape\b|\barea\(')


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def outside_strings(text, change):
    """text with change made of each part of it that is not in a string
    (interpolated code is in one, and is left: the cases interpolate
    literals alone, and calls that are written the same in Elixir)."""
    out, i, start = [], 0, 0
    while i < len(text):
        if text[i] == '"':
            out.append(change(text[start:i]))
            j = i + 1
            while j < len(text) and text[j] != '"':
                j += 2 if text[j] == '\\' else 1
            out.append(text[i:j + 1])
            i = start = j + 1
            continue
        i += 1
    out.append(change(text[start:]))
    return ''.join(out)


def untyped(code):
    def callback(m):
        names = ', '.join(p.split(':')[0] for p in m.group(1).split(', ') if p)
        # A written option return asks for the value or nil. Leave
        # untyped fetches tagged, even when the same callback takes one.
        body = code[m.end():]
        convert = '): option[' in m.group() and re.match(r'\(?(?:Enum|Map|Keyword)\.fetch\(', body)
        return 'fn ' + names + ' -> ' + ('Cases.fetch_option ' if convert else '')

    code = TYPED_FN.sub(callback, code)
    code = SOME_ARM.sub(r'\1\2 when \2 != nil ->', code)
    return NONE.sub('nil', code)


def option_chunks(lines):
    """The generator writes the Alchem-only option pair for chunk_while.
    Erasing some/none would pass an untagged pair to Elixir."""
    for line in lines:
        _, call, arguments = line.partition('Enum.chunk_while(')
        if call and re.search(r'\bfn\b.*?(?:->|\bdo)\s*\{(?:some\(|none,)', arguments, re.S):
            return True
    return False


def twin(lines):
    """The Elixir text of a case's lines, or None for a case that names a
    sum type or uses option callbacks for Enum.chunk_while."""
    if any(SUM.search(line) for line in lines) or option_chunks(lines):
        return None
    made = [outside_strings(TYPED_BINDING.sub(r'\1 = ', line), untyped) for line in lines]
    text = '\n'.join(made)
    return text


def elixir_script(cases, replay=False, kinds=False):
    """The script that prints, for each of [(number, lines)] that has a
    twin, its number and what Elixir makes of it."""
    out = [PRELUDE]
    for number, lines in cases:
        text = twin(lines)
        if text is not None:
            out.append(f'Recorder.run({number}, {json.dumps(text, ensure_ascii=False)}, {str(replay).lower()}, {str(kinds).lower()})'.replace('#{', '\\#{'))
    return '\n'.join(out) + '\n'


def elixir_answers(cases, replay=False, kinds=False):
    """{number: ('gave', answer) | ('undefined' | 'refused', why)} of the
    cases Elixir was given. A case Elixir does not come back from (one that
    asks for more memory than there is) is found alone, and is refused."""
    wanted = [str(n) for n, lines in cases if twin(lines) is not None]
    if not wanted:
        return {}
    with tempfile.TemporaryDirectory(prefix='alchem-record-') as top:
        path = Path(top) / 'cases.exs'
        path.write_text(elixir_script(cases, replay, kinds))
        try:
            run = subprocess.run(['bash', '-c', 'ulimit -v 16000000; exec elixir "$0"', str(path)], capture_output=True, text=True, errors='replace', timeout=300, cwd=top)
            out = run.stdout
        except subprocess.TimeoutExpired:
            out = ''
    found = {}
    for line in out.split('\n'):
        m = re.match(r'(\d+) (gave|undefined|refused) (.*)', line)
        if m:
            found[m.group(1)] = (m.group(2), m.group(3))
    if all(n in found for n in wanted):
        return found
    if len(cases) == 1:
        return {wanted[0]: ('refused', 'Elixir does not come back from it')}
    half = len(cases) // 2
    return {**elixir_answers(cases[:half], replay, kinds), **elixir_answers(cases[half:], replay, kinds)}


def elixir_version():
    if not shutil.which('elixir'):
        raise SystemExit('elixir is not on the path: the answers are recorded with Elixir ' + ELIXIR)
    said = subprocess.run(['elixir', '--version'], capture_output=True, text=True).stdout
    m = re.search(r'Elixir (\d+\.\d+)', said)
    if not m or m.group(1) != ELIXIR:
        raise SystemExit(f'the answers are recorded with Elixir {ELIXIR}, and this is {m.group(0) if m else said.strip()[:80]}')


def alchem_answers(made, alchem, programs):
    """{number: what alchem prints}, each program of cases run as the gate
    runs it. A case alchem refuses when it compiles is found alone, and its
    answer is "refused: " and what `check` says of it."""
    def one(cases):
        status, out, said = made.command(alchem, 'run', made.program(cases)[0])
        if status == 0 and out.endswith('end\n'):
            return made.answers(out)
        if len(cases) == 1:
            checked, _, told = made.command(alchem, 'check', made.program(cases)[0])
            if checked == 0:
                raise SystemExit(f'alchem compiles case {cases[0][0]} and does not run it: status {status}: {said.strip()[-400:]}')
            return {str(cases[0][0]): REFUSED + told.strip()}
        half = len(cases) // 2
        return {**one(cases[:half]), **one(cases[half:])}
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        return {n: text for part in pool.map(one, programs) for n, text in part.items()}


def why_only(lines, found):
    """Why a case is not an Elixir program, from what Elixir said of it."""
    if found is None:
        return 'a sum type' if any(SUM.search(line) for line in lines) else 'Enum.chunk_while with option callbacks'
    kind, said = found
    if kind == 'undefined':
        m = re.search(r'function (\S+) is undefined', said)
        return 'not in Elixir: ' + (m.group(1) if m else said[:80])
    m = re.search(r'undefined function (\w+[?!]?/\d+)', said)
    if m:
        return 'not in Elixir: ' + m.group(1)
    return 'Elixir refuses it: ' + said[:120]


def differences():
    """{number: cause} of harness/programs-differences.tsv."""
    listed = {}
    for line in DIFFERENCES.read_text().split('\n') if DIFFERENCES.exists() else []:
        if line and not line.startswith('#'):
            number, cause = line.split('\t')
            listed[number] = cause
    return listed


def write_differences(listed):
    head = '# The cases of harness/programs.json.xz that are Elixir programs and that alchem\n# answers otherwise, each with its cause (harness/programs.py CAUSES tells them).\n# scripts/record-program-cases.py --probe strikes those alchem mends.\n'
    DIFFERENCES.write_text(head + ''.join(f'{n}\t{cause}\n' for n, cause in sorted(listed.items(), key=lambda item: (item[1], int(item[0])))))


def recorded(alchem, probe=False, propose=None):
    """What programs.json.xz is to hold, and the differences listed."""
    made = load('program_cases', ROOT / 'scripts/generate-program-cases.py')
    held = json.loads(lzma.decompress(CASES.read_bytes()))
    programs = [part[0] if isinstance(part[0], list) and part and isinstance(part[0][0], list) else part for part in held['programs']]
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        elixir = {n: found for part in pool.map(elixir_answers, programs) for n, found in part.items()}
    given = alchem_answers(made, alchem, programs)
    listed = differences()
    answers, source, only, unlisted, mended = {}, {}, {}, [], []
    refused = {n: text[len(REFUSED):] for n, text in given.items() if text.startswith(REFUSED)}
    for cases in programs:
        for number, lines in cases:
            n = str(number)
            found = elixir.get(n)
            if found and found[0] == 'gave':
                source[n] = 'elixir'
                answers[n] = found[1]
                # What Elixir fails when it runs, alchem may refuse when it
                # compiles: no difference to list.
                same = given[n] == found[1] or (n in refused and found[1].startswith('"failed: '))
                if not same and n not in listed:
                    unlisted.append((number, lines, found[1], given[n]))
                elif same and n in listed:
                    mended.append(n)
            else:
                source[n] = 'alchem'
                answers[n] = given[n]
                only[n] = why_only(lines, found)
    if propose is not None:
        propose.extend(unlisted)
    elif unlisted:
        shown = '\n'.join(f'--- {n}\n' + '\n'.join(lines) + f'\n  elixir: {wanted}\n  alchem: {got}' for n, lines, wanted, got in unlisted[:5])
        raise SystemExit(f'{len(unlisted)} cases are Elixir programs that alchem answers otherwise and that harness/programs-differences.tsv does not list:\n{shown}')
    stale = [n for n in listed if source.get(n) != 'elixir']
    if mended or stale:
        if not probe:
            raise SystemExit(f'cases {(mended + stale)[:8]} are listed as differences and alchem answers them as Elixir does (--probe strikes them)')
        listed = {n: cause for n, cause in listed.items() if n not in mended and n not in stale}
    differing = {n: given[n] for n in listed}
    return {'programs': programs, 'answers': answers, 'source': source, 'only': only, 'differing': differing, 'refused': refused}, listed


def probe_held(alchem):
    """Run every case against the recorded answers. Keep Elixir answers fixed.
    On hosts without a working virtual memory limit, this avoids asking
    Elixir to allocate lists larger than the machine can hold."""
    held = json.loads(lzma.decompress(CASES.read_bytes()))
    made = load('program_cases', ROOT / 'scripts/generate-program-cases.py')
    given = alchem_answers(made, alchem, held['programs'])
    listed = differences()
    assert set(given) == set(held['answers'])
    assert set(listed) == set(held['differing'])
    changed = []
    for n, answer in given.items():
        if n in held['refused']:
            expected = REFUSED + held['refused'][n]
        else:
            expected = held['differing'].get(n, held['answers'][n])
        if answer == expected:
            continue
        if n in listed and held['source'][n] == 'elixir' and answer == held['answers'][n]:
            del listed[n]
            del held['differing'][n]
        elif n in held['only'] and expected.startswith('"failed: ') and answer.startswith('"failed: '):
            print(f'{n} Alchem-only failure: {expected} -> {answer}')
            held['answers'][n] = answer
        else:
            changed.append((n, expected, answer))
    if changed:
        raise SystemExit(f'{len(changed)} other answers changed: {str(changed[:5])[:1200]}')
    return held, listed


def elixir_alone():
    """What programs.json.xz holds as Elixir's is what Elixir gives, and
    what it holds as no Elixir program is none: (held, the cases asked,
    those that are not so). alchem is not asked."""
    held = json.loads(lzma.decompress(CASES.read_bytes()))
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        elixir = {n: found for part in pool.map(elixir_answers, held['programs']) for n, found in part.items()}
    wrong = []
    for n, source in sorted(held['source'].items(), key=lambda item: int(item[0])):
        found = elixir.get(n)
        if source == 'elixir' and (found is None or found != ('gave', held['answers'][n])):
            wrong.append((int(n), 'Elixir gives', found))
        elif source == 'alchem' and found is not None and found[0] == 'gave':
            wrong.append((int(n), 'an Elixir program after all', found))
    return held, len(elixir), wrong


def pack(held):
    return lzma.compress(json.dumps(held, sort_keys=True, ensure_ascii=False).encode(), preset=9)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('alchem', type=Path, nargs='?')
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--probe', action='store_true')
    parser.add_argument('--probe-held', action='store_true')
    parser.add_argument('--elixir', action='store_true')
    parser.add_argument('--twin', type=int)
    parser.add_argument('--survey', type=Path, help='write what differs, unlisted, to this file, and no answers')
    args = parser.parse_args()
    if args.twin is not None:
        held = json.loads(lzma.decompress(CASES.read_bytes()))
        for part in held['programs']:
            for number, lines in (part[0] if isinstance(part[0][0], list) else part):
                if number == args.twin:
                    text = twin(lines)
                    print(text if text is not None else '# no Elixir program: ' + why_only(lines, None))
                    return 0
        raise SystemExit(f'no case {args.twin}')
    if args.probe_held and (args.elixir or args.survey or args.probe):
        parser.error('--probe-held takes no other recording mode')
    if not args.probe_held:
        elixir_version()
    if args.elixir:
        held, asked, wrong = elixir_alone()
        if wrong:
            raise SystemExit(f'harness/programs.json.xz is not what Elixir {ELIXIR} gives for {len(wrong)} cases: {wrong[:4]}')
        print(f'programs.json.xz holds what Elixir {ELIXIR} gives: {asked} of its {len(held["source"])} cases asked again; {sum(s == "elixir" for s in held["source"].values())} are held to Elixir and {len(held["only"])} are none of its own')
        return 0
    if args.alchem is None:
        parser.error('ALCHEM is needed')
    if args.survey:
        unlisted = []
        held, listed = recorded(args.alchem.resolve(), probe=True, propose=unlisted)
        args.survey.write_text(json.dumps({'unlisted': unlisted, 'only': held['only'], 'source': held['source']}, ensure_ascii=False))
        print(f'{len(unlisted)} unlisted differences; {sum(s == "elixir" for s in held["source"].values())} of {len(held["source"])} cases are Elixir programs')
        return 0
    held, listed = probe_held(args.alchem.resolve()) if args.probe_held else recorded(args.alchem.resolve(), probe=args.probe)
    if args.check:
        now = json.loads(lzma.decompress(CASES.read_bytes()))
        if now != json.loads(json.dumps(held)):
            keys = [k for k in held if now.get(k) != held[k]]
            raise SystemExit(f'harness/programs.json.xz is not what Elixir {ELIXIR} and this alchem give: {keys} differ')
        print(f'programs.json.xz holds what Elixir {ELIXIR} gives for {sum(s == "elixir" for s in held["source"].values())} cases and what alchem gives for {len(held["only"])} that are no Elixir programs; {len(listed)} differences are listed')
        return 0
    CASES.write_bytes(pack(held))
    write_differences(listed)
    print(f'wrote {CASES.name}: {sum(s == "elixir" for s in held["source"].values())} answers from Elixir {ELIXIR}, {len(held["only"])} from alchem (no Elixir programs), {len(listed)} differences listed')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
