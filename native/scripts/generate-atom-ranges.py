#!/usr/bin/env python3
"""spec/atom-ranges.json from Elixir's own tables, for the inspection of
atoms (spec/integer-parse-x86_64.s, scripts/generate-parse-runtime.py).
Not used by normal builds; needs Elixir.

    generate-atom-ranges.py [ELIXIR]

Elixir writes an atom after a colon as it is when its tokenizer of
identifiers (String.Tokenizer) takes the whole text as one identifier: the
characters it may begin with (the uppercase ones apart), those that may
follow, each with the set of scripts it belongs to, as Elixir restricts
Unicode's identifiers (UAX #31 and the Allowed characters of UTS #39);
and only when the text is in normalization form C. Elixir keeps the first
three as private functions of String.Tokenizer: they are read from the
debug information of its compiled module, which holds them as code, one
clause per range. Normalization is Erlang's (:unicode_util): the canonical
combining class of the characters that have one, the primary composites
with the two characters each is made of, and the characters normalization
changes even alone, which Elixir's tables already leave out (checked
here). Only what an identifier can hold is kept: the composites and the
classes of the characters that decomposing an identifier's characters, and
composing them again, can meet.
"""
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
TARGET = ROOT / 'spec/atom-ranges.json'
CLASSES = {'unicode_start': 1, 'unicode_upper': 2, 'unicode_continue': 3}

DUMP = r'''
{:ok, {_, [debug_info: {:debug_info_v1, backend, data}]}} =
  :beam_lib.chunks(:code.which(String.Tokenizer), [:debug_info])
{:ok, module} = backend.debug_info(:elixir_v1, String.Tokenizer, data, [])
ranges = fn name ->
  [clauses] = for {{^name, 1}, _, _, clauses} <- module.definitions, do: clauses
  for clause <- clauses, range = (case clause do
    {_, [n], [], value} when is_integer(n) and is_integer(value) -> [n, n, value]
    {_, [{:entry, _, _}], [{_, _, [_, {_, _, [{_, _, [_, low]}, {_, _, [_, high]}]}]}], value}
        when is_integer(low) and is_integer(high) and is_integer(value) -> [low, high, value]
    {_, [{:_, _, _}], [], 0} -> nil
  end), range != nil, do: range
end
points = Enum.concat(0..0xD7FF, 0xE000..0x10FFFF)
nfc = &:unicode.characters_to_nfc_list/1
ccc = for p <- points, (c = :unicode_util.lookup(p).ccc) != 0, do: [p, c]
changed = for p <- points, nfc.([p]) != [p], do: p
pairs = for p <- points, (canon = :unicode_util.lookup(p).canon) != [], nfc.([p]) == [p] do
  {rest, [{_, b}]} = Enum.split(canon, -1)
  [a] = nfc.(Enum.map(rest, &elem(&1, 1)))
  [p, a, b]
end
IO.puts(:json.encode(%{
  elixir: System.version(),
  otp: List.to_string(:erlang.system_info(:otp_release)),
  unicode: String.Unicode.version() |> Tuple.to_list() |> Enum.join("."),
  erlang_unicode: :unicode_util.spec_version() |> Tuple.to_list() |> Enum.join("."),
  tables: Map.new(~w(unicode_start unicode_upper unicode_continue)a, &{&1, ranges.(&1)}),
  ccc: ccc, changed: changed, pairs: pairs
}))
'''

S_BASE, L_BASE, V_BASE, T_BASE = 0xAC00, 0x1100, 0x1161, 0x11A7
L_COUNT, V_COUNT, T_COUNT = 19, 21, 28
S_COUNT = L_COUNT * V_COUNT * T_COUNT


def merged(points):
    """[first, last, value] runs of {code point: value}."""
    runs = []
    for point, value in sorted(points.items()):
        if runs and runs[-1][1] == point - 1 and runs[-1][2] == value:
            runs[-1][1] = point
        else:
            runs.append([point, point, value])
    return runs


def build(dump):
    sets = sorted({value for rows in dump['tables'].values() for _, _, value in rows})
    assert len(sets) < 64 and 0 not in sets, len(sets)
    identifier = {}
    for name, rows in dump['tables'].items():
        for first, last, value in rows:
            for point in range(first, last + 1):
                assert point not in identifier, (name, point)
                identifier[point] = (CLASSES[name], sets.index(value))
    assert not set(dump['changed']) & set(identifier), 'an identifier character normalization changes alone'
    # Elixir's tables and Erlang's normalization of one version of Unicode.
    assert dump['unicode'].startswith(dump['erlang_unicode'] + '.'), (dump['unicode'], dump['erlang_unicode'])
    pair_of = {x: (a, b) for x, a, b in dump['pairs']}

    def decomposed(point):
        if S_BASE <= point < S_BASE + S_COUNT:
            index = point - S_BASE
            return [L_BASE + index // (V_COUNT * T_COUNT), V_BASE + index % (V_COUNT * T_COUNT) // T_COUNT] + ([T_BASE + index % T_COUNT] if index % T_COUNT else [])
        if point in pair_of:
            a, b = pair_of[point]
            return decomposed(a) + [b]
        return [point]
    # What decomposing an identifier's characters gives (µ is taken for μ),
    # and what composing those gives, until nothing new comes.
    met, longest = set(), 0
    for point in list(identifier) + list(range(128)) + [0x3BC]:
        parts = decomposed(point)
        met.update(parts)
        longest = max(longest, len(parts) / len(chr(point).encode()))
    # The runtime holds the decomposition of an atom in 1.5 code points a byte.
    assert longest <= 1.5, longest
    while True:
        found = [[x, a, b] for x, (a, b) in pair_of.items() if a in met and b in met]
        if all(x in met for x, _, _ in found):
            pairs = sorted(found)
            break
        met.update(x for x, _, _ in found)
    ccc = merged({point: value for point, value in dump['ccc'] if point in met})
    assert all(value < 256 and last - first < 2048 for first, last, value in ccc)
    runs = merged(identifier)
    assert all(last - first < 32768 for first, last, _ in runs)
    return {
        'elixir': dump['elixir'], 'otp': dump['otp'], 'unicode': dump['unicode'],
        'format': 'identifier: [first, last, class (1 start, 2 upper, 3 continue), index in scriptsets]; '
                  'ccc: [first, last, canonical combining class]; pairs: [composite, first, second], '
                  'primary composites only; Hangul syllables are made and taken apart by the runtime',
        'scriptsets': sets,
        'identifier': [[first, last, value[0], value[1]] for first, last, value in runs],
        'ccc': ccc,
        'pairs': pairs,
    }


def main():
    elixir = sys.argv[1] if len(sys.argv) > 1 else 'elixir'
    done = subprocess.run([elixir, '-e', DUMP], capture_output=True, text=True, check=True, timeout=600)
    table = build(json.loads(done.stdout))
    # One range to a line.
    lines = []
    for key, value in table.items():
        if isinstance(value, list) and value and isinstance(value[0], list):
            value = '[\n' + ',\n'.join('  ' + json.dumps(row) for row in value) + '\n ]'
        else:
            value = json.dumps(value)
        lines.append(f' {json.dumps(key)}: {value}')
    text = '{\n' + ',\n'.join(lines) + '\n}'
    TARGET.write_text(text + '\n')
    print(f'{TARGET.relative_to(ROOT)}: {len(table["identifier"])} identifier ranges, {len(table["scriptsets"])} script sets, '
          f'{len(table["ccc"])} combining class ranges, {len(table["pairs"])} composites (Elixir {table["elixir"]}, Unicode {table["unicode"]})')


if __name__ == '__main__':
    main()
