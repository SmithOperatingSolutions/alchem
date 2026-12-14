#!/usr/bin/env python3
"""Programs behind the differences that were closed give what Elixir gives.

harness/gaps-cases.json.xz holds the programs (cases) and, for each, one
answer and where it is from (scripts/record-gaps-cases.py records them;
Elixir is not run here):

- a program that is an Elixir program, as it is written or once its types
  are taken away (via tells those held by their twins), is held to the
  status Elixir ends with and what it prints (source "elixir");
- a program that is not (it names a sum type, Elixir refuses its text, it
  calls what Elixir's library has not, or it is too much for Elixir) is
  held to what the compiler's program gave when it was recorded, or to
  being refused (source "alchem"), and why it is no Elixir program is kept
  with it (only). OWN is the most there may be of them.

What a program writes on standard error is the compiler's own, and is held
to what it was when recorded (stderr).

A program that is Elixir's and that the compiler answers otherwise, or
refuses, is listed in harness/gaps-differences.tsv with its cause, one of
CAUSES. It is held to what the compiler gives now; one that comes to give
Elixir's answer is struck from the list (record-gaps-cases.py --probe), and
LISTED, the most that may be listed, comes down with it. The list only gets
shorter.

The programs (scripts/generate-gaps-cases.py makes most of them) are
lambdas wherever a type is expected of them (arguments, list elements,
tuple parts, map values, struct fields, branches, pipes, returned values,
nested), lambda bodies that take their type from the result expected,
values that are functions called where they stand, function values through
generic library functions, the bitwise operators, the list functions kept
without a module, put_elem, String.normalize, the words that may name a
binding, programs at and past each fixed limit the native compiler had and
at sizes of a few thousand (spec/source-capacity.md), generic functions
that need equality for a type variable (spec/alchem-generics.md) and
arguments of the library's enum parameters."""
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import json
import lzma
import subprocess
import threads
import sys
import tempfile

ROOT=Path(__file__).resolve().parents[1]
CASES=ROOT/'harness/gaps-cases.json.xz'
DIFFERENCES=ROOT/'harness/gaps-differences.tsv'
# The most programs that may be listed as differing from Elixir, and the
# most that may be held to the compiler's own answer. (OWN rose once, by
# one: program 10 pipes a capture into a function, as Elixir does not read
# it, and printed 8; read as Elixir reads it, the capture's body gives that
# function an integer where its written type asks a function, which the
# compiler refuses, and a refused program is asked of Elixir as written,
# which with its types is no Elixir program.)
LISTED=197
OWN=644
# Why a listed program differs. Each is wrong (a value Elixir does not give,
# or one where Elixir fails: to mend), refused (Elixir gives a value and the
# compiler refuses the program: to mend), message (both fail, and the
# compiler's program says something else: to mend) or documented (a spec or
# docs/elixir-parity.md records it).
CAUSES={
    # Wrong values: the compiler's program gives a value Elixir does not, or one where Elixir fails.
    'rescue-message':('wrong','a rescue arm that is a name alone, m ->, binds the failure\'s message; Elixir\'s binds the exception'),
    'shift-64-bit':('documented','a shift whose result does not fit 64 bits fails with integer overflow, as + and * do; Elixir\'s integer grows (docs/elixir-parity.md)'),
    # Refused: Elixir gives a value and the program is not compiled.
    'unreachable-arm':('refused','a case arm no value reaches (after _, or a second arm of one value) is refused, "unreachable case branch"; Elixir warns and runs'),
    # Recorded: by spec/source-capacity.md ("Fixed limits"), docs/elixir-parity.md, and
    # docs/testing.md for what is so of the compiler given a program alone, as here.
    'case-without-rest':('documented','the compiler alone refuses a case of numbers with no arm for the rest; alchem, which gives the compiler its programs, compiles it, and it gives what Elixir gives'),
    'chain-1024':('documented','an expression chains more than 1024 operations (spec/source-capacity.md)'),
    'inspect-one-line':('documented','the compiler alone writes an inspected value on one line; alchem lays it out at 80 columns, as Elixir does'),
    'field-call':('documented','the compiler alone calls the function a field of v holds for v.run(3); alchem refuses it where it is written, naming v.run.(3), as Elixir reads v.run(3) as a call of a function of a module and raises'),
    'list-index':('documented','the compiler alone reads a list indexed by a number, list[0], as its element; alchem refuses it where it is written, naming Enum.at, as Elixir\'s Access indexes no list'),
    'puts-unit':('documented','the compiler alone has a function that ends in IO.puts give {} where the program\'s types ask it for the empty tuple (tuple[], or a type variable); alchem refuses the one that writes tuple[], with the type to write (fn[..., atom]: Elixir\'s gives :ok), and gives :ok for the other (docs/elixir-parity.md, spec/alchem-system.md)'),
    'integer-64-bit':('documented','an integer written past 64 bits is refused; Elixir\'s integers grow'),
    'nesting-256':('documented','brackets, operators or blocks nested more than 256 deep (spec/source-capacity.md)'),
}

