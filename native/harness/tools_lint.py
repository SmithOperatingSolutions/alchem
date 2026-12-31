#!/usr/bin/env python3
"""What the compiler refuses in its own tools and library, found by reading.

tools/*.alc and library/*.alc are given to the compiler as they are written:
no front end reads them first, so what it does not take ends the build with
`E_COMPILE: invalid or unsupported Alchem function program` and no place.
Each rule here is one such cause, said with its file and line before
anything is built (scripts/verify-quick.py runs lint() first):

- `bound twice`: a name bound where an enclosing scope of the function
  already holds it: a parameter, `name = ...`, a name in a pattern or a
  closure's parameter. Sibling arms and closures may share a name.
- `reserved`: a name bound that the compiler reads as a word of its own
  (RESERVED).
- `defined twice`: two functions of one name and number of parameters in
  one tools module.
- `bare nil`: `nil ->` as an arm of a `case`; `:nil` is the pattern.
- `needs`: a `#:` line that names a function the library does not hold, or
  leaves out one its function calls (scripts/generate-prelude.py's own
  reading, with the line).

- `other group`: a library function's call, by the name alone, of a
  function that another group of its file holds and its own does not. The
  library's functions of one module, number of parameters and form (the
  number in the `#:` line, whatever the function itself takes) are one
  module to the compiler (scripts/generate-prelude.py), and a name alone
  is of that module: `opt64(o)` in Base.decode64/2 finds no `#: opt64/1`.
  `Base.opt64(o)` does, from any group.
- `kernel name`: a library function's call by a name of Kernel's that
  another function of its group takes. The library's functions of one
  module, number of parameters and form are one module to the compiler
  (scripts/generate-prelude.py), where a name is the module's own for a
  number of arguments one of the module's takes: `max(n, 0)` in
  Enum.split/2 is Enum.max/2 in a program that calls that, and the
  compiler's own nowhere else. `Kernel.max(n, 0)` is Kernel's always.

One rule is not of what the compiler refuses:

- `uncalled`: a function of a tools module that nothing calls, by its name
  in its own file or by its module's from another file, a script or the
  harness. The compiler takes it and nothing runs it, so no gate shows
  what it does: it is to be taken out, or called.

verify(compiler) is the gate: it shows that each rule is a real one. The
compiler refuses each rule's example and takes the same example put right;
a rule whose example it takes has outlived its reason and is to go. (The
`needs` rule is of how the library is packed, and is shown by its examples
alone.)

What this does not find, the build names: scripts/build-alchem.py asks the
compiler which function it could not make when a tool does not build.
"""
import importlib.util
from pathlib import Path
import re
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
REFUSED='E_COMPILE: invalid or unsupported Alchem function program'

# The names the compiler refuses as a binding. verify() compiles one
# function per word of CANDIDATES and holds this to what it refuses.
RESERVED=set('and assert case cond def defmodule do else end false fn for if import in length main map not or raise true when with'.split())
CANDIDATES=RESERVED|set('after alias atom binary boolean bytes catch div elem error float hd index inspect integer list max min nil none ok option receive rem rescue result self send some spawn string struct tl try tuple type use'.split())

JOINS={'++','--','<>','+','-','*','/','|>','and','or','=','==','!=','<','>','<=','>=','||','&&','|',',','in','not','<-','->','=>'}
OPENERS={'case','cond','if','unless','receive','try','for','with','def','defp','defmodule','struct','type','enum','protocol','impl','test','describe'}
CONSTANTS={'true','false','nil','none','_'}
TOKEN=re.compile(r'''
    (?P<comment>\#[^\n]*)
  | (?P<heredoc>"""(?:\\.|[^\\])*?""")
  | (?P<string>"(?:\\.|[^"\\])*")
  | (?P<sigil>~[a-zA-Z](?:/(?:\\.|[^/\\\n])*/|"(?:\\.|[^"\\\n])*"|\((?:\\.|[^)\\\n])*\)|\[(?:\\.|[^\]\\\n])*\])[a-zA-Z]*)
  | (?P<char>\?(?:\\.|.))
  | (?P<atom>:[A-Za-z_]\w*[?!]?|:"(?:\\.|[^"\\])*")
  | (?P<name>[A-Za-z_]\w*[?!]?)
  | (?P<number>\d[\w.]*)
  | (?P<newline>\n)
  | (?P<space>[ \t\r]+)
  | (?P<op>->|<-|=>|==|!=|=~|<=|>=|\|>|\+\+|--|<>|\|\||&&|::|\.\.|[=()\[\]{},.|&<>+\-*/!:;%^@\\])
''',re.X)


