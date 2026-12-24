#!/usr/bin/env python3
"""alchem's commands that print documentation (tools/alchem-guide.alc):
help, syntax, doc, docs, agent-guide and agent-install as the pinned command
line prints them, and version; the flags of build, run, check and new as
the pinned command line reads them; and doc of a source file, of a module
of the project in the current directory and of a package it imports
(tools/alchem-sources.alc); alx, the shell, in sessions; and fmt, which
formats files in place (tools/alchem-format.alc).

harness/commands-cases.json.xz holds scenes (scripts/generate-command-cases.py
makes it from alchem, the source of what its command line says; it was
first recorded of the pinned Go command, which alchem gives the same as
but where a scene's departs say): the files a directory starts with, the
command lines run in it one after another with the status, standard output
and standard error of each, and the files the directory holds at the end.
alchem is built by the compiler under test and run through the same scenes:
the same status and text for every command line, and the same files.

version is not the pinned command's, which names the Go toolchain it builds
with: it is `alchem VERSION SYSTEM/MACHINE`, of the programs the compiler
makes, and the same two as JSON.

    commands.py COMPILER
    commands.py --windows ALCHEM
    commands.py --record-windows ALCHEM

With --windows nothing is built: the scenes are run by the alchem given and
held to what alchem.exe gave on Windows when recorded (WINDOWS).
Use --record-windows on Windows to regenerate those answers."""
from pathlib import Path
import json
import lzma
import os
import re
import socket
import subprocess
import sys
import tempfile
from importlib.util import module_from_spec,spec_from_file_location

ROOT=Path(__file__).resolve().parents[1]
CASES=Path(__file__).resolve().parent/'commands-cases.json.xz'

# Scenes: (name, files, command lines). HOME is the directory home of each.
READS=[[],['help'],['-h'],['--help'],['nope'],['help','syntax'],
    ['syntax'],['syntax','--all'],['syntax','--json'],['syntax','case'],['syntax','CASE'],['syntax','nope'],['syntax','cas'],['syntax','--json','case'],['syntax','--json','nope'],
    ['syntax','--group','basics'],['syntax','--group','Basics','--json'],['syntax','--group','zz'],['syntax','--group','data','case'],['syntax','a','b'],['syntax','-zz'],['syntax','-h'],['syntax','--help'],['syntax','--group'],['syntax','-all=maybe'],['syntax','---x'],['syntax','-all=false'],['syntax','-all=1','--'],['syntax','--','case'],['syntax','-','x'],
    ['doc'],['doc','--all'],['doc','--json'],['doc','--all','--json'],['doc','Enum'],['doc','enum'],['doc','--all','Enum'],['doc','Kernel'],['doc','Testing'],['doc','--all','Testing'],['doc','Enum.map'],['doc','enum.MAP/2'],['doc','abs'],['doc','assert'],['doc','--json','Enum.map'],['doc','--json','Enum'],['doc','Nope'],['doc','Enum.mapp'],['doc','Enum.ma'],['doc','IO.ANSI'],['doc','IO.ANSI.red'],['doc','/2'],
    ['doc','--group','text'],['doc','--group','files-and-system'],['doc','--group','Files and system','--json'],['doc','--group','nope'],['doc','--group','text','Enum'],['doc','--search','split'],['doc','--search','split','--json'],['doc','--search','zzzq'],['doc','--search','zzzq','--json'],['doc','--search',' '],['doc','--search','<'],['doc','--search','case'],['doc','--search','ENUM.MAP'],['doc','a','b'],['doc','-h'],['doc','Enum','--json'],['doc','-search'],['doc','-group=text'],
    ['agent-guide'],['agent-guide','--json'],['agent-guide','x'],['agent-guide','-h'],['agent-guide','-json=x'],
    ['agent-install','--list'],['agent-install','--list','--json'],['agent-install'],['agent-install','nope'],['agent-install','a','b'],['agent-install','--scope','zz','claude'],['agent-install','--scope','user','cursor'],['agent-install','-h'],
    ['docs','-h'],['docs','-zz'],['version','x'],['version','-h'],['version','-zz'],
    # alchem help COMMAND is what COMMAND -h prints, of every command; the
    # commands that read their own arguments answer -h and a flag of none
    # as the rest do.
    ['help','fmt'],['help','test'],['help','nope'],['help','fmt','x'],['fmt','-h'],['fmt','-zz'],['test','-h'],['test','-zz'],['test','-cover-functions'],['lsp','-h'],['lsp','-zz'],['alx','-h']]
BLOCK='<!-- BEGIN alchem agent guide -->\nold text\n<!-- END alchem agent guide -->\n'
# The flags of build, run, check and new, and what each says before it
# builds anything: no command line here needs a compiler to answer.
FLAGS=[['build','-h'],['run','-h'],['check','-h'],['new','-h'],['run','--help'],['build'],['run'],['check'],['new'],['new','a','b'],['new','-x','a'],
    ['build','-zz','ok.alc'],['run','-zz','ok.alc'],['check','-zz','ok.alc'],['build','-o'],['build','-trace=maybe','ok.alc'],['build','-timeout','x','ok.alc'],['build','-timeout','1.5','ok.alc'],
    ['build','-max-call-depth','x','ok.alc'],['build','-max-call-depth=1.5','ok.alc'],['build','-target','x','ok.alc'],['build','-target','a/b/c','ok.alc'],['build','ok.alc','lib.alc'],['build','ok.txt'],
    ['build','nothere.alc'],['build','-json','nothere.alc'],['build','-race','-trace=false','-timeout','1m30s','-shutdown-timeout','.5s','-max-call-depth','10','lib.alc'],['build','lib.alc'],['build','--','-lib.alc'],
    ['run','-timeout','x','ok.alc'],['run','-shutdown-timeout','1','ok.alc'],['run','-json','ok.alc'],['run','nothere.alc','a'],['run','-locked','-race','lib.alc'],['run','ok.txt'],
    ['check','a.alc','b.alc'],['check','nothere.alc'],['check','-json','nothere.alc'],['check','-json=maybe','lib.alc'],
    ['new','proj'],['new','proj'],['new','sub/my-app_2'],['fmt','--check','proj','sub/my-app_2'],['new','9lives'],['new','--','-odd']]
