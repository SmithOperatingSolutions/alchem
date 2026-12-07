#!/usr/bin/env python3
"""Real code and source metadata across 16 MiB of source, where a position takes its fourth byte; the input limit."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import resource
import subprocess
import time
import tempfile
import sys
from self_hosted_components import verify_program

LIMIT=1073740799
# Where a position was three bytes: the last source that fitted, and the first that did not.
OLD=16776191
OVER=b'E_RUNTIME_INPUT: input exceeds byte limit\n'
REJECTED=b'E_COMPILE: invalid or unsupported Alchem function program\n'


def program(padding):
    return 'defmodule M do\n'+('# padding\n'*(padding//10))+'def answer(): integer do value=40\n value+2 end\ndef main() do System.halt(answer()) end\nend\n'


# A call chain through functions spread over the source: a for, an if used as
# a value, a for with two generators and a filter, and a failure after
# two-byte characters on the last function's line. The spacers keep the lines
# of the pinned compiler's generated code inside each function's own stretch.
SPACER='#\n'*24
LATE=['defmodule M do\n',
      'def f3(n: integer): integer do\n text = "late é"\n seen = for x <- [n], y <- [x + 1], x < y do\n  f2(y) + String.length(text)\n end\n Enum.count(seen) + 6\nend\n'+SPACER,
      'def f1(n: integer): integer do\n total = for x <- [n, n + 1] do\n  f0(x) + 1\n end\n Enum.count(total)\nend\n'+SPACER,
      'def f2(n: integer): integer do\n value = if n > 0 do\n  f1(n) + 1\n else\n  0\n end\n value * 2\nend\n'+SPACER,
      'def main() do\n IO.puts("start")\n System.halt(f3(1))\nend\n'+SPACER,
      'def f0(n: integer): integer do\n w = String.length("éé") + div(n, n - n)\n w\nend\n','end\n']
# What the pinned compiler prints for ''.join(LATE), which it accepts (its own limit is 1 MiB).
LATE_TRACE=('<stdin>:124:28: division by zero\n  at M.f0 (<stdin>:124)\n  at M.f1 <closure> (<stdin>:35)\n  at M.f1 <closure> (<stdin>:36)\n'
            '  at M.f1 <closure> (<stdin>:36)\n  at M.f1 (<stdin>:40)\n  at M.f2 <closure> (<stdin>:65)\n  at M.f2 (<stdin>:64)\n'
            '  at M.f3 <closure> (<stdin>:5)\n  at M.f3 <closure> (<stdin>:6)\n  at M.f3 <closure> (<stdin>:9)\n  at M.f3 <closure> (<stdin>:6)\n'
            '  at M.f3 (<stdin>:12)\n  at M.main (<stdin>:97)\n')


def late_program(total):
    """LATE with comment lines between its functions up to total bytes, and the
    trace it must end with: the pinned one with every line moved by the
    padding before it."""
    base=''.join(LATE)
    if not total:return base,LATE_TRACE
    room=total-len(base.encode());gaps=len(LATE)-3;each=room//gaps
    out=[LATE[0]];shift=[0]*LATE[0].count('\n');added=0
    for index,block in enumerate(LATE[1:-1]):
        if index>0:
            size=each if index<gaps else room-each*(gaps-1)
            pad='# padding\n'*(size//10);pad+=' '*(size-len(pad));out.append(pad);added+=pad.count('\n')
        out.append(block);shift+=[added]*block.count('\n')
    out.append(LATE[-1]);shift+=[added]
    text=''.join(out);assert len(text.encode())==total,(len(text.encode()),total)
    return text,re.sub(r'<stdin>:(\d+)',lambda m:'<stdin>:%d'%(int(m.group(1))+shift[int(m.group(1))-1]),LATE_TRACE)


def deep_conds(levels):
    """A for whose body ends in conds of 249 arms nested in their last arms: the
    pinned compiler's generated code puts the generator 249 lines further for each."""
    def cond(level,indent):
        pad=' '*indent
        arms=''.join(f'{pad} x == {1000+i} -> {i}\n' for i in range(248))
        inner=f'{pad}  div(x, x - x)\n' if level==0 else cond(level-1,indent+2)
        return f'{pad}cond do\n{arms}{pad} true ->\n{inner}{pad}end\n'
    return 'defmodule M do\ndef f(n: integer): integer do\n seen = for x <- [n] do\n'+cond(levels-1,2)+' end\n Enum.count(seen)\nend\ndef main() do\n System.halt(f(1))\nend\nend\n'