def tokens(text,line=1):
    """(kind, text, line) of what the text holds, comments and spaces left out."""
    out=[];at=0
    while at<len(text):
        found=TOKEN.match(text,at)
        if not found:at+=1;continue
        kind=found.lastgroup;word=found[0]
        if kind not in ('comment','space'):out.append((kind,word,line))
        line+=word.count('\n');at=found.end()
    return out


def functions(text):
    """(name, arity, line of its def, tokens) of each function at a module's
    first level, as the tools and the library write them."""
    starts=[(m.start(),m[1]) for m in re.finditer(r'^  defp? ([a-z_]\w*[?!]?)',text,re.M)]
    out=[]
    for k,(at,name) in enumerate(starts):
        stop=starts[k+1][0] if k+1<len(starts) else len(text)
        line=text.count('\n',0,at)+1
        body=tokens(text[at:stop],line)
        out.append((name,arity(body),line,body))
    return out


def arity(body):
    """The number of parameters of the function whose tokens these are."""
    if len(body)<3 or body[2][1]!='(':return 0
    depth=0;count=0;empty=True
    for kind,word,_ in body[2:]:
        if word in '([{' and kind=='op':depth+=1
        elif word in ')]}' and kind=='op':
            depth-=1
            if depth==0:return 0 if empty else count+1
        elif word==',' and depth==1:count+=1
        elif kind!='newline':empty=False
    return 0


def pattern_names(part):
    """The names a pattern binds: not a constructor or a call (`some(`), a
    field's or a key's name (`start:` inside brackets), a module's part
    (`.null`), or what follows `when`. `name: type` outside brackets is a
    typed binding of the name, and its type holds no names."""
    out=[];depth=0;typed=False
    for k,(kind,word,line) in enumerate(part):
        if kind=='op' and word in '([{':depth+=1
        elif kind=='op' and word in ')]}':depth-=1
        if typed:
            if word==',' and depth==0:typed=False
            continue
        if kind=='name' and word=='when':break
        if kind!='name' or not (word[0].islower() or word[0]=='_'):continue
        before=part[k-1][1] if k else '';after=part[k+1][1] if k+1<len(part) else ''
        if word in CONSTANTS and not (after==':' and depth==0):continue
        if before in ('.','&','%','^','@') or after in ('(','.'):continue
        if after==':':
            if depth==0:out.append((word,line));typed=True
            continue
        out.append((word,line))
    return out


def parameters(part):
    """The names of a typed parameter list, `(a: T, b: list[T])`, or of an
    untyped one, whose parameters are patterns."""
    if not any(word==':' for _,word,_ in part):return pattern_names(part)
    out=[];depth=0;first=True
    for kind,word,line in part:
        if kind=='op' and word in '([{':depth+=1
        elif kind=='op' and word in ')]}':depth-=1
        elif word==',' and depth==0:first=True;continue
        elif first and kind=='name' and depth==0:out.append((word,line));first=False
    return out


