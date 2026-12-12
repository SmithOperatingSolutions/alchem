#!/usr/bin/env python3
"""Regenerate harness/grapheme-cases.json.xz: where Elixir ends each grapheme
of every text the gates graphemes and string_graphemes take. Not used by
normal builds.

    generate-grapheme-cases.py COMPILER           write the boundaries
    generate-grapheme-cases.py COMPILER --probe   strike the differences no longer there
    generate-grapheme-cases.py --elixir           what is written as Elixir's is what Elixir gives (no compiler)

Each text is given to Elixir's String.graphemes, and the ends of its
graphemes are written by the hex of the text, with the Unicode version of
that Elixir, which the gates check against spec/grapheme-ranges.json.

The compiler's String.graphemes is asked too. A text whose ends it gives
otherwise is a difference: harness/grapheme-differences.tsv lists it with
its cause (harness/graphemes.py, CAUSES), and the gates hold the compiler to
what it gives now (differing). One that is not listed stops the recording:
it is mended or listed, by hand; --probe strikes the listed ones the
compiler now ends as Elixir does. A text Elixir raises on (its own failure)
is held to the compiler's ends (own), and why.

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
import graphemes  # noqa: E402
import string_graphemes  # noqa: E402
import threads  # noqa: E402

ELIXIR = r'''
IO.read(:stdio, :eof) |> String.split("\n", trim: true) |> Enum.each(fn hex ->
  bin = if hex == "-", do: "", else: Base.decode16!(hex, case: :lower)
  try do
    {ends, _} = Enum.map_reduce(String.graphemes(bin), 0, fn g, at -> {at + byte_size(g), at + byte_size(g)} end)
    IO.puts("ok " <> Enum.join(ends, ","))
  rescue
    e -> IO.puts("raises " <> inspect(e.__struct__))
  end
end)
IO.puts("unicode " <> (String.Unicode.version() |> Tuple.to_list() |> Enum.join(".")))
'''


def ends(line):
    return [int(v) for v in line.split(',')] if line else []


def elixir(texts):
    """({hex: ends}, {hex: what Elixir raises}, its Unicode version)."""
    with tempfile.TemporaryDirectory(prefix='alchem-grapheme-cases-') as d:
        script = Path(d) / 'g.exs'
        script.write_text(ELIXIR)
        run = subprocess.run(['elixir', str(script)], input='\n'.join(data.hex() or '-' for data in texts) + '\n', capture_output=True, text=True, timeout=600)
    assert run.returncode == 0, run.stderr[-2000:]
    lines = run.stdout.split('\n')[:-1]
    assert len(lines) == len(texts) + 1 and lines[-1].startswith('unicode '), (len(lines), len(texts))
    gave, raised = {}, {}
    for data, line in zip(texts, lines):
        kind, _, rest = line.partition(' ')
        if kind == 'ok':
            gave[data.hex()] = ends(rest)
        else:
            raised[data.hex()] = f'Elixir raises {rest}'
    return gave, raised, lines[-1].split(' ', 1)[1]


def compiled(compiler, texts):
    """{hex: ends} of the compiler's String.graphemes, a program to 32 texts."""
    found = {}
    with tempfile.TemporaryDirectory(prefix='alchem-grapheme-cases-') as d:
        for first in range(0, len(texts), 32):
            part = texts[first:first + 32]
            body = ''.join(f'    IO.puts(Enum.join(Enum.map(String.graphemes({graphemes.literal(data)}), fn g -> byte_size(g) end), ","))\n' for data in part)
            source = 'defmodule M do\n  def main() do\n' + body + '  end\nend\n'
            built = threads.run([str(compiler)], input=source.encode(), capture_output=True, env={'PATH': ''}, timeout=300)
            assert built.returncode == 0, built.stderr[-500:]
            out = Path(d) / 'g'
            threads.executable(out, built.stdout)
            run = threads.run([str(out)], capture_output=True, env={'PATH': ''}, timeout=300)
            out.unlink()
            assert run.returncode == 0, run.stderr[-500:]
            for data, line in zip(part, run.stdout.decode().split('\n')):
                at, bounds = 0, []
                for size in ends(line):
                    at += size
                    bounds.append(at)
                found[data.hex()] = bounds
    return found


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    probe = '--probe' in sys.argv
    snapshot = json.loads((ROOT / 'spec/grapheme-ranges.json').read_text())
    texts = sorted(set(graphemes.texts(snapshot) + [data for _, data, _, _ in string_graphemes.cases(random.Random(5151))]))
    if sys.argv[1:] == ['--elixir']:
        held = graphemes.recorded()
        gave, raised, unicode = elixir(texts)
        wrong = [h for h in gave if held['bounds'].get(h) != gave[h]] + [h for h in raised if h not in held['own']]
        assert unicode == held['unicode'] and set(held['bounds']) == set(gave) and set(held['own']) == set(raised) and not wrong, (unicode, wrong[:4])
        print(f'grapheme-cases.json.xz holds where Elixir with Unicode {unicode} ends the graphemes of its {len(texts)} texts, and the {len(raised)} it raises on')
        return
    if len(args) != 1:
        raise SystemExit(__doc__)
    gave, raised, unicode = elixir(texts)
    assert unicode == snapshot['unicode'], f'Elixir has Unicode {unicode} and spec/grapheme-ranges.json {snapshot["unicode"]}'
    ours = compiled(Path(args[0]).resolve(), texts)
    listed = graphemes.listed()
    differ = {h for h in gave if ours[h] != gave[h]}
    unlisted = sorted(differ - set(listed))
    if unlisted:
        shown = '\n'.join(f'{h}: Elixir {gave[h]}, the compiler {ours[h]}' for h in unlisted[:8])
        raise SystemExit(f'{len(unlisted)} texts the compiler ends otherwise than Elixir, and harness/grapheme-differences.tsv does not list:\n{shown}')
    mended = sorted(set(listed) - differ)
    if mended and not probe:
        raise SystemExit(f'{len(mended)} listed texts the compiler ends as Elixir does now (--probe strikes them): {mended[:4]}')
    listed = {h: cause for h, cause in listed.items() if h in differ}
    graphemes.write_listed(listed)
    held = {'unicode': unicode, 'bounds': gave, 'differing': {h: ours[h] for h in listed},
            'own': {h: ours[h] for h in raised}, 'why': raised}
    graphemes.CASES.write_bytes(lzma.compress(json.dumps(held, sort_keys=True).encode(), preset=9))
    print(f'wrote {graphemes.CASES.relative_to(ROOT)}: {len(texts)} texts, Elixir with Unicode {unicode}; {len(listed)} listed as ended otherwise, {len(raised)} Elixir raises on')


if __name__ == '__main__':
    main()
