#!/usr/bin/env python3
"""The nil of an option, a result and a sum type, and the calls that are no
statements or give no value (spec/alchem-failures.md), given to the compiler
alone.

harness/nil-forms-cases.json.xz holds the programs (scripts/generate-nil-forms-cases.py
chooses them from the hand-written probes of harness/nil-forms-hand.json.xz)
and for each one answer and where it is from (scripts/record-held-cases.py
nil_forms records them; Elixir is not run here). They read the value a
receive that ran out of time leaves beside false (an option, a result, a
sum type, structs and tuples of them) in every way a program can: inspect
and interpolation, == and != (also through type variables, lists, tuples,
maps and structs), case with and without a catch-all, clauses, with, for,
pattern bindings, the library's functions that take an option from a
function, JSON, sending the value on, tasks and agents. And they hold the
forms the pinned language rejected: Kernel. before what is no function of
its own, elem, put_elem and a variant of a sum type as a statement, a
pipeline that ends in one, Process.self as a statement, and a call of a
function that gives no value where a value is used.

- a program that is an Elixir program, as it is written or once its types
  are taken away, is held to the status Elixir ends with and what it prints;
  the start of an agent, a task or a registry is given to Elixir matched to
  {:ok, name} (elixir_forms.matched) and to the compiler bound as the front
  end binds it (elixir_forms.bound);
- one that is not (most name a sum type) is held to what the compiler gave
  when it was recorded, or to being refused, with why. OWN is the most there
  may be of them.

What a program writes on standard error is the compiler's own, and is held
to what it was when recorded.

A program that is Elixir's and that the compiler answers otherwise, or
refuses, is listed in harness/nil-forms-differences.tsv with its cause, one
of CAUSES, and held to what the compiler gives now; the list only gets
shorter (record-held-cases.py nil_forms --probe, and LISTED with it)."""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
# The most programs that may be listed as differing from Elixir, and the
# most that may be held to the compiler's own answer.
LISTED = 76
OWN = 688
# Why a listed program differs (as harness/written.py tells them).
CAUSES = {
    'compiler-alone': ('documented', 'the gate gives the compiler the program alone, and alchem, whose front end rewrites it first, gives what Elixir gives: a for of IO.write or Process.sleep gives [{}, {}] or [0, 0] where Elixir gives [:ok, :ok], Process.sleep(1) gives 0, and calls that give nothing are refused as statements'),
    'agent-update': ('refused', 'Agent.update(ag, f) bound to a name or inspected is a compile error with no place from the compiler alone, which the gate gives the program; alchem, whose front end makes the call a statement in a function that gives :ok, gives :ok as Elixir does where the program starts the agent as Elixir writes it, {:ok, ag} = Agent.start(fn -> 1 end) (tests/elixir/agent_update_value)'),
    'for-statement': ('refused', 'for({a, _} <- l, do: IO.puts("x")) as a statement, in brackets, is a compile error with no place in alchem too; Elixir prints'),
}


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def verify(compiler):
    recorder = load('record_held_cases', ROOT / 'scripts/record-held-cases.py')
    recorder.examples()
    print('PASS nil_forms: ' + recorder.verify('nil_forms', compiler, LISTED, OWN, CAUSES))


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
