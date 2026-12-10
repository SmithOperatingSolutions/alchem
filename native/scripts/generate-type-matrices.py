#!/usr/bin/env python3
"""Writes the type-test and type-join matrix test modules.

    tests/fixtures/type_test_matrix*_test.alc    every test of a type, of every
                                                 kind of value, however it arrives
    tests/fixtures/type_join_matrix*_test.alc    two values of each pair of types
                                                 met in one place

What each cell must give is Elixir's answer. scripts/type-matrices.tsv says
which cells and pairs alchem does not compile yet:

    dot    MODE  KIND  TEST            a cell written as a dot
    out    UNIT                        a row left out whole
    join   PLACE  A  B  STATE  WANT    a pair: full (values and inspect read),
                                       shown (inspect only) or out; WANT is
                                       what Elixir prints for it

Usage, from native/:

    scripts/generate-type-matrices.py            write the modules
    scripts/generate-type-matrices.py --check    fail where a module on disk
                                                 is not what would be written
    scripts/generate-type-matrices.py --twins DIR
        write each module as an ExUnit file into DIR; `elixir DIR/NAME.exs`
        must pass, which shows the modules assert what Elixir gives
    scripts/generate-type-matrices.py --probe ALCHEM
        run every dot and every pair left out under Elixir and under ALCHEM,
        one small program each, and every pair whose inspect alone is read
        as a test of its own; take out of the table those that now give
        Elixir's answer; then write the modules, and run them
        (ALCHEM test tests/fixtures/type_*matrix*_test.alc)

A cell is moved from a dot to an assertion by --probe (or by deleting its
line), never by editing a module. A module that no longer compiles as a
whole after that names the function; put its row back as `out`, or the
cell back as `dot`.
"""
import concurrent.futures
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
TABLE = os.path.join(HERE, 'type-matrices.tsv')
FIXTURES = os.path.join(HERE, '..', 'tests', 'fixtures')

# ---------------------------------------------------------------- type tests
KINDS = [
    ('integer', '1'), ('float', '1.5'), ('string', '"s"'), ('atom', ':a'), ('yes', 'true'), ('no', 'false'),
    ('nil', 'nil'), ('list', '[1, 2]'), ('empty', '[]'), ('map', '%{a: 1}'), ('struct', '%Pt{x: 1, y: 2}'),
    ('tuple', '{1, "a"}'), ('function', 'fn n -> n + 1 end'), ('exception', '%RuntimeError{message: "m"}'),
]
TYPED = [
    ('integer', 'integer', '1'), ('float', 'float', '1.5'), ('string', 'string', '"s"'), ('atom', 'atom', ':a'),
    ('yes', 'boolean', 'true'), ('no', 'boolean', 'false'), ('list', 'list[integer]', '[1, 2]'), ('empty', 'list[integer]', '[]'),
    ('map', 'map[atom, integer]', '%{a: 1}'), ('struct', 'Pt', '%Pt{x: 1, y: 2}'), ('tuple', 'tuple[integer, string]', '{1, "a"}'),
    ('function', 'fn[integer, integer]', 'fn n -> n + 1 end'), ('exception', 'RuntimeError', '%RuntimeError{message: "m"}'),
    ('maybe_integer', 'option[integer]', '1'), ('maybe_integer_nil', 'option[integer]', 'nil'),
    ('maybe_string', 'option[string]', '"s"'), ('maybe_string_nil', 'option[string]', 'nil'),
    ('maybe_yes', 'option[boolean]', 'true'), ('maybe_no', 'option[boolean]', 'false'), ('maybe_boolean_nil', 'option[boolean]', 'nil'),
    ('maybe_list', 'option[list[integer]]', '[1, 2]'), ('maybe_list_nil', 'option[list[integer]]', 'nil'),
    ('maybe_struct', 'option[Pt]', '%Pt{x: 1, y: 2}'), ('maybe_struct_nil', 'option[Pt]', 'nil'),
]
PREDS = ['is_nil(x)', 'is_integer(x)', 'is_float(x)', 'is_number(x)', 'is_binary(x)', 'is_atom(x)',
         'is_boolean(x)', 'is_list(x)', 'is_map(x)', 'is_tuple(x)', 'is_function(x)', 'is_struct(x)', 'is_exception(x)',
         'x == nil', 'x != nil', 'x in [nil, false]',
         'if x do true else false end', 'unless x do true else false end', '(x && :and) == :and', '(x || :or) == :or', '!x']
GROUPS = [13, 3, 5]
TYPES = ['nil', 'integer', 'float', 'number', 'binary', 'atom', 'boolean', 'list', 'map', 'tuple', 'function', 'struct', 'exception']
IS = {'integer': {'integer', 'number'}, 'float': {'float', 'number'}, 'string': {'binary'}, 'atom': {'atom'},
      'yes': {'atom', 'boolean'}, 'no': {'atom', 'boolean'}, 'nil': {'nil', 'atom'}, 'list': {'list'}, 'empty': {'list'},
      'map': {'map'}, 'struct': {'map', 'struct'}, 'tuple': {'tuple'}, 'function': {'function'},
      'exception': {'map', 'struct', 'exception'}}
