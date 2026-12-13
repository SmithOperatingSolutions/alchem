#!/usr/bin/env python3
"""String.reverse, capitalize, pad_leading and pad_trailing give what Elixir
gives for each call of cases (harness/string-cases.json.xz, recorded by
scripts/record-string-cases.py; Elixir is not run here).

A call the compiler answers otherwise is listed in
harness/string-differences.tsv with its cause, one of CAUSES, and held to
what the compiler gives now (differing); one that comes to give Elixir's
answer is struck (record-string-cases.py --probe), and LISTED, the most
that may be listed, comes down with it.

A program that fails ends with status 1, as Elixir's scripts do, where the
reference's ended with 2 (elixir_forms.ended)."""
import json
import lzma
from pathlib import Path
import random
import subprocess
import sys
import tempfile
from native_memory import floor_arena
from run import FUNCTION_LIMIT,at_limit
from elixir_forms import ended

ROOT=Path(__file__).resolve().parents[1]
CASES=ROOT/'harness/string-cases.json.xz'
DIFFERENCES=ROOT/'harness/string-differences.tsv'
# The most calls that may be listed as answered otherwise than Elixir.
LISTED=21
# Why a listed call differs: wrong (to mend) or documented.
CAUSES={
    'fill-bytes':('documented','a fill holding a byte that is no UTF-8: the compiler alone pads with U+FFFD in its place; alchem run pads with the byte, as Elixir (String.pad_fill)'),
    'fill-graphemes':('documented','a fill whose grapheme is several code points (e and a combining accent): the compiler alone pads code point by code point; alchem run pads grapheme by grapheme, as Elixir (String.pad_fill)'),
    'compiler-alone':('documented','a negative count or an empty fill: Elixir raises FunctionClauseError, as alchem run does; the compiler alone pads with nothing'),
}


def recorded():
    """{'cases': [line], 'elixir': [answer], 'differing': {n: answer}}."""
    return json.loads(lzma.decompress(CASES.read_bytes()))


def listed():
    """{number: cause} of harness/string-differences.tsv."""
    found={}
    for line in DIFFERENCES.read_text().split('\n') if DIFFERENCES.exists() else []:
        if line and not line.startswith('#'):
            number,cause=line.split('\t');found[number]=cause
    return found


def write_listed(found):
    head='# The calls of harness/string-cases.json.xz the compiler answers otherwise than Elixir,\n# each with its cause (harness/string_graphemes.py CAUSES). scripts/record-string-cases.py --probe strikes those mended.\n'
    DIFFERENCES.write_text(head+''.join(f'{n}\t{c}\n' for n,c in sorted(found.items(),key=lambda i:(i[1],int(i[0])))))


def literal(data):
    if len(data)<=128:return '"'+''.join(chr(b) if 32<=b<127 and b not in (34,35,92) else f'\\x{b:02x}' for b in data)+'"'
    middle=len(data)//2
    return '('+literal(data[:middle])+' <> '+literal(data[middle:])+')'


def call(kind,data,width,fill):
    if kind in ('reverse','capitalize'):return f'String.{kind}({literal(data)})'
    return f'String.{kind}({literal(data)},{width})' if fill is None else f'String.{kind}({literal(data)},{width},{literal(fill)})'


def cases(rng):
    base=['','hello','hELLO wÖRLD','\r\n','A\r\nB','école','؀A','각','각','🇺🇸🇨🇦🇬','👩🏽‍🚀x','क्ष','a‌b','©️','ǆungla','ßtraße','ŉa','ﬁsh','İstanbul','ΣΑΣ']
    texts=[s.encode() for s in base]+[b'\xffAB',b'a\xc3',b'\xed\xa0\x80x',b'x\x80y',b'\xe2\x82']
    pieces=[s.encode() for s in base[1:]]+[b'\xff',b'a',b'Z',b' ']
    texts+=[b''.join(rng.choice(pieces) for _ in range(rng.randrange(1,5)))[:100] for _ in range(60)]
    fills=[None,b' ',b'ab',b'-',b'\xc3\xa9',b'\xc3\xa9\xff',b'\xff',b'e\xcc\x81',b'',b'\xf0\x9f\x98\x80x']
    out=[]
    for data in texts:
        out.append(('reverse',data,0,None));out.append(('capitalize',data,0,None))
        out.append((rng.choice(['pad_leading','pad_trailing']),data,rng.randrange(-2,14),rng.choice(fills)))
    return out


