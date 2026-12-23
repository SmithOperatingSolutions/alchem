#!/usr/bin/env python3
"""Regenerate the checked failure-trace runtime literal; not used by normal builds."""
import importlib.util
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('alchem_parse_runtime',ROOT/'scripts/generate-parse-runtime.py')
shared=importlib.util.module_from_spec(spec);spec.loader.exec_module(shared)


def generate():
    """The routine (tr_blob), and as a program that names the arguments no
    clause takes has it (tb_blob, with BLAME defined)."""
    source=(ROOT/'spec/trace-x86_64.s').read_text()
    raw,found=shared.assemble_sites(source)
    text=shared.module_text('NativeTraceData','tr',raw,'Generated from spec/trace-x86_64.s.','generated failure-trace runtime',found)
    more,sites=shared.assemble_sites('.set BLAME,1\n'+source)
    blamed=shared.module_text('NativeTraceData','tb',more,'','',sites)
    functions=''.join(line for line in blamed.splitlines(True) if line.startswith('  def tb_'))
    return text.replace('  # Native smoke test',functions+'  # Native smoke test',1),len(raw)


if __name__=='__main__':
    text,size=generate()
    (ROOT/'implementations/alchem/native-trace-data.alc').write_text(text)
    print(f'Failure-trace runtime: {size} bytes')