SAID = {'integer': 'an integer', 'float': 'a float', 'string': 'a string', 'atom': 'an atom', 'yes': 'true', 'no': 'false',
        'nil': 'nil', 'list': 'a list', 'empty': 'an empty list', 'map': 'a map', 'struct': 'a struct', 'tuple': 'a tuple',
        'function': 'a function', 'exception': 'an exception'}
LIT = dict(KINDS)
TYPED_OF = {k: (t, l) for k, t, l in TYPED}
TYPED_SAID = {'maybe_integer': 'an integer that may be nil', 'maybe_integer_nil': 'nil for an integer that may be nil',
              'maybe_string': 'a string that may be nil', 'maybe_string_nil': 'nil for a string that may be nil',
              'maybe_yes': 'true that may be nil', 'maybe_no': 'false that may be nil', 'maybe_boolean_nil': 'nil for a boolean that may be nil',
              'maybe_list': 'a list that may be nil', 'maybe_list_nil': 'nil for a list that may be nil',
              'maybe_struct': 'a struct that may be nil', 'maybe_struct_nil': 'nil for a struct that may be nil'}
TYPED_ROW = {'maybe_integer': 'integer', 'maybe_string': 'string', 'maybe_yes': 'yes', 'maybe_no': 'no', 'maybe_list': 'list', 'maybe_struct': 'struct'}
MODES = [
    ('literal', 'a value written where it is tested'),
    ('typed', 'a parameter with its type written'),
    ('one', 'a parameter its one call types'),
    ('bound', 'a value bound to a name'),
    ('case', 'a value a case arm binds'),
    ('tagged', 'a value taken out of a tagged tuple'),
    ('mapget', 'what Map.get gives for a key the map has'),
    ('mapmiss', 'what Map.get gives for a key the map has not'),
    ('at', 'what Enum.at gives inside the list'),
    ('atmiss', 'what Enum.at gives past the end of the list'),
    ('elem', 'each element of a list, in a fn'),
    ('elemnil', 'each element of a list that holds nil too, in a fn'),
    ('recv', 'a message a receive took'),
]
CAPTURED = ['is_' + t for t in TYPES[:10]]
HEAD = 'defmodule Pt do\n  defstruct x: 0, y: 0\nend\n\n'


def row(kind):
    """The answers Elixir gives for a value of kind, one for each of PREDS."""
    falsy = kind in ('nil', 'no')
    types = [t in IS[kind] for t in TYPES]
    return types + [kind == 'nil', kind != 'nil', falsy] + [not falsy, falsy, not falsy, falsy, falsy]


def shown(answers, kept):
    out, i = [], 0
    for n in GROUPS:
        out.append(''.join(('T' if answers[j] else 'F') if kept[j] else '.' for j in range(i, i + n)))
        i += n
    return ' '.join(out)


def cells(kept):
    """The three lines of a row's cells, a dot for one left out."""
    lines, i = [], 0
    for n in GROUPS:
        lines.append(' <> '.join('t(' + PREDS[j] + ')' if kept[j] else '"."' for j in range(i, i + n)))
        i += n
    return lines


def joined(kept, indent='    '):
    lines = cells(kept)
    first = lines[0].split(' <> ')
    return (f'{indent}' + ' <> '.join(first[:7]) + f' <>\n{indent}  ' + ' <> '.join(first[7:])
            + f' <>\n{indent}  " " <> {lines[1]} <>\n{indent}  " " <> {lines[2]}')


def written(pred, lit):
    """A test of a literal: the literal where the test has x."""
    return re.sub(r'\bx\b', lambda m: lit if ' ' not in lit and not lit.startswith('fn') else '(' + lit + ')', pred)