PROJECT={
'lib/shapes.alc':'''defmodule Shapes do
  @moduledoc """
  Shapes and their areas.

  More about them.
  """

  @typedoc "A shape of the plane."
  type Shape do
    circle(radius: float)
    rect(width: float, height: float)
    empty
  end

  struct Box[t] do
    held: t
    count: integer = 0
  end

  @doc """
  The area of a shape.

      alx> Shapes.area(Shape.empty)
      0.0
  """
  def area(shape: Shape): float do
    case shape do
      Shape.circle(r) -> 3.14 * r * r
      Shape.rect(w, h) -> w * h
      Shape.empty -> 0.0
    end
  end

  def scale(0, shape: Shape): Shape do Shape.empty end
  def scale(n: integer, shape: Shape): Shape do shape end
  def scale(f: float, shape: Shape): Shape do shape end

  @doc "Says a word some times."
  def say(word: string, times: integer \\\\ 2): string do
    String.duplicate(word, times)
  end

  defp hidden(x: integer): integer do x end
end
''',
'lib/version.alc':'''defmodule Version do
  @moduledoc "The project's own versions."
  @doc "Reads a version."
  def parse(text: string): integer do
    String.length(text)
  end
end
''',
'main.alc':'''defmodule Main do
  import "lib/shapes.alc"
  import "example.com/Owner/repo@v1.0.0/lib/thing.alc"

  def helper(): integer do 1 end

  def main() do
    IO.puts("hi")
  end
end
''',
'test/shapes_test.alc':'''defmodule ShapesTest do
  import "../lib/shapes.alc"

  test "area" do
    assert(Shapes.area(Shapes.Shape.empty) == 0.0)
  end
end
''',
'.hidden/x.alc':'defmodule Hidden do\n  def area(): integer do 1 end\nend\n',
'node_modules/y.alc':'defmodule Noded do\n  def area(): integer do 1 end\nend\n',
'vendor/z.alc':'defmodule Vendored do\n  def area(): integer do 1 end\nend\n',
'notes.alc':'just notes, no module\n',
'home/go/pkg/mod/example.com/!owner/repo@v1.0.0/lib/thing.alc':'''defmodule Thing do
  import "util.alc"
  import "../other/far.alc"
  @moduledoc "A thing of a package."
  @doc "Makes an area of things."
  def make(n: integer): integer do Util.twice(n) end
end
''',
'home/go/pkg/mod/example.com/!owner/repo@v1.0.0/lib/util.alc':'defmodule Util do\n  @doc "Twice a number."\n  def twice(n: integer): integer do n * 2 end\nend\n',
'home/go/pkg/mod/example.com/!owner/repo@v1.0.0/other/far.alc':'defmodule Far do\n  def away(): integer do 1 end\nend\n',
}
PROJECT_LINES=[['doc','Shapes'],['doc','shapes'],['doc','Shapes.area'],['doc','shapes.AREA/1'],['doc','Shapes.scale'],['doc','Shapes.nope'],['doc','Shapes.are'],['doc','--json','Shapes'],['doc','--json','Shapes.area'],['doc','--json','Shapes.nope'],
['doc','Version'],['doc','Version.parse'],['doc','Version.compare'],['doc','--json','Version'],['doc','Main'],['doc','ShapesTest'],['doc','Hidden'],['doc','Noded'],['doc','Vendored'],['doc','Thing'],['doc','Thing.make'],['doc','Util'],['doc','Far'],['doc','--json','Util.twice'],
['doc','--search','area'],['doc','--search','version'],['doc','--search','--json','shapes'],['doc','--search','twice'],['doc','Nope'],['doc','lib/shapes.alc'],['doc','--json','lib/shapes.alc'],['doc','--all','Shapes'],['doc','Enum.map'],['doc','--json']]


def tree():
    """Source files of the repository, by path: the files the scene `files`
    documents one by one. Empty where the repository is not there: the
    scene is then as the cases hold it. ALCHEM_REPOSITORY names the
    repository where it is not the directory above this one's."""
    top=Path(os.environ.get('ALCHEM_REPOSITORY',ROOT.parent))
    paths=sorted((top/'examples/kv').rglob('*.alc'))+[top/'native/tests/fixtures/storage_test.alc']+[top/'native/tests/elixir'/name for name in ('protocols.alc','closures.alc')]+[top/'benchmarks/alchem/suite/processes.alc']
    return {path.relative_to(top).as_posix():path.read_text() for path in paths if path.exists()}


# alx: sessions, each the input of one run (an argument that begins with <
# is the input of its command line). No input here is refused by the
# compiler, whose message is not the pinned compiler's.
ALX=[['alx','<1 + 1\nx = 5\nx * 2\n{a, b} = {1, "two"}\nb\nIO.puts("hello")\ndef triple(n: integer): integer do\n  n * 3\nend\ntriple(x)\nimport "lib.alc"\nLib.twice(21)\n'
              'names: list[string] = ["a", "b"]\nEnum.map(names, fn n ->\n  String.upcase(n)\nend)\nh Enum.at\nh(Lib.twice)\nh Nope.nope\ndiv(1, 0)\nx\n\n:reset\n1.5 * 2.0\n:quit\nnot read\n'],
     ['alx','<struct Point do\n  x: integer\n  y: integer\nend\np = %Point{x: 1, y: 2}\np.x + p.y\ncase p do\n  %Point{x: 1} -> "one"\n  _ -> "other"\nend\n[1, 2, 3] |> Enum.map(fn n -> n * n end) |> Enum.sum()\n"a" <> "b"\nexit\n'],
     ['alx','<text = "a = b"\nString.length(text)\nlist = [1, 2]\n[first | rest] = list\nfirst\nrest\nraise("stopped here")\nfirst + 1\n'],
     ['alx','-h'],['alx','-zz']]
TREE=tree()
# fmt: files formatted and not, one the parser refuses, and directories with
# .git and artifacts, which are passed over; the command lines change the
# files one after another.
UNFORMATTED='\n'.join(line.lstrip(' ') for line in PROJECT['lib/shapes.alc'].split('\n')).replace(', ',',')
FORMATTING={'p/a.alc':PROJECT['lib/version.alc'],'p/b.alc':UNFORMATTED,'p/sub/c.alc':UNFORMATTED,'p/sub/deep/d.alc':PROJECT['main.alc'].replace('  ','    '),
    'p/sub/notes.txt':'not source\n','p/.git/e.alc':UNFORMATTED,'p/artifacts/f.alc':UNFORMATTED,'empty/notes.txt':'x\n','broken.alc':'defmodule X do\n  def f( do\nend\n',
    'ugly.alc':UNFORMATTED,'library.alc':'def twice(n: integer): integer do n * 2 end\n'}