def bindings(body):
    """Each (name, line, held) a function binds, held saying that a scope
    around the binding holds the name already. Scopes are a `do` block, an
    `else` or the like, an arm of a `case`, `receive` or `fn`."""
    out=[];stack=[];depth=0;openers=[];k=0;start=True
    def bind(names):
        for name,line in names:
            if name=='_':continue
            out.append((name,line,any(name in scope['names'] for scope in stack)))
            if stack:stack[-1]['names'].add(name)
    def settle():
        # What a statement's left side binds is bound when its right side,
        # whose closures may use the same names, is over.
        if stack and stack[-1].get('pending'):
            names=stack[-1].pop('pending');bind(names)
    def close_arm():
        if stack and stack[-1]['kind']=='arm':stack.pop()
    def ahead(k,base):
        """Where the statement at k ends its head: the index of a `->`,
        `=` or `<-` at this level, before a block or a closure begins."""
        level=base;found=[]
        for j in range(k,len(body)):
            kind,word,_=body[j]
            if kind=='op' and word in '([{':level+=1
            elif kind=='op' and word in ')]}':
                level-=1
                if level<base:break
            elif level==base:
                if kind=='name' and word=='fn' and j+1<len(body) and body[j+1][1]=='[':continue
                if kind=='newline' or (kind=='op' and word==';') or (kind=='name' and word in ('do','fn','end','else')):break
                if kind=='op' and word in ('->','=','<-'):found.append((word,j))
                if kind=='op' and word=='->':break
        return found
    # The head: def name(parameters): type do
    if len(body)>2 and body[2][1]=='(':
        level=0
        for j in range(2,len(body)):
            if body[j][1] in ('(','[','{') and body[j][0]=='op':level+=1
            elif body[j][1] in (')',']','}') and body[j][0]=='op':
                level-=1
                if level==0:break
        stack.append({'kind':'block','names':set(),'base':0,'opener':'def'})
        bind(parameters(body[3:j]))
        k=j+1
        while k<len(body) and not (body[k][0]=='name' and body[k][1]=='do'):k+=1
        k+=1
    else:
        stack.append({'kind':'block','names':set(),'base':0,'opener':'def'})
        while k<len(body) and not (body[k][0]=='name' and body[k][1]=='do'):k+=1
        k+=1
    while k<len(body):
        kind,word,line=body[k]
        base=next((s['base'] for s in reversed(stack) if s['kind']=='block'),0)
        if start and kind!='newline' and depth==base:
            start=False
            settle()
            block=next((s for s in reversed(stack) if s['kind']=='block'),None)
            found=ahead(k,depth)
            arrow=next((j for w,j in found if w=='->'),None)
            if arrow is not None and block and block['opener'] in ('case','receive','fn','try','with','cond'):
                close_arm()
                stack.append({'kind':'arm','names':set()})
                if block['opener']!='cond':
                    head=body[k:arrow]
                    typed=block['opener']=='fn' and head and head[0][1]=='('
                    if typed:
                        level=0
                        for j,(kd,w,_) in enumerate(head):
                            if kd=='op' and w=='(':level+=1
                            elif kd=='op' and w==')':
                                level-=1
                                if level==0:break
                        bind(parameters(head[1:j]))
                    else:bind(pattern_names(head))
                k=arrow+1;start=True;continue
            equals=next((j for w,j in found if w in ('=','<-')),None)
            if equals is not None and not (block and block['opener'] in ('struct','type','defmodule')):
                left=body[k:equals]
                # A generator's pattern stands after `for` or `with`.
                while left and left[0][0]=='name' and left[0][1] in ('for','with'):left=left[1:]
                if body[equals][1]=='<-':bind(pattern_names(left))
                else:stack[-1]['pending']=stack[-1].get('pending',[])+pattern_names(left)
                k=equals+1;continue
        if kind=='op' and word in '([{':depth+=1
        elif kind=='op' and word in ')]}':depth-=1
        elif kind=='newline' or (kind=='op' and word==';'):
            # A line that ends in an operator, or is followed by one, goes on.
            j=k-1
            while j>=0 and body[j][0]=='newline':j-=1
            before=body[j] if j>=0 else None
            j=k+1
            while j<len(body) and body[j][0]=='newline':j+=1
            after=body[j] if j<len(body) else None
            goes_on=kind=='newline' and ((before and before[1] in JOINS and before[0] in ('op','name')) or (after and after[1] in JOINS and after[0] in ('op','name')))
            if depth==base and not goes_on:start=True
        elif kind=='op' and word==',' and depth==base:
            # with a <- b, c <- d: the next generator is a statement's start.
            block=next((s for s in reversed(stack) if s['kind']=='block'),None)
            if openers and openers[-1] in ('for','with'):start=True
        elif kind=='name' and word in OPENERS and not (k+1<len(body) and body[k+1][1]==':'):openers.append(word)
        elif kind=='name' and word=='fn' and not (k+1<len(body) and body[k+1][1]=='['):
            stack.append({'kind':'block','names':set(),'base':depth,'opener':'fn','at':k});start=True
        elif kind=='name' and word=='do' and not (k+1<len(body) and body[k+1][1]==':') and stack[-1].get('opener')=='fn' and stack[-1]['kind']=='block':
            # fn(a: T): R do ... end: a closure written with its types.
            head=body[stack[-1]['at']+1:k];level=0;stop=len(head)
            for j,(kd,w,_) in enumerate(head):
                if kd=='op' and w=='(':level+=1
                elif kd=='op' and w==')':
                    level-=1
                    if level==0:stop=j;break
            stack[-1]['opener']='do';bind(parameters(head[1:stop]));start=True
        elif kind=='name' and word=='do' and not (k+1<len(body) and body[k+1][1]==':'):
            stack.append({'kind':'block','names':set(),'base':depth,'opener':openers.pop() if openers else 'do'});start=True
        elif kind=='name' and word in ('else','rescue','catch','after') and depth==base and not (k+1<len(body) and body[k+1][1]==':'):
            close_arm()
            if len(stack)>1:
                old=stack.pop()
                stack.append({'kind':'block','names':set(),'base':old['base'],'opener':'case' if old['opener'] in ('with','try') else old['opener']})
            start=True
        elif kind=='name' and word=='end':
            close_arm()
            if len(stack)>1:stack.pop()
        k+=1
    return out