def type_units(table):
    dots, out = table['dot'], table['out']
    units = []
    for mode, title in MODES:
        kinds = [k for k, _ in KINDS] if mode != 'typed' else [k for k, _, _ in TYPED]
        for kind in kinds:
            lit = LIT[kind] if mode != 'typed' else TYPED_OF[kind][1]
            kept = [(mode, kind, p) not in dots for p in PREDS]
            if mode == 'recv':
                # (A message that may be false or nil is no condition of && and ||.)
                kept[18] = kept[19] = False
            f = f'{mode}_{kind}'
            if f in out:
                continue
            body = joined(kept)
            base = TYPED_ROW.get(kind, 'nil' if kind.endswith('_nil') else kind) if mode == 'typed' else kind
            want = shown(row(base), kept)
            nil_want = shown(row('nil'), kept)
            said = SAID.get(kind) or TYPED_SAID[kind]
            call, expect = f'{f}({lit})', f'"{want}"'
            if mode == 'literal':
                fn = f'  def {f}() do\n' + re.sub(r'\bx\b', lambda m: lit, joined(kept)) + '\n  end\n'
                call = f'{f}()'
            elif mode == 'typed':
                fn = f'  def {f}(x: {TYPED_OF[kind][0]}) do\n{body}\n  end\n'
            elif mode == 'one':
                fn = f'  def {f}(x) do\n{body}\n  end\n'
            elif mode == 'bound':
                fn = f'  def {f}() do\n    x = {lit}\n\n{body}\n  end\n'
                call = f'{f}()'
            elif mode == 'case':
                fn = f'  def {f}(v) do\n    case v do\n      x ->\n{joined(kept, "        ")}\n    end\n  end\n'
            elif mode == 'tagged':
                fn = f'  def {f}(v) do\n    case v do\n      {{:ok, x}} ->\n{joined(kept, "        ")}\n    end\n  end\n'
                call = f'{f}({{:ok, {lit}}})'
            elif mode in ('mapget', 'mapmiss'):
                key = ':k' if mode == 'mapget' else ':zz'
                fn = f'  def {f}(m) do\n    x = Map.get(m, {key})\n\n{body}\n  end\n'
                call = f'{f}(%{{k: {lit}}})'
                if mode == 'mapmiss':
                    expect = f'"{nil_want}"'
            elif mode in ('at', 'atmiss'):
                at = '0' if mode == 'at' else '5'
                fn = f'  def {f}(l) do\n    x = Enum.at(l, {at})\n\n{body}\n  end\n'
                call = f'{f}([{lit}])'
                if mode == 'atmiss':
                    expect = f'"{nil_want}"'
            elif mode in ('elem', 'elemnil'):
                fn = f'  def {f}(l) do\n    Enum.map(l, fn x ->\n{joined(kept, "      ")}\n    end)\n  end\n'
                call = f'{f}([{lit}])' if mode == 'elem' else f'{f}([{lit}, nil])'
                expect = f'["{want}"]' if mode == 'elem' else f'["{want}", "{nil_want}"]'
            elif mode == 'recv':
                fn = f'  def {f}() do\n    receive do\n      x ->\n{joined(kept, "        ")}\n    end\n  end\n'
                call = f'{f}()'
            if mode == 'recv':
                test = f'    test "{said}" do\n      send(self(), {lit})\n      assert({call} == {expect})\n    end\n'
            else:
                test = f'    test "{said}" do\n      assert({call} == {expect})\n    end\n'
            units.append((title, f, fn, test))
    # a held false or nil with || and &&
    title = 'a value that may be nil with || and &&, where it holds false or nil'
    units.append((title, 'held_or', '  def held_or(m), do: Map.get(m, :k) || true\n',
                  '    test "false || true is true" do\n      assert(held_or(%{k: false}) == true)\n      assert(held_or(%{k: true}) == true)\n      assert(held_or(%{z: false}) == true)\n    end\n'))
    units.append((title, 'held_or_false', '  def held_or_false(m), do: Map.get(m, :k) || false\n',
                  '    test "false || false is false" do\n      assert(held_or_false(%{k: false}) == false)\n      assert(held_or_false(%{k: true}) == true)\n      assert(held_or_false(%{z: true}) == false)\n    end\n'))
    units.append((title, 'held_and', '  def held_and(m), do: Map.get(m, :k) && true\n',
                  '    test "false && true is false, nil && true nil" do\n      assert(held_and(%{k: false}) == false)\n      assert(held_and(%{k: true}) == true)\n      assert(held_and(%{z: true}) == nil)\n    end\n'))
    units.append((title, 'held_and_maybe', '  def held_and_maybe(m), do: Map.get(m, :k) && Map.get(m, :j)\n',
                  '    test "false && a value that may be nil is false" do\n      assert(held_and_maybe(%{k: false, j: true}) == false)\n      assert(held_and_maybe(%{k: true, j: false}) == false)\n      assert(held_and_maybe(%{k: true, j: true}) == true)\n      assert(held_and_maybe(%{k: true}) == nil)\n    end\n'))
    units.append((title, 'held_nil_or', '  def held_nil_or(m), do: Map.get(m, :k) || :other\n',
                  '    test "a nil the map holds || a default is the default" do\n      assert(held_nil_or(%{k: nil}) == :other)\n      assert(held_nil_or(%{z: nil}) == :other)\n    end\n'))
    units.append((title, 'held_nil_and', '  def held_nil_and(m), do: Map.get(m, :k) && 1\n',
                  '    test "a nil the map holds && a value is nil" do\n      assert(held_nil_and(%{k: nil}) == nil)\n      assert(held_nil_and(%{z: nil}) == nil)\n    end\n'))
    units.append((title, 'held_nil_if', '  def held_nil_if(l) do\n    if Enum.at(l, 0) do\n      "there"\n    else\n      "nil"\n    end\n  end\n',
                  '    test "a nil the list holds is no condition" do\n      assert(held_nil_if([nil]) == "nil")\n      assert(held_nil_if([nil, nil]) == "nil")\n    end\n'))
    # captures
    for mode, title in [('cap', 'a test given as &is_nil/1 and the like, over a list'), ('capnil', 'the same over a list that holds nil too')]:
        for kind, lit in KINDS:
            f = f'{mode}_{kind}'
            if f in out or any((mode, kind, n + '(x)') in dots for n in CAPTURED):
                continue
            counts = [2 if t in IS[kind] else 0 for t in TYPES[:10]]
            if mode == 'capnil':
                counts = [c + (1 if t in IS['nil'] else 0) for c, t in zip(counts, TYPES[:10])]
            nils = counts[0]
            total = 2 if mode == 'cap' else 3
            lst = f'[{lit}, {lit}]' if mode == 'cap' else f'[{lit}, nil, {lit}]'
            fn = (f'  def {f}(l) do\n    [\n      ' + ', '.join(f'Enum.count(l, &{n}/1)' for n in CAPTURED[:5]) + ',\n      '
                  + ', '.join(f'Enum.count(l, &{n}/1)' for n in CAPTURED[5:]) + '\n    ]\n  end\n\n'
                  f'  def {f}_nils(l) do\n    {{length(Enum.filter(l, &is_nil/1)), length(Enum.reject(l, &is_nil/1)), Enum.any?(l, &is_nil/1), Enum.all?(l, &is_nil/1)}}\n  end\n')
            test = (f'    test "{SAID[kind]}" do\n      assert({f}({lst}) == {counts})\n'
                    f'      assert({f}_nils({lst}) == {{{nils}, {total - nils}, {"true" if nils else "false"}, {"true" if nils == total else "false"}}})\n    end\n')
            units.append((title, f, fn, test))
    # dispatch
    title = 'a value of several types, told apart'
    order = ['nil', 'boolean', 'atom', 'integer', 'float', 'binary', 'list', 'map', 'tuple']
    named = {'nil': 'absent'}
    lits = [('1', 'integer'), ('1.5', 'float'), ('"s"', 'binary'), (':a', 'atom'), ('true', 'boolean'), ('false', 'boolean'), ('nil', 'absent'),
            ('[1, 2]', 'list'), ('[]', 'list'), ('%{a: 1}', 'map'), ('{1, "a"}', 'tuple')]
    fn = ''.join(f'  def kind(x) when is_{o}(x), do: :{named.get(o, o)}\n' for o in order)
    test = '    test "by the guards of clauses" do\n' + ''.join(f'      assert(kind({l}) == :{w})\n' for l, w in lits) + '    end\n'
    units.append((title, 'kind', fn, test))
    fn = '  def which(x) do\n    case x do\n' + ''.join(f'      v when is_{o}(v) -> :{named.get(o, o)}\n' for o in order) + '    end\n  end\n'
    test = '    test "by the guards of a case in the body" do\n' + ''.join(f'      assert(which({l}) == :{w})\n' for l, w in lits if l != '[]') + '    end\n'
    units.append((title, 'which', fn, test))
    fn = ('  def each(list) do\n    Enum.map(list, fn x ->\n      case x do\n'
          + ''.join(f'        v when is_{o}(v) -> :{o}\n' for o in ['boolean', 'atom', 'integer', 'float', 'binary']) + '      end\n    end)\n  end\n')
    test = ('    test "the elements of a list of several types" do\n'
            '      assert(each([1, 1.5, "s", :a, true, false]) == [:integer, :float, :binary, :atom, :boolean, :boolean])\n    end\n')
    units.append((title, 'each', fn, test))
    # structs and exceptions among values of several types
    lits = [('1', 'integer'), ('%Pt{x: 1, y: 2}', 'struct'), ('%Sz{w: 1}', 'struct'), ('%RuntimeError{message: "m"}', 'exception'),
            ('%{a: 1}', 'map'), ('"s"', 'binary')]
    fn = ('  def built(x) when is_integer(x), do: :integer\n  def built(x) when is_exception(x), do: :exception\n'
          '  def built(x) when is_struct(x), do: :struct\n  def built(x) when is_map(x), do: :map\n  def built(x) when is_binary(x), do: :binary\n')
    test = '    test "a struct and an exception by the guards of clauses" do\n' + ''.join(f'      assert(built({l}) == :{w})\n' for l, w in lits) + '    end\n'
    units.append((title, 'built', fn, test))
    fn = ('  def shaped(x) do\n    case x do\n      v when is_binary(v) -> :binary\n      v when is_struct(v) -> :struct\n'
          '      v when is_list(v) -> :list\n    end\n  end\n')
    test = ('    test "a struct by the guards of a case in the body" do\n      assert(shaped("s") == :binary)\n'
            '      assert(shaped(%Pt{x: 1, y: 2}) == :struct)\n      assert(shaped([1]) == :list)\n    end\n')
    units.append((title, 'shaped', fn, test))
    return units


