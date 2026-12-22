#!/usr/bin/env python3
"""Multi-module programs: bundled imports, qualified calls and their rules."""
from concurrent.futures import ThreadPoolExecutor
import importlib.util
from pathlib import Path
import subprocess
import sys
import tempfile
from run import FUNCTION_LIMIT,at_limit
import threads

ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('alchem_bundle',ROOT/'scripts/bundle-alchem.py')
bundler=importlib.util.module_from_spec(spec);spec.loader.exec_module(bundler)
spec=importlib.util.spec_from_file_location('build_alchem',ROOT/'scripts/build-alchem.py')
builder=importlib.util.module_from_spec(spec);spec.loader.exec_module(builder)

UTIL='defmodule Util do\n  def twice(n: integer): integer do\n    n * 2\n  end\n\n  defp hidden(n: integer): integer do\n    n\n  end\nend\n'
MATH='defmodule Math do\n  import "util.alc"\n\n  def double(n: integer): integer do\n    Util.twice(n)\n  end\n\n  defp secret(n: integer): integer do\n    n\n  end\n\n  def helper(n: integer): integer do\n    secret(n) + 1\n  end\nend\n'


def app(imports,body,extra=''):
    lines=''.join(f'  import "{path}"\n' for path in imports)
    return 'defmodule App do\n'+lines+extra+'  def main() do\n'+''.join(f'    {line}\n' for line in body)+'    System.halt(0)\n  end\nend\n'


def padded(text,size):
    """text with a comment line that makes it size bytes."""
    return text+'#'*(size-len(text)-1)+'\n'