# A library function's name in a comment or in the text of a string appends
# nothing (ny_pick reads code): both programs of a pair are the same but
# for such names, so their images have the same size. An interpolated
# expression is code and appends what it calls.
QUIET=('defmodule M do\n  # nothing to see: plain words in a comment, of the same length.\n  def main() do\n'
       '    IO.puts("a plain text: no names; only words of the same len")\n    IO.puts("count #{length([1, 2])}")\n  end\nend\n')
NAMED=('defmodule M do\n  # HTTP.serve(a, f) and Enum.chunk_every(x, 2) in a comment here\n  def main() do\n'
       '    IO.puts("HTTP.serve: not started; Regex.run( Enum.zip(a, b)")\n    IO.puts("count #{length([1, 2])}")\n  end\nend\n')
CALLED=('defmodule M do\n  def main() do\n    IO.puts("count #{Enum.count(Enum.dedup([1, 1, 2]))}")\n  end\nend\n',0,b'count 2\n')


def listed():
    """{number: cause} of the differences listed."""
    found={}
    for line in DIFFERENCES.read_text().split('\n'):
        if line and not line.startswith('#'):
            number,cause=line.split('\t')
            assert number not in found,number
            found[number]=cause
    return found


def held():
    """The programs, their answers and the differences, as they must hold
    together: every program one answer with its source, every one that is
    no Elixir program its reason, and every listed difference an Elixir
    program with the compiler's own answer, which is not Elixir's."""
    cases=json.loads(lzma.decompress(CASES.read_bytes()))
    differing=listed()
    numbers={str(n) for n in range(len(cases['cases']))}
    assert numbers==set(cases['answers'])==set(cases['source']),'a program without one answer and one source'
    assert set(cases['source'].values())<={'elixir','alchem'},set(cases['source'].values())
    assert set(cases['only'])=={n for n,source in cases['source'].items() if source=='alchem'},'a program that is no Elixir program without its reason'
    assert len(cases['only'])<=OWN,f"{len(cases['only'])} programs are held to the compiler's own answer, and OWN is {OWN}: a program that is Elixir's is held to Elixir"
    assert all(cases['source'][n]=='elixir' for n in cases['via']) and set(cases['via'].values())<={'twin'}
    assert set(differing.values())<=set(CAUSES),sorted(set(differing.values())-set(CAUSES))
    assert all(kind in ('wrong','refused','message','documented') for kind,_ in CAUSES.values())
    assert len(differing)<=LISTED,(len(differing),LISTED)
    assert set(differing)==set(cases['differing']),'the differences listed are not those recorded'
    assert all(cases['source'][n]=='elixir' and cases['differing'][n]!=cases['answers'][n] for n in differing),'a difference listed that is none'
    assert all(cases['source'][n]=='elixir' and cases['answers'][n][0]!=0 for n in cases['refused']),'a program refused where Elixir gives a value, and not listed'
    assert all(cases['answers'][n] is not None for n in numbers if cases['source'][n]=='elixir')
    assert set(cases['stderr'])<=numbers
    return cases,differing


