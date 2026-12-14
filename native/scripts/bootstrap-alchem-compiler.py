#!/usr/bin/env python3
"""The compiler's source as one module (source_text): what the pinned
release, and every compiler after it, builds the compiler from."""
from collections import Counter
import itertools
import string
import json
import re
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
COMPONENTS=[ROOT/'implementations/alchem'/name for name in ('lexer.alc','encoder.alc','compiler.alc')]




def compact_source(text):
    # Preserve quoted bytes and token/newline boundaries; no semantic rewriting.
    output=[];quoted=False;escaped=False;comment=False;pending=''
    for char in text:
        if comment:
            if char in '\r\n':comment=False;pending+='\n'
        elif quoted:
            output.append(char)
            if escaped:escaped=False
            elif char=='\\':escaped=True
            elif char=='"':quoted=False
        elif char=='#':comment=True
        elif char in ' \t\r\n':pending+=char
        else:
            if output and pending:output.append('\n' if '\n' in pending or '\r' in pending else ' ')
            pending='';output.append(char)
            if char=='"':quoted=True
    return ''.join(output)+('' if quoted or not output or output[-1]=='\n' else '\n')


def compact_identifiers(text):
    # Simultaneous injective alpha-renaming, only for the assembled distribution.
    token=re.compile(r'"(?:\\.|[^"\\])*"|[A-Za-z_][A-Za-z_0-9]*')
    words=Counter(m[0] for m in token.finditer(text) if not m[0].startswith('"'))
    reserved=set('div bytes b defmodule def defp do end if else case integer list string boolean option some none true false not and or main native_compile native_traced nc_compile nc_explain nc_checked fn in as is on of when with for receive after rescue try catch raise throw use alias import require quote unquote cond unless struct enum protocol impl extern type return void float atom map tuple stream result ok error nil module super self while reduce async await spawn send'.split())
    # The builtins' names, which no parameter or binding may have: kept, a
    # source that gives one to a variable is refused as it would be unrenamed.
    reserved.update('length prepend concat map filter reduce put get has_key'.split())
    reserved.update(re.findall(r'\.([A-Za-z_][A-Za-z_0-9]*)',text))
    reserved.update(word for word in words if word[0].isupper())
    names=sorted(set(words)-reserved,key=lambda word:(-words[word],word))
    # Nor may a short name be a word the seed's frontend keeps for its builtins.
    kept=reserved|set('get put has_key'.split())
    aliases=(''.join(parts) for size in range(1,5) for parts in itertools.product(string.ascii_lowercase,repeat=size) if ''.join(parts) not in kept)
    mapping={word:next(aliases) for word in names}
    return token.sub(lambda match:mapping.get(match[0],match[0]),text)