FORMAT=[['fmt'],['fmt','-h'],['fmt','-zz','p'],['fmt','--check'],['fmt','missing.alc'],['fmt','empty'],['fmt','library.alc'],['fmt','--check','p'],['fmt','-check','p/a.alc'],
    ['fmt','-check','broken.alc','p'],['fmt','p/sub'],['fmt','--check','p'],['fmt','./p/'],['fmt','--check','p'],['fmt','p','p/b.alc'],['fmt','-check=false','ugly.alc'],['fmt','--check','.'],['fmt','.'],['fmt','--','ugly.alc']]
# Refusals the pinned compiler's loader gives, across files: an import
# missing, a private function, the arity of another module's function, main
# in an imported module, a protocol declared twice (AlchemCheck.merged).
LIBRARY='defmodule Lib do\n  def twice(n: integer): integer do n * 2 end\n  defp hidden(n: integer): integer do n end\n  def two(a: integer): integer do a end\n  def two(a: integer, b: integer): integer do a + b end\nend\n'
def entry(body, imports=('lib.alc',)):
    return 'defmodule Main do\n' + ''.join(f'  import "{i}"\n' for i in imports) + '  def main() do\n' + body + '  end\nend\n'
REFUSING={'lib.alc':LIBRARY,
    'missing.alc':entry('    IO.puts(Integer.to_string(Lib.twice(2)))\n', ()),
    'private.alc':entry('    IO.puts(Integer.to_string(Lib.hidden(2)))\n'),
    'arity.alc':entry('    IO.puts(Integer.to_string(Lib.two(1, 2, 3)))\n'),
    'reference.alc':entry('    f = &Lib.two\n    IO.puts("x")\n'),
    'fits.alc':entry('    IO.puts(Integer.to_string(Lib.two(1, 2)))\n'),
    'inner/main.alc':'defmodule Inner do\n  def main() do\n    IO.puts("x")\n  end\nend\n',
    'twomains.alc':entry('    IO.puts("y")\n', ('inner/main.alc',)),
    'a.alc':'defmodule A do\n  defprotocol Show do\n    def show(x)\n  end\nend\n',
    'b.alc':'defmodule B do\n  defprotocol Show do\n    def show(x)\n  end\nend\n',
    'protocols.alc':entry('    IO.puts("y")\n', ('a.alc', 'b.alc')),
    'deep/lib.alc':'defmodule Deep do\n  def f(n: integer): integer do Other.g(n) end\nend\n',
    'deep.alc':entry('    IO.puts(Integer.to_string(Deep.f(1)))\n', ('deep/lib.alc',)),
    # An imported file that does not parse: -json gives its diagnostic, not the import's.
    'unparsed/lib.alc':'defmodule Unparsed do\n  def f( do\nend\n',
    'unparsed.alc':entry('    IO.puts("x")\n', ('unparsed/lib.alc',)),
    'syntax.alc':entry('    x = [1, 2\n'),
    'gone.alc':entry('    IO.puts("x")\n', ('nothere.alc',)),
    # What the checker finds before any body: AlchemAnalyze.
    'void.alc':'defmodule Main do\n  def helper(): Nope do\n    1\n  end\n  def main() do\n    helper()\n  end\nend\n',
    'name.alc':'defmodule Main do\n  def Bad(): integer do 1 end\n  def main() do\n    IO.puts("x")\n  end\nend\n',
    'mainargs.alc':'defmodule Main do\n  def main(x: integer) do\n    IO.puts("x")\n  end\nend\n',
    'testsmain.alc':'defmodule MainTest do\n  test "a" do\n    assert(true)\n  end\n  def main() do\n    IO.puts("x")\n  end\nend\n'}
REFUSALS=[line for name in ('missing', 'private', 'arity', 'reference', 'fits', 'twomains', 'protocols', 'deep', 'unparsed', 'syntax', 'gone', 'void', 'name', 'mainargs', 'testsmain') for line in (['check', name + '.alc'], ['check', '--json', name + '.alc'])]
# Programs with macros and uses, which the front end expands as the pinned
# ExpandMacros does (tools/alchem-macros.alc): each problem it finds, and one
# inside a template, reported where the macro is called.
MACRO_LIBRARY = '''defmodule Shapes do
  defmacro square(value) do
    quote do
      unquote(value) * scale()
    end
  end

  defmacro report(value) do
    quote do
      shown = unquote(value)
      IO.puts(shown)
    end
  end

  defmacro guarded(do: body) do
    quote do
      if ready() do
        unquote(body)
      end
    end
  end

  defmacro __using__(greeting) do
    quote do
      def greet(): string do
        unquote(greeting)
      end
    end
  end

  def scale(): integer do 2 end
  def ready(): boolean do true end
end
'''

def macro_main(body, extra=''):
    return 'defmodule Main do\n  import "shapes.alc"\n' + extra + '  def main() do\n' + body + '  end\nend\n'

def macro_local(body, macros):
    return 'defmodule Main do\n' + macros + '  def main() do\n' + body + '  end\nend\n'