def file_problems(path,text,library=False):
    """The refusals of one file's text, as (line, rule, message)."""
    out=[];seen={}
    found=functions(text)
    for name,count,line,body in found:
        if not library:
            if (name,count) in seen:out.append((line,'defined twice',f'{name}/{count} is defined at line {seen[(name,count)]} too'))
            else:seen[(name,count)]=line
        for bound,at,held in bindings(body):
            if bound in RESERVED:out.append((at,'reserved',f'`{bound}` is bound in {name}/{count}; the compiler reads it as a word of its own'))
            elif held:out.append((at,'bound twice',f'`{bound}` is bound in {name}/{count} where the function already holds that name'))
        for k,(kind,word,at) in enumerate(body):
            if kind=='name' and word=='nil' and k+1<len(body) and body[k+1][1]=='->' and body[k-1][1] in ('\n','do',';') and not held_as_value(body,k):
                out.append((at,'bare nil',f'`nil ->` in {name}/{count}; the pattern is `:nil`'))
    return out


# Kernel's functions the compiler has code of its own for, which a library
# function calls by the name alone.
KERNELS=set('abs byte_size ceil div elem floor hd inspect length map_size max min put_elem rem round tl to_string trunc'.split())
HEADER=re.compile(r'#: (\S+)/(\d+)(?: form (\d+))?( exact)?(?: needs (.*))?')