TYPE_HEAD = '''defmodule TypeTestMatrixTest do
  @moduletag area: "types"
  # Every test of a type, comparison with nil and use as a condition, of
  # every kind of value: ABOUT. Each row is what Elixir 1.20 gives.
  #
  # A row is three groups of answers, T or F:
  #
  #   is_nil is_integer is_float is_number is_binary is_atom is_boolean
  #   is_list is_map is_tuple is_function is_struct is_exception
  #
  #   x == nil, x != nil, x in [nil, false]
  #
  #   if x, unless x, (x && :and) == :and, (x || :or) == :or, !x
  #
  # A dot stands where the cell is not compiled yet. The modules are
  # written by scripts/generate-type-matrices.py.

  defmodule Pt do
    defstruct x: 0, y: 0
  end

  defmodule Sz do
    defstruct w: 0
  end

  def t(b) do
    if b do
      "T"
    else
      "F"
    end
  end

'''

# --------------------------------------------------------------------- joins
JOINED = [
    ('integer', '1', '2'), ('float', '1.5', '2.5'), ('string', '"s"', '"t"'), ('atom', ':a', ':b'), ('boolean', 'true', 'false'),
    ('nil', 'nil', 'nil'), ('list', '[1, 2]', '[3]'), ('map', '%{a: 1}', '%{a: 2}'), ('tuple', '{1, "a"}', '{2, "b"}'),
    ('struct', '%Pt{x: 1, y: 2}', '%Pt{x: 3, y: 4}'),
    ('maybe_integer', 'Enum.at([1], 0)', 'Enum.at([1], 5)'), ('maybe_string', 'Enum.at(["s"], 0)', 'Enum.at(["s"], 5)'),
]
PART = 48
PLACES = ['calls', 'list', 'if', 'case', 'cond', 'map', 'values', 'or']
JSAID = {'calls': 'two calls of a function with no types written', 'list': 'the elements of a list', 'if': 'the arms of an if',
         'case': 'the arms of a case', 'cond': 'the arms of a cond', 'map': 'what the fn of Enum.map gives', 'values': 'the values of a map',
         'or': 'a value that may be nil and its default'}
