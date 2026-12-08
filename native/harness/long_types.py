#!/usr/bin/env python3
"""Types of many parts: structs, tuples and sum types of 254 to 5,000 parts,
whose descriptions (spec/integer-parse-x86_64.s) need a count of more than
a byte and a node, a variant or an offset of more than 16 bits. Each
program is written here, with what it has to print: inspect, JSON.encode
and JSON.decode_as of the type itself and through a type variable, and
the type as a message between nodes and processes (the forms of
native-nodes.alc). With them the other fields of a byte or two that were
checked then: the name of a type variable and the parameters of a function.

    long_types.py COMPILER [RUNNER...]     the programs made by COMPILER, run by RUNNER
    long_types.py --reference COMMAND...   each program as `COMMAND file.alc` runs it
"""
from elixir_forms import charlists, optioned
from pathlib import Path
import subprocess
import sys
import tempfile
import threads
from concurrent.futures import ThreadPoolExecutor
import time


# Values: an integer, a string, a boolean, a list, ('some', v) or 'none',
# ('tuple', [v]), ('struct', name, [(field, v)]), ('variant', type, name, [v]).
def source(v):
    if isinstance(v,bool):return 'true' if v else 'false'
    if isinstance(v,int):return str(v)
    if isinstance(v,str):return 'none' if v=='none' else '"'+v[1:]+'"'
    if isinstance(v,list):return '['+', '.join(source(x) for x in v)+']'
    if v[0]=='some':return 'some('+source(v[1])+')'
    if v[0]=='tuple':return '{'+', '.join(source(x) for x in v[1])+'}'
    if v[0]=='struct':return '%'+v[1]+'{'+', '.join(f'{n}: {source(x)}' for n,x in v[2])+'}'
    return v[1]+'.'+v[2]+('('+', '.join(source(x) for x in v[3])+')' if v[3] else '')


# What inspect writes of a value is how the program writes it, as far as
# Elixir's limit goes: 200 elements of collections (struct fields, tuple
# parts, list elements, a variant's fields, an option's value), one budget
# for the whole value, then ... for the rest.
def shown(v,budget=None):
    left=[200] if budget is None else budget
    def items(values,each=lambda x:shown(x,left)):
        out=[]
        for x in values:
            if left[0]<=0:out.append('...');break
            left[0]-=1;out.append(each(x))
        return ', '.join(out)
    if isinstance(v,(bool,int,str)):return source(v)
    if isinstance(v,list) and v and left[0]>=len(v) and all(isinstance(x,int) and not isinstance(x,bool) and (32<=x<=126 or 7<=x<=13 or x==27) for x in v):
        # a list of printable integers is written as Elixir's charlist,
        # its items spent from the limit as a list's are
        left[0]-=len(v)
        return charlists('['+', '.join(str(x) for x in v)+']')
    if isinstance(v,list):return '['+items(v)+']'
    if v[0]=='some':return 'some('+items([v[1]])+')'
    if v[0]=='tuple':return '{'+items(v[1])+'}'
    if v[0]=='struct':return '%'+v[1]+'{'+items(v[2],lambda f:f'{f[0]}: {shown(f[1],left)}')+'}'
    return v[1]+'.'+v[2]+('('+items(v[3])+')' if v[3] else '')


def json(v):
    if isinstance(v,bool):return 'true' if v else 'false'
    if isinstance(v,int):return str(v)
    if isinstance(v,str):return 'null' if v=='none' else '"'+v[1:]+'"'
    if isinstance(v,list):return '['+','.join(json(x) for x in v)+']'
    if v[0]=='some':return json(v[1])
    if v[0]=='tuple':return '['+','.join(json(x) for x in v[1])+']'
    if v[0]=='struct':return '{'+','.join(f'"{n}":{json(x)}' for n,x in v[2])+'}'
    return '{"'+v[2]+'":['+','.join(json(x) for x in v[3])+']}' if v[3] else '"'+v[2]+'"'


def text(s):
    """A string of the program's: one written with a leading $ here, so that 'none' stays the option."""
    return '$'+s