def source_text(language="arithmetic",compact=True,seed=False,traced=False):
    # Local component assembly only: discard module envelopes and smoke mains.
    # Parsing, validation, evaluation and ELF writing remain in the Alchem bodies.
    bodies=[]
    components=COMPONENTS if language=="arithmetic" else COMPONENTS[:1]+[ROOT/"implementations/alchem/native-compiler.alc",ROOT/"implementations/alchem/native-runtime.alc",ROOT/"implementations/alchem/native-memory.alc",ROOT/"implementations/alchem/native-memory-data.alc",ROOT/"implementations/alchem/native-strings.alc",ROOT/"implementations/alchem/native-booleans.alc",ROOT/"implementations/alchem/native-graphemes.alc",ROOT/"implementations/alchem/native-grapheme-data.alc",ROOT/"implementations/alchem/native-options.alc",ROOT/"implementations/alchem/native-types.alc",ROOT/"implementations/alchem/native-structures.alc",ROOT/"implementations/alchem/native-records.alc",ROOT/"implementations/alchem/native-equality.alc",ROOT/"implementations/alchem/native-ordering.alc",ROOT/"implementations/alchem/native-sort-data.alc",ROOT/"implementations/alchem/native-patterns.alc",ROOT/"implementations/alchem/native-clauses.alc",ROOT/"implementations/alchem/native-generics.alc",ROOT/"implementations/alchem/native-blocks.alc",ROOT/"implementations/alchem/native-operators.alc",ROOT/"implementations/alchem/native-floats.alc",ROOT/"implementations/alchem/native-float-data.alc",ROOT/"implementations/alchem/native-crypto-data.alc",ROOT/"implementations/alchem/native-tls-data.alc",ROOT/"implementations/alchem/native-json.alc",ROOT/"implementations/alchem/native-testing.alc",ROOT/"implementations/alchem/native-comprehensions.alc",ROOT/"implementations/alchem/native-sigils.alc",ROOT/"implementations/alchem/native-macros.alc",ROOT/"implementations/alchem/native-protocols.alc",ROOT/"implementations/alchem/native-templates.alc",ROOT/"implementations/alchem/native-regex.alc",ROOT/"implementations/alchem/native-regex-data.alc",ROOT/"implementations/alchem/native-sets.alc",ROOT/"implementations/alchem/native-processes.alc",ROOT/"implementations/alchem/native-network.alc",ROOT/"implementations/alchem/native-system.alc",ROOT/"implementations/alchem/native-try.alc",ROOT/"implementations/alchem/native-failures.alc",ROOT/"implementations/alchem/native-described.alc",ROOT/"implementations/alchem/native-tail.alc",ROOT/"implementations/alchem/native-inspect.alc",ROOT/"implementations/alchem/native-prelude.alc",ROOT/"implementations/alchem/native-prelude-data.alc",ROOT/"implementations/alchem/native-trace.alc",ROOT/"implementations/alchem/native-trace-data.alc",ROOT/"implementations/alchem/native-collections.alc",ROOT/"implementations/alchem/native-collection-data.alc",ROOT/"implementations/alchem/native-maps.alc",ROOT/"implementations/alchem/native-library.alc",ROOT/"implementations/alchem/native-library-data.alc",ROOT/"implementations/alchem/native-parse-data.alc",ROOT/"implementations/alchem/native-file-data.alc",ROOT/"implementations/alchem/native-case-data.alc",ROOT/"implementations/alchem/native-functions.alc",ROOT/"implementations/alchem/native-nodes.alc",ROOT/"implementations/alchem/native-enumerable.alc",ROOT/"implementations/alchem/native-enumerable-data.alc",ROOT/"implementations/alchem/native-needs.alc",ROOT/"implementations/alchem/native-speed.alc",ROOT/"implementations/alchem/native-arms.alc",ROOT/"implementations/alchem/native-scope.alc",ROOT/"implementations/alchem/native-arm64.alc",ROOT/"implementations/alchem/native-macho.alc",ROOT/"implementations/alchem/native-memory-data-arm64.alc",ROOT/"implementations/alchem/native-memory-data-darwin.alc",ROOT/"implementations/alchem/native-x86arm.alc",ROOT/"implementations/alchem/native-runtimes-arm64.alc",ROOT/"implementations/alchem/native-marked-data.alc",ROOT/"implementations/alchem/native-windows.alc",ROOT/"implementations/alchem/native-windows-data.alc"]
    for component in components:
        text=component.read_text()
        prefix,marker,_=text.partition('  # Native smoke test;')
        if not marker or not prefix.startswith('defmodule '):raise ValueError(f'invalid component envelope: {component}')
        body=prefix.split('\n',1)[1]
        if language!='arithmetic' and component.name=='lexer.alc':
            core={'is_digit','is_letter','is_space','punctuation','classify_ascii','byte_at','is_identifier_continue','decimal_status','decimal_digits'}
            starts=list(re.finditer(r'^  def (\w+)\(',body,re.M));selected=[];found=set()
            for i,match in enumerate(starts):
                if match.group(1) in core:
                    found.add(match.group(1));selected.append(body[match.start():starts[i+1].start() if i+1<len(starts) else len(body)])
            if found!=core:raise ValueError('lexer core manifest mismatch')
            body=''.join(selected)
        bodies.append(body)
    module="NativeArithmeticCompiler" if language=="arithmetic" else "NativeSourceCompiler"
    entry='' if language=='arithmetic' else '  def native_compile(source: bytes): bytes do nc_compile(source) end\n'
    # A compiler that says where it ends (nc_entry_table): for looking, not for release.
    if traced:entry+='  def native_traced(): integer do 1 end\n'
    text=f'defmodule {module} do\n'+''.join(bodies)+entry+'  def main() do System.halt(0) end\nend\n'
    if language!='arithmetic' and not seed:text=fast(text)
    return compact_identifiers(compact_source(text)) if compact and language!='arithmetic' else text


def swapped(text,component,wanted):
    """The source (not compacted) with the functions wanted as component has
    them, and what else it defines; a function of the source it does not
    name stays."""
    body=(ROOT/'implementations/alchem'/component).read_text().split('  # Native smoke test;',1)[0].split('\n',1)[1]
    names=set(re.findall(r'^  def (\w+)\(',body,re.M));replaced=set();kept=[]
    for part in re.split(r'^(?=  def )',text,flags=re.M):
        name=re.match(r'  def (\w+)\(',part)
        if name and name.group(1) in wanted:
            replaced.add(name.group(1))
            # What follows the function, a comment of the next one, stays.
            line=part.split('\n',1)[0]
            end=len(line)+1 if line.endswith(' end') else part.index('\n  end\n')+len('\n  end\n')
            if len(replaced)==1:kept.append(body)
            kept.append(part[end:])
        else:
            if name and name.group(1) in names:raise ValueError(component+' defines '+name.group(1)+' again')
            kept.append(part)
    if replaced!=set(wanted):raise ValueError('the compiler source has no '+' '.join(sorted(set(wanted)-replaced)))
    return ''.join(kept)


def darwin(text):
    """The source (not compacted) of the compiler that makes macOS programs:
    SHA-256 as native-sha.alc has it."""
    return swapped(text,'native-sha.alc',{'sh_tables','sh_blocks'})


def fast(text):
    """The source (not compacted) for a compiler of this repository: the
    arithmetic of native-fast.alc, which the seed frontend does not take."""
    body=(ROOT/'implementations/alchem/native-fast.alc').read_text().split('  # Native smoke test;',1)[0]
    return swapped(text,'native-fast.alc',set(re.findall(r'^  def (\w+)\(',body,re.M))&set(re.findall(r'^  def (\w+)\(',text,re.M)))


if __name__=='__main__':raise SystemExit('bootstrap-alchem-compiler.py is a module: source_text assembles the compiler source the pinned release builds')