MACRO_TWICE = '  defmacro twice(v) do\n    quote do\n      unquote(v) + unquote(v)\n    end\n  end\n\n'
MACRO_FILES = {
    'shapes.alc': MACRO_LIBRARY,
    'fine.alc': macro_main('    IO.puts(Integer.to_string(Shapes.square(3)))\n    Shapes.report("x")\n    IO.puts(greet())\n', '  use Shapes, greeting: "hi"\n'),
    'inside.alc': macro_main('    Shapes.report(3)\n'),
    'value.alc': macro_main('    IO.puts(Shapes.square("a"))\n'),
    'arity.alc': macro_main('    IO.puts(Integer.to_string(Shapes.square(1, 2)))\n'),
    'noblock.alc': macro_main('    Shapes.guarded()\n'),
    'block.alc': macro_main('    Shapes.square(2) do\n      IO.puts("x")\n    end\n'),
    'statements.alc': macro_main('    x = Shapes.report("a")\n    IO.puts(x)\n'),
    'notmacro.alc': macro_main('    Enum.each([1]) do\n      IO.puts("x")\n    end\n'),
    'option.alc': macro_main('    IO.puts(greet())\n', '  use Shapes, welcome: "hi"\n'),
    'unknown.alc': macro_main('    IO.puts("x")\n', '  use Missing, greeting: "hi"\n'),
    'defined.alc': macro_main('    IO.puts(greet())\n', '  use Shapes, greeting: "hi"\n  def greet(): string do "mine" end\n'),
    'clash.alc': macro_local('    IO.puts(Integer.to_string(twice(1)))\n', MACRO_TWICE + '  def twice(v: integer): integer do v end\n'),
    'unquoted.alc': macro_local('    IO.puts(Integer.to_string(bad(1)))\n', '  defmacro bad(v) do\n    quote do\n      unquote(w) + 1\n    end\n  end\n\n'),
    'forever.alc': macro_local('    IO.puts(Integer.to_string(again(1)))\n', '  defmacro again(v) do\n    quote do\n      again(unquote(v))\n    end\n  end\n\n'),
    'guard.alc': macro_local('    IO.puts(Integer.to_string(f(3)))\n', MACRO_TWICE + '  def f(x: integer): integer when twice(x) > "a" do\n    1\n  end\n\n  def f(x: integer): integer do\n    0\n  end\n\n'),
    'hygiene.alc': macro_local('    shown = 1\n    report(2)\n    IO.puts(shown)\n', '  defmacro report(v) do\n    quote do\n      shown = unquote(v)\n      IO.puts(Integer.to_string(shown))\n    end\n  end\n\n'),
    # A value a macro pipes into IO.puts has no text where the macro is
    # called: refused there, not left to the compiler (#444).
    'piped.alc': macro_local('    shout(3)\n', '  defmacro shout(v) do\n    quote do\n      said = unquote(v)\n      said |> IO.puts()\n    end\n  end\n\n'),
}
MACRO_LINES=[line for name in MACRO_FILES if name != 'shapes.alc' for line in (['check', name], ['check', '--json', name])]
SCENES=[
    ('alx',{'lib.alc':'defmodule Lib do\n  @doc "Twice a number."\n  def twice(n: integer): integer do n * 2 end\nend\n'},ALX),
    ('reads',{},READS),
    ('project',PROJECT,PROJECT_LINES),
    ('files',TREE,[line for path in TREE for line in (['doc',path],['doc','--json',path])]+[['doc','Protocol'],['doc','--search','subscribe'],['doc','--search','--json','reply']]),
    ('flags',{'lib.alc':'defmodule Lib do\n  def twice(n: integer): integer do n * 2 end\nend\n'},FLAGS),
    ('install',{'.clinerules/alchem.md':'mine\n','AGENTS.md':'# Agents\n\nRead the code.\n','.github/copilot-instructions.md':'a\n<!-- BEGIN alchem agent guide -->\nno end\n'},
     [['agent-install','claude'],['agent-install','claude'],['agent-install','--json','cursor'],['agent-install','--json','cursor'],['agent-install','windsurf'],
      ['agent-install','cline'],['agent-install','--force','cline'],['agent-install','--force','cline'],['agent-install','copilot'],['agent-install','agents'],['agent-install','agents'],
      ['agent-install','--scope','user','claude'],['agent-install','--scope=user','--json','agents'],['agent-install','--dir','sub/deep','claude'],['agent-install','--dir','./other/','--scope','user','agents'],
      ['agent-install','--scope','project','--dir','sub','windsurf']]),
    ('blocks',{'AGENTS.md':'before\n'+BLOCK+'\nafter\n','.github/copilot-instructions.md':BLOCK,'one/AGENTS.md':'\n\n','two/AGENTS.md':'x\n<!-- END alchem agent guide -->\n<!-- BEGIN alchem agent guide -->\n','three/AGENTS.md':'no newline at the end'},
     [['agent-install','agents'],['agent-install','copilot'],['agent-install','--dir','one','agents'],['agent-install','--dir','two','agents'],['agent-install','--dir','three','agents'],['agent-install','--dir','three','--json','agents']]),
    ('fmt',FORMATTING,FORMAT),
    ('refusals',REFUSING,REFUSALS),
    ('macros',MACRO_FILES,MACRO_LINES),
    ('docs',{'held/cli-reference.md':'old\n'},
     [['docs','--check'],['docs'],['docs'],['docs','--check'],['docs','--dir','out/ref'],['docs','--dir','./dot/'],['docs','--check','--dir','held'],['docs','--dir','held'],['docs','-check=false','-dir=held'],['docs','x']]),
]


def cases():
    return json.loads(lzma.decompress(CASES.read_bytes()))


def lay(files,root):
    for path,text in files.items():
        (root/path).parent.mkdir(parents=True,exist_ok=True);(root/path).write_bytes(text.encode())


# What the pinned command's Go toolchain leaves in the home directory.
TOOLCHAIN=('home/.cache/','home/.config/go/','home/go/pkg/mod/cache/','home/AppData/')


def held(root):
    """The files under a directory, by path, but for the Go toolchain's own."""
    return {p.relative_to(root).as_posix():p.read_bytes().decode('utf8','replace') for p in sorted(root.rglob('*')) if p.is_file() and not p.relative_to(root).as_posix().startswith(TOOLCHAIN)}


def scene(command,files,lines,pinned=False):
    """A scene run by a command: what each command line gave, and the files
    left. The pinned command finds a package with the Go toolchain, which it
    is given (pinned); alchem is given none. What the Go toolchain counts of
    its own runs under the home directory is no file of the scene."""
    with tempfile.TemporaryDirectory(prefix='alchem-commands-') as d:
        root=Path(d).resolve();lay(files,root);(root/'home').mkdir(exist_ok=True)
        runs=[]
        for arguments in lines:
            given=''.join(a[1:] for a in arguments if a.startswith('<')).encode()
            run=subprocess.run([str(command)]+[a for a in arguments if not a.startswith('<')],input=given,capture_output=True,cwd=root,env=surroundings(root/'home',pinned,arguments[:1]==['alx']),timeout=900)
            runs.append([run.returncode]+[text.decode('utf8','replace').replace(str(root)+os.sep,'.'+os.sep).replace(json.dumps(str(root)+os.sep)[1:-1],json.dumps('.'+os.sep)[1:-1]) for text in (run.stdout,run.stderr)])
        return runs,{path:text for path,text in held(root).items() if '/go/telemetry/' not in path}


def surroundings(home,pinned=False,building=False):
    """The environment of a command line: the home directory, on Windows
    what a program needs to start, and for the pinned command the Go
    toolchain, kept from the network. Where the pinned command builds (alx)
    it has the surroundings of this program, with the packages its
    programs are made of."""
    if pinned and building:return dict(os.environ,HOME=str(home),USERPROFILE=str(home),GOTELEMETRY='off',GOCACHE=os.environ.get('GOCACHE',str(Path.home()/'.cache/go-build')),GOMODCACHE=os.environ.get('GOMODCACHE',str(ROOT/'.cache/gomod')),GOFLAGS='-mod=mod',GOTOOLCHAIN='local')
    go={'GOPROXY':'off','GOFLAGS':'-mod=mod','GOTOOLCHAIN':'local','GOTELEMETRY':'off'} if pinned else {}
    if os.name!='nt':return {'PATH':os.environ.get('PATH','/usr/bin:/bin') if pinned else '/usr/bin:/bin','HOME':str(home),**go}
    return {**{name:os.environ[name] for name in ('SystemRoot','SystemDrive','TEMP','TMP','PATH') if name in os.environ},'USERPROFILE':str(home),**go}