def group_problems(text,kernel=False):
    """The `kernel name` refusals of a library file's text, as (line, rule,
    message): a call by one of KERNELS with a number of arguments that
    another function of the caller's group takes by that name; and the
    `other group` ones: a call by the name alone of a function only
    another group of the file holds. kernel: the file is Kernel's, whose
    functions are called by their names alone from anywhere; ok, error
    and some build values where the group has no function of the name."""
    entries=[];current=None
    for number,line in enumerate(text.split('\n'),1):
        head=HEADER.fullmatch(line)
        if head:current={'name':head[1],'group':(int(head[2]),int(head[3] or 1)),'first':number+1,'lines':[]};entries.append(current)
        elif line.startswith('#: '):current=None
        elif current is not None:current['lines'].append(line)
    defined={};groups={}
    for e in entries:
        e['functions']=[(name,count,line+e['first']-1,[(kind,word,at+e['first']-1) for kind,word,at in body]) for name,count,line,body in functions('\n'.join(e['lines']))]
        for name,count,_,_ in e['functions']:
            defined.setdefault((e['group'],name,count),[]).append(e)
            groups.setdefault(name,set()).add(e['group'])
    out=[]
    for e in entries:
        own={(name,count) for name,count,_,_ in e['functions']}
        for name,count,_,body in e['functions']:
            bound={held for held,_,_ in bindings(body)}
            for k,(kind,word,at) in enumerate(body):
                if kind!='name' or k+1>=len(body) or body[k+1][1]!='(' or k==0 or body[k-1][1] in ('.','def','defp','&'):continue
                if word in KERNELS:
                    given=arity(body[k-1:])+(1 if body[k-1][1]=='|>' else 0)
                    if (word,given) in own or (e['group'],word,given) not in defined:continue
                    out.append((at,'kernel name',f'`{word}` of {given} in {name}/{count} is the library\'s {word}/{given} in a program that calls that; `Kernel.{word}` is Kernel\'s'))
                elif not kernel and word not in ('ok','error','some') and word in groups and e['group'] not in groups[word] and word not in bound:
                    held=sorted(groups[word])[0]
                    out.append((at,'other group',f'`{word}` in {name}/{count} is a function of the group of {held[0]}'+(f' form {held[1]}' if held[1]>1 else '')+f' (`#: {word}/{held[0]}`), which this group of {e["group"][0]}'+(f' form {e["group"][1]}' if e['group'][1]>1 else '')+' calls with its module\'s name before it'))
    return out


def held_as_value(body,k):
    """Whether the `nil ->` at k is an arm of a `cond`, where nil is a
    value and no pattern."""
    level=0
    for j in range(k-1,-1,-1):
        kind,word,_=body[j]
        if kind=='name' and word=='end':level+=1
        elif kind=='name' and word=='do' and body[j+1][1]!=':':
            if level==0:
                for back in range(j-1,-1,-1):
                    if body[back][0]=='newline':break
                    if body[back][0]=='name' and body[back][1]=='cond':return True
                return False
            level-=1
    return False


def generator():
    spec=importlib.util.spec_from_file_location('generate_prelude',ROOT/'scripts/generate-prelude.py')
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
    return module


def problems(root=ROOT):
    """Every refusal under root, as lines `path:line: rule: message`."""
    out=[]
    for folder,library in (('tools',False),('library',True)):
        for path in sorted((root/folder).glob('*.alc')):
            for line,rule,message in file_problems(path,path.read_text(),library)+(group_problems(path.read_text(),path.stem=='Kernel') if library else []):
                out.append(f'{folder}/{path.name}:{line}: {rule}: {message}')
    out+=generator().needs_problems(root)
    return out


# What starts a tool: main, and the entry scripts/tools-reach.py gives its
# counting copy of the command.
ENTRIES={'main','cover_main'}


def uncalled(root=ROOT):
    """Every function of tools/*.alc that nothing calls, as lines
    `path:line: uncalled: message`. A name in a string or a field of the
    same name counts as a call: what is said here is called by nothing."""
    def code(text):
        return '\n'.join(line for line in text.split('\n') if not line.lstrip().startswith('#'))
    chain=re.compile(r'(?<![\w.])[A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*[?!]?')
    def named(text):
        """How often each name stands alone, and each after a module's."""
        alone={};after={}
        for word in chain.findall(text):
            head,_,last=word.rpartition('.')
            if head:after[(head,last)]=after.get((head,last),0)+1
            else:alone[last]=alone.get(last,0)+1
        return alone,after
    tools={path:code(path.read_text()) for path in sorted((root/'tools').glob('*.alc'))}
    around=[code(path.read_text()) for pattern in ('scripts/*.alc','scripts/*.py','harness/*.py','implementations/alchem/*.alc') for path in sorted(root.glob(pattern))]
    far={}
    for text in list(tools.values())+around:
        for key,count in named(text)[1].items():far[key]=far.get(key,0)+count
    out=[]
    for path,text in tools.items():
        module=re.search(r'^defmodule ([\w.]+)',text,re.M)
        if not module:continue
        alone=named(text)[0];defined={};first={}
        for found in re.finditer(r'^  defp? ([a-z_]\w*[?!]?)',text,re.M):
            defined[found[1]]=defined.get(found[1],0)+1
            first.setdefault(found[1],found.start())
        written=path.read_text()
        for name,count in defined.items():
            if name in ENTRIES or alone.get(name,0)>count or far.get((module[1],name)):continue
            line=written.count('\n',0,re.search(r'^  defp? '+re.escape(name)+r'(?![\w?!])',written,re.M).start())+1
            out.append(f'tools/{path.name}:{line}: uncalled: nothing calls {module[1]}.{name}')
    return out


