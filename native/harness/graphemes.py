#!/usr/bin/env python3
"""Grapheme count/slice/first/last against Elixir's String.graphemes.

Where Elixir ends each grapheme of each text is recorded in
harness/grapheme-cases.json.xz by scripts/generate-grapheme-cases.py, with
the Unicode version of that Elixir (spec/grapheme-ranges.json's): the gate
needs no Elixir, only the file. A text the compiler ends otherwise is listed
in harness/grapheme-differences.tsv with its cause, one of CAUSES, and held
to the compiler's ends (differing); the list only gets shorter (LISTED). A
text Elixir raises on is held to the compiler's ends (own), at most OWN."""
import json
import lzma
from pathlib import Path
from source_syntax import native_bytes
import random
import subprocess
import sys
import tempfile
from run import ROOT
from self_hosted_components import verify_legacy_program as verify_program


def literal(data):
    if len(data)<=128:return '"'+''.join(f'\\x{v:02x}' for v in data)+'"'
    middle=len(data)//2
    return '('+literal(data[:middle])+' <> '+literal(data[middle:])+')'


CASES=ROOT/'harness/grapheme-cases.json.xz'


DIFFERENCES=ROOT/'harness/grapheme-differences.tsv'
# The most texts that may be listed as ended otherwise than Elixir ends them,
# and the most Elixir raises on.
LISTED=44
OWN=1
# Why a listed text differs (as harness/written.py tells them).
CAUSES={
    'spacing-mark':('wrong','a letter before one of the marks Unicode takes out of SpacingMark (U+102B, U+102C, U+1038, U+1062-U+1064, U+1067-U+106D, U+1083, U+1087-U+108C, U+108F, U+109A-U+109C, U+1A61, U+1A63, U+1A64, U+AA7B, U+AA7D, U+11720, U+11721) is one grapheme with it; Elixir ends one before the mark'),
    'indic-conjunct':('wrong','a consonant, a virama and a consonant, क्ष, are two graphemes; Elixir, after Unicode 15.1\'s rule of conjuncts (GB9c), one'),
    'pictographic':('wrong','U+23FF, U+1F000 and U+1F200 are taken as pictographic, so a joiner after them and a mark joins what follows; Elixir ends there'),
    'invalid-bytes':('wrong','a byte that starts a character whose next byte is no continuation is one grapheme with what follows; Elixir ends after the byte'),
}


def recorded():
    """The recorded boundaries, by the hex of each text."""
    return json.loads(lzma.decompress(CASES.read_bytes()))


def listed():
    """{hex: cause} of the texts listed as ended otherwise than Elixir ends them."""
    found={}
    for line in DIFFERENCES.read_text().split('\n') if DIFFERENCES.exists() else []:
        if line and not line.startswith('#'):
            text,cause=line.split('\t');assert text not in found,text;found[text]=cause
    return found


def write_listed(found):
    head='# The texts of harness/grapheme-cases.json.xz the compiler ends otherwise than Elixir,\n# by their hex, with the cause (harness/graphemes.py CAUSES).\n# scripts/generate-grapheme-cases.py --probe strikes those mended.\n'
    DIFFERENCES.write_text(head+''.join(f'{text}\t{cause}\n' for text,cause in sorted(found.items(),key=lambda item:(item[1],item[0]))))


def bounds_of(texts):
    """The ends of each text's graphemes the gates hold the compiler to:
    Elixir's, but the compiler's own where it is listed as ending them
    otherwise or Elixir raises on the text."""
    held=recorded()
    snapshot=json.loads((ROOT/'spec/grapheme-ranges.json').read_text())
    assert held['unicode']==snapshot['unicode'],'harness/grapheme-cases.json.xz is of another Unicode: run scripts/generate-grapheme-cases.py'
    differing=listed()
    assert set(differing)==set(held['differing']),'the texts listed are not those recorded as ended otherwise'
    assert set(differing.values())<=set(CAUSES) and len(differing)<=LISTED,(sorted(set(differing.values())-set(CAUSES)),len(differing),LISTED)
    assert all(held['differing'][h]!=held['bounds'][h] for h in differing),'a text listed that the compiler ends as Elixir does'
    assert len(held['own'])<=OWN and set(held['own'])==set(held['why']),(len(held['own']),OWN)
    ends={**held['bounds'],**held['differing'],**held['own']}
    missing=[data for data in texts if data.hex() not in ends]
    assert not missing,(f'{len(missing)} texts have no recorded boundaries: run scripts/generate-grapheme-cases.py',missing[:3])
    return [ends[data.hex()] for data in texts]