# What the native compiler says where it cannot compile a program it took:
# never what a command is meant to say, so never a departure recorded as
# meant (scripts/generate-command-cases.py records alchem's answers).
BARE='E_COMPILE: the native compiler does not take something'


def unmeant(known):
    """The departures the cases record that are the native compiler failing
    to compile a program it took, not an answer meant."""
    return [(s['name'],s['lines'][i]) for s in known for i in s.get('departs',[]) if any(BARE in text for text in s['runs'][i][1:])]


# What alchem.exe gives in each scene on Windows, by the scene's name:
# written while the pinned Windows command of the reference compiler, since
# removed, still gave the same, and held by --windows.
WINDOWS=Path(__file__).resolve().parent/'commands-windows.json.xz'


def windows_answers(alchem):
    """Run exactly the recorded scenes, including the files they leave."""
    known=cases()
    assert not unmeant(known),unmeant(known)
    answers={}
    for recorded in known:
        name,files,lines=recorded['name'],recorded['files'],recorded['lines']
        runs,left=scene(alchem,files,lines)
        assert len(runs)==len(lines) and name not in answers,name
        assert not any(BARE in text for run in runs for text in run[1:]),name
        answers[name]={'runs':runs,'left':left}
    return answers


def record_windows(alchem):
    if os.name!='nt':
        raise SystemExit('--record-windows requires Windows and its native alchem.exe')
    answers=windows_answers(alchem)
    packed=lzma.compress(json.dumps(answers,sort_keys=True).encode(),preset=9)
    WINDOWS.write_bytes(packed)
    print(f'Wrote {WINDOWS.name} from {len(answers)} scenes')


def windows(alchem):
    """The scenes run by alchem.exe on Windows give what WINDOWS holds."""
    held=json.loads(lzma.decompress(WINDOWS.read_bytes()))
    answers=windows_answers(alchem)
    assert answers.keys()==held.keys(),answers.keys() ^ held.keys()
    count=0
    for recorded in cases():
        name,lines=recorded['name'],recorded['lines']
        ours,kept=answers[name]['runs'],answers[name]['left']
        assert len(held[name]['runs'])==len(lines),name
        for arguments,seen,expected in zip(lines,ours,held[name]['runs']):
            assert seen==expected,(name,arguments,seen,expected)
            count+=1
        assert kept==held[name]['left'],(name,{path:(kept.get(path),held[name]['left'].get(path)) for path in set(kept)|set(held[name]['left']) if kept.get(path)!=held[name]['left'].get(path)})
    runs,_=scene(alchem,{},[['version'],['version','--json']])
    assert runs[0][0]==0 and runs[0][1].startswith('alchem ') and runs[0][2]=='' and set(json.loads(runs[1][1]))=={'version','platform'},runs
    print(f'PASS commands: {count} command lines in {len(cases())} scenes as harness/commands-windows.json.xz holds them, with the files they write; {runs[0][1].strip()}')


def platform(compiler):
    spec=spec_from_file_location('build_alchem',ROOT/'scripts/build-alchem.py');builder=module_from_spec(spec);spec.loader.exec_module(builder)
    return builder,builder.platform_of(compiler)


# The flags each command reads (tools/alchem.alc, flagged): the help
# spec/guide.json gives lists these and no other, and no flag or command is
# said to be of a toolchain alchem does not use.
READ_FLAGS={'build':{'json','locked','o','target'},'run':{'locked'}}


def help_true():
    """What spec/guide.json says of the commands that is not so: a flag of
    build or run that alchem does not read, or a word of the Go toolchain.
    (harness/check_docs.py asks alchem itself for every command and flag.)"""
    guide=json.loads((ROOT/'spec/guide.json').read_text())
    wrong=[]
    for name,usage,summary,flags in guide['commands']:
        if name in READ_FLAGS and {f[0] for f in flags}!=READ_FLAGS[name]:
            wrong.append(f'{name} lists {sorted(f[0] for f in flags)}, reads {sorted(READ_FLAGS[name])}')
        for text in [usage,summary]+[f[2] for f in flags]:
            if ' Go ' in f' {text} ' or 'GOOS' in text or 'Go toolchain' in text:
                wrong.append(f'{name}: {text.strip()[:80]}')
    return wrong


