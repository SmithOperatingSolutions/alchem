#!/usr/bin/env python3
"""Regenerate harness/string-cases.json.xz: what Elixir gives for each
String.reverse, capitalize, pad_leading and pad_trailing of the gate
string_graphemes (harness/string_graphemes.py, cases). Not used by normal
builds.

    record-string-cases.py COMPILER           write the answers
    record-string-cases.py COMPILER --probe   strike the differences no longer there
    record-string-cases.py --elixir           what is written as Elixir's is what Elixir gives (no compiler)

Each call is given to Elixir, and its answer written: ["ok", the hex of the
text it gives] or ["raises", the exception's module]. The compiler's
program is asked too, each call alone; a call it answers otherwise is a
difference: harness/string-differences.tsv lists it with its cause
(harness/string_graphemes.py, CAUSES), and the gate holds the compiler to
what it gives now (differing). One that is not listed stops the recording:
it is mended or listed, by hand; --probe strikes the listed ones the
compiler now answers as Elixir does.

Elixir is needed here, and nowhere in the gates."""
import json
import lzma
from pathlib import Path
import random
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'harness'))
import string_graphemes  # noqa: E402
import threads  # noqa: E402

ELIXIR = r'''
IO.read(:stdio, :eof) |> String.split("\n", trim: true) |> Enum.each(fn line ->
  [kind, hex, width, fill] = String.split(line, " ")
  bin = fn "-" -> ""; h -> Base.decode16!(h, case: :lower) end
  text = bin.(hex)
  count = String.to_integer(width)
  try do
    out =
      case {kind, fill} do
        {"reverse", _} -> String.reverse(text)
        {"capitalize", _} -> String.capitalize(text)
        {"pad_leading", "nil"} -> String.pad_leading(text, count)
        {"pad_leading", _} -> String.pad_leading(text, count, bin.(fill))
        {"pad_trailing", "nil"} -> String.pad_trailing(text, count)
        {"pad_trailing", _} -> String.pad_trailing(text, count, bin.(fill))
      end
    IO.puts("ok " <> if(out == "", do: "-", else: Base.encode16(out, case: :lower)))
  rescue
    e -> IO.puts("raises " <> inspect(e.__struct__))
  end
end)
'''


def line_of(case):
    kind, data, width, fill = case
    return f"{kind} {data.hex() or '-'} {width} {'nil' if fill is None else (fill.hex() or '-')}"


def answer_of(line):
    kind, _, rest = line.partition(' ')
    return [kind, '' if rest == '-' else rest]


def elixir(cases):
    """[answer] of each call, as Elixir gives it."""
    with tempfile.TemporaryDirectory(prefix='alchem-string-cases-') as d:
        script = Path(d) / 's.exs'
        script.write_text(ELIXIR)
        run = subprocess.run(['elixir', str(script)], input=''.join(line_of(c) + '\n' for c in cases), capture_output=True, text=True, timeout=600)
    assert run.returncode == 0, run.stderr[-2000:]
    lines = run.stdout.split('\n')[:-1]
    assert len(lines) == len(cases), (len(lines), len(cases))
    return [answer_of(line) for line in lines]


def compiled(compiler, cases):
    """[answer] of each call, the compiler's program of it alone: ["ok", hex]
    where it ends with 0, ["raises", status] where it fails."""
    with tempfile.TemporaryDirectory(prefix='alchem-string-cases-') as d:
        def one(item):
            number, (kind, data, width, fill) = item
            source = 'defmodule M do def main() do IO.puts(' + string_graphemes.call(kind, data, width, fill) + ')\nSystem.halt(0) end end'
            built = threads.run([str(compiler)], input=source.encode(), capture_output=True, env={'PATH': ''}, timeout=120)
            assert built.returncode == 0, built.stderr[-500:]
            out = Path(d) / f's{number}'
            threads.executable(out, built.stdout)
            run = threads.run([str(out)], capture_output=True, env={'PATH': ''}, timeout=120)
            out.unlink()
            if run.returncode != 0:
                return ['raises', run.returncode]
            assert run.stdout.endswith(b'\n'), run.stdout[-80:]
            return ['ok', run.stdout[:-1].hex()]
        from concurrent.futures import ThreadPoolExecutor
        with ThreadPoolExecutor(8) as pool:
            return list(pool.map(one, enumerate(cases)))


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    cases = string_graphemes.cases(random.Random(5151))
    if sys.argv[1:] == ['--elixir']:
        held = string_graphemes.recorded()
        gave = elixir(cases)
        wrong = [n for n, answer in enumerate(gave) if held['elixir'][n] != answer]
        assert held['cases'] == [line_of(c) for c in cases] and not wrong, wrong[:4]
        print(f'string-cases.json.xz holds what Elixir gives for its {len(cases)} calls')
        return
    if len(args) != 1:
        raise SystemExit(__doc__)
    gave = elixir(cases)
    ours = compiled(Path(args[0]).resolve(), cases)
    listed = string_graphemes.listed()
    differ = {str(n) for n in range(len(cases)) if ours[n] != gave[n]}
    unlisted = sorted(differ - set(listed), key=int)
    if unlisted:
        shown = '\n'.join(f'{n} {line_of(cases[int(n)])}: Elixir {gave[int(n)]}, the compiler {ours[int(n)]}' for n in unlisted[:8])
        raise SystemExit(f'{len(unlisted)} calls the compiler answers otherwise than Elixir, and harness/string-differences.tsv does not list:\n{shown}')
    mended = sorted(set(listed) - differ, key=int)
    if mended and '--probe' not in sys.argv:
        raise SystemExit(f'{len(mended)} listed calls the compiler answers as Elixir does now (--probe strikes them): {mended[:4]}')
    listed = {n: cause for n, cause in listed.items() if n in differ}
    string_graphemes.write_listed(listed)
    held = {'cases': [line_of(c) for c in cases], 'elixir': gave, 'differing': {n: ours[int(n)] for n in listed}}
    string_graphemes.CASES.write_bytes(lzma.compress(json.dumps(held, sort_keys=True).encode(), preset=9))
    print(f'wrote {string_graphemes.CASES.relative_to(ROOT)}: {len(cases)} calls; {len(listed)} listed as answered otherwise')


if __name__ == '__main__':
    main()