GENERIC=('  def show(x: a): string do\n    inspect(x)\n  end\n'
         '  def shows(x: a): string do\n    inspect({[x], some(x)})\n  end\n'
         '  def write(x: a): string do\n    JSON.encode!(x)\n  end\n'
         '  def writes(x: a): string do\n    JSON.encode!([x])\n  end\n'
         '  def read(_: a, text: string): result[a, string] do\n    JSON.decode_as(text)\n  end\n'
         '  def reads(_: a, text: string): result[list[a], string] do\n    JSON.decode_as(text)\n  end\n')


def exercised(kind,value,wrong,message):
    """Lines of main that show value of the type kind every way, and what they print;
    wrong is a JSON text that does not fit and message what is said of it."""
    lines=(f'    x: {kind} = {source(value)}\n'
           '    IO.puts(inspect(x))\n    IO.puts(show(x))\n    IO.puts(shows(x))\n'
           '    t = JSON.encode!(x)\n    IO.puts(t)\n    IO.puts(write(x))\n    IO.puts(writes(x))\n'
           f'    y: result[{kind}, string] = JSON.decode_as(t)\n'
           '    IO.puts(inspect(y == ok(x)))\n    IO.puts(inspect(read(x, t) == ok(x)))\n'
           '    IO.puts(inspect(reads(x, "[" <> t <> "," <> t <> "]") == ok([x, x])))\n'
           f'    z: result[{kind}, string] = JSON.decode_as("{wrong}")\n'
           f'    IO.puts(inspect(z))\n    IO.puts(inspect(read(x, "{wrong}")))\n')
    s=shown(value);j=json(value);said=f'error("{message}")'
    both=shown(('tuple',[[value],('some',value)]))
    return lines,f'{s}\n{s}\n{both}\n{j}\n{j}\n[{j}]\ntrue\ntrue\ntrue\n{said}\n{said}\n'


def program(declarations,parts):
    """A program of the declarations whose main runs the parts (each lines and output), in blocks of their own."""
    body='';out=''
    for index,(lines,printed) in enumerate(parts):
        body+=f'  def part{index}(): integer do\n{lines}    0\n  end\n';out+=printed
    return ('defmodule Main do\n'+declarations+GENERIC+body+'  def main() do\n'
            +''.join(f'    part{index}()\n' for index in range(len(parts)))+'  end\nend\n'),out.encode()


def field_types(index):
    return ('integer','string','list[integer]','option[integer]','boolean')[index%5] if index%11==3 or index<5 else 'integer'


def field_value(index):
    kind=field_types(index)
    return {'integer':index,'string':text(f's{index}'),'list[integer]':[index,index+1],'option[integer]':('some',index) if index%2 else 'none','boolean':index%2==0}[kind]


def struct(name,names):
    return f'  struct {name} do\n'+''.join(f'    {n}: {field_types(i)}\n' for i,n in enumerate(names))+'  end\n'


def struct_value(name,names):
    return ('struct',name,[(n,field_value(i)) for i,n in enumerate(names)])


def struct_node(name,names):
    """How many bytes the description of such a struct is: per field the length of its
    name, the name and its node, behind the struct's name and the field count."""
    sizes={'integer':3,'string':3,'boolean':3,'list[integer]':6,'option[integer]':6}
    payload=1+len(name)+(1 if len(names)<255 else 5)+sum(1+len(n)+sizes[field_types(i)] for i,n in enumerate(names))
    return payload+(3 if payload<=65532 else 7)


SHORT=lambda count:[f'f{i}' for i in range(count)]
LONG=lambda count:[f'field_{i:04d}_of_the_record' for i in range(count)]


def sized(total):
    """Field names of a struct Big whose description is total bytes."""
    names=LONG(2600)
    while struct_node('Big',names)>total-40:names.pop()
    return next(names+['z'*size] for size in range(1,80) if struct_node('Big',names+['z'*size])==total)


def struct_program(names):
    return program(struct('Big',names),[exercised('Big',struct_value('Big',names),'{}',names[0]+': missing')])