def verify(compiler):
    rng=random.Random(5151)
    all_cases=cases(rng)
    with tempfile.TemporaryDirectory(prefix='alchem-string-graphemes-') as d:
        root=Path(d)
        held=recorded()
        found=listed()
        assert held['cases']==[f"{k} {d.hex() or '-'} {w} {'nil' if f is None else (f.hex() or '-')}" for k,d,w,f in all_cases],'harness/string-cases.json.xz holds other calls: scripts/record-string-cases.py'
        assert set(found)==set(held['differing']) and len(found)<=LISTED and set(found.values())<=set(CAUSES),(len(found),LISTED)
        # What each call is held to: Elixir's answer, or the compiler's own
        # where the call is listed.
        wanted=[held['differing'].get(str(n),answer) for n,answer in enumerate(held['elixir'])]
        def build(source):
            r=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120)
            assert (r.returncode,r.stderr)==(0,b''),(source[:300],r.returncode,r.stderr)
            out=root/'out';out.unlink(missing_ok=True);out.write_bytes(r.stdout);out.chmod(0o700);return out
        def alone(kind,data,width,fill):
            return subprocess.run([str(build('defmodule M do def main() do IO.puts('+call(kind,data,width,fill)+')\nSystem.halt(0) end end'))],capture_output=True,env={'PATH':''},timeout=120)
        # A call that fails is run alone, and must fail; the others sixteen
        # to a program.
        failing=[n for n,w in enumerate(wanted) if w[0]=='raises']
        for n in failing:
            one=alone(*all_cases[n])
            assert one.returncode!=0 and one.stdout==b'',(all_cases[n],one.returncode,one.stdout[:80])
        ok=[n for n,w in enumerate(wanted) if w[0]=='ok']
        for first in range(0,len(ok),16):
            batch=ok[first:first+16]
            source='defmodule M do def main() do\n'+''.join(f'IO.puts({call(*all_cases[n])})\n' for n in batch)+'System.halt(0) end end'
            run=subprocess.run([str(build(source))],capture_output=True,env={'PATH':''},timeout=120)
            want=b''.join(bytes.fromhex(wanted[n][1])+b'\n' for n in batch)
            if (run.returncode,run.stdout,run.stderr)!=(0,want,b''):
                for n in batch:
                    one=alone(*all_cases[n])
                    assert one.stdout==bytes.fromhex(wanted[n][1])+b'\n',(n,all_cases[n],one.stdout,wanted[n],'listed: '+found.get(str(n),'no'))
                raise AssertionError(('grapheme string batch',first,run.returncode))
        # A fill larger than the arena (here its 4 MiB floor, floor_arena) exits71 without looping;
        # many calls share one runtime.
        many=''.join(f'IO.puts(String.pad_leading(String.reverse(String.capitalize("x{i}")),4,"."))\n' for i in range(14))
        # A fill past 2^48 bytes is a panic of the pinned runtime (alchem-failures.md); one the arena cannot hold exits 71.
        for body,status,stdout in [('IO.puts(String.pad_leading("a",9223372036854775807))\nSystem.halt(0)',2,b''),
                                   ('IO.puts(String.pad_leading("a",200000000000))\nSystem.halt(0)',71,b''),
                                   ('IO.puts(String.pad_trailing("a",5000000,"é"))\nSystem.halt(0)',71,b''),
                                   (many+'System.halt(0)',0,b''.join(b'.%sX\n'%str(i)[::-1].encode() if i>9 else b'..%dX\n'%i for i in range(14)))]:
            built=build('defmodule M do def main() do '+body+' end end')
            run=subprocess.run([str(built)],capture_output=True,env={'PATH':''},timeout=120,preexec_fn=floor_arena(built))
            assert (run.returncode,run.stdout,run.stderr)==(ended(status),stdout,b'<runtime>: panic: runtime error: makeslice: len out of range\n' if status==2 else b''),(body[:80],run.returncode,run.stdout[:200])
        # Shared runtimes sit beyond the user functions: the full 65535 may use them.
        helpers=lambda count:''.join(f'def f{i}(n: integer): integer do n+1 end ' for i in range(count))
        full=at_limit([str(compiler)],input=('defmodule M do '+helpers(FUNCTION_LIMIT-1)+f'def main() do System.halt(f{FUNCTION_LIMIT-2}(String.length("e\\xcc\\x81"))+40) end end').encode(),capture_output=True,env={'PATH':''},timeout=600)
        assert (full.returncode,full.stderr)==(0,b''),('65535 functions with String.length',full.returncode,full.stderr)
        out=root/'full';out.unlink(missing_ok=True);out.write_bytes(full.stdout);out.chmod(0o700)
        run=subprocess.run([str(out)],capture_output=True,env={'PATH':''},timeout=120)
        assert run.returncode==42,('65535 functions with String.length',run.returncode)
        rejections=['x = String.reverse(1)','x = String.reverse("a","b")','x = String.capitalize()','x = String.capitalize("a","b")','x = String.pad_leading("a")',
                    'x = String.pad_leading("a","b")','x = String.pad_trailing("a",1,2)','x = String.pad_trailing("a",1,"b","c")','x: integer = String.reverse("a")']
        sources=['defmodule M do def main() do '+statement+'\nSystem.halt(0) end end' for statement in rejections]
        for source in sources:
            r=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120)
            assert (r.returncode,r.stdout)==(65,b''),(source[-100:],r.returncode)
    print(f'PASS grapheme strings: {len(all_cases)} reverse/capitalize/pad calls give what Elixir gives ({len(found)} listed as answered otherwise), arena limits, shared runtime reuse, 65535 functions with the runtime, {len(sources)} rejections')


if __name__=='__main__':verify(Path(sys.argv[1]).resolve())
