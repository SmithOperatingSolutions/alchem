#!/usr/bin/env python3
"""Floats on ARM64 as on x86-64, which are Elixir's: each operation rounded
on its own.

Elixir's arithmetic never fuses a product with the sum it stands in: a * b
+ c is a * b rounded, then the sum rounded. Go's compiler for ARM64, which
made the pinned compiler's ARM64 programs, fused them (FMADDD and its kin,
through a name and through a function it inlined), and so did this
compiler's ARM64 code until it was made to round each, which the double
arithmetic of the library's :math needs (ErlangMath.alc: the error of a
product, a * b - p, is 0.0 where the product is rounded, as Elixir has it).

A program of FORMS, each a function of four floats parsed at run time (so
that no compiler folds them), built for ARM64 and for x86-64 by the
compiler, must print on each what the x86-64 program printed when
harness/arm64-floats.json was recorded (`--freeze`, with
build/dev/alchem-upstream at hand, makes it again but for the lines of an
infinity or a NaN, where each call is rescued and the line is
ArithmeticError as Elixir's arithmetic fails, and for the forms that take a
power, which hold what Elixir prints: glibc's pow, as Elixir's :math.pow,
spec/float-x86_64.s). ROUNDED, a program of the forms the library's double
arithmetic is made of, must print what Elixir prints for it (ELIXIR) on
both."""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import json
import os
import random
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
from run import ARM64_RUN, ROOT  # noqa: E402

TOOLS = ROOT / 'build/arm64-tools/bin'
FROZEN = Path(__file__).resolve().parent / 'arm64-floats.json'
FORMS = ['a * b + c', 'a * b - c', 'c - a * b', 'c + a * b', 'a * b * c + d', '(a + b) * c + d', 'a / b + c', 'a * b',
         'a + b + c', 'a * b - c * d', 'a * a - b * b', 'sq(a) + b', 'b - sq(a)', 'mul(a, b) + c', 'c - mul(a, b)',
         '(a * b) + c', '-(a * b) + c', '-(a * b) - c', 'c + (a * b) * d', 'big(a, b) + c', 'scaled(a) - c',
         'VARt = a * b\n    t + c', 'VARt = a * b\n    c - t', 'VARt = mul(a, b)\n    t + c', 'VARt = a * b\n    u = t + d\n    u + c',
         # Constants through names, which Go's compiler folds (and then fuses nothing).
         'VARk = 2.5\n    t = k * 3.0\n    t + a', 'VARk = 2.5\n    t = k * a\n    t + c', 'VARk = 1.0e308\n    u = k * 10.0\n    u - u + a',
         'VARk = -(0.5 * 3.0)\n    k * b + c',
         'Float.pow(abs(a), b / 10.0)', 'Float.pow(a, 3.0)', 'Float.round(a, 3)', 'Float.floor(a * 100.0) / 100.0',
         'Float.round(a * b + c, 5)', 'Float.ceil(a, 2)', 'a ** b', 'abs(a) ** (b / 7.0)',
         'Float.pow(1.0 + abs(a) / 1000.0, abs(b) * 100.0)']
HELPERS = ['  def p(s: string): float do', '    case Float.parse(s) do', '      ok(x) -> x', '      error(_) -> 0.0', '    end', '  end',
           '  def abs(x: float): float do if x < 0.0 do 0.0 - x else x end end',
           '  def sq(x: float): float do x * x end',
           '  def mul(x: float, y: float): float do x * y end',
           # Inlined by Go and a product at its top: (x+y)*(x-y)*0.5.
           '  def big(x: float, y: float): float do (x + y) * (x - y) * 0.5 end',
           '  def scaled(x: float): float do 2.5e-3 * x end']


# The forms of ErlangMath's double arithmetic, with what Elixir 1.20.5
# prints for them: the error of a product (0.0 where each product is
# rounded), Dekker's split, a product beside a sum written out, and one
# through names.
ROUNDED = '''defmodule M do
  def p(s: string): float do
    case Float.parse(s) do
      ok(x) -> x
      error(_) -> 0.0
    end
  end
  def err(a: float, b: float): float do
    q = a * b
    a * b - q
  end
  def split(a: float): float do
    c = 134217729.0 * a
    c - (c - a)
  end
  def main() do
    a = p("0.1")
    b = p("0.7")
    c = p("-0.07")
    IO.inspect(err(a, b))
    IO.inspect(err(p("1.0000000000000002"), p("0.9999999999999998")))
    IO.inspect(split(p("0.3333333333333333")))
    IO.inspect(a * b + c)
    IO.inspect(c - a * b)
  end
end
'''
ELIXIR = '0.0\n0.0\n0.3333333358168602\n-1.3877787807814457e-17\n-0.14\n'