JLIT = {t: (a, b) for t, a, b in JOINED}
JVAL = {'Enum.at([1], 0)': '1', 'Enum.at([1], 5)': 'nil', 'Enum.at(["s"], 0)': '"s"', 'Enum.at(["s"], 5)': 'nil'}
JNAME = {'maybe_integer': 'an integer that may be nil', 'maybe_string': 'a string that may be nil'}


def pair(ta, tb):
    return JLIT[ta][0], (JLIT[tb][1] if ta == tb else JLIT[tb][0])


def join_units(table):
    units = []
    for (c, ta, tb), (state, want) in table['join'].items():
        if state == 'out':
            continue
        a, b = pair(ta, tb)
        va, vb = JVAL.get(a, a), JVAL.get(b, b)
        f = f'{c}_{ta}_{tb}'
        name = f'{JNAME.get(ta, ta)} and {JNAME.get(tb, tb)}'
        want = want.replace('%Pt{', '%TypeJoinMatrixTest.Pt{').replace('\\', '\\\\').replace('"', '\\"')
        if c == 'calls':
            fn = f'  def {f}(x), do: x\n'
            checks = [f'{f}({a}) == {va}', f'{f}({b}) == {vb}', f'inspect({f}({a})) <> " " <> inspect({f}({b})) == "{want}"']
        elif c == 'list':
            fn = f'  def {f}(), do: [{a}, {b}]\n'
            checks = [f'{f}() == [{va}, {vb}]', f'Enum.at({f}(), 0) == {va}', f'Enum.at({f}(), 1) == {vb}',
                      f'inspect({f}()) <> " " <> inspect(Enum.at({f}(), 0)) <> " " <> inspect(Enum.at({f}(), 1)) <> " " <> inspect(Enum.reverse({f}())) == "{want}"']
        elif c == 'if':
            fn = f'  def {f}(c) do\n    if c do\n      {a}\n    else\n      {b}\n    end\n  end\n'
            checks = [f'{f}(true) == {va}', f'{f}(false) == {vb}', f'inspect({f}(true)) <> " " <> inspect({f}(false)) == "{want}"']
        elif c == 'case':
            fn = f'  def {f}(n) do\n    case n do\n      1 -> {a}\n      _ -> {b}\n    end\n  end\n'
            checks = [f'{f}(1) == {va}', f'{f}(2) == {vb}', f'inspect({f}(1)) <> " " <> inspect({f}(2)) == "{want}"']
        elif c == 'cond':
            fn = f'  def {f}(n) do\n    cond do\n      n > 1 -> {a}\n      true -> {b}\n    end\n  end\n'
            checks = [f'{f}(2) == {va}', f'{f}(1) == {vb}', f'inspect({f}(2)) <> " " <> inspect({f}(1)) == "{want}"']
        elif c == 'map':
            fn = f'  def {f}(l) do\n    Enum.map(l, fn n ->\n      if n == 1 do\n        {a}\n      else\n        {b}\n      end\n    end)\n  end\n'
            checks = [f'{f}([1, 2]) == [{va}, {vb}]', f'inspect({f}([1, 2])) == "{want}"']
        elif c == 'values':
            fn = f'  def {f}(), do: %{{"p" => {a}, "q" => {b}}}\n'
            checks = [f'Map.get({f}(), "p") == {va}', f'Map.get({f}(), "q") == {vb}', f'Map.get({f}(), "zz") == nil',
                      f'inspect({f}()) <> " " <> inspect(Map.get({f}(), "p")) <> " " <> inspect(Map.get({f}(), "q")) <> " " <> inspect(Map.get({f}(), "zz")) == "{want}"']
        elif c == 'or':
            fn = f'  def {f}(m, k), do: Map.get(m, k) || {b}\n'
            first = vb if va in ('nil', 'false') else va
            checks = [f'{f}(%{{k: {a}}}, :k) == {first}', f'{f}(%{{k: {a}}}, :zz) == {vb}',
                      f'inspect({f}(%{{k: {a}}}, :k)) <> " " <> inspect({f}(%{{k: {a}}}, :zz)) == "{want}"']
        if state == 'shown':
            checks = checks[-1:]
        test = f'    test "{name}" do\n' + ''.join(f'      assert({ch})\n' for ch in checks) + '    end\n'
        units.append((JSAID[c], f, fn, test))
    return units


