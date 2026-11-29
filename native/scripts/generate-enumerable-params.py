#!/usr/bin/env python3
"""Regenerate implementations/alchem/native-enumerable-data.alc: which
parameters of the pinned library's functions are written enum[...] in its
registrations (compiler/syntax/*.go, lib and libAlso). Not used by normal
builds.

The pinned checker types an argument for such a parameter with no expected
type unless it is the literal [] (library(), compiler/syntax/library.go), so
a value that needs its type from its context (Enum.reverse(Enum.reverse([])),
Map.new([{"a", []}])) is rejected there; native-enumerable.alc does the same
from this table. A row is the length of the name, the name (Module.function),
the number of parameters and a bit for each enum parameter; where overloads
of one name and arity disagree, only the parameters all of them write so.

A second table, of the same rows, marks the parameters that have a type
variable (one letter) no parameter before has, and the enum ones: the pinned
checker gives such an argument no type to expect unless what is expected of
the call settles the variable, so abs(hd([])), max(hd([]), 1) and
length(List.update_at([], 0, f)) are rejected there, and min(1, hd([])) is
not. A third marks those of them whose variables the result does not have
(and the enum ones), which nothing expected of the call settles:
inspect(hd([])) where a string is expected. A fourth marks, with its first
bit, the functions whose result has type variables and has them all from
the first parameter: what is expected of such a call types a [] given to it
(List.update_at([], 0, f) where a list of strings is expected), as it does
not for Enum.reduce([], 0, f), whose result is its accumulator's."""
from pathlib import Path
import collections
import re
import sys

sys.path.insert(0,str(Path(__file__).resolve().parent))
import reference

ROOT=Path(__file__).resolve().parents[1]


def bare(parts,result=None):
    """The bits of the parameters the pinned checker gives no type to expect:
    an enum[...] one (it gives one only to a literal [], library()), and one
    with a type variable no parameter before has; with result, of those whose
    variables result does not have either."""
    mask=0
    for index,part in enumerate(parts):
        before=set(re.findall(r'\b[a-z]\b',','.join(parts[:index])))
        open_=set(re.findall(r'\b[a-z]\b',part))-before
        free=result is None or not open_&set(re.findall(r'\b[a-z]\b',result))
        if part.startswith('enum[') or (open_ and free):mask|=1<<index
    return mask


def led(parts,result):
    """1 when result has type variables and every one is the first parameter's."""
    letters=set(re.findall(r'\b[a-z]\b',result))
    return 1 if parts and letters and letters<=set(re.findall(r'\b[a-z]\b',parts[0])) else 0


def rows(kind='enum'):
    upstream=reference.tree()
    found=collections.defaultdict(list)
    for path in sorted((upstream/'compiler/syntax').glob('*.go')):
        if path.name.endswith('_test.go'):continue
        for match in re.finditer(r'\blib(?:Also|Hidden)?\(\s*"([^"]+)",\s*"([^"]*)"',path.read_text()):
            name,signature=match.group(1),match.group(2)
            parts=[];depth=0;current=''
            for ch in signature.split('->')[0].strip():
                depth+=(ch=='[')-(ch==']')
                if ch==',' and depth==0:parts.append(current.strip());current=''
                else:current+=ch
            if current.strip():parts.append(current.strip())
            assert all('enum[' not in part or part.startswith('enum[') for part in parts),(name,parts)
            result=signature.split('->')[1] if '->' in signature else ''
            found[(name,len(parts))].append(sum(1<<index for index,part in enumerate(parts) if part.startswith('enum[')) if kind=='enum' else bare(parts) if kind=='bare' else led(parts,result) if kind=='led' else bare(parts,result))
    out=[]
    for (name,arity),masks in sorted(found.items()):
        mask=masks[0]
        for other in masks[1:]:mask&=other
        if mask and ('.' in name or kind!='enum'):
            assert len(name)<256 and arity<8 and mask<256,(name,arity)
            out.append((name,arity,mask))
    return out


def table(prefix,found):
    raw=bytearray()
    for name,arity,mask in found:raw+=bytes([len(name)])+name.encode()+bytes([arity,mask])
    raw+=b'\0'
    pieces=[];names=[]
    for i in range(0,len(raw),384):
        name=f'{prefix}_part_{i//384}';names.append(name)
        items=['b['+','.join(map(str,raw[j:min(j+128,i+384)]))+']' for j in range(i,min(i+384,len(raw)),128)]
        pieces.append(f'  def {name}(): bytes do '+(items[0] if len(items)==1 else 'nc_join('+','.join(items+['b[]']*(3-len(items)))+')')+' end\n')
    level=0
    while len(names)>1:
        merged=[]
        for i in range(0,len(names),3):
            group=names[i:i+3];name=f'{prefix}_group_{level}_{i//3}';merged.append(name)
            pieces.append(f'  def {name}(): bytes do nc_join('+','.join([part+'()' for part in group]+['b[]']*(3-len(group)))+') end\n')
        names=merged;level+=1
    return pieces,names[0]


def generate():
    enum,enum_top=table('en',rows())
    loose,loose_top=table('eb',rows('bare'))
    free,free_top=table('ef',rows('free'))
    ledby,led_top=table('el',rows('led'))
    return ('defmodule NativeEnumerableData do\n  # Generated by scripts/generate-enumerable-params.py from the pinned library registrations.\n'+''.join(enum)+
            f'  def en_table(): bytes do {enum_top}() end\n'+''.join(loose)+
            f'  # The parameters that are a bare type variable no parameter before has.\n  def en_bare_table(): bytes do {loose_top}() end\n'+''.join(free)+
            f'  # Those of them whose variable the result does not have.\n  def en_free_table(): bytes do {free_top}() end\n'+''.join(ledby)+
            f'  # The functions whose result has its type variables from the first parameter.\n  def en_led_table(): bytes do {led_top}() end\n  # Native smoke test; generated table of enum parameters.\n  def main() do System.halt(0) end\nend\n'),len(rows())


if __name__=='__main__':
    text,count=generate()
    (ROOT/'implementations/alchem/native-enumerable-data.alc').write_text(text)
    print(f'enum parameters: {count} library functions')