def verify(compiler):
    assert not help_true(),('spec/guide.json says what alchem does not do',help_true())
    known=cases()
    assert not unmeant(known),('departures that are a program alchem could not compile',unmeant(known))
    # The rule the file's departs are kept by when it is made again.
    spec=spec_from_file_location('generate_command_cases',ROOT/'scripts/generate-command-cases.py');made=module_from_spec(spec);spec.loader.exec_module(made);made.examples()
    # Where the repository is not there the scene of its files is the cases'.
    mine=[[name,files,lines] for name,files,lines in SCENES if name!='files' or TREE]
    assert mine==[[s['name'],s['files'],s['lines']] for s in known if s['name']!='files' or TREE],'harness/commands-cases.json.xz is not of these scenes: run scripts/generate-command-cases.py'
    builder,target=platform(compiler)
    with tempfile.TemporaryDirectory(prefix='alchem-commands-') as top:
        # The alchem the other gates build (scripts/build-alchem.py keeps what
        # the compiler makes of one source), whose version is devel: one
        # built with a version of its own for this gate alone took a build
        # of alchem, most of the gate's time.
        alchem=Path(top)/'alchem';builder.build(compiler,alchem,target.startswith('darwin/'))
        count=0
        for expected in known:
            runs,left=scene(alchem,expected['files'],expected['lines'])
            for arguments,seen,pinned in zip(expected['lines'],runs,expected['runs']):
                assert seen==pinned,(expected['name'],arguments,seen,pinned)
                count+=1
            assert left==expected['left'],(expected['name'],{path:(left.get(path),expected['left'].get(path)) for path in set(left)|set(expected['left']) if left.get(path)!=expected['left'].get(path)})
        # A refusal the front end does not explain names the function the
        # compiler could not make and where it is: not the pinned
        # compiler's message, so not of the scenes. Calling a function
        # from a map literal stands in for a gap the compiler still has.
        refused={'lib/lib.alc':'defmodule Lib do\n  def ok(n: integer): integer do n end\n\n  def twice(n: integer): integer do\n    IO.inspect(%{x: fn -> n end}.x.())\n    n * 2\n  end\nend\n',
                 'a.alc':'defmodule Main do\n  import "lib/lib.alc"\n  def main() do\n    IO.puts(Integer.to_string(Lib.twice(2)))\n  end\nend\n',
                 'b.alc':'defmodule Main do\n  def helper(x: integer): string do\n    IO.inspect(%{x: fn -> x end}.x.())\n    Integer.to_string(x)\n  end\n  def main() do\n    IO.puts(helper(1))\n  end\nend\n',
                 # (In a file's second module, after one whose name is of
                 # several parts: issue #232.)
                 'c.alc':'defmodule Tui.Canvas do\n  def width(), do: 80\nend\n\ndefmodule Main do\n  def helper(x: integer): string do\n    IO.inspect(%{x: fn -> x end}.x.())\n    Integer.to_string(x + Tui.Canvas.width())\n  end\n  def main() do\n    IO.puts(helper(1))\n  end\nend\n',
                 # (In a test, which the compiler names test$N: where its
                 # module starts, not a function of the library.)
                 'd_test.alc':'defmodule DTest do\n  test "refused" do\n    IO.inspect(%{x: fn -> 1 end}.x.())\n  end\nend\n',
                 # (In a script's statements, which are no function the
                 # file writes: where they start, after a comment, after
                 # a module, before one, and beside a module named Main.)
                 'e.exs':'# a script\n\nx = 1\nIO.inspect(%{x: fn -> x end}.x.())\n',
                 'f.exs':'defmodule F do\n  def one, do: 1\nend\n\nIO.inspect(%{x: fn -> F.one() end}.x.())\n',
                 'g.exs':'IO.puts("a")\ndefmodule F do\n  def one, do: 1\nend\nIO.inspect(%{x: fn -> F.one() end}.x.())\n',
                 'h.exs':'defmodule Main do\n  def one, do: 1\nend\n  IO.inspect(%{x: fn -> Main.one() end}.x.())\n'}
        runs,_=scene(alchem,refused,[['check','a.alc'],['build','b.alc'],['alx','<x = 1\nString.to_charlists("a")\ndef f(n: integer): string do\n  n <> "a"\nend\nx\n'],['build','c.alc'],['test','d_test.alc']])
        compiler='E_COMPILE: the native compiler does not take something in '
        assert runs[0]==[1,'',f'.{os.sep}lib{os.sep}lib.alc:4:3: {compiler}Lib.twice/1\n'],runs[0]
        assert runs[1]==[1,'',f'.{os.sep}b.alc:2:3: {compiler}Main.helper/1\n'],runs[1]
        assert runs[3]==[1,'',f'.{os.sep}c.alc:6:3: {compiler}Main.helper/1\n'],runs[3]
        assert runs[4][0]==1 and f'd_test.alc:1:1: {compiler}DTest.test$0/1, a test or setup block of the module\n' in runs[4][1]+runs[4][2],runs[4]
        runs,_=scene(alchem,refused,[['run','e.exs'],['run','f.exs'],['run','g.exs'],['run','h.exs']])
        stated=[f'.{os.sep}e.exs:3:1: ',f'.{os.sep}f.exs:5:1: ',f'.{os.sep}g.exs:1:1: ',f'.{os.sep}h.exs:4:3: ']
        assert runs==[[1,'',place+compiler+"the script's statements\n"] for place in stated],runs
        # alx's inputs, explained by the checker's walk, as the pinned alx
        # says them.
        assert 'alx(2)> ** line 1: undefined function String.to_charlists\nalx(3)> ...(3)> ...(3)> ** line 2: expected integer, found string\nalx(4)> 1\n' in runs[2][1],runs[2]
        # One it does explain is said as the pinned compiler says it.
        runs,_=scene(alchem,{'lib/lib.alc':refused['lib/lib.alc'].replace('    IO.inspect(%{x: fn -> n end}.x.())\n    n * 2\n','    nope_here(n) * 2\n'),'a.alc':refused['a.alc']},[['check','a.alc']])
        assert runs[0]==[1,'',f'.{os.sep}lib{os.sep}lib.alc:5:5: undefined function nope_here\n'],runs[0]
        runs,_=scene(alchem,{},[['version'],['--version'],['version','--json'],['version','-json']])
        text=f'alchem devel {target}\n';data=json.dumps({'version':'devel','platform':target},indent=2)+'\n'
        assert runs==[[0,text,''],[0,text,''],[0,data,''],[0,data,'']],runs
        # What it says is what the module of its build says (version and
        # platform of tools/alchem-guide.alc), and a build given a version
        # writes that one there and changes nothing else: so a release says
        # its own, which the release's jobs look at in each program they
        # publish (.github/workflows/release.yml).
        named,plain=builder.guide_module('v9.8.7-test',target,'b'),builder.guide_module('devel',target,'b')
        assert [(a,b) for a,b in zip(named.split('\n'),plain.split('\n')) if a!=b]==[('  def version(): string do "v9.8.7-test" end','  def version(): string do "devel" end')] and named.count('\n')==plain.count('\n'),'the version of a build is not one line of its guide'
        scripts(alchem)
        replaced(alchem)
        streamed(alchem)
        placed(alchem)
        # The reference pages under docs/ are what this alchem writes, from
        # spec/guide.json: the documentation is the native compiler's.
        if TREE:
            pages=subprocess.run([str(alchem),'docs','--check','--dir',str(ROOT.parent/'docs')],capture_output=True,text=True)
            assert pages.returncode==0,('docs/ is not what alchem docs writes; run native/build/dev/alchem docs --dir docs',pages.stdout,pages.stderr)
    print(f'PASS commands: {count} command lines of help, syntax, doc (the library, files, a project and its packages), docs, agent-guide, agent-install, alx, fmt, the refusals of check and the flags of build, run, check and new in {len(known)} scenes as recorded, with the files they write; version for {target}; a refusal named by its function and place; scripts and the programs run keeps')