def lint(root=ROOT):
    found=problems(root)
    if found:
        raise SystemExit('\n'.join(found)+f'\n{len(found)} place(s) the compiler would refuse with no place of its own (harness/tools_lint.py says why)')
    idle=uncalled(root)
    if idle:
        raise SystemExit('\n'.join(idle)+f'\n{len(idle)} function(s) of the tools that nothing calls: no gate shows what they do (harness/tools_lint.py says why)')


# One example per rule: (rule, library?, what is refused, the line, the same put right).
HEAD='defmodule M do\n'
TAIL='  def main() do\n    IO.puts(inspect(f(1)))\n  end\nend\n'
EXAMPLES=[
    ('bound twice',False,'  def f(n: integer): integer do\n    s = 2\n    length(Enum.map([1, 2], fn s -> s + n end)) + s\n  end\n',4,
     '  def f(n: integer): integer do\n    s = 2\n    length(Enum.map([1, 2], fn t -> t + n end)) + s\n  end\n'),
    ('bound twice',False,'  def f(n: integer): integer do\n    x = 1\n    case {n, 2} do\n      {x, _} -> x\n    end\n  end\n',5,
     '  def f(n: integer): integer do\n    x = 1\n    case {n, 2} do\n      {y, _} -> y + x\n    end\n  end\n'),
    ('bound twice',False,'  def f(n: integer): integer do\n    s = 2\n    s = s + n\n    s\n  end\n',4,
     '  def f(n: integer): integer do\n    s = 2\n    t = s + n\n    t\n  end\n'),
    ('bound twice',False,'  def f(n: integer): integer do\n    length(Enum.map(["a"], fn n -> n <> "b" end)) + n\n  end\n',3,
     '  def f(n: integer): integer do\n    length(Enum.map(["a"], fn m -> m <> "b" end)) + n\n  end\n'),
    ('reserved',False,'  def f(main: integer): integer do\n    main + 1\n  end\n',2,
     '  def f(first: integer): integer do\n    first + 1\n  end\n'),
    ('reserved',False,'  def f(n: integer): integer do\n    cond = n + 1\n    cond\n  end\n',3,
     '  def f(n: integer): integer do\n    held = n + 1\n    held\n  end\n'),
    ('defined twice',False,'  def g(n: integer): integer do n end\n  def f(n: integer): integer do\n    g(n)\n  end\n  def g(n: integer): integer do n + 1 end\n',6,
     '  def g(n: integer): integer do n end\n  def f(n: integer): integer do\n    g(n) + g(n, 1)\n  end\n  def g(n: integer, m: integer): integer do n + m end\n'),
    ('bare nil',False,'  def g(a: atom): integer do\n    case a do\n      nil -> 0\n      _ -> 1\n    end\n  end\n  def f(n: integer): integer do\n    g(:x) + n\n  end\n',4,
     '  def g(a: atom): integer do\n    case a do\n      :nil -> 0\n      _ -> 1\n    end\n  end\n  def f(n: integer): integer do\n    g(:x) + n\n  end\n'),
]
# What must stay free of every rule: sibling arms and closures share names.
FINE=('  def f(n: integer): integer do\n    a = Enum.map([1], fn x -> x + n end)\n    b = Enum.map([1], fn x -> x + 2 end)\n'
      '    k = case n do\n      1 ->\n        y = 2\n        y + n\n      _ ->\n        y = 3\n        y\n    end\n'
      '    j = if n > 0 do\n      z = 2\n      z + n\n    else 0 end\n    z = 5\n    {_, p} = {n, 2}\n    {_, q} = {n, 3}\n'
      '    case some(n) do\n      some(v) -> v + length(a) + length(b) + k + j + z + p + q\n      none -> 0\n    end\n  end\n')


