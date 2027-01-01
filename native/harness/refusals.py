#!/usr/bin/env python3
"""What `alchem check` says of every program the gates know is refused.

The programs are those of REJECTS in the files of harness/, and LOOSE. What the pinned
command says of each, its file, line, column and reason, is in
harness/refusals.json.xz by the program's SHA-256, and alchem says the same,
word for word. A program the pinned check accepts and the compiler refuses
(UNSAID: the pinned command then fails to build it and names no place) is
said with the place of the function at least, and so is one that calls a
function whose result follows Elixir where the pinned one's did not
(elixir_forms.started), which the pinned reason may no longer fit; one the
pinned command refused for an integer met by a float is taken, as Elixir's
arithmetic takes it, and so is one that compares values of different types
with == or !=, as Elixir does (of two lists, maps or sets of types of
their own, equal where both are empty, it is refused at the comparison,
with what to write), and one whose arms give plain values of
several types, one with a ~c that interpolates or a ~W, one that reads
the value of a call that gives nothing, which is Elixir's :ok, one that
binds an if or case whose branch ends in IO.puts (Elixir's :ok) or an if
without an else (Elixir's nil where it is not run), one that
calls tuple_size, a string with an escape Elixir reads as its
character or with a line break, and an if, !, && or || of a value that
is not a boolean, which Elixir takes as true unless nil or false, and an
and, or or not of one, which Elixir raises for unless it is an atom that
is true or false; one whose
length is of no list is refused where it was, as Elixir's length takes a
list alone; one that gives a range, a set, a stream or a map where a list
is asked says too that Enum.to_list makes the list; one that indexes a
list or a tuple with [ ] is refused there, as Elixir's Access indexes
neither; one that
binds a name with = among the clauses of a with, ends a for's or a
function's body in an assignment, or puts a list of code points into a
string is taken, as Elixir takes it; one that
sorts or takes the least or greatest of numbers among nils is taken, as
Elixir orders every number before nil; one with a regular expression whose
group has a name Elixir refuses (one given twice, one that starts with a
digit) is refused at that pattern; one that asks Process.whereis for a
process and does not say what it takes is taken. Nothing is refused with
the one message alone.

    refusals.py --record PINNED   write refusals.json.xz from the pinned command line
"""
from concurrent.futures import ThreadPoolExecutor
import hashlib
from importlib import import_module
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
from elixir_forms import started

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/refusals.json.xz'
# How many the pinned check accepts: constants whose arithmetic overflows.
UNSAID = 6


def programs():
    """{the SHA-256 of a refused program: its text}."""
    sys.path.insert(0, str(ROOT / 'harness'))
    found = {}
    for path in sorted((ROOT / 'harness').glob('*.py')):
        if path.stem == 'refusals' or not re.search(r'^REJECTS ?=', path.read_text(), re.M):
            continue
        for item in import_module(path.stem).REJECTS:
            text = item if isinstance(item, str) else item[0] if isinstance(item, (tuple, list)) and item and isinstance(item[0], str) else ''
            if 'defmodule' in text:
                found[hashlib.sha256(text.encode('utf8', 'surrogateescape')).hexdigest()] = text
    for text in LOOSE:
        found[hashlib.sha256(text.encode()).hexdigest()] = text
    return found


# Programs the compiler would take and the pinned check refuses: alchem asks
# the front end first.
FUNCTIONS = ['if true do fn b -> true end else fn c -> false end', 'Map.fetch!(%{1 => fn b -> true end}, 1)', 'Enum.fetch!([fn b -> true end], 0)',
             'try do\n      fn b -> true end\n    rescue\n      _ -> fn c -> false end\n    end', 'case 1 do\n      1 -> fn b -> true end\n      _ -> fn c -> false end\n    end']
PLACES = ['f: fn[integer, boolean] = %s\n    IO.inspect(f(1))', 'IO.inspect(Enum.map([1], %s))', 'IO.inspect(then(1, %s))', 'IO.inspect(tap(1, %s))',
          'IO.inspect(Enum.sort_by([1], %s))', 'IO.inspect(Enum.any?([1], %s))', 'IO.inspect(MapSet.filter(MapSet.new([1]), %s))']
LOOSE = ['defmodule M do\n  def main() do\n    ' + place % ('(' + function + ')' if ' do' in function[:8] else function) + '\n  end\nend\n' for function in FUNCTIONS for place in PLACES]