JOIN_HEAD = '''defmodule TypeJoinMatrixTest do
  @moduletag area: "types"
  # Two values of each pair of types, met in one place: ABOUT.
  # Each test reads the values back and their inspect, as Elixir 1.20
  # gives them.
  #
  # A pair that is missing is one Alchem does not compile there yet. The
  # modules are written by scripts/generate-type-matrices.py.

  defmodule Pt do
    defstruct x: 0, y: 0
  end

'''

# ------------------------------------------------------------------- writing
TYPE_FILES = [
    ('type_test_matrix_test', 'TypeTestMatrixTest', ['typed', 'one', 'bound'],
     'of a value where its type is known: a parameter, or bound to a name'),
    ('type_test_matrix_written_test', 'TypeTestMatrixWrittenTest', ['literal'],
     'of a value written where it is tested'),
    ('type_test_matrix_bound_test', 'TypeTestMatrixBoundTest', ['case', 'tagged', 'elem', 'elemnil'],
     'of a value a pattern or a fn binds'),
    ('type_test_matrix_maybe_test', 'TypeTestMatrixMaybeTest', ['mapget', 'mapmiss', 'at', 'atmiss', 'held'],
     'of a value that may be nil: what Map.get and Enum.at give'),
    ('type_test_matrix_told_test', 'TypeTestMatrixToldTest', ['recv', 'kind', 'which', 'each', 'built', 'shaped'],
     'of a message, and of a value of several types'),
    ('type_test_matrix_captured_test', 'TypeTestMatrixCapturedTest', ['cap', 'capnil'],
     'through a capture, &is_nil/1 and the like'),
]
JOIN_FILES = [
    ('type_join_matrix_test', 'TypeJoinMatrixTest', ['calls'], 'two calls of one function with no types written'),
    ('type_join_matrix_list_test', 'TypeJoinMatrixListTest', ['list'], 'the elements of a list'),
    ('type_join_matrix_if_test', 'TypeJoinMatrixIfTest', ['if'], 'the arms of an if'),
    ('type_join_matrix_case_test', 'TypeJoinMatrixCaseTest', ['case'], 'the arms of a case'),
    ('type_join_matrix_cond_test', 'TypeJoinMatrixCondTest', ['cond'], 'the arms of a cond'),
    ('type_join_matrix_fn_test', 'TypeJoinMatrixFnTest', ['map'], 'what the fn of Enum.map gives'),
    ('type_join_matrix_values_test', 'TypeJoinMatrixValuesTest', ['values'], 'the values of a map'),
    ('type_join_matrix_default_test', 'TypeJoinMatrixDefaultTest', ['or'], 'a value that may be nil and its default after ||'),
]


def module(head, units):
    text = head
    titles = []
    for title in [u[0] for u in units]:
        if title not in titles:
            titles.append(title)
    for title in titles:
        text += ''.join(u[2] + '\n' for u in units if u[0] == title)
    for title in titles:
        text += f'  describe "{title}" do\n' + '\n'.join(u[3] for u in units if u[0] == title) + '  end\n\n'
    return text.rstrip('\n') + '\nend\n'


def twin(text):
    text = re.sub(r'(def typed_\w+)\(x: [^)]*\) do', r'\1(x) do', text)
    return 'ExUnit.start()\n\n' + re.sub(r'^(defmodule \w+ do)\n', r'\1\n  use ExUnit.Case\n', text, count=1)