# The pinned compiler's trace for deep_conds(3): the generator stands 745 lines
# past the body's last statement and the function 749, more than the 127 a
# 32-bit immediate holds above a 24-bit position.
DEEP_TRACE=('<stdin>:754:9: division by zero\n  at M.f <closure> (<stdin>:754)\n  at M.f <closure> (<stdin>:1499)\n'
            '  at M.f <closure> (<stdin>:5)\n  at M.f (<stdin>:1503)\n  at M.main (<stdin>:762)\n')


def deep(compiler,root,total):
    source=deep_conds(3);source=' '*(total-len(source))+source
    built=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=300)
    assert (built.returncode,built.stderr)==(0,b''),('deep line count compile',total,built.returncode,built.stderr)
    out=root/f'deep-{total}';out.unlink(missing_ok=True);out.write_bytes(built.stdout);out.chmod(0o700)
    run=started(out)
    assert (run.returncode,run.stdout,run.stderr.decode())==(1,b'',DEEP_TRACE),('deep line count',total,run.returncode,run.stderr)


def started(out):
    """Run a program this process has just written. Another thread's fork may
    still hold the file open for writing for a moment (ETXTBSY)."""
    for attempt in range(200):
        try:return subprocess.run([str(out)],capture_output=True,env={'PATH':''},timeout=120)
        except OSError as error:
            if error.errno!=26 or attempt==199:raise
            time.sleep(0.02)


def traced(compiler,root,total):
    source,trace=late_program(total)
    built=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=300)
    assert (built.returncode,built.stderr)==(0,b''),('late trace compile',total,built.returncode,built.stderr)
    out=root/f'late-{total}';out.unlink(missing_ok=True);out.write_bytes(built.stdout);out.chmod(0o700)
    run=started(out)
    assert (run.returncode,run.stdout,run.stderr.decode())==(1,b'start\n',trace),('late trace',total,run.returncode,run.stdout,run.stderr,trace)
    return trace


# What is rewritten before it is compiled (spec/alchem-macros.md): macros, a
# block given to one, a protocol, a clause-style fn and an HTML template, and
# a failure inside an expansion.
REWRITTEN=['defmodule M do\n'
           '  defmacro square(value) do\n    quote do\n      unquote(value) * unquote(value)\n    end\n  end\n'
           '  defmacro wrap(do: body) do\n    quote do\n      IO.puts("before")\n      unquote(body)\n      IO.puts("after")\n    end\n  end\n'
           '  defmacro over(value) do\n    quote do\n      div(unquote(value), unquote(value) - unquote(value))\n    end\n  end\n'
           '  defprotocol Count do\n    def deep(value): integer\n  end\n'
           '  defimpl Count, for: integer do\n    def deep(n): integer do\n      if n == 0 do 0 else 1 + Count.deep(n - 1) end\n    end\n  end\n'
           '  def pick(f: fn[integer, string], x: integer): string do\n    f(x)\n  end\n',
           '  def fail(n: integer): integer do\n    over(square(n))\n  end\n'
           '  def main() do\n    IO.puts(Integer.to_string(square(7)))\n    wrap() do\n      IO.puts(Integer.to_string(Count.deep(3)))\n    end\n'
           '    IO.puts(pick(fn\n      1 -> "a"\n      n when n > 5 -> "b"\n      _ -> "c"\n    end, 9))\n'
           '    IO.puts(Markup.to_string(~h"<p>#{Integer.to_string(square(3))}</p>"))\n    IO.puts(Integer.to_string(fail(2)))\n  end\nend\n']
REWRITTEN_OUT=b'49\nbefore\n3\nafter\nb\n<p>9</p>\n'
# A file of tests: a describe block, a test that passes and one that does not.
TESTS='defmodule T do\n  describe "sums" do\n    test "adds" do\n      assert(1 + 1 == 2)\n    end\n    test "fails" do\n      assert(1 + 1 == 3)\n    end\n  end\nend\n'
BLANK=' '*79+'\n'


def unmoved(text,first,lines):
    """text with every line number past first taken back by lines."""
    return re.sub(rb':(\d+)',lambda m:b':%d'%(int(m.group(1))-lines) if int(m.group(1))>first+lines else m.group(0),text)


def ran(compiler,root,name,source):
    built=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=600)
    assert (built.returncode,built.stderr)==(0,b''),(name,'compile',len(source),built.returncode,built.stderr)
    out=root/name;out.unlink(missing_ok=True);out.write_bytes(built.stdout);out.chmod(0o700)
    run=started(out)
    return run.returncode,run.stdout,run.stderr