def says(command, text, pinned=False):
    """What `command check m.alc` says, the directory left out; '' when it accepts it."""
    with tempfile.TemporaryDirectory(prefix='alchem-refusals-') as top:
        path = Path(top).resolve() / 'm.alc'
        path.write_bytes(text.encode('utf8', 'surrogateescape'))
        env = dict(os.environ) if pinned else {'PATH': '/usr/bin:/bin', 'HOME': top}
        done = subprocess.run([str(command), 'check', str(path)], capture_output=True, env=env, timeout=600)
        return '' if done.returncode == 0 else (done.stdout + done.stderr).decode('utf8', 'replace').strip().replace(str(path), 'm.alc')


def all_of(command, texts, pinned=False):
    with ThreadPoolExecutor(4) as pool:
        return dict(zip(texts, pool.map(lambda text: says(command, text, pinned), texts.values())))


def record(pinned):
    held = all_of(pinned, programs(), True)
    CASES.write_bytes(lzma.compress(json.dumps(held, sort_keys=True).encode(), preset=9))
    print(f'wrote {CASES.name}: {len(held)} programs, {sum(1 for said in held.values() if not said)} the pinned check accepts')


def verify(compiler):
    texts = programs()
    held = json.loads(lzma.decompress(CASES.read_bytes()))
    assert set(held) == set(texts), 'harness/refusals.json.xz is not of these programs: run harness/refusals.py --record'
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-refusals-') as top:
        alchem = Path(top) / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        seen = all_of(alchem, texts)
        # In these three programs one callback supplies the input type
        # of the next. Check the results as well as acceptance.
        composed = {
            'b64be2b0': '6\n',
            '64c35173': 'say 1\nsay 2\n3\n{~c"\\r\\n", 13, 10}\n"31"\n["ccc", "bb", "a"]\n[{1, "a"}, {2, "b"}]\n"a"\n"bb"\n["11", "12"]\n[3, 3]\n2\n1\n',
            'b2891012': 'true\nfalse\n"2!"\n["bb", "a"]\n["ccc", "bb", "a"]\n"a"\n6\n',
            # A reference to a function written for any type, given
            # to Enum.map: of the type the list's elements are.
            '35d81872': '[1, 2]\n',
        }
        accepted = {k for k in texts if k[:8] in composed}
        assert len(accepted) == len(composed)
        for key in accepted:
            (Path(top) / 'composed.alc').write_text(texts[key])
            result = subprocess.run([str(alchem), 'run', 'composed.alc'], cwd=top, capture_output=True, text=True, timeout=60)
            assert (result.returncode, result.stdout) == (0, composed[key[:8]]), result
    unsaid = departed = 0
    loose = {hashlib.sha256(text.encode()).hexdigest() for text in LOOSE}
    for key, text in texts.items():
        if held[key] and re.search(r': \S+ returns no value$', held[key]) and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])):
            # A call of no value whose value is read, Elixir's :ok: taken,
            # or refused for what follows.
            departed += 1
        elif held[key] and re.search(r': (every branch of an if or case used as a value must end in a value|an if used as a value needs an else)$', held[key]) and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])):
            # An if or case bound to a name whose branch ends in IO.puts,
            # Elixir's :ok, or an if without an else, Elixir's nil where it
            # is not run: taken, or refused for what follows.
            departed += 1
        elif held[key] and seen[key] == '' and re.search(r': Enum\.(sort|min|max|min_max) needs values with an order .*, which option\[(integer|float)\] does not have$', held[key]):
            # Numbers among nils, ordered: taken, as Elixir orders every
            # number before nil (Kernel._nil_min and the like).
            departed += 1
        elif key in accepted and ('cannot infer the type of parameter 1' in held[key] or held[key].endswith(' needs an expected function type')):
            assert seen[key] == '', (text, seen[key])
            departed += 1
        elif held[key].endswith(': ordering requires integers, floats, strings or atoms'):
            # Lists, tuples and booleans now have operators. An unordered
            # operand is still refused at the same operator, naming its type.
            place = held[key].split(': ordering requires')[0]
            assert seen[key].startswith(place + ': ordering requires values with an order, found '), (text, seen[key])
            departed += 1
        elif held[key] and seen[key] == '' and key in loose and held[key].endswith(', or pass it where a function type is expected'):
            # A case or a try whose ways out are functions of no written
            # types, given where a function is taken: each is typed by what
            # it is given there.
            departed += 1
        elif held[key] and seen[key] == '' and held[key].endswith(': cannot infer the result type of Process.whereis here; annotate the binding it is assigned to'):
            # The process of a name, whatever it takes, as Elixir's: a pid.
            departed += 1
        elif key in loose:
            # Some of these are programs.
            assert seen[key] == held[key], (text, seen[key], held[key])
        elif held[key] and seen[key] == '' and re.search(r': expected (integer, found float|float, found integer)$', held[key]):
            # An integer with a float, which Elixir's arithmetic takes.
            departed += 1
        elif held[key] and held[key].endswith(': cannot infer the parameter types of this function here; write fn(name: type): type do ... end, or pass it where a function type is expected') and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])):
            # A fn standing alone, typed by its body or its patterns, as
            # Elixir takes it: taken, or refused for what follows.
            departed += 1
        elif held[key] and held[key].endswith(': unsupported syntax: expected EOF "", found identifier "defmodule"') and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])):
            # Several modules in one file, as Elixir's: taken, or refused for
            # what follows.
            departed += 1
        elif held[key] and re.search(r': (immutable binding "[^"]*" already defined|[a-z_]+ is reserved for a builtin and cannot name a (binding|parameter)|(closure )?parameter [a-z_]* ?shadows an existing binding(: [a-z_]+)?|unsupported syntax: expected operator "<-", found : ":"|no else arm of this with handles a .*|unsupported syntax: (parameter \d+ of \S+|\S+) needs a (return )?type in one clause|\S+ returns void, which is not a valid type|IO\.puts/1 is undefined; IO\.puts takes 2 arguments)$', held[key]) and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])):
            # Elixir's rebinding, x = x + 1, a parameter or an arm that names
            # a variable bound outside (an else arm of a with among them), a
            # variable named map or length, and with ..., do: value: taken,
            # or refused for what follows.
            departed += 1
        elif held[key] and seen[key] == '' and re.search(r': expected [a-z_\[\], ]+, found [a-z_\[\], ]+$', held[key]) and re.search(r'[=!]= ', text):
            # == or != of values of different types, which Elixir takes:
            # false, or true.
            departed += 1
        elif held[key] and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])) and re.search(r': expected (string|integer|float|boolean|atom), found (string|integer|float|boolean|atom)$', held[key]):
            # An if, case, with or try whose arms give plain values of
            # several types, which Elixir takes: one of them, or the text
            # refused for what follows.
            departed += 1
        elif held[key] and held[key].endswith(': expected binding or function call') and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])):
            # A block that ends in a value nothing takes, as Elixir's may:
            # taken, or refused for what follows.
            departed += 1
        elif held[key] and (re.search(r': empty (list|map) requires an expected (list|map) type$', held[key]) or ': the empty reduce: value needs a type' in held[key]) and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])):
            # [] or %{} nothing types (a for's reduce: too), which Elixir takes: taken, or refused
            # for what follows.
            departed += 1
        elif held[key] and seen[key] == '' and re.search(r': (~c does not interpolate|unknown sigil ~W: .*)$', held[key]):
            # A ~c that interpolates and ~W, which Elixir takes.
            departed += 1
        elif held[key] and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])) and re.search(r': (unsupported syntax: )?(invalid string: invalid syntax|invalid escape .*|newline in (string|sigil))$', held[key]):
            # A string as Elixir reads it: an escape it does not have stands
            # for its character and a line break is text, which are taken;
            # a \x or \u that is not whole is refused, with Elixir's words.
            departed += 1
        elif held[key] and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])) and held[key].endswith(': undefined function tuple_size'):
            # tuple_size, Elixir's size of a tuple: taken, or the text
            # refused for what follows.
            departed += 1
        elif held[key] and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])) and re.search(r': (if requires boolean condition|unary not requires boolean|boolean operator requires booleans)$', held[key]):
            # A condition, !, && or || of a value that is not a boolean,
            # which Elixir takes as true unless nil or false: taken, or the
            # text refused for what follows.
            departed += 1
        elif held[key] and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])) and re.search(r': expected a boolean on left-side of "(and|or)", found [^ ]+$', held[key]):
            # and and or of a value that is not a boolean on the left,
            # which Elixir compiles and raises BadBooleanError for (an atom
            # being the boolean it may be): taken, or the text refused for
            # what follows.
            departed += 1
        elif held[key] and (seen[key] == '' or re.match(r'm\.alc:\d+:\d+: ', seen[key])) and ': a default value is a constant: ' in held[key]:
            # A default that is no constant, a call or a function: worked
            # out at each call that leaves the argument out, as Elixir's
            # is; taken, or the text refused for what follows.
            departed += 1
        elif held[key] and held[key].endswith(': length requires a list, tuple or map'):
            # length takes a list alone, as Elixir's does: refused at the
            # same place, with what was found.
            departed += 1
            assert seen[key].startswith(held[key][:-len(', tuple or map')] + ', found '), (text, seen[key], held[key])
        elif held[key] and seen[key] == held[key] + ': Enum.to_list makes a list of it' and re.search(r'expected list\[[^,]*\], found (Range|(set|stream|map)\[.*\])$', held[key]):
            # A range, a set, a stream or a map where a list is asked, as
            # Elixir's List functions ask: the same refusal, and that
            # Enum.to_list makes the list.
            departed += 1
        elif held[key] and re.match(r'm\.alc:\d+:\d+: a (list|tuple) is not indexed with \[ \]', seen[key]):
            # A list or a tuple is not indexed with [ ], as Elixir's Access
            # indexes neither: refused at the index, before what the pinned
            # command found wrong with the element.
            departed += 1
        elif held[key] and ': invalid regular expression: ' in held[key] and re.search(r': invalid regular expression: (two named subpatterns have the same name|subpattern name must start with a non-digit)', seen[key]):
            # A group's name that Elixir refuses and the engine here would
            # take is refused where its pattern is written, before what the
            # pinned command found wrong with a later one.
            departed += 1
        elif held[key] and seen[key] == '' and re.search(r': (unsupported syntax: expected operator "<-", found = "="|the body of for must end in a value|function "[^"]*" must return on every path|to_string needs strings, integers, floats or booleans, found list\[integer\]|interpolation requires a string, integer, float, boolean or atom, found list\[integer\])$', held[key]):
            # name = value among the clauses of a with, a body that ends in
            # an assignment, which gives its value, and a list of code
            # points put into a string or given to to_string: taken, as
            # Elixir takes them.
            departed += 1
        elif held[key] and seen[key] == '' and 'Gen.one_of([' in text and re.search(r': expected generator\[(integer|float|string|boolean|atom)\], found generator\[(integer|float|string|boolean|atom)\]$', held[key]):
            # Generators of plain values of several types given to
            # Gen.one_of: taken, and it gives a value of one of them.
            departed += 1
        elif held[key] and '~s(' in text and ': interpolation requires' in held[key]:
            # What stands in a #{...} of a sigil has its own column.
            departed += 1
            assert seen[key].split(': ', 1)[1] == held[key].split(': ', 1)[1] and seen[key].split(':')[1] == held[key].split(':')[1], (text, seen[key], held[key])
        elif held[key] and '[1] ++ 2..3' in text:
            # ++ and .. bind alike and group from the right, as Elixir's: the
            # range is what the list is joined to.
            departed += 1
            assert seen[key].endswith(': expected list[integer], found Range: Enum.to_list makes a list of it'), (text, seen[key])
        elif held[key] and started(text):
            departed += 1
            assert re.match(r'm\.alc:\d+:\d+: ', seen[key]), (text, seen[key])
        elif held[key].endswith(': no imported module has that name') and ':1:1: doctest ' in held[key]:
            # A doctest of a module no import gives: the same, at its line.
            departed += 1
            line = next(i for i, written in enumerate(text.split('\n'), 1) if written.strip().startswith('doctest '))
            assert seen[key] == held[key].replace(':1:1: ', f':{line}:3: '), (text, seen[key], held[key])
        elif held[key] and re.search(r'[=!]= ', text) and re.match(r'm\.alc:\d+:\d+: [=!]= of .*: values of these two types are equal only where the lists, maps or sets in which they differ are empty; test that, each compared with its own empty value$', seen[key]):
            # == or != of two lists, maps or sets of types of their own,
            # which Elixir finds equal where both are empty: refused where
            # the comparison stands, with what to write.
            departed += 1
        elif held[key]:
            assert seen[key] == held[key], (text, seen[key], held[key])
        else:
            unsaid += 1
            assert re.match(r'm\.alc:\d+:\d+: ', seen[key]), (text, seen[key])
    assert unsaid <= UNSAID, unsaid
    print(f'refusals: {len(texts) - unsaid - departed} programs are refused word for word as the pinned command refuses them, and {unsaid + departed} more with a place')


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == '--record':
        record(Path(sys.argv[2]).resolve())
    else:
        verify(Path(sys.argv[1]).resolve())