def modules(table):
    """Each module's name and text."""
    made = []
    for files, units, head0 in ((TYPE_FILES, type_units(table), TYPE_HEAD), (JOIN_FILES, join_units(table), JOIN_HEAD)):
        for name0, mod0, prefixes, about in files:
            every = [u for u in units if u[1].split('_')[0] in prefixes]
            # The checker's time grows faster than a module does: a module
            # holds at most PART units, the rest in modules of their own.
            count = max(1, -(-len(every) // PART))
            size = -(-len(every) // count) if every else 0
            parts = [every[i * size:(i + 1) * size] for i in range(count)]
            for k, part in enumerate(parts):
                name = name0 if k == 0 else name0[:-len('_test')] + f'_part{k + 1}_test'
                mod = mod0 if k == 0 else mod0[:-len('Test')] + f'Part{k + 1}Test'
                mine = [tuple(x.replace('%TypeJoinMatrixTest.Pt{', '%' + mod + '.Pt{') for x in u) for u in part]
                head = head0.replace('TypeTestMatrixTest', mod).replace('TypeJoinMatrixTest', mod).replace('ABOUT', about)
                if mod0 != 'TypeTestMatrixToldTest':
                    head = head.replace('  defmodule Sz do\n    defstruct w: 0\n  end\n\n', '')
                made.append((name, module(head, mine)))
    return made


# --------------------------------------------------------------- the table
def read_table():
    table = {'dot': set(), 'out': set(), 'join': {}}
    for line in open(TABLE):
        r = line.rstrip('\n').split('\t')
        if r[0] == 'dot':
            table['dot'].add((r[1], r[2], r[3]))
        elif r[0] == 'out':
            table['out'].add(r[1])
        elif r[0] == 'join':
            table['join'][(r[1], r[2], r[3])] = (r[4], r[5])
    return table


def write_table(table):
    modes = [m for m, _ in MODES] + ['cap', 'capnil']
    kinds = [k for k, _ in KINDS] + [k for k, _, _ in TYPED]
    dots = sorted(table['dot'], key=lambda d: (modes.index(d[0]), kinds.index(d[1]), (PREDS + [n + '(x)' for n in CAPTURED]).index(d[2])))
    with open(TABLE, 'w') as out:
        for d in dots:
            out.write('dot\t' + '\t'.join(d) + '\n')
        for u in sorted(table['out']):
            out.write('out\t' + u + '\n')
        for (c, ta, tb), (state, want) in table['join'].items():
            out.write('\t'.join(['join', c, ta, tb, state, want]) + '\n')


# ------------------------------------------------------------------ probing
def wrapped(text):
    mod, _, script = text.rpartition('\n\n')
    lines = ''.join('    ' + l + '\n' for l in script.split('\n'))
    return mod + '\n\ndefmodule Main do\n  def run() do\n' + lines + '  end\nend\n\nMain.run()'


def cell_program(mode, lit, pred):
    if mode == 'literal':
        return f'IO.puts(inspect({written(pred, lit)}))'
    if mode == 'one':
        return f'defmodule M do\n  def f(x) do\n    {pred}\n  end\nend\n\nIO.puts(inspect(M.f({lit})))'
    if mode == 'bound':
        return f'defmodule M do\n  def f() do\n    x = {lit}\n    {pred}\n  end\nend\n\nIO.puts(inspect(M.f()))'
    if mode == 'case':
        return f'defmodule M do\n  def f(v) do\n    case v do\n      x -> {pred}\n    end\n  end\nend\n\nIO.puts(inspect(M.f({lit})))'
    if mode == 'tagged':
        return f'defmodule M do\n  def f(v) do\n    case v do\n      {{:ok, x}} -> {pred}\n    end\n  end\nend\n\nIO.puts(inspect(M.f({{:ok, {lit}}})))'
    if mode in ('mapget', 'mapmiss'):
        key = ':k' if mode == 'mapget' else ':zz'
        return f'defmodule M do\n  def f(m) do\n    x = Map.get(m, {key})\n    {pred}\n  end\nend\n\nIO.puts(inspect(M.f(%{{k: {lit}}})))'
    if mode in ('at', 'atmiss'):
        at = '0' if mode == 'at' else '5'
        return f'defmodule M do\n  def f(l) do\n    x = Enum.at(l, {at})\n    {pred}\n  end\nend\n\nIO.puts(inspect(M.f([{lit}])))'
    if mode in ('elem', 'elemnil'):
        given = f'[{lit}]' if mode == 'elem' else f'[{lit}, nil]'
        return f'defmodule M do\n  def f(l), do: Enum.map(l, fn x -> {pred} end)\nend\n\nIO.puts(inspect(M.f({given})))'
    if mode == 'recv':
        return f'defmodule M do\n  def f() do\n    receive do\n      x -> {pred}\n    end\n  end\nend\n\nsend(self(), {lit})\nIO.puts(inspect(M.f()))'
    name = pred.split('(')[0]
    given = f'[{lit}, {lit}]' if mode == 'cap' else f'[{lit}, nil, {lit}]'
    return (f'defmodule M do\n  def f(l), do: {{Enum.count(l, &{name}/1), length(Enum.filter(l, &{name}/1)), length(Enum.reject(l, &{name}/1)), '
            f'Enum.any?(l, &{name}/1), Enum.all?(l, &{name}/1)}}\nend\n\nIO.puts(inspect(M.f({given})))')


def join_program(c, a, b):
    if c == 'calls':
        return f'defmodule M do\n  def id(x), do: x\nend\n\nIO.puts(inspect(M.id({a})) <> " " <> inspect(M.id({b})))'
    if c == 'list':
        return f'defmodule M do\n  def f(), do: [{a}, {b}]\nend\n\nl = M.f()\nIO.puts(inspect(l) <> " " <> inspect(Enum.at(l, 0)) <> " " <> inspect(Enum.at(l, 1)) <> " " <> inspect(Enum.reverse(l)))'
    if c == 'if':
        return f'defmodule M do\n  def f(c) do\n    if c do\n      {a}\n    else\n      {b}\n    end\n  end\nend\n\nIO.puts(inspect(M.f(true)) <> " " <> inspect(M.f(false)))'
    if c == 'case':
        return f'defmodule M do\n  def f(n) do\n    case n do\n      1 -> {a}\n      _ -> {b}\n    end\n  end\nend\n\nIO.puts(inspect(M.f(1)) <> " " <> inspect(M.f(2)))'
    if c == 'cond':
        return f'defmodule M do\n  def f(n) do\n    cond do\n      n > 1 -> {a}\n      true -> {b}\n    end\n  end\nend\n\nIO.puts(inspect(M.f(2)) <> " " <> inspect(M.f(1)))'
    if c == 'map':
        return f'defmodule M do\n  def f(l), do: Enum.map(l, fn n -> if n == 1, do: {a}, else: {b} end)\nend\n\nIO.puts(inspect(M.f([1, 2])))'
    if c == 'values':
        return f'defmodule M do\n  def f(), do: %{{"p" => {a}, "q" => {b}}}\nend\n\nm = M.f()\nIO.puts(inspect(m) <> " " <> inspect(Map.get(m, "p")) <> " " <> inspect(Map.get(m, "q")) <> " " <> inspect(Map.get(m, "zz")))'
    return f'defmodule M do\n  def f(m, k), do: Map.get(m, k) || {b}\nend\n\nIO.puts(inspect(M.f(%{{k: {a}}}, :k)) <> " " <> inspect(M.f(%{{k: {a}}}, :zz)))'


def ran(command, path):
    try:
        r = subprocess.run(command + [path], capture_output=True, text=True, timeout=120)
        return r.stdout.strip() if r.returncode == 0 else 'ERR ' + (r.stderr.strip() or r.stdout.strip())[:300].replace('\n', ' | ')
    except subprocess.TimeoutExpired:
        return 'TIMEOUT'


def probe(table, alchem):
    """Take out of the table what now gives Elixir's answer."""
    work = tempfile.mkdtemp(prefix='type-matrices-')

    def cell(item):
        mode, kind, pred = item
        name = f'{work}/{mode}_{kind}_{(PREDS + [n + "(x)" for n in CAPTURED]).index(pred)}'
        if mode == 'typed':
            typ, lit = TYPED_OF[kind]
            def text(param, last):
                return (HEAD + f'defmodule M do\n  def f({param}) do\n    {pred}\n  end\nend\n\n'
                        f'defmodule Main do\n  def main() do\n    IO.puts(inspect(M.f({lit})))\n  end\nend\n' + last)
            open(name + '.alc', 'w').write(text(f'x: {typ}', ''))
            open(name + '.exs', 'w').write(text('x', '\nMain.main()\n'))
            return item, ran(['elixir'], name + '.exs'), ran([alchem, 'run'], name + '.alc')
        open(name + '.exs', 'w').write(HEAD + wrapped(cell_program(mode, LIT[kind], pred)) + '\n')
        return item, ran(['elixir'], name + '.exs'), ran([alchem], name + '.exs')

    def joining(key):
        c, ta, tb = key
        path = f'{work}/{c}_{ta}_{tb}.exs'
        open(path, 'w').write(HEAD + wrapped(join_program(c, *pair(ta, tb))) + '\n')
        return key, ran(['elixir'], path), ran([alchem], path)

    def whole(key):
        # (A pair whose inspect alone is read: a module of its one test,
        # the values read too.)
        alone = {'dot': set(), 'out': set(), 'join': {key: ('full', table['join'][key][1])}}
        path = f'{work}/whole_{"_".join(key)}_test.alc'
        open(path, 'w').write(module(JOIN_HEAD.replace('ABOUT', 'one pair'), join_units(alone)))
        r = subprocess.run([alchem, 'test', path], capture_output=True, text=True, timeout=300)
        return key, r.returncode == 0 and '1 test, 0 failures' in r.stdout

    with concurrent.futures.ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        cells_now = list(pool.map(cell, sorted(table['dot'])))
        joins_now = list(pool.map(joining, [k for k, (state, _) in table['join'].items() if state == 'out']))
        whole_now = list(pool.map(whole, [k for k, (state, _) in table['join'].items() if state == 'shown']))
    for item, elixir, got in cells_now:
        if elixir == got and not elixir.startswith('ERR'):
            table['dot'].discard(item)
            print('now compiled:', *item)
    for key, elixir, got in joins_now:
        if elixir == got and not elixir.startswith('ERR'):
            table['join'][key] = ('full', elixir)
            print('now joined:', *key)
    for key, passed in whole_now:
        if passed:
            table['join'][key] = ('full', table['join'][key][1])
            print('now read whole:', *key)
    write_table(table)


if __name__ == '__main__':
    table = read_table()
    if '--probe' in sys.argv:
        probe(table, os.path.abspath(sys.argv[sys.argv.index('--probe') + 1]))
        table = read_table()
    if '--twins' in sys.argv:
        where = sys.argv[sys.argv.index('--twins') + 1]
        os.makedirs(where, exist_ok=True)
        for name, text in modules(table):
            open(os.path.join(where, name + '.exs'), 'w').write(twin(text))
        sys.exit(0)
    stale = []
    made = modules(table)
    for name, text in made:
        path = os.path.join(FIXTURES, name + '.alc')
        if '--check' in sys.argv:
            if not os.path.exists(path) or open(path).read() != text:
                stale.append(name)
        else:
            open(path, 'w').write(text)
    # A module the table no longer makes (a part gone) is not left behind.
    names = {name for name, _ in made}
    for left in sorted(f[:-4] for f in os.listdir(FIXTURES) if re.fullmatch(r'type_\w*matrix\w*_test\.alc', f) and f[:-4] not in names):
        if '--check' in sys.argv:
            stale.append(left)
        else:
            os.remove(os.path.join(FIXTURES, left + '.alc'))
    if stale:
        sys.exit('not as scripts/generate-type-matrices.py writes them: ' + ', '.join(stale))