def named_program():
    """Names of 255 bytes and more: a struct (of 291, whose length is written 255 and then
    35, the byte a handle's name starts with), a field, a sum type and a variant."""
    long,field,kind,case='L'+'o'*290,'f'*255,'S'+'u'*299,'v'*256
    declarations=(f'  struct {long} do\n    first: integer\n    {field}: string\n    last: option[{long}]\n  end\n'
                  f'  type {kind} do\n    plain\n    {case}(n: integer, held: {long})\n    other(s: string)\n  end\n')
    inner=('struct',long,[('first',1),(field,text('in')),('last','none')])
    outer=('struct',long,[('first',2),(field,text('out')),('last',('some',inner))])
    return program(declarations,[
        exercised(long,outer,'{\\"first\\":1}',field+': missing'),
        exercised(f'list[{kind}]',[('variant',kind,case,[7,outer]),('variant',kind,'other',[text('o')]),('variant',kind,'plain',[])],'[{\\"'+case+'\\":[1]}]',f'[0].{case}: expected 2 fields, found 1')])


def tuple_program(count):
    kinds=['integer' if i%3 else 'string' for i in range(count)]
    value=('tuple',[i if i%3 else text(f't{i}') for i in range(count)])
    return program('',[exercised('tuple['+', '.join(kinds)+']',value,'[1]',f'expected a list of {count}, found one of 1')])


def variants(count,name):
    """The variants of a sum type: every third takes an integer, every seventh an integer and a string."""
    return [(name(i),['integer','string'] if i%7==6 else ['integer'] if i%3==2 else []) for i in range(count)]


def sum_type(kind,cases):
    return f'  type {kind} do\n'+''.join('    '+n+('('+', '.join(f'p{j}: {k}' for j,k in enumerate(fields))+')' if fields else '')+'\n' for n,fields in cases)+'  end\n'


def variant_value(kind,cases,index):
    n,fields=cases[index]
    return ('variant',kind,n,[index if k=='integer' else text(f'v{index}') for k in fields])