def verify(compiler):
    # What records the answers is tried here: its twin of a typed program,
    # and which text it holds a program by.
    spec=spec_from_file_location('record_gaps_cases',ROOT/'scripts/record-gaps-cases.py')
    recorder=module_from_spec(spec);spec.loader.exec_module(recorder);recorder.examples()
    cases,differing=held()
    wanted={**cases['answers'],**cases['differing'],**{n:None for n in cases['refused']}}
    with tempfile.TemporaryDirectory(prefix='alchem-gaps-') as d:
        def one(item):
            number,source=item
            n=str(number)
            built=threads.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120)
            if built.returncode!=0:
                assert (built.returncode,built.stdout)==(65,b''),(source,built.returncode)
                return None
            assert built.stderr==b'',(source,built.stderr)
            out=Path(d)/f'p{number}';threads.executable(out,built.stdout)
            for attempt in range(50):
                try:run=threads.run([str(out)],capture_output=True,env={'PATH':''},cwd=d,stdin=subprocess.DEVNULL,timeout=120);break
                except OSError as error:
                    # Another thread's fork may still hold the file open for writing.
                    if error.errno!=26 or attempt==49:raise
            out.unlink()
            assert run.stderr.decode('utf8','replace')==cases['stderr'].get(n,''),(source,run.stderr,cases['stderr'].get(n,''))
            return [run.returncode,run.stdout.decode('utf8','replace')]
        with ThreadPoolExecutor(8) as pool:gave=list(pool.map(one,enumerate(cases['cases'])))
        mended=[n for n in differing if gave[int(n)]==cases['answers'][n]]
        assert not mended,f'programs {mended[:8]} are listed as differing from Elixir and give its answers now: scripts/record-gaps-cases.py --probe strikes them (and LISTED comes down)'
        found=[(n,cases['cases'][n][:400],f"{cases['source'][str(n)]}: {wanted[str(n)]}"+(f' (listed: {differing[str(n)]})' if str(n) in differing else ''),got) for n,got in enumerate(gave) if got!=wanted[str(n)]]
        assert not found,(len(found),found[:4])
        sizes=[]
        for source in (QUIET,NAMED):
            built=threads.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120)
            assert (built.returncode,built.stderr)==(0,b''),(source,built.returncode)
            sizes.append(len(built.stdout))
        assert sizes[0]==sizes[1],('library names in a comment and a string appended something',sizes)
        source,status,stdout=CALLED
        built=threads.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120)
        assert built.returncode==0 and len(built.stdout)>sizes[0],('an interpolated call appended nothing',built.returncode,len(built.stdout),sizes)
        out=Path(d)/'called';threads.executable(out,built.stdout)
        run=threads.run([str(out)],capture_output=True,env={'PATH':''},timeout=120)
        assert (run.returncode,run.stdout)==(status,stdout),run
    total=len(cases['cases'])
    elixir=sum(source=='elixir' for source in cases['source'].values())
    kinds={kind:sum(CAUSES[cause][0]==kind for cause in differing.values()) for kind in ('wrong','refused','message','documented')}
    print(f"PASS gaps: {total} programs; {elixir-len(differing)} give what Elixir gives ({sum(n not in differing for n in cases['via'])} of them by their twins, without their types, and {len(cases['refused'])} refused, where Elixir fails), "
          f"{total-elixir} that are no Elixir programs what the compiler gave when recorded ({sum(answer is None for answer in cases['answers'].values())} of them refused), "
          f"and {len(differing)} are listed as differing from Elixir: {kinds['wrong']} wrong values, {kinds['refused']} refused, {kinds['message']} failures of another text, {kinds['documented']} documented; "
          'lambdas wherever a type is expected, bodies held to the result expected, calls of any function value, function values through generic functions, bitwise operators, the functions kept without a module, put_elem, String.normalize, binding names, fixed limits, and library names in comments and strings')


if __name__=='__main__':verify(Path(sys.argv[1]).resolve())