def rewritten(compiler,root,name,parts,front,middle):
    """parts with front blank lines before them and middle between the first and
    the rest: what the program does is what it does with none, every line moved."""
    # A name of its own: two of these run at a time, and one would write the
    # program the other is running (ETXTBSY).
    plain=ran(compiler,root,name+f'-plain-{front}-{middle}',''.join(parts))
    moved=ran(compiler,root,name+f'-{front}-{middle}',BLANK*front+parts[0]+BLANK*middle+''.join(parts[1:]))
    first=parts[0].count('\n')
    back=lambda text:unmoved(unmoved(text,first+front,middle),0,front)
    assert (moved[0],back(moved[1]),back(moved[2]))==plain,(name,front,middle,plain,moved)
    return plain


def long_comment(compiler,root,size):
    """One comment line of size bytes after a statement, and under 8 MiB before
    the program and in the module too (a comment's scan stopped at 4 MiB)."""
    line='#'+'c'*(size-1)+'\n';short=line if size<8388608 else '# c\n'
    source=short+'defmodule M do\n'+short+'  def main() do\n    value = 40 '+line+'    System.halt(value + 2)\n  end\nend\n'
    assert ran(compiler,root,f'comment-{size}',source)==(42,b'',b''),('comment line',size)


# A declared type is named in a type by where it is declared, so those bytes may
# be any value, a type's tag among them: a generic call with a library type
# (Markup) as its argument was refused when one was 26 or 29.
PLACED='defmodule T do\n  def main() do\n    a = Markup.template("0123456789abcdef", ["b", ""], [Markup.of(1)])\n    IO.puts(inspect(Enum.member?([a], a)))\n  end\nend\n'


def placed(compiler,size):
    """PLACED behind size bytes of blank lines compiles."""
    blank=(BLANK*(size//80)+(' '*(size%80-1)+'\n' if size%80 else '')).encode()
    built=subprocess.run([str(compiler)],input=blank+PLACED.encode(),capture_output=True,env={'PATH':''},timeout=120)
    assert built.returncode==0 and built.stderr==b'' and built.stdout,('a declared type at any place',size,built.returncode,built.stderr)
    return built.stdout


def long_words(compiler,root):
    """A megabyte of one letter in a string and in a comment, for each letter a
    word the compiler searches a text for starts with: the search read the
    token at every byte of the run, a megabyte each time (minutes for 100,000
    bytes). A name of 200,000 bytes for a function and for a module, which
    showing the name went into a call deep for; and a name of 16 MiB, which
    is refused (a record holds a name's length in three bytes)."""
    for letter in 'SiFGIJnrs':
        run=letter*1048576
        source='defmodule M do\n  # '+run+'\n  def main() do\n    IO.puts(Integer.to_string(byte_size("'+run+'")))\n  end\nend\n'
        built=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120)
        assert (built.returncode,built.stderr)==(0,b''),('a megabyte of',letter,built.returncode,built.stderr)
    assert ran(compiler,root,'letters',source)==(0,b'1048576\n',b''),'a megabyte of one letter'
    name='f'*200000
    source='defmodule A'+name+' do\n  def '+name+'(n: integer): integer do\n    div(n, n - n)\n  end\n  def main() do\n    System.halt('+name+'(1))\n  end\nend\n'
    status,out,err=ran(compiler,root,'names',source)
    assert (status,out)==(1,b'') and err==('<stdin>:3:5: division by zero\n  at A%s.%s (<stdin>:3)\n  at A%s.main (<stdin>:6)\n'%(name,name,name)).encode(),('long names',status,err[:80],err[-80:])
    # A name of 254 bytes has its length in a byte of the trace's table, a longer one in four.
    for size in [253,254,255,256]:
        name='g'*(size-2);source='defmodule A do\n  def '+name+'(n: integer): integer do\n    div(n, n - n)\n  end\n  def main() do\n    System.halt('+name+'(1))\n  end\nend\n'
        assert ran(compiler,root,'named',source)==(1,b'',('<stdin>:3:5: division by zero\n  at A.%s (<stdin>:3)\n  at A.main (<stdin>:6)\n'%name).encode()),('a name of',size)
    for size,status in [(16777215,0),(16777216,65)]:
        source='defmodule M do\n  def main() do\n    '+'v'*size+' = 42\n    System.halt(0)\n  end\nend\n'
        built=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=300)
        assert (built.returncode,built.stderr,bool(built.stdout))==(status,REJECTED if status else b'',status==0),('a name of',size,built.returncode,built.stderr)