# The `kernel name` rule's example: two functions of one group of the
# library, as the compiler is given them (one module), the line of the
# call, and the same put right.
GROUP=('  def max(items: list[integer], order: fn[integer, integer, boolean]): integer do\n    Enum.reduce(tl(items), hd(items), fn x, m -> if order(x, m) do x else m end end)\n  end\n',
       '  def f(n: integer, m: integer): integer do\n    max(n, m)\n  end\n',7,
       '  def f(n: integer, m: integer): integer do\n    Kernel.max(n, m)\n  end\n')
GROUP_TAIL='  def main() do\n    IO.puts(inspect(f(1, 0)))\n  end\nend\n'


def as_library(*parts):
    """Functions as a library file writes them: each after its `#:` line."""
    return ''.join(f'#: {re.match(r"  def ([a-z_]+)",part)[1]}/{arity(tokens(part))}\n{part}' for part in parts)


def examples_checked():
    """Each rule finds its example, at its line, and nothing in the example
    put right."""
    for rule,library,bad,line,good in EXAMPLES:
        text=bad if library else HEAD+bad+TAIL
        name='library/Example.alc' if library else 'tools/example.alc'
        found=file_problems(name,text,library)
        assert [(at,which) for at,which,_ in found]==[(line,rule)],(rule,bad,found)
        if good:assert not file_problems(name,HEAD+good+TAIL,library),(rule,good,file_problems(name,HEAD+good+TAIL,library))
    assert not file_problems('tools/example.alc',HEAD+FINE+TAIL),file_problems('tools/example.alc',HEAD+FINE+TAIL)
    held,bad,line,good=GROUP
    assert [(at,which) for at,which,_ in group_problems(as_library(held,bad))]==[(line,'kernel name')],group_problems(as_library(held,bad))
    assert not group_problems(as_library(held,good)),group_problems(as_library(held,good))
    # Of another number of arguments than the group's, the name is Kernel's to the compiler.
    assert not group_problems(as_library(held,'  def f(n: integer, m: integer, k: integer): integer do\n    max(n, m) + k\n  end\n'))
    # A helper of the group of 1 called by its name alone from the group of 2.
    apart='#: opt64/1\n  def opt64(n: integer): integer do n + 64 end\n#: pick/2\n  def pick(n: integer, m: integer): integer do\n    opt64(n) + m\n  end\n'
    assert [(at,which) for at,which,_ in group_problems(apart)]==[(5,'other group')],group_problems(apart)
    assert not group_problems(apart.replace('    opt64(n)','    Example.opt64(n)')),group_problems(apart.replace('    opt64(n)','    Example.opt64(n)'))
    assert not group_problems(apart.replace('#: opt64/1','#: opt64/2')),group_problems(apart.replace('#: opt64/1','#: opt64/2'))
    assert generator().needs_examples_checked()
    # As lint() says them: file, line, rule.
    import tempfile
    with tempfile.TemporaryDirectory(prefix='alchem-lint-') as top:
        (Path(top)/'tools').mkdir();(Path(top)/'library').mkdir()
        (Path(top)/'tools/example.alc').write_text(HEAD+EXAMPLES[4][2]+TAIL)
        (Path(top)/'library/Example.alc').write_text('#: twice/1\n  def twice(n: integer): integer do\n    x = n\n    x = Example.once(x)\n    x\n  end\n#: once/1\n  def once(n: integer): integer do n end\n')
        # A function nothing calls; one called by its name; one called by its
        # module's name from a script; and a name in a comment is no call.
        (Path(top)/'scripts').mkdir()
        (Path(top)/'tools/idle.alc').write_text('defmodule Idle do\n  def used(n: integer): integer do n end\n  # (left is not what kept calls.)\n  def left(n: integer): integer do n end\n'
                                                '  def far(n: integer): integer do n end\n  def kept(n: integer): integer do used(n) end\n  def main() do\n    IO.puts(inspect(kept(1)))\n  end\nend\n')
        assert uncalled(Path(top))==['tools/idle.alc:4: uncalled: nothing calls Idle.left','tools/idle.alc:5: uncalled: nothing calls Idle.far'],uncalled(Path(top))
        (Path(top)/'scripts/far-dump.alc').write_text('defmodule FarDump do\n  import "../tools/idle.alc"\n  def main() do\n    IO.puts(inspect(Idle.far(1)))\n  end\nend\n')
        assert uncalled(Path(top))==['tools/idle.alc:4: uncalled: nothing calls Idle.left'],uncalled(Path(top))
        (Path(top)/'tools/idle.alc').unlink()
        assert problems(Path(top))==['tools/example.alc:2: reserved: `main` is bound in f/1; the compiler reads it as a word of its own',
                                     'library/Example.alc:4: bound twice: `x` is bound in twice/1 where the function already holds that name',
                                     'library/Example.alc:1: needs: twice/1 calls Example.once/1, which its #: line does not name'],problems(Path(top))


