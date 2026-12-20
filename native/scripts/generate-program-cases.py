#!/usr/bin/env python3
"""Random programs, and what the pinned compiler makes of them: the cases of
harness/programs.py, and a search for programs the native compiler makes
otherwise.

    generate-program-cases.py PINNED --write ALCHEM COUNT [--seed N]    write harness/programs.json.xz
    generate-program-cases.py PINNED --search ALCHEM COUNT [--seed N] [--keep DIR]
    generate-program-cases.py ALCHEM --elixir COUNT [--seed N] [--keep DIR]

A case is the body of a function that gives a string: an expression of a
random type, built from the signatures `doc --all --json` of the pinned
command lists for the library and from the forms of the language (if, case,
cond, with, for, fn, captures, pipes, patterns, structs, sum types, guards,
interpolation, try), shown with inspect. A body that fails gives its message.
A hundred cases are one program. The pinned `check` refuses a case by its
line: the case is left out of the program.

--search runs COUNT cases through ALCHEM too, and prints, smallest first, the
cases it refuses or that print otherwise; --keep writes each to DIR. A case
the pinned `check` refused is checked again alone, by both commands: ALCHEM
must refuse it with the same status and say the same, the same message at
the same line and column.
--write keeps every case, with the numbers of those ALCHEM refuses (the gate
lets these be refused, and no others). A case ALCHEM answers otherwise than
the pinned command is an error: it is mended, not written down.

--elixir needs no pinned command: the cases are made from what ALCHEM's
`doc --all --json` lists, those its `check` refuses are left out, and each
case that is an Elixir program once its types are taken away (the twin of
scripts/record-program-cases.py) is given to Elixir; it prints, smallest
first, the cases ALCHEM prints otherwise than Elixir, and --keep writes
each to DIR. A different result or exception type fails the run, as does a case that
fails where Elixir gives a value, or the other way round; a case where both
fail and only the message differs, or an integer past 64 bits fails in
alchem where Elixir's grows (a documented difference), is shown and does
not fail it: each differing case is run once more with alchem, its rescues
letting a failure of the 64-bit range through, so that such a failure is
found where it was raised, whether it ended the case, was rescued, or came
before the failure Elixir reports. What ALCHEM refuses is not compared,
and neither is a case that is no Elixir program.

The answers the gate holds the cases to are not the pinned compiler's:
scripts/record-program-cases.py records them afterwards, from Elixir where
a case is an Elixir program, and writes the file the gate reads.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
import os
from pathlib import Path
import random
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/programs.json.xz'
BATCH = 100
# Modules whose functions wait, reach outside the program, or give what
# differs from run to run; single functions likewise. Float.pow is as the
# processor is: Go's uses fused multiply-add where there is one
# (spec/alchem-floats.md, harness/floats.py).
LEFT = set('Process Task Task.Supervisor Agent Server Supervisor DynamicSupervisor Registry Port Node TCP UDP HTTP WebSocket System File IO Logger Testing Gen DiskStore TLS Markup'.split())
LEFT_FUNCTIONS = re.compile(r'Float\.pow|random|shuffle|strong_rand|hash_password|verify_password|utc_now|utc_today|\.now|today|monotonic|sleep|crash|throw|raise|halt|exit|to_existing_atom|from_local|local|expand|absname|wildcard|cwd|tzdata|run_until|interval|repeatedly|cycle|iterate|unfold|resource|flunk|assert|refute|^Kernel\.|print|inspect|unique|memory')
SCALARS = ['integer', 'float', 'string', 'boolean', 'atom']
PRELUDE = '''  struct P do
    x: integer
    name: string = "p"
    tags: list[string] = []
  end

  type Shape do
    dot
    circle(r: integer)
    rect(w: integer, h: integer)
  end

  def area(s: Shape): integer do
    case s do
      Shape.dot -> 0
      Shape.circle(r) when r > 2 -> r * r * 3
      Shape.circle(r) -> r
      Shape.rect(w, h) -> w * h
    end
  end

  def fact(0): integer do
    1
  end

  def fact(n: integer): integer do
    if n < 0 do 0 - n else n * fact(n - 1) end
  end

  def pair(a: a, b: b): tuple[b, a] do
    {b, a}
  end

  def apply_to(x: a, f: fn[a, b]): b do
    f(x)
  end

  def opt(n: integer): option[integer] do
    if n > 0 do some(n) else none end
  end

  def res(n: integer): result[integer, string] do
    if n > 0 do ok(n) else error("bad " <> to_string(n)) end
  end

  defp twice(n: integer, by: integer \\\\ 2): integer do
    n * by
  end
'''


def split_types(text):
    parts, depth, current = [], 0, ''
    for ch in text:
        depth += (ch == '[') - (ch == ']')
        if ch == ',' and depth == 0:
            parts.append(current.strip())
            current = ''
        else:
            current += ch
    return parts + [current.strip()] if current.strip() else parts


def head(t):
    i = t.find('[')
    return (t, []) if i < 0 else (t[:i], split_types(t[i + 1:-1]))


def subst(t, b):
    if t in b:
        return b[t]
    name, args = head(t)
    return name if not args and '[' not in t else f'{name}[{",".join(subst(a, b) for a in args)}]'


def unify(pattern, t, b):
    """Bind the one-letter variables of pattern so that it is t."""
    if re.fullmatch(r'[a-z]', pattern):
        if pattern in b:
            return b[pattern] == t
        b[pattern] = t
        return True
    (p, ps), (n, ns) = head(pattern), head(t)
    return p == n and len(ps) == len(ns) and all(unify(x, y, b) for x, y in zip(ps, ns))


def variables(t):
    return set(re.findall(r'(?<![A-Za-z_.])[a-z](?![A-Za-z_])', t))


# The library's signatures the cases are made from, as the pinned command
# listed them (doc --all --json), kept for --elixir, which has no pinned
# command to ask.
LIBRARY = ROOT / 'harness/program-library.json.xz'
# What --elixir leaves out: functions whose difference from Elixir is
# documented (docs/elixir-parity.md), which would fail every search.
# The pinned signatures generate only the Alchem option callbacks for
# Enum.chunk_while. The tagged callbacks are covered in tests/elixir.
DOCUMENTED = {'IO.ANSI.format', 'Enum.chunk_while'}


ASKED = r'''
for line <- IO.stream(:stdio, :line) do
  [full, arity] = String.split(String.trim(line), " ")
  {name, modules} = List.pop_at(String.split(full, "."), -1)
  module = if hd(modules) =~ ~r/^:/, do: String.to_atom(String.trim_leading(Enum.join(modules, "."), ":")), else: Module.concat(modules)
  Code.ensure_loaded(module)
  {name, arity} = {String.to_atom(name), String.to_integer(arity)}
  unless function_exported?(module, name, arity) or macro_exported?(module, name, arity), do: IO.puts(line)
end
'''


def own(functions):
    """Those of the functions (name, parameter types, result type) Elixir
    has not, by name and number of arguments, as Elixir itself says: the
    library's own (Date.week_of_year/1, List.take/2, String.contains/2).
    A case that calls one is no Elixir program, and inside a rescue it
    would give Elixir's fallback and alchem the function's answer."""
    asked = sorted({f'{full} {len(parameters)}' for full, parameters, _ in functions if '.' in full})
    said = subprocess.run(['elixir', '-e', ASKED], input='\n'.join(asked) + '\n', capture_output=True, text=True, check=True).stdout.split('\n')
    return {tuple(line.split()) for line in said if line.strip()}


def library(pinned, elixir=False):
    """[(name, parameter types, result type)] of the functions used: from
    the pinned command, or from LIBRARY where pinned is None; with elixir,
    without those Elixir has not (own)."""
    if pinned is None:
        modules = json.loads(lzma.decompress(LIBRARY.read_bytes()))
    else:
        modules = json.loads(subprocess.run([str(pinned), 'doc', '--all', '--json'], capture_output=True, text=True, check=True).stdout)
    found = []
    for module in modules:
        for f in module['functions']:
            name = f['name']
            full = name if '.' in name or module['name'] == 'Kernel' else module['name'] + '.' + name
            if module['name'] in LEFT or LEFT_FUNCTIONS.search(full) or (pinned is None and full in DOCUMENTED):
                continue
            for signature in f['signatures']:
                m = re.fullmatch(r'[^(]*\((.*)\) -> (.*)', signature)
                if m and 'pid' not in signature and 'generator' not in signature and 'pattern' not in signature:
                    found.append((full, split_types(m.group(1)), m.group(2).strip()))
    if elixir:
        left = own(found)
        found = [f for f in found if (f[0], str(len(f[1]))) not in left]
    return found


class Make:
    def __init__(self, seed, functions):
        self.r = random.Random(seed)
        self.functions = functions
        self.by_result = {}
        for f in functions:
            self.by_result.setdefault(head(f[2])[0] if not re.fullmatch(r'[a-z]', f[2]) else '?', []).append(f)
        self.count = 0

    def name(self):
        self.count += 1
        return f'v{self.count}'

    def type(self, depth=2):
        r = self.r
        if depth == 0 or r.random() < .45:
            return r.choice(SCALARS + ['integer', 'string'])
        kind = r.choice(['list', 'list', 'list', 'option', 'result', 'tuple', 'map', 'set', 'P', 'Shape', 'Date'])
        inner = lambda: self.type(depth - 1)
        if kind == 'option':
            # No option directly within an option: some(none) is no Elixir
            # value apart from none (its twin gives nil for both), so a
            # case of one would differ from Elixir by the twin alone.
            held = inner()
            return f'option[{held[len("option["):-1] if held.startswith("option[") else held}]'
        if kind == 'list':
            return f'{kind}[{inner()}]'
        if kind == 'set':
            return f'set[{r.choice(["integer", "string", "atom"])}]'
        if kind == 'result':
            return f'result[{inner()},string]'
        if kind == 'tuple':
            return f'tuple[{",".join(inner() for _ in range(r.choice([2, 2, 3])))}]'
        if kind == 'map':
            return f'map[{r.choice(["string", "integer", "atom"])},{inner()}]'
        return kind

    def literal(self, t, depth):
        r = self.r
        name, args = head(t)
        e = lambda x: self.expr(x, depth - 1, {})
        if t == 'integer':
            return str(r.choice([0, 1, 2, 3, 5, 7, 10, 42, 100, 255, 1000, -1, -7, 9223372036854775807]))
        if t == 'float':
            return r.choice(['0.0', '1.0', '1.5', '-2.25', '3.75', '100.0', '1.0e10', '0.1'])
        if t == 'string':
            return r.choice(['""', '"a"', '"abc"', '"Hello, World"', '"héllo"', '"a b c"', '"1"', '"42"', '"x\\ty\\n"', '"👍🏽z"', '"AbC,d"', '"  pad "', '"a\\"b"', '"#{1 + 1}z"'])
        if t == 'boolean':
            return r.choice(['true', 'false'])
        if t == 'atom':
            return r.choice([':a', ':b', ':ok', ':lower', ':nfc', ':x_y'])
        if t == 'P':
            return r.choice(['%P{x: ' + e('integer') + '}', '%P{x: 1, name: ' + e('string') + ', tags: ' + e('list[string]') + '}'])
        if t == 'Shape':
            return r.choice(['Shape.dot', f'Shape.circle({e("integer")})', f'Shape.rect({e("integer")}, {e("integer")})'])
        if t == 'Date':
            return r.choice(['~D[2026-01-05]', '~D[2024-02-29]', '~D[1999-12-31]'])
        if t == 'Time':
            return r.choice(['~T[13:04:05]', '~T[00:00:00.250]'])
        if t == 'NaiveDateTime':
            return '~N[2026-01-05 13:04:05]'
        if t == 'DateTime':
            return '~U[2026-01-05 13:04:05Z]'
        if t == 'Range':
            return r.choice(['1..3', '0..5', '5..1//-2', '1..10//3'])
        if t == 'regex':
            return r.choice(['~r/a/', '~r/[a-z]+/i', '~r/(\\d)(\\w*)/'])
        if t == 'Duration':
            return r.choice(['Duration.new!([day: 2])', 'Duration.new!([hour: 1, minute: 30])'])
        if t == 'URI':
            return 'URI.parse("http://e.com/a?b=1")'
        if t == 'Version':
            return 'Version.parse!("1.2.3")'
        if name == 'list':
            if args[0].startswith('tuple[atom,') and r.random() < .3:
                return f'[k: {e(head(args[0])[1][1])}]'
            return '[' + ', '.join(e(args[0]) for _ in range(r.randrange(0 if depth > 0 else 1, 4))) + ']'
        if name == 'option':
            return f'some({e(args[0])})' if r.random() < .75 else 'none'
        if name == 'result':
            return f'ok({e(args[0])})' if r.random() < .7 else f'error({e(args[1])})'
        if name == 'tuple':
            return '{' + ', '.join(e(a) for a in args) + '}'
        if name == 'map':
            return '%{' + ', '.join(f'{self.literal(args[0], 0)} => {e(args[1])}' for _ in range(r.randrange(1, 3))) + '}'
        if name == 'set':
            return f'MapSet.new({self.literal("list[" + args[0] + "]", 0)})'
        if name == 'stream':
            return f'Stream.map({self.literal("list[" + args[0] + "]", 0)}, fn s -> s end)'
        if name == 'enum':
            return self.literal(f'list[{args[0]}]', depth)
        if name == 'fn':
            return self.function(args, depth, {})
        raise KeyError(t)

    def function(self, args, depth, scope):
        params, result = args[:-1], args[-1]
        names = [self.name() for _ in params]
        inner = {**scope, **dict(zip(names, params))}
        body = self.expr(result, depth - 1, inner)
        if self.r.random() < .25:
            return 'fn(' + ', '.join(f'{n}: {p}' for n, p in zip(names, params)) + f'): {result} do {body} end'
        return f'fn {", ".join(names)} -> {body} end' if names else f'fn -> {body} end'

    def call(self, t, depth, scope):
        r = self.r
        pool = self.by_result.get(head(t)[0], []) + self.by_result.get('?', [])
        for _ in range(12):
            if not pool:
                break
            name, params, result = r.choice(pool)
            b = {}
            if not unify(result, t, b):
                continue
            for v in sorted(set().union(*[variables(p) for p in params], set()) - set(b)):
                b[v] = r.choice(['integer', 'string', 'atom', 'tuple[integer,string]', 'list[integer]'] if r.random() < .4 else ['integer', 'string'])
            # (No option within an option, which a variable bound to an
            # option makes of a parameter option[a]: see type.)
            if any('option[option[' in subst(p, b) for p in params):
                continue
            try:
                args = [self.expr(subst(p, b), depth - 1, scope) for p in params]
            except KeyError:
                continue
            if args and r.random() < .2:
                return f'({args[0]} |> {name}({", ".join(args[1:])}))'
            return f'{name}({", ".join(args)})'
        return self.literal(t, depth)

    def expr(self, t, depth, scope):
        r = self.r
        held = [n for n, ty in scope.items() if ty == t]
        if held and r.random() < .5:
            return r.choice(held)
        if depth <= 0:
            return r.choice(held) if held else self.literal(t, 0)
        e = lambda x, s=None: self.expr(x, depth - 1, scope if s is None else s)
        roll = r.random()
        if roll < .2:
            return self.literal(t, depth)
        if roll < .62:
            return self.call(t, depth, scope)
        forms = ['if', 'case', 'cond', 'with', 'apply', 'elem', 'unwrap', 'casetuple', 'caselist', 'try', 'caseshape', 'capture']
        if t == 'integer':
            forms += ['arith', 'arith', 'area', 'fact', 'bits', 'field', 'reduce', 'twice']
        if t == 'boolean':
            forms += ['compare', 'compare', 'logic', 'in', 'match']
        if t == 'string':
            forms += ['concat', 'interpolate', 'interpolate', 'inspect', 'heredoc']
        if t == 'float':
            forms += ['farith']
        if t.startswith('list['):
            forms += ['for', 'for', 'append', 'cons', 'forfilter', 'minus']
        if t == 'P':
            forms += ['update']
        f = r.choice(forms)
        v, w = self.name(), self.name()
        if f == 'if':
            return f'(if {e("boolean")} do {e(t)} else {e(t)} end)'
        if f == 'case':
            return f'(case opt({e("integer")}) do some({v}) -> {e(t, {**scope, v: "integer"})}; none -> {e(t)} end)'.replace('; ', '\n      ').replace(' do some', ' do\n      some').replace(' end)', '\n    end)', 1) if False else f'(case opt({e("integer")}) do\n      some({v}) -> {e(t, {**scope, v: "integer"})}\n      none -> {e(t)}\n    end)'
        if f == 'caseshape':
            return f'(case {e("Shape")} do\n      Shape.circle({v}) when {v} > 1 -> {e(t, {**scope, v: "integer"})}\n      Shape.rect({v}, _) -> {e(t, {**scope, v: "integer"})}\n      _ -> {e(t)}\n    end)'
        if f == 'casetuple':
            a = r.choice(SCALARS)
            return f'(case {{{e("integer")}, {e(a)}}} do\n      {{0, _}} -> {e(t)}\n      {{{v}, {w}}} -> {e(t, {**scope, v: "integer", w: a})}\n    end)'
        if f == 'caselist':
            a = r.choice(SCALARS)
            return f'(case {e("list[" + a + "]")} do\n      [] -> {e(t)}\n      [{v}] -> {e(t, {**scope, v: a})}\n      [{v}, {w} | _] -> {e(t, {**scope, v: a, w: a})}\n    end)'
        if f == 'cond':
            return f'(cond do\n      {e("boolean")} -> {e(t)}\n      true -> {e(t)}\n    end)'
        if f == 'with':
            return f'(with ok({v}) <- res({e("integer")}),\n          some({w}) <- opt({e("integer")}) do\n      {e(t, {**scope, v: "integer", w: "integer"})}\n    else\n      _ -> {e(t)}\n    end)' if r.random() < .0 else f'(with ok({v}) <- res({e("integer")}) do\n      {e(t, {**scope, v: "integer"})}\n    else\n      error(_) -> {e(t)}\n    end)'
        if f == 'apply':
            a = r.choice(SCALARS + ['list[integer]'])
            return f'apply_to({e(a)}, {self.function([a, t], depth, scope)})'
        if f == 'capture':
            return f'apply_to({e("integer")}, &({self.expr(t, depth - 2, {**scope, "&1": "integer"})}))' if r.random() < 2 and False else f'apply_to({e("integer")}, fn {v} -> {e(t, {**scope, v: "integer"})} end)'
        if f == 'elem':
            return f'elem({{{e("integer")}, {e(t)}}}, 1)'
        if f == 'unwrap':
            return f'elem(pair({e(t)}, {e("string")}), 1)'
        if f == 'try':
            return f'(try do\n      {e(t)}\n    rescue\n      _ -> {e(t)}\n    end)'
        if f == 'arith':
            return f'({e("integer")} {r.choice(["+", "-", "*"])} {e("integer")})' if r.random() < .7 else f'{r.choice(["div", "rem"])}({e("integer")}, {e("integer")})'
        if f == 'bits':
            return f'({e("integer")} {r.choice(["&&&", "|||", "^^^"])} {e("integer")})'
        if f == 'farith':
            return f'({e("float")} {r.choice(["+", "-", "*", "/"])} {e("float")})'
        if f == 'area':
            return f'area({e("Shape")})'
        if f == 'fact':
            return f'fact({r.choice(["0", "3", "5", "20"])})'
        if f == 'twice':
            return f'twice({e("integer")})' if r.random() < .5 else f'twice({e("integer")}, {e("integer")})'
        if f == 'field':
            return f'({e("P")}).x' if False else f'apply_to({e("P")}, fn {v} -> {v}.x end)'
        if f == 'reduce':
            return f'Enum.reduce({e("list[integer]")}, {e("integer")}, fn {v}, {w} -> {e("integer", {**scope, v: "integer", w: "integer"})} end)'
        if f == 'compare':
            a = self.type(1)
            return f'({e(a)} {r.choice(["==", "!="])} {e(a)})' if r.random() < .6 else f'({e("integer")} {r.choice(["<", ">", "<=", ">="])} {e("integer")})'
        if f == 'logic':
            return f'({e("boolean")} {r.choice(["and", "or"])} {e("boolean")})' if r.random() < .7 else f'(not {e("boolean")})'
        if f == 'in':
            a = r.choice(['integer', 'string', 'atom'])
            return f'({e(a)} in {e("list[" + a + "]")})'
        if f == 'match':
            return f'({e("string")} =~ ~r/[a-c]/)'
        if f == 'concat':
            return f'({e("string")} <> {e("string")})'
        if f == 'interpolate':
            return f'"<#{{{e(r.choice(["integer", "string", "float", "boolean", "atom"]))}}}>"' if depth < 2 else f'("<" <> "#{{{self.literal(r.choice(["integer", "float", "boolean"]), 0)}}}" <> {e("string")})'
        if f == 'inspect':
            return f'inspect({e(self.type(2))})'
        if f == 'heredoc':
            return '~s(a "b" #{' + self.literal('integer', 0) + '})'
        if f == 'for':
            a = r.choice(SCALARS)
            return f'for {v} <- {e("list[" + a + "]")}, do: {e(t[5:-1], {**scope, v: a})}' if r.random() < .0 else f'(for {v} <- {e("list[" + a + "]")} do {e(t[5:-1], {**scope, v: a})} end)'
        if f == 'forfilter':
            return f'(for {v} <- {e("list[integer]")}, {v} > {self.literal("integer", 0)}, {w} <- [1, 2] do {e(t[5:-1], {**scope, v: "integer", w: "integer"})} end)'
        if f == 'append':
            return f'({e(t)} ++ {e(t)})'
        if f == 'minus':
            return f'({e(t)} -- {e(t)})'
        if f == 'cons':
            return f'[{e(t[5:-1])} | {e(t)}]'
        if f == 'update':
            return f'apply_to({e("P")}, fn {v} -> %P{{{v} | x: {e("integer", {**scope, v: "P"})}}} end)'
        raise AssertionError(f)

    def case(self):
        """The text of a body that gives a string, and what it reads as."""
        while True:
            self.count = 0
            t = self.type(2)
            r = self.r
            try:
                lines, scope = [], {}
                for _ in range(r.choice([0, 0, 1, 2])):
                    n, ty = self.name(), self.type(1)
                    lines.append(f'{n}: {ty} = {self.expr(ty, 2, scope)}' if r.random() < .5 else f'{n} = {self.expr(ty, 2, scope)}')
                    scope[n] = ty
                lines.append(f'inspect({self.expr(t, r.choice([1, 2, 2, 3]), scope)})')
            except KeyError:
                continue
            if sum(map(len, lines)) < 700:
                return lines


# What alchem's failures say where a value leaves its integer's 64 bits (the
# calendar's counts of days and of time among them), or a text or a list
# the size the runtime makes: Elixir's integer grows there, and its text and
# list as far as memory goes (docs/elixir-parity.md).
RANGE_FAILURES = ('integer overflow: an integer is 64 bits; give the value the type BigInt', 'float out of integer range', 'duplicate needs a nonnegative count and a result under 1 GiB', 'duplicate needs a count between 0 and 67108864', 'padding needs a result under 4 GiB')
# What nil fails with where Elixir keeps it as a value and the type here
# holds none (Map.put(map, key, nil) into a map of plain values, [h | nil],
# list ++ nil): the documented difference of docs/elixir-parity.md, as the
# checker gives it (tools/alchem-typing.alc, nil_kept).
NIL_KEPT = "nil where a value is taken: Elixir's result for nil here has no plain type"
KNOWN_FAILURES = RANGE_FAILURES + (NIL_KEPT,)
# For range_failed: a rescue of a case hands what it rescued to this, which
# fails again with a failure of the 64-bit range, or of a nil kept, and
# lets any other be.
PROBE = '  def ranged__(m: string): tuple[] do\n    if m in [' + ', '.join(json.dumps(m) for m in KNOWN_FAILURES) + '] do raise(m) end\n    {}\n  end\n'
RESCUE_ANY = re.compile(r'\brescue(\s+)_\s*->')


def program(cases, kinds=False, probed=False):
    """The program of [(number, lines)], and for each line the case it is of.
    probed: with each rescue of a case letting a failure of the 64-bit
    range through (range_failed)."""
    if probed:
        cases = [(number, [RESCUE_ANY.sub(r'rescue\1e__ ->\1ranged__(Exception.message(e__))\1', line) for line in lines]) for number, lines in cases]
    out = ['defmodule Cases do'] + (PRELUDE + (PROBE if probed else '')).split('\n')
    of = {}
    for number, lines in cases:
        first = len(out)
        out += [f'  def c{number}(): string do'] + ['    ' + part for line in lines for part in line.split('\n')] + ['  end', '']
        for i in range(first, len(out)):
            of[i + 1] = number
    failure = '"failed: " <> ' + ('inspect(e.__struct__) <> ": " <> ' if kinds else '') + 'Exception.message(e)'
    out += ['  def shown(n: integer, f: fn[string]): tuple[] do', '    text = try do', '      f()', '    rescue', '      e -> ' + failure, '    end', '    IO.puts("#{n} " <> inspect(text))', '    {}', '  end', '', '  def main() do']
    out += [f'    shown({number}, fn -> c{number}() end)' for number, _ in cases]
    out += ['    IO.puts("end")', '  end', 'end', '']
    return '\n'.join(out), of


def answers(text):
    return dict(line.split(' ', 1) for line in text.split('\n') if re.match(r'\d+ ', line))


def command(tool, verb, text, *more, timeout=300):
    with tempfile.TemporaryDirectory(prefix='alchem-programs-') as top:
        path = Path(top).resolve() / 'm.alc'
        path.write_text(text)
        try:
            run = subprocess.run([str(tool), verb, *more, str(path)], capture_output=True, text=True, errors='replace', timeout=timeout, cwd=top)
        except subprocess.TimeoutExpired:
            return 124, '', 'timed out'
        return run.returncode, run.stdout, (run.stdout + run.stderr).replace(str(path), 'm.alc')


def taken(pinned, cases, refused=None, kinds=False):
    """The cases the pinned compiler takes, and what it prints for each. Those
    its check refuses are added to refused, when given. A refusal that names
    no line of a case (one without a place, or at a line of no case) is
    found by halves, as a case that ends the program is: the one case it is
    of is refused, and the others of its hundred are kept. They were all
    left out before, a hundred at a time, which is what moved the share of
    cases that are programs from seed to seed."""
    cases = list(cases)
    for _ in range(4 * len(cases)):
        text, of = program(cases, kinds)
        status, _, said = command(pinned, 'check', text)
        if status == 0:
            break
        m = re.search(r'm\.alc:(\d+):', said)
        number = of.get(int(m.group(1))) if m else None
        if number is None:
            if len(cases) == 1:
                if refused is not None:
                    refused.extend(cases)
                return [], {}
            half = len(cases) // 2
            (a, x), (b, y) = taken(pinned, cases[:half], refused, kinds), taken(pinned, cases[half:], refused, kinds)
            return a + b, {**x, **y}
        if refused is not None:
            refused.extend(c for c in cases if c[0] == number)
        cases = [c for c in cases if c[0] != number]
    if not cases:
        return [], {}
    status, out, said = command(pinned, 'run', program(cases, kinds)[0])
    if status == 0 and out.endswith('end\n'):
        # A case that makes a text of megabytes is about memory.
        # One that ends in a panic of the pinned runtime is a fault of it.
        given = {n: text for n, text in answers(out).items() if len(text) < 4000 and 'panic: runtime error' not in text}
        return [c for c in cases if str(c[0]) in given], given
    if len(cases) == 1:
        return [], {}
    # A case ends the program, or Go refuses what the check took.
    half = len(cases) // 2
    (a, x), (b, y) = taken(pinned, cases[:half], refused, kinds), taken(pinned, cases[half:], refused, kinds)
    return a + b, {**x, **y}


def differing(alchem, cases, wanted):
    """[(number, lines, wanted, what alchem gives)]."""
    status, out, said = command(alchem, 'run', program(cases)[0])
    got = answers(out)
    if status == 0 and all(got.get(str(n)) == wanted.get(str(n)) for n, _ in cases):
        return []
    if len(cases) == 1:
        n, lines = cases[0]
        return [(n, lines, wanted.get(str(n)), got.get(str(n)) if status == 0 else f'status {status}: {said.strip()[:300]}')]
    if status == 0:
        return [(n, lines, wanted.get(str(n)), got.get(str(n))) for n, lines in cases if got.get(str(n)) != wanted.get(str(n))]
    half = len(cases) // 2
    found = differing(alchem, cases[:half], wanted) + differing(alchem, cases[half:], wanted)
    # A program that fails as a whole while each half of it passes (one that
    # is at a limit, or fails now and then) is no pass: it is reported as it
    # is, by its first case.
    return found or [(cases[0][0], [f'the {len(cases)} cases from {cases[0][0]} to {cases[-1][0]} as one program'], 'status 0', f'status {status}: {said.strip()[-300:]}')]


def refusal(alchem, pinned, case):
    """(number, lines, what pinned says, what alchem says) for a case the
    pinned check refuses, checked alone, when alchem says otherwise; None
    when it says the same, or the pinned check takes the case alone."""
    text = program([case])[0]
    wanted = command(pinned, 'check', text)
    if wanted[0] == 0:
        return None
    got = command(alchem, 'check', text)
    if (got[0], got[2]) == (wanted[0], wanted[2]):
        return None
    return case[0], case[1], f'status {wanted[0]}: {wanted[2].strip()[:300]}', f'status {got[0]}: {got[2].strip()[:300]}'


# The share of the cases made that must be programs. Six in ten are, seed
# after seed, now that a refusal without a place costs one case and not its
# hundred; a generator that has stopped making programs, or a command that
# has stopped taking them, gives next to none. The bound stands well under
# what a seed gives, so that it tells the two apart and no seed trips it.
ENOUGH = 3


def enough(programs, count, who):
    """Ends the run where too few of the count cases made are programs."""
    if programs * ENOUGH < count:
        raise SystemExit(f'{programs} of {count} cases are programs, fewer than one in {ENOUGH}: the generator or {who} is at fault')


def taken_examples():
    """taken with a command that stands for the compiler: its check refuses
    the text POISON without naming a line, and a line that holds REFUSED by
    that line; its run answers each case with its number."""
    tool = ('#!/usr/bin/env python3\nimport re, sys\ntext = open(sys.argv[-1]).read()\nlines = text.split("\\n")\n'
            'if "POISON" in text:\n    print("E_COMPILE: invalid or unsupported program"); sys.exit(1)\n'
            'named = [i + 1 for i, line in enumerate(lines) if "REFUSED" in line]\n'
            'if named:\n    print(f"{sys.argv[-1]}:{named[0]}:5: refused"); sys.exit(1)\n'
            'if sys.argv[1] == "run":\n    print("\\n".join(f"{n} \\"c{n}\\"" for n in re.findall(r"shown\\((\\d+), fn", text)) + "\\nend")\n')
    with tempfile.TemporaryDirectory(prefix='alchem-programs-tool-') as top:
        path = Path(top) / 'tool'
        path.write_text(tool)
        path.chmod(0o700)
        cases = [(n, ['"POISON"' if n in (3, 90) else '"REFUSED"' if n == 50 else f'"{n}"']) for n in range(100)]
        refused = []
        kept, answered = taken(path, cases, refused)
        # The two cases without a place and the one with a line are refused,
        # each alone; the other 97 are kept and answered.
        assert sorted(c[0] for c in refused) == [3, 50, 90], sorted(c[0] for c in refused)
        assert [c[0] for c in kept] == [n for n in range(100) if n not in (3, 50, 90)], len(kept)
        assert answered == {str(n): f'"c{n}"' for n, _ in kept}
        assert taken(path, [(1, ['"POISON"'])]) == ([], {})
    # The bound: what the seeds give passes, a generator that makes next to
    # nothing does not, and the share that tripped the old bound of a half
    # (1,498 of 3,000) passes.
    for programs in (3000, 1803, 1498, 1000):
        enough(programs, 3000, 'alchem')
    for programs in (999, 100, 0):
        try:
            enough(programs, 3000, 'alchem')
        except SystemExit as stopped:
            assert 'fewer than one in 3' in str(stopped)
        else:
            raise AssertionError(programs)


def batches(pinned, count, seed, refused=None, kept=False):
    functions = library(None if kept else pinned, elixir=kept)
    def one(k):
        make = Make(f'{seed}/{k}', functions)
        return taken(pinned, [(k * BATCH + i, make.case()) for i in range(BATCH)], refused, kinds=kept)
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        return list(pool.map(one, range((count + BATCH - 1) // BATCH)))


def failure_kind(answer):
    """Search failures carry the exception name before the message."""
    match = re.match(r'"failed: ([A-Za-z0-9_.]+): ', answer or '')
    return match[1] if match else None


def range_failed(alchem, differ):
    """The numbers of the cases of differ, each (number, lines, ...), in
    whose run alchem raised a failure of the 64-bit range (RANGE_FAILURES):
    each case is run alone, as the program of the search but that a rescue
    of the case raises such a failure again, so that it ends the case
    wherever it was raised: where it ended the case before, where a rescue
    took it and gave another value, and where it came before the failure
    Elixir reports. A case that is no program so, or ends otherwise, is not
    among them."""
    wanted = {json.dumps(f'failed: RuntimeError: {m}') for m in KNOWN_FAILURES}
    def one(d):
        status, out, _ = command(alchem, 'run', program([(d[0], d[1])], kinds=True, probed=True)[0])
        return status == 0 and out.endswith('end\n') and answers(out).get(str(d[0])) in wanted
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        return {d[0] for d, found in zip(differ, pool.map(one, differ)) if found}


def sorted_differences(differ, recorder=None, alchem=None):
    """(the cases that give another value, those shown and no failure of
    the run) of differ, each (number, lines, Elixir's answer, alchem's).
    Where both fail and only what they say differs, the case is a message
    to mend, not a value. Where alchem fails with integer overflow, an
    integer past 64 bits was made, which Elixir's integer holds and alchem
    fails on: the documented difference integer-64-bit, whether or not the
    program prints it (an overflow is never another value). So is a case
    whose answer in Elixir holds an integer past 64 bits, which alchem never
    makes: what it gives instead is what the overflow led to, as a try's
    rescue that gives another value where Enum.sum or Enum.product went
    past 64 bits. With alchem, the command, the cause is looked for and
    not read from the answers: a case in whose run alchem raised a failure
    of the 64-bit range (range_failed) is that difference, whatever the
    two answers are; one in whose run it raised none is not, and stays
    another value unless its answers alone say otherwise."""
    said = [d for d in differ if failure_kind(d[2]) and failure_kind(d[2]) == failure_kind(d[3])]
    said += [d for d in differ if d not in said and (d[3] == '"failed: RuntimeError: integer overflow: an integer is 64 bits; give the value the type BigInt"' or (not failure_kind(d[2]) and past_64_bits(d[2])))]
    # (And a nil Elixir keeps as a value where the type here holds none:
    # the documented difference, whatever Elixir gives.)
    said += [d for d in differ if d not in said and d[3] == json.dumps(f'failed: RuntimeError: {NIL_KEPT}')]
    if recorder:
        candidates = [(n, lines) for n, lines, _, _ in differ if n not in {d[0] for d in said}
                      and re.search(r'Enum\.(?:sum|product)\b', '\n'.join(lines))]
        replay = recorder.elixir_answers(candidates, replay=True, kinds=True)
        said += [d for d in differ if d not in said and replay.get(str(d[0])) == ('gave', d[3])]
    if alchem:
        ranged = range_failed(alchem, [d for d in differ if d not in said])
        said += [d for d in differ if d not in said and d[0] in ranged]
    return [d for d in differ if d not in said], said


def past_64_bits(answer):
    """Whether an answer holds an integer past 64 bits (not one within a
    name or a float's digits)."""
    return any(not -2 ** 63 <= int(n) <= 2 ** 63 - 1 for n in re.findall(r'(?<![\w.])-?\d+(?![\w.])', str(answer or '')))


def sorted_examples(recorder, alchem=None):
    kind = (12, [], '"failed: ArgumentError: same"', '"failed: RuntimeError: same"')
    zone = (13, [], '"failed: ArgumentError: cannot build datetime"', '"failed: RuntimeError: unknown time zone"')
    assert sorted_differences([kind, zone]) == ([kind, zone], [])
    told = (1, [], '"failed: MatchError: no match"', '"failed: MatchError: no match of right hand side"')
    grown = (2, [], '"18446744073709551616"', '"failed: RuntimeError: integer overflow: an integer is 64 bits; give the value the type BigInt"')
    unprinted = (3, [], '"ok"', '"failed: RuntimeError: integer overflow: an integer is 64 bits; give the value the type BigInt"')
    value = (4, [], '"true"', '"false"')
    rescued = (5, ['(try do', '  Enum.sum([9223372036854775807, 9223372036854775807])', 'rescue', '  _ -> 0', 'end)'], '"18446744073709551614"', '"0"')
    held = (6, [], '"{-9223372036854775809, :a}"', '"{0, :a}"')
    edge = (7, [], '"9223372036854775807"', '"-9223372036854775808"')
    floated = (8, [], '"1.8446744073709552e19"', '"0.0"')
    assert sorted_differences([told, grown, unprinted, value, rescued, held, edge, floated]) == ([value, edge, floated], [told, grown, unprinted, rescued, held])
    kept = (14, ['inspect(Map.put(%{"a" => 1}, "b", Enum.at([1], 5)))'], '"%{\\"a\\" => 1, \\"b\\" => nil}"', json.dumps(f'failed: RuntimeError: {NIL_KEPT}'))
    assert sorted_differences([kept, value]) == ([value], [kept])
    hidden = (9, ['inspect(try do rem(Enum.sum([9223372036854775807, 1]), 7) rescue _ -> 0 end)'], '"1"', '"0"')
    wrong = (10, hidden[1], '"1"', '"2"')
    safe = (11, ['inspect(try do rem(Enum.product([3, 4]), 7) rescue _ -> 0 end)'], '"5"', '"0"')
    assert sorted_differences([hidden, wrong, safe], recorder) == ([wrong, safe], [hidden])
    if alchem:
        # A failure of the 64-bit range is found where alchem raised it. One
        # a rescue took, of which neither answer shows a thing:
        taken = (20, ['inspect((try do\n      (-7 * 9223372036854775807)\n    rescue\n      _ -> Integer.gcd(-7, 5)\n    end) > 0)'], '"false"', '"true"')
        # one inside another rescue, and written on one line:
        nested = (21, ['inspect((try do (try do rem(Integer.pow(7, 1000), 5) rescue _ -> 3 end) rescue _ -> 2 end))'], '"1"', '"3"')
        # an amount of time or of days out of range before the failure
        # Elixir reports:
        before = (22, ['inspect(NaiveDateTime.before?(NaiveDateTime.add(~N[2026-01-05 13:04:05], 9223372036854775807, :day), NaiveDateTime.from_iso8601!("x")))'],
                  '"failed: ArgumentError: cannot parse \\"x\\" as naive datetime, reason: :invalid_format"', '"failed: RuntimeError: integer overflow: an integer is 64 bits; give the value the type BigInt"')
        days = (23, ['inspect(Date.add(~D[2024-02-29], 9223372036854775807) == Date.from_iso8601!("x"))'],
                '"failed: ArgumentError: cannot parse \\"x\\" as date, reason: :invalid_format"', '"failed: RuntimeError: integer overflow: an integer is 64 bits; give the value the type BigInt"')
        # and a text, a list and a padding past what the runtime makes:
        text = (27, ['inspect(byte_size(String.duplicate("ab", 1073741824)) == String.to_integer("x"))'],
                '"failed: ArgumentError: not an integer"', '"failed: RuntimeError: duplicate needs a nonnegative count and a result under 1 GiB"')
        copies = (28, ['inspect(length(List.duplicate(1, 67108865)) == String.to_integer("x"))'],
                  '"failed: ArgumentError: not an integer"', '"failed: RuntimeError: duplicate needs a count between 0 and 67108864"')
        padded = (29, ['inspect(byte_size(String.pad_leading("a", 4294967296)) == String.to_integer("x"))'],
                  '"failed: ArgumentError: not an integer"', '"failed: RuntimeError: padding needs a result under 4 GiB"')
        # But another value where nothing left the range stays one: with a
        # rescue that took another failure, with no rescue, and where the
        # two fail differently for another reason.
        other = (24, ['inspect((try do\n      String.to_integer("x")\n    rescue\n      _ -> 7\n    end))'], '"7"', '"8"')
        small = (25, ['inspect((-7 * 3))'], '"-21"', '"21"')
        kinds = (26, ['inspect(String.to_integer("x"))'], '"failed: ArgumentError: not an integer"', '"failed: RuntimeError: not an integer"')
        # and a float past what an integer holds, made one:
        whole = (30, ['inspect(trunc(1.0e30) == String.to_integer("x"))'],
                 '"failed: ArgumentError: not an integer"', '"failed: RuntimeError: float out of integer range"')
        # and a nil kept where the type holds none, which a rescue took:
        stored = (31, ['inspect((try do\n      map_size(Map.put(%{"a" => 1}, "b", Enum.at([1], 5)))\n    rescue\n      _ -> 0\n    end))'], '"2"', '"0"')
        examples = [taken, nested, before, days, text, copies, padded, whole, stored, other, small, kinds]
        assert range_failed(alchem, examples) == {20, 21, 22, 23, 27, 28, 29, 30, 31}, range_failed(alchem, examples)
        assert sorted_differences(examples, recorder, alchem) == ([other, small, kinds], [before, days, taken, nested, text, copies, padded, whole, stored]), [d[0] for d in sorted_differences(examples, recorder, alchem)[1]]
        # Without the command the answers alone are read, as before.
        assert sorted_differences([taken, text, other]) == ([taken, text, other], [])
        # The rescues of a program are as they were unless it is probed.
        assert 'ranged__' not in program([(20, taken[1])], kinds=True)[0] and program([(20, taken[1])], kinds=True, probed=True)[0].count('ranged__(Exception.message(e__))') == 1
    # The option return annotation converts a fetch even through tap.
    tapped = 'inspect(apply_to(5, fn(v1: integer): option[integer] do (Enum.fetch([-1], v1) |> tap(fn _ -> nil end)) end))'
    plain = tapped.replace('fn(v1: integer): option[integer] do', 'fn v1 ->')
    direct = 'inspect(apply_to(0, fn(v1: integer): option[integer] do Enum.fetch([-1], v1) end))'
    answers = recorder.elixir_answers([(12, [tapped]), (13, [plain]), (14, [direct])])
    assert answers == {'12': ('gave', '"nil"'), '13': ('gave', '":error"'), '14': ('gave', '"-1"')}, answers
    # Case 586 doubles a count before List.duplicate. Exercise the same
    # path with a smaller list and heap so a broken guard is safe to test.
    limited = 'inspect(length("abc" |> List.duplicate(twice(100000))))'
    check = recorder.PRELUDE + f'\nRecorder.run(15, {json.dumps(limited)}, false, false, 100000)\nRecorder.run(16, "inspect(42)", false, false)\n'
    result = subprocess.run(['elixir', '-e', 'Code.eval_string(IO.read(:stdio, :eof))'], input=check, text=True, capture_output=True, timeout=60)
    assert result.stdout.splitlines() == ['15 refused Elixir heap limit', '16 gave "42"'], (result.stdout, result.stderr[-500:])
    make = Make('nested', {})
    assert all('option[option[' not in make.type(4) for _ in range(2000))
    # Nor through a library signature's type variable: a function of a to
    # a, asked for an option, given an option of that option.
    called = Make('nested-call', [('F.same', ['option[a]'], 'a')])
    made = [called.call('option[string]', 2, {}) for _ in range(500)]
    assert not any('some(some(' in m or 'some(none' in m for m in made), [m for m in made if 'some(some(' in m or 'some(none' in m][:3]


def against_elixir(alchem, count, seed, keep=None):
    """The --elixir search: (cases ALCHEM prints otherwise than Elixir) as
    lines on standard output; 1 where there are any."""
    spec = spec_from_file_location('record_program_cases', ROOT / 'scripts/record-program-cases.py')
    recorder = module_from_spec(spec)
    spec.loader.exec_module(recorder)
    recorder.elixir_version()
    sorted_examples(recorder, alchem)
    taken_examples()
    # Elixir has Date.add/2 and no Date.week_of_year/1, List.take/2 or
    # one-argument DateTime.from_naive!.
    probe = [('Date.add', ['Date', 'integer'], 'Date'), ('Date.week_of_year', ['Date'], 'integer'), ('List.take', ['list[a]', 'integer'], 'list[a]'), ('DateTime.from_naive!', ['NaiveDateTime'], 'DateTime'), ('String.contains?', ['string', 'string'], 'boolean')]
    assert own(probe) == {('Date.week_of_year', '1'), ('List.take', '2'), ('DateTime.from_naive!', '1')}, own(probe)
    made = batches(alchem, count, seed, kept=True)
    cases = [case for part, _ in made for case in part]
    given = {n: text for _, answers in made for n, text in answers.items()}
    parts = [cases[i:i + 64] for i in range(0, len(cases), 64)]
    with ThreadPoolExecutor(max(1, (os.cpu_count() or 4) // 2)) as pool:
        found = {n: f for part in pool.map(lambda part: recorder.elixir_answers(part, kinds=True), parts) for n, f in part.items()}
    asked = [(n, lines) for n, lines in cases if found.get(str(n), ('', ''))[0] == 'gave']
    differ = sorted([(n, lines, found[str(n)][1], given.get(str(n))) for n, lines in asked if given.get(str(n)) != found[str(n)][1]], key=lambda d: sum(map(len, d[1])))
    wrong, said = sorted_differences(differ, recorder, alchem)
    print(f'{len(cases)} of {count} cases are programs alchem takes; {len(asked)} of them are Elixir programs; {len(wrong)} give another value or exception type, and {len(said)} differ in wording or integer range')
    enough(len(cases), count, 'alchem')
    for n, lines, wanted, got in wrong + said:
        print(f'--- {n}')
        print('\n'.join(lines))
        print('  elixir:', wanted)
        print('  alchem:', got)
        if keep:
            keep.mkdir(parents=True, exist_ok=True)
            (keep / f'{seed}-{n}.alc').write_text(program([(n, lines)], kinds=True)[0])
    return 1 if wrong else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('pinned', type=Path)
    parser.add_argument('--write', nargs=2, metavar=('ALCHEM', 'COUNT'))
    parser.add_argument('--search', nargs=2, metavar=('ALCHEM', 'COUNT'))
    parser.add_argument('--elixir', type=int, metavar='COUNT')
    parser.add_argument('--seed', default='1')
    parser.add_argument('--keep', type=Path)
    args = parser.parse_args()
    pinned = args.pinned.resolve()
    if args.elixir:
        return against_elixir(pinned, args.elixir, args.seed, args.keep)
    if args.search:
        alchem, count = Path(args.search[0]).resolve(), int(args.search[1])
        refused = []
        made = batches(pinned, count, args.seed, refused)
        with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
            found = [d for part in pool.map(lambda m: differing(alchem, *m) if m[0] else [], made) for d in part]
            told = [d for d in pool.map(lambda case: refusal(alchem, pinned, case), refused) if d]
        total = sum(len(cases) for cases, _ in made)
        print(f'{total} of {count} cases are programs; {len(found)} differ')
        print(f'{len(refused)} cases are refused by the pinned check; {len(told)} of them are refused otherwise')
        found += told
        enough(total, count, 'the pinned command')
        found.sort(key=lambda d: sum(map(len, d[1])))
        for n, lines, wanted, got in found:
            print(f'--- {n}')
            print('\n'.join(lines))
            print('  pinned:', wanted)
            print('  native:', got)
            if args.keep:
                args.keep.mkdir(parents=True, exist_ok=True)
                (args.keep / f'{args.seed}-{n}.alc').write_text(program([(n, lines)])[0])
        return 1 if found else 0
    alchem, count = Path(args.write[0]).resolve(), int(args.write[1])
    made = [m for m in batches(pinned, count, args.seed) if m[0]]
    total = sum(len(cases) for cases, _ in made)
    enough(total, count, 'the pinned command')
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        found = [d for part in pool.map(lambda m: differing(alchem, *m), made) for d in part]
    wrong = [d for d in found if 'E_COMPILE' not in (d[3] or '')]
    if wrong:
        raise SystemExit(f'{len(wrong)} cases are answered otherwise than the pinned command answers them: {str(wrong[0])[:1500]}')
    CASES.write_bytes(lzma.compress(json.dumps({'programs': made, 'refused': sorted(d[0] for d in found)}).encode(), preset=9))
    print(f'wrote {CASES.name}: {total} cases in {len(made)} programs, {len(found)} of them refused')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