def verify(compiler):
    with tempfile.TemporaryDirectory(prefix='alchem-source-capacity-') as d:
        root=Path(d)
        for size in [65520,65540,131072,262144]:
            source=program(size)
            verify_program(source,compiler,root,('source capacity',len(source)),42)
        base=program(0);remaining=OLD-len(base.encode());prefix='# padding\n'*(remaining//10)+' '*(remaining%10)
        exact=base.replace('def answer()',prefix+'def answer()',1)
        assert len(exact.encode())==OLD
        def exact_runs():
            built=subprocess.run([str(compiler)],input=exact.encode(),capture_output=True,env={'PATH':''},timeout=300)
            assert (built.returncode,built.stderr)==(0,b''),('exact limit compile',built.returncode,built.stderr)
            out=root/'exact';out.unlink(missing_ok=True);out.write_bytes(built.stdout);out.chmod(0o700)
            run=started(out)
            assert (run.returncode,run.stdout,run.stderr)==(42,b'',b''),('exact limit run',run)
        def refused(bad,message):
            result=subprocess.run([str(compiler)],input=bad.encode(),capture_output=True,env={'PATH':''},timeout=300)
            assert (result.returncode,result.stdout,result.stderr)==(65,b'',message),('capacity rejection',len(bad),result.returncode,result.stderr)
        def past(size,status):
            """A source one byte past the old limit, and further, compiles and runs."""
            source=program(0).replace('def answer()','# padding\n'*((size-len(base.encode()))//10)+'def answer()',1)
            built=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=600)
            assert (built.returncode,built.stderr)==(0,b''),('past the old limit',size,built.returncode,built.stderr)
            out=root/f'past-{size}';out.unlink(missing_ok=True);out.write_bytes(built.stdout);out.chmod(0o700)
            run=started(out)
            assert (run.returncode,run.stdout,run.stderr)==(status,b'',b''),('past the old limit run',size,run)
        def over():
            """One byte more than the limit is refused as it is read: the bytes are
            written as the compiler takes them, and it stops taking them."""
            child=subprocess.Popen([str(compiler)],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,env={'PATH':''})
            block=b' '*(1<<20);left=LIMIT+1
            try:
                while left>0:
                    child.stdin.write(block[:left]);left-=min(left,len(block))
                child.stdin.close()
            except (BrokenPipeError,OSError):pass
            out,err=child.stdout.read(),child.stderr.read();status=child.wait(timeout=300)
            assert (status,out,err)==(65,b'',OVER),('input limit',status,err[:200])
        # The large sources are compiled side by side: each takes seconds. Positions
        # past 1, 2, 3, 4, 8 and 12 MiB carry bits 20 to 23, all of a position's
        # 24 (a value's flags are a byte of their own); the trace word keeps a
        # for's lines above bit 23.
        with ThreadPoolExecutor(4) as pool:
            jobs=[pool.submit(traced,compiler,root,total) for total in [0,1048575,1048577,2097200,3200000,4194305,8388609,12582913,OLD]]
            jobs+=[pool.submit(deep,compiler,root,0),pool.submit(deep,compiler,root,OLD),pool.submit(exact_runs),
                   pool.submit(refused,exact.replace('value+2','missing',1),REJECTED)]
            results=[job.result() for job in jobs]
        last=results[8]
        assert last.startswith('<stdin>:1677672:28: division by zero\n  at M.f0 (<stdin>:1677672)\n') and last.endswith('  at M.main (<stdin>:1258258)\n'),last
        # Past 16 MiB a position has a fourth byte, and a frame's word its lines
        # above bit 31 (the trace routine is told: nz_routine): the same program
        # with its functions further apart, a for whose lines pass the 127 a
        # sign-extended immediate holds, and sources that only run. Two at a
        # time: each takes two to three GB.
        with ThreadPoolExecutor(2) as pool:
            jobs=[pool.submit(traced,compiler,root,total) for total in [OLD+2,16777217,20971521]]
            jobs+=[pool.submit(deep,compiler,root,OLD+1026),pool.submit(deep,compiler,root,20971521),pool.submit(past,OLD+1,42),pool.submit(past,25165825,42),pool.submit(over)]
            wide=[job.result() for job in jobs]
        assert int(wide[2].split(':')[1])>2000000,wide[2][:200]
        # What is rewritten keeps its places in four bytes too: the same program
        # with 16 MiB of blank lines before it, between its macros and their
        # calls, and both; a file of tests, also behind the 200,000 bytes that
        # once walked a describe block a byte at a time; a comment line past 4 MiB
        # and one past 16.
        far=209716
        with ThreadPoolExecutor(2) as pool:
            jobs=[pool.submit(rewritten,compiler,root,'rewritten',REWRITTEN,front,middle) for front,middle in [(far,0),(0,far),(far,far)]]
            jobs+=[pool.submit(rewritten,compiler,root,'tests',[TESTS],front,0) for front in [2500,far]]
            jobs+=[pool.submit(long_comment,compiler,root,size) for size in [4194321,16777217]]
            moved=[job.result() for job in jobs]
        assert moved[0][0]==1 and moved[0][1].startswith(REWRITTEN_OUT) and b'division by zero' in moved[0][2] and b'M.fail' in moved[0][2],moved[0]
        assert moved[3][0]==1 and moved[3][1].startswith(b'.F\n\n  1) test sums fails (T)\n     <stdin>:6\n     <stdin>:7:7: assertion failed\n'),moved[3]
        long_words(compiler,root)
        # Every value of the low byte of a library type's place, and of the next.
        with ThreadPoolExecutor(4) as pool:
            images=list(pool.map(lambda size:placed(compiler,size),[size for low in range(256) for size in (low,low*256)]))
        out=root/'placed';out.write_bytes(images[-1]);out.chmod(0o700)
        run=started(out)
        assert (run.returncode,run.stdout,run.stderr)==(0,b'true\n',b''),('a declared type at any place',run)
        # The compiler's arena is every program's: 16 GiB reserved lazily, halved
        # until the system grants it down to 4 MiB, and collected, so a small
        # address space is enough for a small program: 3 GiB and 32 MiB are,
        # 6 MiB is not (exit 71).
        for space,status in [(3<<30,0),(32<<20,0),(6<<20,71)]:
            result=subprocess.run([str(compiler)],input=program(0).encode(),capture_output=True,env={'PATH':''},timeout=120,preexec_fn=lambda:resource.setrlimit(resource.RLIMIT_AS,(space,space)))
            assert result.returncode==status and bool(result.stdout)==(status==0),('arena under an address-space limit',space,result.returncode,result.stderr)
        source=program(65540).replace('value=40\n value+2','text="é"\n if String.length(text) == 1 do 42 else 7 end')
        verify_program(source,compiler,root,'late Unicode/source cursor',42)
        # An image beyond 16 MiB whose one function holds more than 16 MiB of code
        # (lengths and the image size are 32-bit fields): 140000 statements
        # (a string literal is no longer copied where it is used, so each is 128 bytes).
        lines=140000
        source='defmodule M do\ndef f(n: integer): integer do\n if n == 0 do 5 else\n'+'IO.puts("7")\n'*lines+' 1 end\nend\ndef g(n: integer): integer do n * 2 end\ndef main() do System.halt(f(0) + g(f(0))) end\nend\n'
        built=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=300)
        assert (built.returncode,built.stderr)==(0,b''),('large image',built.returncode,built.stderr)
        assert len(built.stdout)>(16<<20)+1000000,('large image size',len(built.stdout))
        out=root/'large';out.unlink(missing_ok=True);out.write_bytes(built.stdout);out.chmod(0o700)
        run=started(out)
        assert (run.returncode,run.stdout,run.stderr)==(15,b'',b''),('large image run',run.returncode,len(run.stdout))
        # 100 functions of about 13KB each (100 statements of 128 bytes), the last ones called above the 1 MiB mark.
        count=100;lines=100
        body=lambda i:f'def f{i}(n: integer): integer do if n == 0 do {i} else\n'+f'IO.puts("{i}")\n'*lines+' 1 end end\n'
        source='defmodule M do\n'+''.join(body(i) for i in range(count))+f'def main() do System.halt(f{count-1}(0) + f0(0) + f{count-1}(1) - {count-42}) end\nend\n'
        small=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120)
        assert (small.returncode,small.stderr)==(0,b''),('1 MiB image',small.returncode,small.stderr)
        assert len(small.stdout)>(1<<20)+200000,('1 MiB image size',len(small.stdout))
        assert subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120).stdout==small.stdout,'image determinism'
        out=root/'calls';out.unlink(missing_ok=True);out.write_bytes(small.stdout);out.chmod(0o700)
        run=started(out)
        assert (run.returncode,run.stdout,run.stderr)==(42,f'{count-1}\n'.encode()*lines,b''),('1 MiB image run',run.returncode,len(run.stdout))
    print(f'PASS widened source cursors: declarations, bindings, calls, Unicode and failure traces up to {OLD} bytes and past 16 MiB, refusal past the {LIMIT}-byte limit; a {len(built.stdout)}-byte image with one function above 16 MiB')


if __name__=='__main__':verify(Path(sys.argv[1]).resolve())