def program(seed=1, count=500):
    rng = random.Random(seed)

    def value():
        k = rng.random()
        if k < .3:
            x = rng.uniform(-10, 10)
        elif k < .6:
            x = rng.uniform(-1, 1) * 10 ** rng.randrange(-20, 20)
        elif k < .8:
            x = rng.uniform(0, 3)
        else:
            x = float(rng.randrange(-100, 100)) / rng.choice([1, 3, 7, 10, 1000])
        return '%.17e' % x
    lines = ['defmodule M do', *HELPERS]
    body = []
    for i in range(count):
        form = rng.choice(FORMS)
        a, b, c, d = value(), value(), value(), value()
        if form.startswith('VAR'):
            lines.append(f'  def f{i}(a: float, b: float, c: float, d: float): float do\n    {form[3:]}\n  end')
        else:
            lines.append(f'  def f{i}(a: float, b: float, c: float, d: float): float do {form} end')
        # A result too large for a float, or none (a NaN), fails as Elixir's
        # arithmetic does, which each call rescues.
        body.append(f'    try do\n      IO.puts(inspect(f{i}(p("{a}"), p("{b}"), p("{c}"), p("{d}"))))\n    rescue\n      _ -> IO.puts("ArithmeticError")\n    end')
    return '\n'.join(lines + ['  def main() do'] + body + ['  end', 'end', ''])


def ran(command, cwd):
    done = subprocess.run(command, capture_output=True, cwd=cwd, timeout=300, stdin=subprocess.DEVNULL)
    return [done.returncode, done.stdout.decode(), done.stderr.decode()]


def freeze():
    source = program()
    env = dict(os.environ, GOTOOLCHAIN='local', GOPROXY='off', GOFLAGS='-mod=mod')
    upstream = ROOT / 'build/dev/alchem-upstream'
    with tempfile.TemporaryDirectory(prefix='alchem-arm64-floats-') as d:
        root = Path(d)
        (root / 'p.alc').write_text(source)
        frozen = {}
        subprocess.run([str(upstream), 'build', '-o', str(root / 'amd64'), str(root / 'p.alc')], check=True, env=env, timeout=600)
        frozen['amd64'] = ran([str(root / 'amd64')], root)
        FROZEN.write_text(json.dumps(frozen, indent=0) + '\n')
    print(f'froze {FROZEN}')


def verify(compiler):
    frozen = json.loads(FROZEN.read_text())
    source = program().encode()
    spec = spec_from_file_location('build_arm64', ROOT / 'scripts/build-arm64.py')
    build = module_from_spec(spec)
    spec.loader.exec_module(build)
    with tempfile.TemporaryDirectory(prefix='alchem-arm64-floats-') as d:
        root = Path(d)
        arm = root / 'alchem-compiler-arm64'
        build.build(compiler, arm)
        for name, made_by, run in (('amd64', compiler, []), ('arm64', arm, ARM64_RUN)):
            made = subprocess.run([str(made_by)], input=source, capture_output=True, env={'PATH': ''}, timeout=300)
            assert made.returncode == 0, (name, made.returncode, made.stderr[:300])
            (root / name).write_bytes(made.stdout)
            (root / name).chmod(0o700)
            got = ran(run + [str(root / name)], root)
            want = frozen['amd64']
            lines = [(i, w, g) for i, (w, g) in enumerate(zip(want[1].split('\n'), got[1].split('\n'))) if w != g]
            assert got == want, (name, got[0], want[0], len(lines), lines[:5], got[2][:300])
            made = subprocess.run([str(made_by)], input=ROUNDED.encode(), capture_output=True, env={'PATH': ''}, timeout=300)
            assert made.returncode == 0, (name, 'rounded', made.returncode, made.stderr[:300])
            (root / 'rounded').write_bytes(made.stdout)
            (root / 'rounded').chmod(0o700)
            got = ran(run + [str(root / 'rounded')], root)
            assert got == [0, ELIXIR, ''], (name, 'rounded', got)
    print(f'PASS arm64_floats: {len(frozen["amd64"][1].splitlines())} float results of {len(FORMS)} forms, each operation rounded on its own,'
          ' the same on ARM64 as on x86-64 (powers as Elixir prints them), and the forms of the library\'s double arithmetic as Elixir prints them')


if __name__ == '__main__':
    if sys.argv[1:] == ['--freeze']:
        freeze()
    else:
        verify(Path(sys.argv[1]).resolve())
