#!/usr/bin/env python3
"""Regenerate the checked Integer.parse runtime literal; not used by normal builds."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'scripts'))
import windows_sites


def packed_ranges():
    ranges=json.loads((ROOT/'spec/print-ranges.json').read_text())['ranges']
    packed=bytearray();previous=127
    for start,end in ranges:
        assert previous<start<=end<=0x10ffff and end-start<(1<<17),(start,end)
        packed.extend((start|((end-start)<<21)).to_bytes(5,'little'));previous=end
    # Lookup reads eight bytes per entry.
    return len(ranges),bytes(packed)+b'\0'*3


def atom_tables(asm):
    """The tables of Elixir's identifiers (spec/atom-ranges.json, made by
    scripts/generate-atom-ranges.py) in the places the inspection of atoms
    reads them."""
    table=json.loads((ROOT/'spec/atom-ranges.json').read_text())
    def lines(directive,values,width=8):
        return '\n'.join(f' {directive} '+','.join(map(str,values[i:i+width])) for i in range(0,len(values),width))
    ranges=bytearray();previous=-1
    for first,last,kind,index in table['identifier']:
        assert previous<first<=last<=0x10ffff and last-first<(1<<15) and 1<=kind<=3 and 0<=index<64,(first,last)
        ranges.extend((first|(last-first)<<21|kind<<36|index<<38).to_bytes(6,'little'));previous=last
    # Lookup reads eight bytes per entry.
    ranges+=b'\0'*2
    ccc=[]
    for first,last,value in table['ccc']:
        assert 0<value<256 and first<=last<=0x10ffff
        ccc+=[first,last<<8|value]
    pairs=[x|a<<21|b<<42 for x,a,b in table['pairs']]
    assert pairs==sorted(pairs,key=lambda v:v&0x1fffff)
    for name,value in (('ATOM_ID_COUNT',len(table['identifier'])),('ATOM_CCC_COUNT',len(table['ccc'])),('ATOM_PAIR_COUNT',len(pairs)),
                       ('# ATOM_SET_DATA',lines('.quad',table['scriptsets'],4)),('# ATOM_PAIR_DATA',lines('.quad',pairs,4)),
                       ('# ATOM_CCC_DATA',lines('.long',ccc)),('# ATOM_ID_DATA',lines('.byte',list(ranges),32))):
        assert name in asm,name
        asm=asm.replace(name,str(value))
    return asm


def assemble(asm):
    return assemble_sites(asm)[0]


def assemble_sites(asm):
    """The code, and where it makes system calls (scripts/windows_sites.py)."""
    with tempfile.TemporaryDirectory(prefix='alchem-runtime-generation-') as d:
        root=Path(d);source=root/'runtime.s';obj=root/'runtime.o';binary=root/'runtime.bin';source.write_text(asm)
        command=['as','--64','-o',str(obj),str(source)]
        subprocess.run(command,check=True)
        subprocess.run(['objcopy','-O','binary','-j','.text',str(obj),str(binary)],check=True)
        windows=windows_sites.assemble(command)
        subprocess.run(['objcopy','-O','binary','-j','.text',str(windows),str(binary)+'.win'],check=True)
        raw=binary.read_bytes()
        return raw,windows_sites.sites(raw,Path(str(binary)+'.win').read_bytes())


def cuts(asm):
    """Where the head of the tables stands, and where the ranges of printable
    characters behind it end and the identifiers begin: a program that needs
    neither, or not these, has the routine up to there (native-library.alc,
    na_printing)."""
    with tempfile.TemporaryDirectory(prefix='alchem-runtime-generation-') as d:
        root=Path(d);(root/'runtime.s').write_text(asm)
        subprocess.run(['as','--64','-o',str(root/'runtime.o'),str(root/'runtime.s')],check=True)
        listing=subprocess.run(['nm',str(root/'runtime.o')],check=True,capture_output=True,text=True).stdout
    where={line.split()[2]:int(line.split()[0],16) for line in listing.splitlines() if len(line.split())==3}
    return where['ip_tables'],where['ip_identifiers']


def module_text(module,prefix,raw,comment,smoke,found=(),words=''):
    """Checked literals in grouped functions; PREFIX_blob() returns the whole routine."""
    pieces=[];names=[]
    for i in range(0,len(raw),384):
        name=f'{prefix}_part_{i//384}';names.append(name)
        items=['b['+','.join(map(str,raw[j:min(j+128,i+384)]))+']' for j in range(i,min(i+384,len(raw)),128)]
        expression=items[0] if len(items)==1 else 'nc_join('+','.join(items+['b[]']*(3-len(items)))+')'
        pieces.append(f'  def {name}(): bytes do {expression} end\n')
    level=0
    while len(names)>1:
        merged=[]
        for i in range(0,len(names),3):
            group=names[i:i+3];name=f'{prefix}_group_{level}_{i//3}';merged.append(name)
            args=[part+'()' for part in group]+['b[]']*(3-len(group))
            pieces.append(f'  def {name}(): bytes do nc_join('+','.join(args)+') end\n')
        names=merged;level+=1
    return (f'defmodule {module} do\n  # {comment}\n'+''.join(pieces)+
            f'  def {prefix}_blob(): bytes do '+windows_sites.wrap(names[0]+'()',found)+' end\n'+words+
            f'  # Native smoke test; {smoke}.\n  def main() do System.halt(0) end\nend\n')


def generate():
    count,packed=packed_ranges()
    asm=(ROOT/'spec/integer-parse-x86_64.s').read_text()
    assert 'PRINT_RANGE_COUNT' in asm and '# PRINT_DATA' in asm
    asm=asm.replace('PRINT_RANGE_COUNT',str(count)).replace('# PRINT_DATA','\n'.join(' .byte '+','.join(map(str,packed[i:i+32])) for i in range(0,len(packed),32)))
    asm=atom_tables(asm)
    raw,found=assemble_sites(asm)
    head,ranges=cuts(asm)
    words=''.join(f'  def {name}(): integer do {value} end\n' for name,value in (('ip_head',head),('ip_ranges_end',ranges)))
    return module_text('NativeParseData','ip',raw,'Generated from spec/integer-parse-x86_64.s, spec/print-ranges.json and spec/atom-ranges.json.','generated Integer.parse runtime',found,words),len(raw)


if __name__=='__main__':
    text,size=generate()
    (ROOT/'implementations/alchem/native-parse-data.alc').write_text(text)
    print(f'Integer.parse runtime: {size} bytes')