def named_by_the_build(compiler):
    """A tool the compiler refuses for a reason no rule here reads (a value
    left unused) is named by the build, function, file and line."""
    import tempfile
    spec=importlib.util.spec_from_file_location('build_alchem',ROOT/'scripts/build-alchem.py')
    build=importlib.util.module_from_spec(spec);spec.loader.exec_module(build)
    with tempfile.TemporaryDirectory(prefix='alchem-lint-') as top:
        entry=Path(top)/'unbuilt.alc'
        entry.write_text('defmodule Unbuilt do\n  def fine(n: integer): integer do n + 1 end\n  def wrong(n: integer): integer do\n    if n > 0 do 1 else 2 end\n    n + 1\n  end\n'
                         '  def main() do\n    IO.puts(inspect(fine(1) + wrong(2)))\n  end\nend\n')
        assert not file_problems(entry,entry.read_text()),file_problems(entry,entry.read_text())
        try:build.build_tool(compiler,entry,Path(top)/'unbuilt')
        except RuntimeError as refusal:said=str(refusal)
        else:raise AssertionError('the compiler takes a value left unused: named_by_the_build needs another example')
        assert said.endswith(f'65 {REFUSED}\nthe compiler does not take something in Unbuilt.wrong/1 ({entry}:3)'),said


def verify(compiler):
    examples_checked()
    def made(source):
        run=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=300)
        return run.returncode,run.stderr.decode(errors='replace').strip()
    for rule,library,bad,line,good in EXAMPLES:
        if library:continue
        assert made(HEAD+bad+TAIL)==(65,REFUSED),f'{rule}: the compiler takes the example, so the rule has outlived its reason:\n{bad}'
        assert made(HEAD+good+TAIL)[0]==0,(rule,good,made(HEAD+good+TAIL))
    assert made(HEAD+FINE+TAIL)[0]==0,made(HEAD+FINE+TAIL)
    held,bad,_,good=GROUP
    assert made(HEAD+held+bad+GROUP_TAIL)==(65,REFUSED),f'kernel name: the compiler takes the example, so the rule has outlived its reason:\n{bad}'
    assert made(HEAD+held+good+GROUP_TAIL)[0]==0,('kernel name',good,made(HEAD+held+good+GROUP_TAIL))
    refused={word for word in sorted(CANDIDATES) if made(HEAD+f'  def f(n: integer): integer do\n    {word} = n + 1\n    {word}\n  end\n'+TAIL)[0]}
    assert refused==RESERVED,f'RESERVED is not what the compiler refuses as a name: it takes {sorted(RESERVED-refused)} and refuses {sorted(refused-RESERVED)}'
    lint()
    named_by_the_build(compiler)
    print(f'PASS tools lint: {len(EXAMPLES)+1} examples refused by the compiler and found by their rule, {len(RESERVED)} reserved names, no place in tools/ or library/')


if __name__=='__main__':
    examples_checked();lint()