def sum_program(count,name,listed=True):
    cases=variants(count,name)
    value=[variant_value('Many',cases,i) for i in sorted({0,2,6,count//2,count-3,count-2,count-1})]
    assert listed or 2+1+len(cases[-1][0])+1>65535//count
    message='[0]: expected one of '+', '.join(n for n,_ in cases)+', found nope' if listed else f'[0].{cases[2][0]}: expected 1 fields, found 0'
    return program(sum_type('Many',cases),[exercised('list[Many]',value,'[\\"nope\\"]' if listed else '[{\\"'+cases[2][0]+'\\":[]}]',message)])


TREE='  type Tree do\n    leaf\n    node(left: Tree, value: integer, right: Tree)\n  end\n'


def tree(depth,value=1):
    return ('variant','Tree','leaf',[]) if depth==0 else ('variant','Tree','node',[tree(depth-1,value*2),value,tree(depth-1,value*2+1)])


def nested_program():
    """Long nodes inside long nodes, and a type that refers to itself before, behind and
    inside them: its node 20 holds an offset of 16 bits that a long node around it moves,
    or one of 32 bits."""
    names=LONG(2600);assert struct_node('Big',names)>65535
    big=struct_value('Big',names)
    declarations=(struct('Big',names)+TREE
        +'  struct Outer do\n    head: Tree\n    big: Big\n    tail: Tree\n    bigs: list[option[Big]]\n    last: string\n  end\n'
        +'  struct Box[t] do\n    item: t\n    more: list[t]\n  end\n'
        +'  type Wide do\n    none_of\n    one(big: Big, tree: Tree)\n    two(tree: Tree, n: integer)\n    three(tree: Tree, big: Big)\n    four(wide: list[Wide])\n  end\n')
    outer=('struct','Outer',[('head',tree(2)),('big',big),('tail',tree(1,5)),('bigs',[('some',big),'none']),('last',text('end'))])
    box=('struct','Box',[('item',big),('more',[big])])
    wide=[('variant','Wide','one',[big,tree(2)]),('variant','Wide','two',[tree(1),5]),('variant','Wide','none_of',[]),
          ('variant','Wide','three',[tree(2,3),big]),('variant','Wide','four',[[('variant','Wide','two',[tree(1),7])]])]
    return program(declarations,[
        exercised('Outer',outer,'{\\"head\\":{\\"node\\":[\\"leaf\\",1,5]}}','head.node[2]: expected one of leaf, node, found an integer'),
        exercised('Box[Big]',box,'{\\"item\\":3}','item: expected an object for Big, found an integer'),
        exercised('list[Wide]',wide,'[{\\"two\\":[\\"leaf\\",true]}]','[0].two[1]: expected an integer, found a boolean')])


def variant_record(node):
    """A sum type whose second variant holds a struct of a description of node bytes: in
    the type's description the variant is its length, its name behind a length, a count
    of one byte and that node, 65535 bytes with a node of 65527."""
    names=sized(node)
    declarations=struct('Big',names)+'  type Holder do\n    empty\n    held(big: Big)\n    after(n: integer)\n  end\n'
    value=[('variant','Holder','held',[struct_value('Big',names)]),('variant','Holder','after',[4]),('variant','Holder','empty',[])]
    return program(declarations,[exercised('list[Holder]',value,'[\\"held\\"]','[0].held: expected 1 fields, found 0')])


def variable(size,described=True):
    """A program whose functions, struct and sum type have a type variable of size bytes;
    with described, a function that needs the description of what it stands for."""
    a='a'*size
    return ('defmodule Main do\n'
            f'  struct Box[{a}] do\n    item: {a}\n  end\n  type Maybe[{a}] do\n    nothing\n    just(v: {a})\n  end\n'
            f'  def same(x: {a}, y: b): tuple[b, {a}] do\n    {{y, x}}\n  end\n'
            +(f'  def show(x: {a}, y: b): string do\n    inspect([x]) <> inspect(y) <> JSON.encode!({{x, y}})\n  end\n'
              f'  def read(_: {a}, t: string): result[list[{a}], string] do\n    JSON.decode_as(t)\n  end\n' if described else
              f'  def show(x: {a}, y: b): string do\n    inspect(y) <> JSON.encode!([y])\n  end\n'
              f'  def read(_: {a}, t: string): result[list[integer], string] do\n    JSON.decode_as(t)\n  end\n')+
            '  def main() do\n    IO.puts(inspect(same(5, "s")) <> inspect(%Box{item: [1]}) <> inspect(Maybe.just(true)) <> JSON.encode!(%Box{item: 2}))\n'
            '    IO.puts(show(1, "t") <> inspect(read(1, "[2]")))\n  end\nend\n'),(b'{"s", 5}%Box{item: [1]}Maybe.just(true){"item":2}\n'+(b'[1]"t"[1,"t"]' if described else b'"t"["t"]')+b'ok([2])\n')


def parameters(count):
    """A program whose function takes count parameters and adds the first and the last."""
    return ('defmodule Main do\n  def f('+', '.join(f'p{i}: integer' for i in range(count))+f'): integer do\n    p0 + p{count-1}\n  end\n'
            '  def main() do\n    IO.puts(Integer.to_string(f('+', '.join(str(i) for i in range(count))+')))\n  end\nend\n'),b'%d\n'%(count-1)


def refused():
    """(what, program) that the compiler does not take: a type variable's name is up to
    255 bytes, and up to 254 where a function needs the description of what it stands for;
    a function of 65,536 parameters (65,534 compile and run, in minutes, so they are not here)."""
    yield 'a type variable of 255 bytes that is described',variable(255)[0]
    yield 'a type variable of 256 bytes',variable(256,False)[0]
    yield 'a type variable of 300 bytes',variable(300,False)[0]
    a='a'*256
    yield 'a function of 65,536 parameters',parameters(65536)[0]
    yield 'a type parameter of 256 bytes',f'defmodule Main do\n  struct Box[{a}] do\n    item: integer\n  end\n  def main() do\n    x: Box[string] = %Box{{item: 5}}\n    IO.puts(inspect(x))\n  end\nend\n'


def programs():
    """(what, program, standard output), the quick ones first."""
    yield 'a type variable of 254 bytes that is described',*variable(254)
    yield 'a type variable of 255 bytes',*variable(255,False)
    yield 'a function of 3,000 parameters',*parameters(3000)
    yield 'names of 255 bytes and more',*named_program()
    yield from ((f'a struct of {n} fields',*struct_program(SHORT(n))) for n in (254,255,256,300))
    yield from ((f'a tuple of {n} parts',*tuple_program(n)) for n in (254,255,256,300))
    yield from ((f'a sum type of {n} variants',*sum_program(n,lambda i:f'v{i}')) for n in (254,255,256,300))
    yield 'a struct whose description is 65535 bytes',*struct_program(sized(65535))
    yield 'a struct whose description is a byte more, a long node',*struct_program(sized(65540))
    yield 'a variant of 65535 bytes in the description',*variant_record(65527)
    yield 'a variant of a byte more, a long one',*variant_record(65528)
    names=LONG(4000);assert struct_node('Big',names)>65535
    yield 'a struct of 4,000 fields',*struct_program(names)
    yield 'a sum type of 5,000 variants',*sum_program(5000,lambda i:f'variant_{i:04d}_of_many',listed=False)
    yield 'long nodes inside long nodes around a type that refers to itself',*nested_program()


def message_program(declarations,kind,value):
    """A value of the type kind as it crosses to a node (here the program's own) and back,
    and as a process's message under a name, which is found by the message type's form."""
    return ('defmodule Main do\n'+declarations+'  def main() do\n'
            f'    x: {kind} = {source(value)}\n'
            f'    IO.puts(inspect(Node.serve(:echo, fn(v: {kind}): {kind} do v end)))\n'
            f'    back: result[{kind}, string] = Node.call(Node.self(), :echo, x)\n'
            '    IO.puts(inspect(back == ok(x)))\n'
            f'    me: pid[{kind}] = Process.self(4)\n'
            '    IO.puts(inspect(Process.register(me, :inbox)))\n'
            f'    found: option[pid[{kind}]] = Process.whereis(:inbox)\n'
            f'    other: option[pid[tuple[{kind}, integer]]] = Process.whereis(:inbox)\n'
            '    IO.puts(inspect(case found do\n      some(p) -> Process.send(p, x, 1000)\n      none -> false\n    end))\n'
            '    IO.puts(inspect(case other do\n      some(_) -> "found"\n      none -> "another type"\n    end))\n'
            '    IO.puts(inspect(Process.receive(me, 1000) == {true, x}))\n'
            '  end\nend\n'),b'true\ntrue\ntrue\ntrue\n"another type"\ntrue\n'


def message_programs():
    """(what, program, standard output) for the forms of types on the wire (native-nodes.alc)."""
    for n in (250,251,254,255,256,300):
        yield f'a struct of {n} fields as a message',*message_program(struct('Big',SHORT(n)),'Big',struct_value('Big',SHORT(n)))
    kinds=['integer' if i%3 else 'string' for i in range(300)]
    yield 'a tuple of 300 parts as a message',*message_program('','tuple['+', '.join(kinds)+']',('tuple',[i if i%3 else text(f't{i}') for i in range(300)]))
    cases=variants(300,lambda i:f'v{i}')
    yield 'a sum type of 300 variants as a message',*message_program(sum_type('Many',cases),'list[Many]',[variant_value('Many',cases,i) for i in (0,2,6,150,297,298,299)])
    # A form of more than 65535 bytes: 300 fields of 80 integers each (243 bytes a field)
    # between two of a type that refers to itself, whose node 20 holds 16 bits in front
    # and 32 behind; and such a struct as the one field of a variant, a long one.
    row='tuple['+', '.join(['integer']*80)+']'
    grid=TREE+'  struct Grid do\n    head: Tree\n'+''.join(f'    r{i}: {row}\n' for i in range(300))+'    tail: Tree\n  end\n'
    value=('struct','Grid',[('head',tree(2))]+[(f'r{i}',('tuple',[i*100+j for j in range(80)])) for i in range(300)]+[('tail',tree(1,9))])
    yield 'a struct whose form is a long node as a message',*message_program(grid,'Grid',value)
    held=grid+'  type Held do\n    nothing\n    grid(g: Grid, t: Tree)\n    tree(t: Tree)\n  end\n'
    yield 'a variant whose form is a long one as a message',*message_program(held,'list[Held]',[('variant','Held','grid',[value,tree(2,3)]),('variant','Held','tree',[tree(1)]),('variant','Held','nothing',[])])


def chosen():
    """The programs that the compiler for ARM64 is given too (harness/arm64.py)."""
    picked=('a struct of 300 fields','a tuple of 300 parts','a sum type of 300 variants','a struct whose description is a byte more, a long node','a variant of a byte more, a long one',
            'long nodes inside long nodes around a type that refers to itself','a sum type of 300 variants as a message','a variant whose form is a long one as a message')
    found=[case for case in [*programs(),*message_programs()] if case[0] in picked]
    assert len(found)==len(picked)
    return found


def verify(compiler,runner=(),cases=programs):
    """Every program made by the compiler prints what it has to; how many there
    were. The programs are built and run side by side (harness/threads.py)
    and checked in their order."""
    with tempfile.TemporaryDirectory(prefix='alchem-long-types-') as d:
        def made(index,what,text_,stdout):
            result=subprocess.run([str(compiler)],input=text_.encode(),capture_output=True,env={'PATH':''},timeout=600)
            assert (result.returncode,result.stderr)==(0,b''),(what,result.returncode,result.stderr[:300])
            out=Path(d)/f'out{index}';out.unlink(missing_ok=True);out.write_bytes(result.stdout);out.chmod(0o700)
            run=subprocess.run([*runner,str(out)],capture_output=True,timeout=600)
            assert (run.returncode,run.stderr)==(0,b''),(what,run.returncode,run.stderr[:300])
            assert run.stdout==optioned(stdout),(what,[(a[:200],b[:200]) for a,b in zip(run.stdout.split(b'\n'),stdout.split(b'\n')) if a!=b][:2])
        def refusal(what,text_):
            result=subprocess.run([str(compiler)],input=text_.encode(),capture_output=True,env={'PATH':''},timeout=600)
            assert (result.returncode,result.stdout)==(65,b''),(what,result.returncode,result.stderr[:300])
        jobs=[(lambda i=i,c=c:made(i,*c)) for i,c in enumerate(cases())]
        jobs+=[(lambda c=c:refusal(*c)) for c in (refused() if cases is programs else ())]
        with ThreadPoolExecutor(threads.count()) as pool:
            threads.ordered(pool,jobs)
    return len(jobs)


def reference(command):
    """The programs as another implementation runs them: each must print the same."""
    with tempfile.TemporaryDirectory(prefix='alchem-long-types-') as d:
        for what,text_,stdout in [*programs(),*message_programs()]:
            path=Path(d)/'main.alc';path.write_text(text_);start=time.time()
            run=subprocess.run([*command,str(path)],capture_output=True,timeout=1800)
            same=(run.returncode,run.stdout)==(0,stdout)
            print('same' if same else 'DIFFERENT',what,f'{time.time()-start:.0f}s',b'' if same else (run.returncode,run.stderr[:300],[(a[:200],b[:200]) for a,b in zip(run.stdout.split(b'\n'),stdout.split(b'\n')) if a!=b][:2]),flush=True)


if __name__=='__main__':
    if sys.argv[1]=='--reference':reference(sys.argv[2:])
    else:print(f'PASS long types: {verify(Path(sys.argv[1]).resolve(),sys.argv[2:])} programs, {verify(Path(sys.argv[1]).resolve(),sys.argv[2:],message_programs)} of messages')