def lined(text,size):
    """text with comment lines of 71 bytes, and a last shorter one, that make it size bytes."""
    rest=size-len(text)
    return text+('#'*70+'\n')*(rest//71)+('#'*(rest%71-1)+'\n' if rest%71 else '')


def long(text,size):
    """The same for a file too long to hold here: write() makes it in pieces."""
    return (text,size)


# (files, stdout): outcomes confirmed against the pinned upstream `alchem run`.
PROJECTS=[
    ({'app.alc':app(['lib/math.alc'],['IO.puts(Integer.to_string(Math.double(21)))','IO.puts(Integer.to_string(double(1)))','IO.puts(Integer.to_string(Math.helper(1)))'],
                    '  def double(n: integer): integer do\n    n + 100\n  end\n\n'),'lib/math.alc':MATH,'lib/util.alc':UTIL},b'42\n101\n2\n'),
    ({'app.alc':app(['lib/math.alc','lib/math.alc','lib/util.alc'],['IO.puts(Integer.to_string(Math.double(1) + Util.twice(1)))']),'lib/math.alc':MATH,'lib/util.alc':UTIL},b'4\n'),
    ({'app.alc':app(['util.alc'],['IO.puts(Integer.to_string(App.f(1) + Util.twice(1)))'],'  def f(n: integer): integer do\n    n\n  end\n\n'),'util.alc':UTIL},b'3\n'),
    # Imports may follow functions, and paths are relative to the importing file.
    ({'src/app.alc':'defmodule App do\n  def f(n: integer): integer do\n    Util.twice(n)\n  end\n\n  import "../shared/util.alc"\n\n  def main() do\n    IO.puts(Integer.to_string(f(1)))\n    System.halt(0)\n  end\nend\n',
      'shared/util.alc':UTIL},b'2\n'),
    # References and captures of imported functions.
    ({'app.alc':app(['util.alc'],['IO.puts(Integer.to_string(Enum.sum(Enum.map([1, 2], &Util.twice)) + Enum.sum(Enum.map([1, 2], &Util.twice/1))))',
                                  'IO.puts(Integer.to_string(Enum.sum(Enum.map([1, 2], &Util.twice(&1 + 1))) + Enum.sum(Enum.map([1, 2], &twice/1))))','f = &Util.twice/1','IO.puts(Integer.to_string(f(4)))'],
                    '  def twice(n: integer): integer do\n    n + 100\n  end\n\n'),'util.alc':UTIL},b'12\n213\n8\n'),
    # Generic functions of an imported module, called and referenced with and without arity.
    ({'app.alc':app(['kept.alc'],['f: fn[string, string] = &Kept.keep/1','g: fn[list[integer], list[integer], boolean] = &Kept.equal','IO.puts(f("q") <> Kept.keep("k") <> Integer.to_string(Kept.keep(7)))',
                                 'IO.puts(if g([1], [1]) and Kept.equal("a", "a") and Kept.equal({1, "x"}, {1, "y"}) == false do "yes" else "no" end)']),
      'kept.alc':'defmodule Kept do\n  def keep(x: t): t do\n    x\n  end\n\n  def equal(x: t, y: t): boolean do\n    x == y\n  end\n\n  defp secret(x: t): t do\n    x\n  end\nend\n'},b'qk7\nyes\n'),
    # A diamond: both branches import the same file, which is bundled once.
    ({'app.alc':app(['a.alc','b.alc'],['IO.puts(A.name() <> B.name())']),
      'a.alc':'defmodule A do\n  import "tagger.alc"\n\n  def name(): string do\n    "a" <> Tagger.tag()\n  end\nend\n',
      'b.alc':'defmodule B do\n  import "tagger.alc"\n\n  def name(): string do\n    "b" <> Tagger.tag()\n  end\nend\n',
      'tagger.alc':'defmodule Tagger do\n  def tag(): string do\n    "!"\n  end\nend\n'},b'a!b!\n'),
    # A file of 1 MiB, the most the pinned compiler reads, one of 3 MiB, and one past the 16 MiB File.read once gave: a file may be as long as a program (UNBUNDLED).
    ({'app.alc':app(['big.alc'],['IO.puts(Integer.to_string(Util.twice(1)))']),'big.alc':padded(UTIL,1048576)},b'2\n'),
    ({'app.alc':app(['big.alc'],['IO.puts(Integer.to_string(Util.twice(2)))']),'big.alc':padded(UTIL,3145728)},b'4\n'),
    ({'app.alc':app(['big.alc'],['IO.puts(Integer.to_string(Util.twice(3)))']),'big.alc':lined(UTIL,16777217)},b'6\n'),
]
# Compiler rejections (exit65) for bundles that break a visibility rule.
REJECTED=[
    ({'app.alc':app(['lib/math.alc'],['IO.puts(Integer.to_string(Math.secret(1)))']),'lib/math.alc':MATH,'lib/util.alc':UTIL},'private function'),
    ({'app.alc':app(['lib/math.alc'],['IO.puts(Integer.to_string(helper(1)))']),'lib/math.alc':MATH,'lib/util.alc':UTIL},'unqualified imported function'),
    ({'app.alc':app(['lib/math.alc'],['IO.puts(Integer.to_string(Util.twice(1)))']),'lib/math.alc':MATH,'lib/util.alc':UTIL},'transitive import'),
    ({'app.alc':app([],['IO.puts(Integer.to_string(Math.double(1)))'])},'module not imported'),
    ({'app.alc':app(['util.alc'],['IO.puts(Integer.to_string(Util.twice(1, 2)))']),'util.alc':UTIL},'wrong arity'),
    ({'app.alc':app(['util.alc'],['IO.puts(Util.twice(1))']),'util.alc':UTIL},'wrong type'),
    ({'app.alc':app(['lib/math.alc'],['IO.puts(Integer.to_string(Enum.sum(Enum.map([1], &Math.secret/1))))']),'lib/math.alc':MATH,'lib/util.alc':UTIL},'reference to a private function'),
    ({'app.alc':app(['lib/math.alc'],['IO.puts(Integer.to_string(Enum.sum(Enum.map([1], &Util.twice/1))))']),'lib/math.alc':MATH,'lib/util.alc':UTIL},'reference through a transitive import'),
    ({'app.alc':app(['util.alc'],['IO.puts(Integer.to_string(Enum.sum(Enum.map([1], &Util.twice/2))))']),'util.alc':UTIL},'reference with the wrong arity'),
]
# Bundler errors, as the pinned compiler reports them before compiling.
UNBUNDLED=[
    ({'app.alc':app(['nope.alc'],['IO.puts("x")'])},'No such file'),
    ({'app.alc':app(['lib/cyc.alc'],['IO.puts("x")']),'lib/cyc.alc':'defmodule Cyc do\n  import "../app.alc"\n\n  def f(n: integer): integer do\n    n\n  end\nend\n'},'import cycle'),
    ({'app.alc':app(['util.alc','other.alc'],['IO.puts("x")']),'util.alc':UTIL,'other.alc':UTIL},'duplicate module Util'),
    ({'app.alc':app(['tool.alc'],['IO.puts("x")']),'tool.alc':'defmodule Tool do\n  def main() do\n    System.halt(1)\n  end\nend\n'},'imported modules cannot define main'),
    # No file is longer than a program may be (1,073,740,799 bytes: the pinned
    # compiler reads none over 1 MiB), imported or the entry.
    ({'app.alc':app(['big.alc'],['IO.puts("x")']),'big.alc':long(UTIL,1073740800)},'read source: source exceeds 1073740799 bytes'),
    ({'app.alc':long(app([],['IO.puts("x")']),1073740800)},'read source: source exceeds 1073740799 bytes'),
]
ONE='defmodule Util do def twice(n: integer): integer do n * 2 end end'
# Raw bundle text the compiler must reject.
INVALID=[
    'defmodule App do def main() do System.halt(1) end end '+ONE+' '+ONE,
    'defmodule App do def main() do System.halt(1) end end defmodule B do def main() do System.halt(2) end end',
    ONE,
    'defmodule App do\nimport "util.alc"\n def main() do System.halt(1) end end',
    'defmodule App do def main() do System.halt(1) end\nimport "module:Util"\n end '+ONE,
    'defmodule App do def main() do System.halt(1) end end defmodule String do def f(n: integer): integer do n end end',
    'defmodule App do def main() do System.halt(1) end end defmodule Registry do def f(n: integer): integer do n end end',
    'defmodule Path do def main() do System.halt(1) end end',
    'defmodule App do def main() do System.halt(1) end end junk',
    'defmodule App do def main() do System.halt(App.main()) end end',
    'defmodule App do\nimport "module:Nope"\n def main() do System.halt(Nope.f(1)) end end',
    'defmodule App do\nimport "module:Util"\n def main() do System.halt(Util.twice) end end '+ONE,
    'defmodule App do\nimport "module:"\n def main() do System.halt(1) end end',
]


# What tools/alchem-bundle.alc reports on standard error for each UNBUNDLED project.
NATIVE_ERRORS=['no such file or directory','import cycle','duplicate module Util','imported modules cannot define main','big.alc: read source: source exceeds 1073740799 bytes','app.alc: read source: source exceeds 1073740799 bytes']


def native_bundler(compiler,base):
    """tools/alchem-bundle.alc built by the compiler under test, and the jobs
    that hold it to the Python bundler: the same bundles for every project
    and path spelling, and its errors. The jobs are independent; the gate
    runs them beside its others and checks them first."""
    tool=base/'alchem-bundle';builder.build_bundler(compiler,base/'made');threads.executable(tool,(base/'made').read_bytes())
    def project(index,files):
        entry=write(base/f'native{index}',files)
        want=bundler.bundle(entry)
        for argument,cwd in [(str(entry),None),(entry.name,entry.parent),('./'+entry.name,entry.parent),('../'+entry.parent.name+'/'+entry.name,entry.parent)]:
            done=threads.run([str(tool),argument],capture_output=True,cwd=cwd,env={'PATH':''},timeout=120)
            assert (done.returncode,done.stdout,done.stderr)==(0,want,b''),('native bundle',index,argument,done.returncode,done.stderr)
    def error(index,files,message):
        done=threads.run([str(tool),str(write(base/f'unbundled-native{index}',files))],capture_output=True,env={'PATH':''},timeout=120)
        assert (done.returncode,done.stdout)==(1,b'') and done.stderr.startswith(b'E_BUNDLE: ') and message.encode() in done.stderr,('native bundler error',message,done)
    def usage():
        for arguments in [[],['a.alc','b.alc'],['--locked']]:
            done=threads.run([str(tool)]+arguments,capture_output=True,env={'PATH':''},timeout=120)
            assert (done.returncode,done.stdout,done.stderr)==(2,b'',b'Usage: alchem-bundle [--locked] ENTRY.alc\n'),('native bundler usage',done)
    def odd():
        # Header forms: a name containing "do", a one-line module, a comment before the header, CRLF lines.
        files={'app.alc':'# defmodule lower do\r\ndefmodule Window do\r\n  import "domino.alc"\r\n  def main() do\r\n    System.halt(Domino.double(21))\r\n  end\r\nend\r\n',
               'domino.alc':'defmodule Domino do def double(n: integer): integer do n * 2 end end'}
        entry=write(base/'nativeodd',files)
        done=threads.run([str(tool),str(entry)],capture_output=True,env={'PATH':''},timeout=120)
        assert (done.returncode,done.stdout,done.stderr)==(0,bundler.bundle(entry),b''),('native bundle header forms',done)
    jobs=[(lambda i=i,f=f:project(i,f)) for i,(f,_) in enumerate(PROJECTS+REJECTED)]
    jobs+=[(lambda i=i,f=f,m=m:error(i,f,m)) for i,((f,_),m) in enumerate(zip(UNBUNDLED,NATIVE_ERRORS))]
    jobs+=[usage,odd]
    return tool,4*len(PROJECTS+REJECTED)+1,jobs


def write(root,files):
    for name,text in files.items():
        path=root/name;path.parent.mkdir(parents=True,exist_ok=True)
        if isinstance(text,str):path.write_text(text);continue
        text,size=text;left=size-len(text)-1
        if path.exists() and path.stat().st_size==size:continue    # made for the other bundler
        with open(path,'w') as out:
            out.write(text)
            while left:
                piece=min(left,1<<20);out.write('#'*piece);left-=piece
            out.write('\n')
    return root/next(iter(files))


def verify(compiler):
    with tempfile.TemporaryDirectory(prefix='alchem-modules-') as d:
        base=Path(d)
        def compiled(source):
            return threads.run([str(compiler)],input=source,capture_output=True,env={'PATH':''},timeout=120)
        def run(source,label):
            # The program and the same compile again, for determinism, at once.
            with ThreadPoolExecutor(2) as twice:
                result,again=twice.map(compiled,[source,source])
            assert (result.returncode,result.stderr)==(0,b''),(label,result.returncode,result.stderr)
            assert again.stdout==result.stdout,(label,'determinism')
            out=base/f'out-{abs(hash(str(label)))}';threads.executable(out,result.stdout)
            return threads.run([str(out)],capture_output=True,env={'PATH':''},timeout=120)
        tool,bundles,native=native_bundler(compiler,base)
        # The cases are independent programs: they are built and run side by
        # side (harness/threads.py), and checked in the order written here.
        def project(index,files,stdout):
            entry=write(base/f'project{index}',files)
            done=run(bundler.bundle(entry),('project',index))
            assert (done.returncode,done.stdout,done.stderr)==(0,stdout,b''),('project',index,done)
        def native_project(index,files,stdout):
            # The same project with no Python between source files and executable.
            entry=write(base/f'project-native{index}',files)
            done=run(threads.run([str(tool),str(entry)],capture_output=True,env={'PATH':''},timeout=120).stdout,('native project',index))
            assert (done.returncode,done.stdout,done.stderr)==(0,stdout,b''),('native project',index,done)
        def rejected(index,files,label):
            result=compiled(bundler.bundle(write(base/f'rejected{index}',files)))
            assert (result.returncode,result.stdout)==(65,b''),(label,result.returncode)
        def unbundled(index,files,message):
            try:bundler.bundle(write(base/f'unbundled{index}',files))
            except bundler.BundleError as error:assert message in str(error),(message,str(error))
            else:raise AssertionError(('bundler accepted',message))
        def invalid(source):
            result=compiled(source.encode())
            assert (result.returncode,result.stdout)==(65,b''),(source[:90],result.returncode)
        def names():
            # An unused import of an absent module is harmless; same names coexist.
            done=run(('defmodule App do\nimport "module:Nope"\nimport "module:Util"\n def twice(n: integer): integer do n end def main() do System.halt(twice(1)+Util.twice(20)+1) end end '+ONE).encode(),'names')
            assert done.returncode==42,('same names in two modules',done.returncode)
        def documented():
            # A module of 3,000 documents with no function between them, as
            # a library's whose functions a program does not call is given:
            # more than 1,023 in a row were refused.
            documents='  @doc "Words."\n'*3000
            done=run(('defmodule App do\n import "module:Lib"\n def main() do System.halt(Lib.one()) end end\ndefmodule Lib do\n'+documents+' def one(): integer do 42 end end\n').encode(),'documents in a row')
            assert done.returncode==42,('documents in a row',done.returncode)
        def chained():
            # 200 modules in a chain: each imports and calls the next, one frame per module.
            chain=['defmodule App do\nimport "module:M0"\n def main() do System.halt(M0.next(0)-157) end end\n']
            for i in range(200):
                last=i==199
                imports='' if last else f'import "module:M{i+1}"\n'
                following='n' if last else f'M{i+1}.next(n+1)'
                chain.append(f'defmodule M{i} do\n{imports} def next(n: integer): integer do {following} end defp unused(n: integer): integer do n end end\n')
            done=run(''.join(chain).encode(),'chain')
            assert done.returncode==42,('200-module chain',done.returncode)
        def wide():
            modules=''.join(f'defmodule W{i} do def f(n: integer): integer do n+{i} end end\n' for i in range(300))
            imports=''.join(f'import "module:W{i}"\n' for i in range(0,300,37))
            calls='+'.join(f'W{i}.f(0)' for i in range(0,300,37))
            done=run((f'defmodule App do\n{imports} def main() do System.halt({calls}-{sum(range(0,300,37))}+42) end end\n'+modules).encode(),'wide')
            assert done.returncode==42,('300 modules',done.returncode)
        def five():
            # Five files of about a megabyte each: no file is over the 1 MiB a file may
            # have, and the program is over the 4 MiB positions once held. The pinned
            # compiler runs it (168427).
            n=0;big={}
            for m in range(5):
                lines=[f'defmodule M{m} do']
                while sum(len(l)+1 for l in lines)<1_000_000:
                    body=''.join(f'    y{k} = x + {k} * {n}\n' for k in range(12))
                    lines.append(f'  def f{n}(x: integer): integer do\n{body}    y0 + y11\n  end');n+=1
                lines.append('end');big[f'm{m}.alc']='\n'.join(lines)+'\n'
            imports=''.join(f'  import "m{m}.alc"\n' for m in range(5))
            big={'main.alc':'defmodule Main do\n'+imports+f'  def main() do IO.puts(Integer.to_string(M4.f{n-1}(1) + M0.f0(2))) end\nend\n',**big}
            source=bundler.bundle(write(base/'five',big))
            assert len(source)>5_000_000,len(source)
            done=run(source,'five megabytes')
            assert (done.returncode,done.stdout,done.stderr)==(0,b'168427\n',b''),('five files of a megabyte',done)
        # A table held 65536 records and a module's header is one: 64 modules
        # of 1023 functions filled it, and one function more was rejected. A
        # record's number is three bytes now (harness/past_limit.py): one
        # more runs as well.
        def spread(extra):
            parts=[];each=(FUNCTION_LIMIT+1)//64-1
            for m in range(64):
                count=each if m else each-1+extra
                functions=''.join(f'def f{i}(n: integer): integer do n+1 end ' for i in range(count))
                if m==0:parts.append('defmodule App do\nimport "module:P63"\n '+functions+f'def main() do System.halt(P63.f{each-1}(f0(40))) end end\n')
                else:parts.append(f'defmodule P{m} do '+functions+'end\n')
            return ''.join(parts).encode()
        def filled(extra,label):
            result=at_limit([str(compiler)],input=spread(extra),capture_output=True,env={'PATH':''},timeout=600)
            assert (result.returncode,result.stderr)==(0,b''),(label,result.returncode,result.stderr)
            out=base/f'spread{extra}';threads.executable(out,result.stdout)
            done=threads.run([str(out)],capture_output=True,env={'PATH':''},timeout=10)
            assert done.returncode==42,(label,done.returncode)
        jobs=list(native)
        for i,(f,s) in enumerate(PROJECTS):
            jobs+=[(lambda i=i,f=f,s=s:project(i,f,s)),(lambda i=i,f=f,s=s:native_project(i,f,s))]
        jobs+=[(lambda i=i,f=f,l=l:rejected(i,f,l)) for i,(f,l) in enumerate(REJECTED)]
        jobs+=[(lambda i=i,f=f,m=m:unbundled(i,f,m)) for i,(f,m) in enumerate(UNBUNDLED)]
        jobs+=[(lambda s=s:invalid(s)) for s in INVALID]
        jobs+=[names,documented,chained,wide,five,lambda:filled(0,'65472 functions in 64 modules'),lambda:filled(1,'65473 functions in 64 modules')]
        # The longest start first: the five megabytes, the two tables at their
        # limit, and the largest projects through both bundlers.
        projects=len(native)
        longest=[len(jobs)-3,len(jobs)-2,len(jobs)-1]+[projects+2*i+k for i in sorted(range(len(PROJECTS)),key=lambda i:-sum(len(v) if isinstance(v,str) else v[1] for v in PROJECTS[i][0].values()))[:3] for k in (0,1)]
        with ThreadPoolExecutor(threads.count()) as pool:
            threads.ordered(pool,jobs,first=longest)
    print(f'PASS modules: {len(PROJECTS)} bundled projects, {bundles} bundles by the Alchem-written bundler identical to the Python one and its {len(NATIVE_ERRORS)} errors, {len(REJECTED)} visibility rejections, {len(UNBUNDLED)} bundler errors, {len(INVALID)} invalid bundles, 300-module programs, 3,000 documents in a row, a 5 MB program of five 1 MB files, 65472/65473 functions across 64 modules (65536/65537 table records)')


if __name__=='__main__':verify(Path(sys.argv[1]).resolve())