def texts(snapshot):
    """The texts of the gate: fixed ones, seeded random ones, and one around
    each boundary of the property ranges."""
    rng=random.Random(171120)
    base=['','hello','\r\n','A\r\nB','e\u0301','\u0600A','\u1100\u1161\u11a8','각','🇺🇸🇨🇦🇬','👩🏽\u200d🚀','👨\u200d👩\u200d👧\u200d👦','क्ष','a\u200cb','©\ufe0f','\u0915\u093e']
    cases=[s.encode() for s in base]+[bytes([v]) for v in range(256)]+[b'\xf0\x90\x80',b'\xed\xa0\x80',b'\xe0\x80\x80',b'\xf4\x90\x80\x80']
    pieces=[s.encode() for s in base]+[bytes([0xff]),b'\0']
    cases += [b''.join(rng.choice(pieces) for _ in range(rng.randrange(1,7))) for _ in range(64)]
    cases += [('a'+'\u0301'*200).encode(),b'a'*1024]
    cases += [(chr(block+offset)+'\u1160').encode() for block in [0xac00,0xb000,0xd780] for offset in range(28)]
    cases += [bytes(rng.randrange(256) for _ in range(rng.randrange(40))) for _ in range(128)]
    # Exercise every property-range boundary inside a cluster-sensitive context.
    for start,end,_ in snapshot['ranges']:
        for value in {start,end}:
            if 0xd800<=value<=0xdfff:continue
            cp=chr(value).encode();cases.append(b'A'+cp+'\u0301\u200d👩'.encode())
    return cases


def verify(compiler):
    snapshot=json.loads((ROOT/'spec/grapheme-ranges.json').read_text())
    cases=texts(snapshot)
    bounds=bounds_of(cases)
    with tempfile.TemporaryDirectory(prefix='alchem-graphemes-') as d:
        root=Path(d)
        for first in range(0,len(cases),4):
            helpers=[];checks=[]
            for j,(data,ends) in enumerate(zip(cases[first:first+4],bounds[first:first+4])):
                helpers.append(f'def probe{j}(): integer do if String.length({literal(data)}) == {len(ends)} do 1 else 0 end end ')
                checks.append(f'probe{j}()')
            source='defmodule M do '+''.join(helpers)+'def main() do if '+' * '.join(checks)+' == 1 do System.halt(0) else System.halt(1) end end end'
            verify_program(source,compiler,root,('grapheme length',first))
        slices=0
        for data,ends in zip(cases[:80],bounds[:80]):
            edges=[0]+ends
            for start,count in [(0,0),(0,1),(1,2),(len(ends),1),(len(ends)+1,3),(0,(1<<63)-1)]:
                expected=data[edges[min(start,len(ends))]:edges[min(start+count,len(ends))]]
                source=('defmodule M do def main() do IO.puts(String.slice('+literal(data)+f',{start},{count})) System.halt(0) end end').encode()
                built=subprocess.run([str(compiler)],input=native_bytes(source),capture_output=True,env={'PATH':''},timeout=120)
                assert built.returncode==0,(source,built.returncode,built.stderr)
                target=root/'slice';target.unlink(missing_ok=True);target.write_bytes(built.stdout);target.chmod(0o700)
                run=subprocess.run([str(target)],capture_output=True,env={'PATH':''},timeout=120)
                assert (run.returncode,run.stdout,run.stderr)==(0,expected+b'\n',b''),(data,start,count,run,expected)
                slices+=1
        option_calls=0
        for data,ends in list(zip(cases[:80],bounds[:80]))+list(zip(cases[-30:],bounds[-30:])):
            for name in ['first','last']:
                expected=(data[:ends[0]] if name=='first' else data[([0]+ends)[-2]:]) if ends else b'NONE'
                source=('defmodule M do def text(v: option[string]): string do case v do some(s) -> s none -> "NONE" end end def main() do IO.puts(text(String.'+name+'('+literal(data)+'))) System.halt(0) end end').encode()
                built=subprocess.run([str(compiler)],input=native_bytes(source),capture_output=True,env={'PATH':''},timeout=120)
                assert built.returncode==0,(name,built.returncode,built.stderr)
                target=root/'option';target.unlink(missing_ok=True);target.write_bytes(built.stdout);target.chmod(0o700)
                run=subprocess.run([str(target)],capture_output=True,env={'PATH':''},timeout=120)
                assert (run.returncode,run.stdout,run.stderr)==(0,expected+b'\n',b''),(name,data,run,expected)
                option_calls+=1
        for expression in ['String.slice("x",1,-1)','String.slice("x",0,-1)']:
            verify_program('defmodule M do def main() do s='+expression+'\nSystem.halt(0) end end',compiler,root,expression,(2,b'slice bounds must be nonnegative'))
    print(f'PASS {len(cases)} grapheme counts and {slices} slices and {option_calls} first/last options as Elixir ends them with Unicode {snapshot["unicode"]}, as recorded')


if __name__=='__main__':verify(Path(sys.argv[1]).resolve())