def replaced(alchem):
    """build puts a new file in place of the output, not the old one written
    again: macOS keeps an executable's signature check with its file and
    kills the next run of one changed in place (#233)."""
    with tempfile.TemporaryDirectory(prefix='alchem-replaced-') as top:
        (Path(top)/'calc.alc').write_text('defmodule Main do\n  def main() do\n    IO.puts("hi")\n  end\nend\n')
        made=[]
        for _ in range(2):
            run=subprocess.run([str(alchem),'build','-o','calc','calc.alc'],cwd=top,capture_output=True,timeout=300)
            assert (run.returncode,run.stdout,run.stderr)==(0,b'',b''),run
            made.append(os.stat(Path(top)/'calc').st_ino)
        assert made[0]!=made[1],('built over the old file in place',made)
        assert sorted(os.listdir(top))==['calc','calc.alc'],os.listdir(top)
        assert subprocess.run([str(Path(top)/'calc')],capture_output=True,timeout=60).stdout==b'hi\n'


# A program that says it is ready and then reads a line, and two nodes: the
# first starts the second through a port with `alchem run`, hears it say it
# has connected, and lists the nodes it is connected to while the second
# still runs (#456).
ECHO='defmodule Echo do\n  def main() do\n    IO.puts("ready")\n    IO.puts("got " <> inspect(IO.read(:line)))\n  end\nend\n'
PEER=('defmodule B do\n  def main() do\n    [peer | _] = System.argv()\n    ok({}) = Node.start("b", "127.0.0.1:0", "cookie-cookie-cookie")\n'
      '    IO.puts("b connect " <> inspect(Node.connect(peer)))\n    IO.puts("ready")\n    Process.sleep(1500)\n  end\nend\n')
FIRST=('defmodule A do\n  def wait(me: pid[PortEvent]): atom do\n    case Process.receive(me, 120000) do\n      {true, PortEvent.data(line)} ->\n'
       '        IO.puts("peer: " <> line)\n        if line == "ready", do: :ok, else: wait(me)\n      _ -> :gone\n    end\n  end\n\n'
       '  def main() do\n    ok({}) = Node.start("a", "127.0.0.1:0", "cookie-cookie-cookie")\n    me: pid[PortEvent] = Process.self(64)\n'
       '    ok(_) = Port.open("alchem", ["run", "b.alc", "--", Node.address()], me)\n    IO.puts("waited: " <> inspect(wait(me)))\n'
       '    IO.puts("a lists " <> inspect(Node.list()))\n    IO.puts("peer ended: " <> inspect(wait(me)))\n  end\nend\n')


def streamed(alchem):
    """run gives the program this command's own input and output, whatever
    they are: what the program writes is read while it runs, and it reads
    what is written to it after. Through pipes, through a socket, which
    /proc cannot open again (#73), and for a node started through a port,
    which the node it connects to lists while it runs (#456: where there is
    no /proc, macOS, the program had no input and what it wrote came when
    it had ended)."""
    with tempfile.TemporaryDirectory(prefix='alchem-streamed-') as d:
        root=Path(d).resolve();(root/'home').mkdir();(root/'bin').mkdir()
        lay({'echo.alc':ECHO,'a.alc':FIRST,'b.alc':PEER},root)
        env=dict(surroundings(root/'home'),ALCHEM_CACHE=str(root/'cache'))
        def ended(process):
            try:process.wait(timeout=300)
            finally:
                if process.poll() is None:process.kill();process.wait()
            return process.returncode
        process=subprocess.Popen([str(alchem),'run','echo.alc'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,cwd=root,env=env)
        try:
            first=process.stdout.readline()
            process.stdin.write(b'x\n');process.stdin.close()
            rest=process.stdout.read();errors=process.stderr.read()
        finally:status=ended(process)
        assert (status,first,rest,errors)==(0,b'ready\n',b'got "x\\n"\n',b''),('run through pipes',status,first,rest,errors)
        if os.name=='nt':return
        mine,theirs=socket.socketpair()
        try:
            process=subprocess.Popen([str(alchem),'run','echo.alc'],stdin=theirs,stdout=theirs,stderr=subprocess.PIPE,cwd=root,env=env)
            theirs.close();mine.settimeout(300);reader=mine.makefile('rb')
            try:
                # (What is sent to a program that reads nothing is an error
                # here: it is told below with what was read.)
                first=rest=b''
                try:
                    first=reader.readline()
                    mine.sendall(b'x\n')
                    rest=reader.read()
                except OSError as error:rest+=str(error).encode()
                errors=process.stderr.read()
            finally:status=ended(process)
        finally:mine.close()
        assert (status,first,rest,errors)==(0,b'ready\n',b'got "x\\n"\n',b''),('run through a socket',status,first,rest,errors)
        # The second node is run by the alchem the first finds on its path.
        os.symlink(alchem,root/'bin'/'alchem')
        built=subprocess.run([str(alchem),'build','a.alc'],capture_output=True,cwd=root,env=env,timeout=900)
        assert (built.returncode,built.stdout,built.stderr)==(0,b'',b''),built
        run=subprocess.run([str(root/'a')],capture_output=True,cwd=root,env=dict(env,PATH=str(root/'bin')+os.pathsep+env['PATH']),timeout=900)
        assert (run.returncode,run.stdout,run.stderr)==(0,b'peer: b connect {:ok, "a"}\npeer: ready\nwaited: :ok\na lists ["b"]\npeer ended: :gone\n',b''),('a node started with alchem run',run)


# A file of several modules, one of them a struct the other matches, with an
# import beside it; the same with a call nothing defines; and a test file.
PLACED=('defmodule Score do\n  defstruct name: "", points: 0\nend\n\ndefmodule Main do\n  import "lib.alc"\n\n  def tag(s) do\n    case s do\n'
        '      x = %Score{points: 0} -> {:none, x.name}\n      %Score{name: "b"} = x -> {:bee, x.points}\n      x -> {:other, x.name}\n    end\n  end\n\n'
        '  def main() do\n    IO.inspect(tag(%Score{name: "a", points: 4}))\n    IO.inspect(Map.put(%{}, Lib.name(), 1))\n  end\nend\n')
PLACED_LIB='defmodule Lib do\n  def name(): string do\n    "lib"\n  end\nend\n'
PLACED_TEST='defmodule PlacedTest do\n  test "adds" do\n    assert 1 + 1 == 2\n  end\nend\n'


def placed(alchem):
    """What a program is does not depend on what its directories are called:
    one in a directory named as a file is (x.alc, x.exs, x_test.alc, a
    module's name, a name with a space, a link) is checked, run, built,
    formatted and tested as the same files are anywhere else, and what is
    said of it names the file. (A module of a file of several is read under
    the path file.alc/Name.alc, AlchemModules.within; a directory is not
    such a file.)"""
    with tempfile.TemporaryDirectory(prefix='alchem-placed-') as d:
        root=Path(d).resolve();(root/'home').mkdir()
        bad=PLACED.replace('Map.put(%{}, Lib.name(), 1)','nope(1)')
        files={'x.alc':PLACED,'Main.alc':PLACED,'lib.alc':PLACED_LIB,'x_test.alc':PLACED_TEST,'bad.alc':bad,'Bad.alc':bad}
        named=['plain','x.alc','x.exs','x_test.alc','a b','Up.alc','deep/x.alc/y.alc']
        for name in named:lay(files,root/name)
        if os.name!='nt':
            os.symlink(root/'plain',root/'link.alc',target_is_directory=True);named.append('link.alc')
        env=dict(surroundings(root/'home'),ALCHEM_CACHE=str(root/'cache'))
        trace=subprocess.run([str(alchem),'check',str(Path('plain')/'x.alc')],cwd=root,
                             env=dict(env,ALCHEM_TIMES='1'),capture_output=True,text=True,timeout=600)
        assert trace.returncode==0 and trace.stderr.count('T reuse ')>=2,trace.stderr
        def ran(name,*arguments):
            run=subprocess.run([str(alchem),*arguments],capture_output=True,text=True,cwd=root,env=env,timeout=600)
            there=str(Path(name));said=lambda text:re.sub(r'Finished in [0-9.]+ seconds|Randomized with seed [0-9]+','',text.replace(there+os.sep,'D'+os.sep))
            return run.returncode,said(run.stdout),said(run.stderr)
        # Checked in every one, by the path given and by the whole path, with
        # what is said of a call nothing defines.
        def checked(name):
            return [(what,ran(name,'check',at)) for what,at in (('check',str(Path(name)/'x.alc')),('check of the whole path',str(root/name/'x.alc')),('check of a file named as a module',str(Path(name)/'Main.alc')),
                                                                ('check of a call nothing defines',str(Path(name)/'bad.alc')),('the same in a file named as a module',str(Path(name)/'Bad.alc')))]
        # Run, built, formatted and tested in the one a module's path could
        # be taken for whatever the file is called.
        def made(name):
            built=ran(name,'build','-o',str(root/'made'),str(Path(name)/'Main.alc'))
            return [('run',ran(name,'run',str(Path(name)/'x.alc'))),('build',built+(subprocess.run([str(root/'made')],capture_output=True,text=True,timeout=60).stdout,)),
                    ('fmt',ran(name,'fmt','--check',str(Path(name)/'x.alc'))),('test',ran(name,'test',str(Path(name)/'x_test.alc')))]
        plain=checked('plain');whole=made('plain')
        refusal=lambda file:(1,'',str(root/'D'/file)+':18:16: undefined function nope\n')
        assert [seen for _,seen in plain]==[(0,'','')]*3+[refusal('bad.alc'),refusal('Bad.alc')],plain
        assert whole[0][1]==(0,'{:other, "a"}\n%{"lib" => 1}\n','') and whole[1][1]==(0,'','',whole[0][1][1]) and whole[2][1]==(0,'','') and whole[3][1][0]==0 and '1 test, 0 failures' in whole[3][1][1],whole
        for name in named[1:]:
            for (what,seen),(_,wanted) in zip(checked(name)+(made(name) if name=='Up.alc' else []),plain+whole):
                assert seen==wanted,('in a directory named '+name,what,seen,wanted)


def scripts(alchem):
    """alchem FILE, which the pinned command does not have: a file of any
    name runs with every argument after it its own, fmt keeps its #! line,
    and run keeps the program it built for the next run of the same bundle."""
    program=lambda said:'#!/usr/bin/env alchem\ndefmodule Hi do\n  def main() do\n    IO.puts("%s " <> Enum.join(System.argv(), ","))\n  end\nend\n'%said
    lib='defmodule Lib do\n  def name(): string do\n    "lib"\n  end\nend\n'
    uses='#!/usr/bin/env alchem\ndefmodule Uses do\n  import "lib.alc"\n  def main() do\n    IO.puts(Lib.name())\n  end\nend\n'
    with tempfile.TemporaryDirectory(prefix='alchem-scripts-') as d:
        root=Path(d).resolve();(root/'home').mkdir()
        lay({'hi':program('hi'),'b.alc':program('b'),'uses.alc':uses,'lib.alc':lib},root)
        env=dict(surroundings(root/'home'),ALCHEM_CACHE=str(root/'cache'))
        def go(*arguments):
            run=subprocess.run([str(alchem),*arguments],capture_output=True,text=True,cwd=root,env=env,timeout=900)
            return [run.returncode,run.stdout,run.stderr]
        assert go('hi','a','-h')==[0,'hi a,-h\n',''],go('hi','a','-h')
        assert go('b.alc','--','x')==[0,'b --,x\n','']
        assert go('run','b.alc','--','x')==[0,'b x\n','']
        assert go('uses.alc')==[0,'lib\n','']
        assert go('fmt','b.alc')[0]==0 and (root/'b.alc').read_text().startswith('#!/usr/bin/env alchem\n'),(root/'b.alc').read_text()
        missing=go('gone.alc')
        assert missing[0]==1 and 'gone.alc' in missing[2] and 'unknown command' not in missing[2],missing
        kept=sorted(p for p in (root/'cache'/'programs').rglob('*') if p.is_file())
        assert len(kept)==3 and len({p.parent for p in kept})==3,kept
        if os.name!='nt':
            # The program kept for hi is the one run: a stand-in says so.
            said=''
            # A kept program is put in place whole, by its name: one that was
            # run a moment ago may not be opened for writing yet (ETXTBSY).
            def put(p,data):
                new=p.with_name(p.name+'.new');new.write_bytes(data);new.chmod(0o700);os.replace(new,p)
            for p in kept:
                original=p.read_bytes();put(p,b'#!/bin/sh\necho kept "$@"\n')
                said=go('hi','z')[1]
                if said=='kept z\n':break
                put(p,original)
            assert said=='kept z\n',said
            # Another text is another program, which takes the old one's place.
            (root/'hi').write_text(program('hey'))
            assert go('hi','z')==[0,'hey z\n','']
            assert len([q for q in p.parent.iterdir()])==1,list(p.parent.iterdir())


if __name__=='__main__':
    if sys.argv[1]=='--windows':windows(Path(sys.argv[2]).resolve())
    elif sys.argv[1]=='--record-windows':record_windows(Path(sys.argv[2]).resolve())
    else:verify(Path(sys.argv[1]).resolve())
