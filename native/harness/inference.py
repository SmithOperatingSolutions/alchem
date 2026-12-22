#!/usr/bin/env python3
"""Where a value takes its type from its context, as the pinned compiler types
programs: values of open type, lambdas in generic calls, argument order."""
from pathlib import Path
import subprocess
import sys
import tempfile
from elixir_forms import options

DECLARATIONS='''  type Tree[t] do
    leaf
    node(left: Tree[t], value: t, right: Tree[t])
  end
  struct Box[t] do
    item: t
    tag: string = "b"
  end
  struct Unit[t] do
    tag: string = "u"
  end
  struct Account do
    owner: string
  end
  type Shape do
    circle(radius: integer)
    empty
  end
  def insert(t: Tree[integer], v: integer): Tree[integer] do Tree.node(t, v, Tree.leaf) end
  def size(t: Tree[x]): integer do
    case t do
      Tree.leaf -> 0
      Tree.node(l, _, r) -> size(l) + 1 + size(r)
    end
  end
  def id(x: t): t do x end
  def twice(f: fn[t, t], x: t): t do f(f(x)) end
  def apply(f: fn[a, b], x: a): b do f(x) end
  def apply2(x: a, f: fn[a, b]): b do f(x) end
  def make(f: fn[t, t]): fn[t, t] do f end
  def both(a: Tree[x], b: Tree[x]): integer do 1 end
  def keep(a: Tree[x], b: Tree[x]): Tree[x] do b end
  def inc(n: integer): integer do n + 1 end
  def add(v: integer, acc: integer): integer do v + acc end
  def pos(v: integer): boolean do v > 0 end
  def mk(name: string): Account do %Account{owner: name} end
  def opt(o: option[integer]): integer do case o do some(n) -> n none -> 0 end end
  def keyed(l: list[tuple[a, b]], key: a): b do
    {_, v} = hd(l)
    v
  end
  def keyed2(key: a, l: list[tuple[a, b]]): b do
    {_, v} = hd(l)
    v
  end
  def yes(b: boolean): string do if b do "y" else "n" end end
'''
# Main bodies the pinned compiler accepts, with their output.
ACCEPTED=[
    ('x = [some(1), none]\ny = [insert(Tree.leaf, 4), Tree.leaf]\nz = [[1], []]\nw = Enum.concat([1], [])\nIO.puts(Integer.to_string(Enum.count(x) + Enum.count(y) + Enum.count(z) + Enum.count(w)))',b'7\n'),
    ('IO.puts(yes(some(1) == none) <> yes(insert(Tree.leaf, 1) == Tree.leaf))\ne: list[integer] = []\nIO.puts(if [] == e do "y" else "n" end)',b'nn\ny\n'),
    ('a = if true do none else some(1) end\nb = if true do some(1) else none end\nc = if true do insert(Tree.leaf, 1) else Tree.leaf end\nd = if true do [] else [1] end\n'
     'e = case 1 do\n  1 -> none\n  _ -> some(2)\nend\nf = case some([1]) do some(l) -> l none -> [] end\nIO.puts(Integer.to_string(opt(a) + opt(b) + size(c) + Enum.count(d) + opt(e) + Enum.count(f)))',b'3\n'),
    ('IO.puts(Integer.to_string(opt(none) + opt(if true do none else some(1) end)))\nIO.puts(Integer.to_string(Tree.leaf |> insert(3) |> size()))',b'0\n1\n'),
    ('y: integer = twice(fn x -> x * 3 end, 2)\nIO.puts(Integer.to_string(y))\nIO.puts(Integer.to_string(twice(fn x -> x * 3 end, 2)))\nIO.puts(apply2(4, fn n -> Integer.to_string(n + 1) end))\n'
     'f: fn[integer, integer] = make(fn x -> x + 1 end)\nIO.puts(Integer.to_string(f(1)))\nn: integer = id(1) + twice(fn x -> x * 3 end, 2)\nIO.puts(Integer.to_string(n))\n'
     'IO.puts(Integer.to_string(1 + twice(fn x -> x * 3 end, 2)) <> Integer.to_string(2 * twice(fn x -> x * 3 end, 2)))\nIO.puts("a" <> twice(fn x -> x <> "!" end, "b"))\nb: boolean = id(1) == 1\nIO.puts(yes(b))',
     b'18\n18\n5\n2\n19\n1936\nab!!\ny\n'),
    ('IO.puts(Integer.to_string(Enum.sum(Enum.map([{1, 2}], fn {a, b} -> a + b end))))\nIO.puts(Integer.to_string(Enum.sum(Enum.map([1], &inc/1)) + apply(&inc/1, 4)))',b'3\n7\n'),
    ('a: Tree[integer] = keep(Tree.leaf, Tree.leaf)\nb: Tree[integer] = Tree.node(Tree.leaf, 1, Tree.leaf)\nc: list[option[integer]] = [none, some(1)]\nd: option[option[integer]] = some(none)\n'
     'e: result[integer, string] = ok(1)\nf: list[integer] = Enum.take([], 2)\ng: list[integer] = Enum.reverse([])\nh: list[integer] = Enum.concat([], [1])\ni: option[integer] = List.first([])\n'
     'j: option[list[integer]] = some([])\nk: map[integer, integer] = Map.put(%{}, 1, 2)\nIO.puts(Integer.to_string(size(a) + size(b) + Enum.count(c) + Enum.count(f) + Enum.count(g) + Enum.count(h) + Map.get(k, 1, 0)))',b'6\n'),
    ('IO.puts(Integer.to_string(Integer.undigits([]) + Enum.sum([]) + Enum.at([], 0, 9)))\nm = %{"a" => [1]}\nIO.puts(Integer.to_string(Enum.count(Map.get(m, "b", [])) + Enum.count(Enum.at([[1]], 5, []))))',b'9\n0\n'),
    # Found by the random search of 2026-11-28: a sum or product of [] where a float is expected; branches that
    # take their type from one another (JSON.decode_as, a library function called with []).
    ('a: float = Enum.sum([])\nb: float = Enum.product([])\nc: float = [] |> Enum.product()\nd: integer = Enum.product([])\ne: float = [] |> Enum.sum()\nIO.puts(Float.to_string(a) <> " " <> Float.to_string(b) <> " " <> Float.to_string(c) <> " " <> Integer.to_string(d) <> " " <> Float.to_string(e))',b'0.0 1.0 1.0 1 0.0\n'),
    ('a = if true do 1.5 else Enum.sum([]) end\nb = if true do Enum.product([]) else 1.5 end\nc = case 1 do\n  1 -> Enum.sum([])\n  _ -> 2.5\nend\nd = cond do\n  false -> 2.5\n  true -> Enum.product([])\nend\nIO.puts(Float.to_string(a) <> " " <> Float.to_string(b) <> " " <> Float.to_string(c) <> " " <> Float.to_string(d))',b'1.5 1.0 0.0 1.0\n'),
    ('a = case Shape.circle(2) do\n  Shape.circle(r) when r > 5 -> Integer.parse("abc")\n  Shape.circle(_) -> JSON.decode_as("7")\n  _ -> ok(7)\nend\nb = if true do JSON.decode_as("5") else Integer.parse("2") end\nc = cond do\n  false -> Integer.parse("1")\n  true -> JSON.decode_as("")\nend\nd = apply2("x", fn t -> case [1] do\n  [] -> JSON.decode_as(t)\n  [_] -> Integer.parse(t)\n  _ -> error("z" <> t)\nend end)\ne = try do\n  JSON.decode_as("5")\nrescue\n  _ -> Integer.parse("abc")\nend\nf = with some(n) <- some(1) do\n  JSON.decode_as("5")\nelse\n  none -> Integer.parse("abc")\nend\nIO.puts(inspect(a) <> " " <> inspect(b) <> " " <> inspect(c) <> " " <> inspect(d) <> " " <> inspect(e) <> " " <> inspect(f))',b'ok(7) ok(5) error("unexpected end of JSON binary at position (byte offset) 0") error("\\"x\\" is not an integer") ok(5) ok(5)\n'),
    ('a = case some(1) do\n  some(_) -> Enum.intersperse(["1"], "x")\n  none -> Enum.map_every([], 2, fn v -> v end)\nend\nb = case some(1) do\n  some(_) -> Enum.map_every([], 2, fn v -> v end)\n  none -> Enum.intersperse(["1"], "x")\nend\nc = cond do\n  false -> Enum.max_by([], fn v -> {255, "a"} end)\n  true -> 7\nend\nd = if true do [4] else Enum.map_every([], 2, fn v -> v end) end\ne = cond do\n  false -> [1.5]\n  false -> Enum.map_every([], 3, fn v -> v end)\n  true -> Enum.reject([], fn v -> v > 1.0 end)\nend\nf = try do\n  Enum.map_every([], 2, fn v -> v end)\nrescue\n  _ -> [1]\nend\ng = with some(n) <- some(1) do\n  Enum.map_every([], 2, fn v -> v end)\nelse\n  none -> [1]\nend\nIO.puts(inspect(a) <> inspect(b) <> inspect(c) <> inspect(d) <> inspect(e) <> inspect(f) <> inspect(g))',b'["1"][]7[4][][][]\n'),
    # Found by the search of seed 2026-11-29: the body of a try that is a call on [], a branch in parentheses.
    ('a = try do\n  Enum.max([])\nrescue\n  _ -> 3.75\nend\nb = try do\n  2.5\nrescue\n  _ -> Enum.max([])\nend\nc = if false do ("" |> JSON.decode_as()) else Integer.parse("1") end\nd = case some(1) do\n  some(_) -> (JSON.decode_as("4"))\n  none -> Integer.parse("1")\nend\ne = if true do 0.5 else ([] |> Enum.max()) end\nIO.puts(inspect(a) <> " " <> inspect(b) <> " " <> inspect(c) <> " " <> inspect(d) <> " " <> inspect(e))',b'3.75 2.5 ok(1) ok(4) 0.5\n'),
    # A call given an empty list alone (hd([]), Enum.max([]), Enum.sum([])) has the
    # type its place asks for: a library function's parameter (an integer is
    # tried, a float, a string and a boolean, and the first the function takes
    # is it), the element before it in a list, the other operand of an operator,
    # a part of an annotated list or tuple, the arm of a rescue.
    ('IO.puts(try do inspect(String.duplicate(hd([]), 3)) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect(Float.round(Enum.sum([]), 1)) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect(Integer.to_string(Enum.product([]))) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect(String.pad_leading(hd([]), Enum.max([]))) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect(String.length((hd([])))) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect([false, Enum.max([])]) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect([1.5, Enum.sum([])]) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect(1.5 + Enum.product([])) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect(1 + Enum.max([])) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect("a" <> hd([])) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect(1.5 < Enum.sum([])) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect(1.5 + Enum.sum([]) + 2.5) rescue m when true -> "failed: " <> m end)\nIO.puts(try do inspect(try do Enum.sum([]) rescue _ -> 1.5 end) rescue m when true -> "failed: " <> m end)\nx: list[float] = [Enum.sum([])]\ny: tuple[float, integer] = {Enum.sum([]), 1}\nIO.puts(inspect(x) <> " " <> inspect(y))',
     b'failed: errors were found at the given arguments:\n\n  * 1st argument: not a nonempty list\n\n0.0\n"1"\nfailed: errors were found at the given arguments:\n\n  * 1st argument: not a nonempty list\n\nfailed: errors were found at the given arguments:\n\n  * 1st argument: not a nonempty list\n\nfailed: empty error\n[1.5, 0.0]\n2.5\nfailed: empty error\nfailed: errors were found at the given arguments:\n\n  * 1st argument: not a nonempty list\n\nfalse\n4.0\n0.0\n[0.0] {0.0, 1}\n'),
    # Found by the search of seed 2026-11-29: a call that holds a lambda (the
    # function a generic call is given, fetched out of a keyword list) as an
    # element after the first of a list, the tail of one, the right operand of ++.
    ('a = [[2], Enum.map([1], Keyword.fetch!([k: fn v -> v + 1 end], :k))]\nb = [2 | Enum.map([1], Keyword.fetch!([k: fn v -> v * 3 end], :k))]\nc = [2.5] ++ Enum.map([1], Keyword.fetch!([k: fn v -> 1.5 end], :k))\nd = [[2], [3], Enum.map([1], hd(Keyword.values([k: fn v -> v end])))]\nIO.puts(inspect(a) <> " " <> inspect(b) <> " " <> inspect(c) <> " " <> inspect(d))',
     b'[[2], [2]] [2, 3] [2.5, 1.5] [[2], [3], [1]]\n'),
    # A list or a map that holds a lambda takes its parameter's type where
    # what is expected of the call and the arguments before it settle that
    # type, and the parameter takes lists alone.
    ('x0: list[integer] = Enum.map([1], Keyword.fetch!([k: fn v -> v + 1 end], :k))\nx1: list[integer] = Enum.map([1], keyed2(1, [{1, fn v -> v + 1 end}]))\nx2: list[integer] = Enum.map([1], Keyword.get([k: fn v -> v + 1 end], :k, hd([fn v -> v + 1 end])))\nx3: list[integer] = Enum.map([1], List.last([fn v -> v + 1 end], hd([fn v -> v + 1 end])))\nIO.puts(inspect([x0, x1, x2, x3]))',
     b'[[2], [2], [2], [2]]\n'),
    # A pipe whose first value is more than one word (-7, :a, a map, a sum,
    # an if) and whose last call needs a type: an argument, a bound value,
    # the value of a branch.
    ('IO.puts(inspect(List.foldl(["a"], [1], -7 |> then(fn _ -> fn v, acc -> acc end end))))\nIO.puts(inspect(List.foldl(["a"], [1], :a |> then(fn _ -> fn v, acc -> acc end end))))\nIO.puts(inspect(List.foldl(["a"], [1], %{1 => 2} |> then(fn _ -> fn v, acc -> acc end end))))\nIO.puts(inspect(List.foldl(["a"], [1], not true |> then(fn _ -> fn v, acc -> acc end end))))\nIO.puts(inspect(List.foldl(["a"], [1], 1 + 2 |> then(fn _ -> fn v, acc -> acc end end))))\nIO.puts(inspect(List.foldl(["a"], [1], if true do 1 else 2 end |> then(fn _ -> fn v, acc -> acc end end))))\nf: fn[string, list[integer], list[integer]] = -7 |> then(fn _ -> fn v, acc -> acc end end)\nx: float = 1 + 2 |> then(fn _ -> Enum.sum([]) end)\ng: fn[integer, integer] = if true do :a |> then(fn _ -> fn v -> v end end) else fn v -> v end end\nIO.puts(inspect({List.foldl(["a"], [2], f), x, g(3)}))',
     b'[1]\n[1]\n[1]\n[1]\n[1]\n[1]\n{[2], 0.0, 3}\n'),
    # A parameter that is a bare type variable gives a call on an empty list
    # a type only where an argument before it or what is expected of the
    # call settles the variable.
    ('IO.puts(try do\n  x: integer = abs(hd([]))\n  inspect(x)\nrescue\n  m when true -> m\nend)\nIO.puts(try do inspect(min(1, hd([]))) rescue m when true -> m end)',
     b'errors were found at the given arguments:\n\n  * 1st argument: not a nonempty list\n\nerrors were found at the given arguments:\n\n  * 1st argument: not a nonempty list\n\n'),
    # A pipe in parentheses piped into a function the compiler builds in: the
    # stage inside takes the parameter's type.
    ('IO.puts(try do inspect(([] |> List.first!()) |> Float.from_integer()) rescue m when true -> m end)',
     b'errors were found at the given arguments:\n\n  * 1st argument: not a nonempty list\n\n'),
    # A struct or a variant is a pattern for a lambda's parameter, as in Elixir.
    ('IO.puts(Enum.join(Enum.map([mk("a")], fn %Account{owner: o} -> o end), ","))',b'a\n'),
    ('IO.puts(Enum.join(Enum.map([{mk("a"), 1}], fn {%Account{owner: o}, n} -> o end), ","))',b'a\n'),
    ('IO.puts(Integer.to_string(Enum.sum(Enum.map([Shape.circle(2)], fn Shape.circle(r) -> r end))))',b'2\n'),
    # A lambda as the default of Map.get beside the map's functions takes
    # their type, as Elixir runs it.
    ('m = %{:b => fn(v: string): integer do 1 end}\nIO.puts(inspect(Map.get(m, :c, fn v -> 0 end).("a")))',b'0\n'),
]
# Main bodies the pinned compiler rejects: (body, what it could not type).
REJECTED=[
    ('IO.puts(inspect(abs(hd([]))))','a call on an empty list for a parameter that is a bare type variable'),
    ('IO.puts(inspect(Kernel.abs(hd([]))))','a call on an empty list for a Kernel parameter that is a bare type variable'),
    ('x: string = inspect(abs(then(7, fn _ -> hd([]) end)))\nIO.puts(x)','such a call where a type is expected of a call whose result does not have the variable'),
    ('l: list[fn[integer, integer]] = [fn x -> x + 1 end] ++ [fn(x: integer): integer do x end]\nIO.puts(inspect(length(l)))','a list of lambdas before ++, which takes no type from the binding'),
    ('IO.puts(Integer.to_string(length(List.update_at([], 0, fn v -> v + 1 end))))','a call on an empty list given to length, which expects nothing of its argument'),
    ('IO.puts(inspect(max(hd([]), 1)))','a call on an empty list before the argument that settles its type variable'),
    ('IO.puts(inspect(abs(then(7, fn _ -> hd([]) end))))','a call holding a lambda for a parameter that is a bare type variable'),
    ('x: list[integer] = Enum.map([1], Enum.fetch!([fn v -> v + 1 end], 0))','a list of lambdas for a parameter that takes any collection'),
    ('x: list[integer] = Enum.map([1], hd(Enum.concat([fn v -> v + 1 end], [fn v -> v + 1 end])))','lists of lambdas for parameters that take any collection'),
    ('x: list[integer] = Enum.map([1], hd(List.flatten([[fn v -> v + 1 end]])))','a list of lists of lambdas for a parameter that takes any collection'),
    ('x: list[integer] = Enum.map([1], Map.fetch!(%{1 => fn v -> v + 1 end}, 1))','a map of lambdas whose key type the argument after it settles'),
    ('x: list[integer] = Enum.map([1], Map.get_lazy(%{1 => fn v -> v + 1 end}, 1, fn -> fn v -> v + 1 end end))','a map of lambdas before its key and a function'),
    ('x: list[integer] = Enum.map([1], keyed([{1, fn v -> v + 1 end}], 1))','a list that holds a lambda before the argument that settles its type'),
    ('IO.inspect([2 | Enum.map([1], Map.fetch!(%{1 => fn v -> v + 1 end}, 1))])','a map of lambdas in a call behind a |'),
    ('l: list[fn[integer, integer]] = [fn x -> x + 1 end] ++ [fn x -> x + 2 end]\nIO.puts(inspect(length(l)))','a list of lambdas as the right operand of ++'),
    ('IO.inspect(hd([]) + 1)','a call on an empty list with more behind it'),
    ('IO.inspect(Enum.max([]))','a call on an empty list given to a function that takes any type'),
    ('IO.puts(inspect(Enum.product([]) + 1.5))','a call on an empty list as a left operand'),
    ('x = none','none bound without a type'),('x = []','an empty list bound without a type'),('x = %{}','an empty map bound without a type'),('x = ok(1)','ok bound without an error type'),
    ('x = Tree.leaf','a variant of a generic type bound without a type'),('x = %Unit{}','a generic struct with an unsettled parameter'),('x = some(none)','none inside some'),
    ('x = [none, some(1)]','a first list element of open type'),('x = {none, 1}','none inside a tuple'),('x = [[], [1]]','an empty list as first element'),
    ('IO.puts(yes(none == some(1)))','none as a left operand'),('IO.puts(yes(Tree.leaf == insert(Tree.leaf, 1)))','a variant as a left operand'),
    ('IO.puts(Integer.to_string(size(Tree.leaf)))','a variant for a parameter with an unsettled variable'),('x = id(Tree.leaf)','an open value through a generic function'),
    ('y = twice(fn x -> x * 3 end, 2)','a lambda before the argument that settles it, without a type'),('IO.puts(Integer.to_string(twice(fn x -> x * 3 end, 2) + 1))','such a call as a left operand'),
    ('IO.puts(twice(fn x -> x <> "!" end, "b") <> "a")','such a call as a left operand of <>'),('IO.puts(apply(fn n -> Integer.to_string(n + 1) end, 4))','a lambda whose parameter only a later argument settles'),
    ('f = make(fn x -> x + 1 end)','a lambda only the result type settles, without one'),('x = if true do [] else [] end','branches that are both open'),
    ('IO.puts(Enum.join(Enum.map(["a"], &id/1), ","))','a generic function reference as a callback'),('IO.puts(Integer.to_string(apply(&id/1, 4)))','a generic function reference for a generic parameter'),
    ('IO.puts(Integer.to_string(both(Tree.leaf, Tree.node(Tree.leaf, 1, Tree.leaf))))','an open first argument'),('IO.puts(Integer.to_string(both(Tree.node(Tree.leaf, 1, Tree.leaf), Tree.leaf)))','an open argument of a constructor'),
    ('x = Tree.node(Tree.leaf, 1, Tree.leaf)','a constructor whose first argument is open, without a type'),('x = Enum.concat([], [1])','an empty first argument of concat, without a type'),
    ('x = Map.put(%{}, "a", 1)','an empty map as first argument, without a type'),('IO.puts(Integer.to_string(Enum.count([])))','count of an empty list'),('IO.puts(Enum.join([], ","))','join of an empty list'),
    ('IO.puts(Integer.to_string(Enum.reduce([], 42, &add/2)))','reduce over an empty list'),('IO.puts(Integer.to_string(Enum.count(Enum.map([], &inc/1))))','map over an empty list'),
    ('IO.puts(Integer.to_string(Enum.count(Enum.filter([], &pos/1))))','filter of an empty list'),('IO.puts(if Enum.empty?([]) do "y" else "n" end)','empty? of an empty list'),
    ('IO.puts(Integer.to_string(Map.get(%{}, 1, 5)))','get from an empty map'),('IO.puts(Integer.to_string(Enum.count(Map.keys(%{}))))','keys of an empty map'),
    ('x = case some(1) do\n  some(_) -> JSON.decode_as("")\n  none -> ok(7)\nend','decode_as beside ok alone, which settles no error type'),
    ('x = case some(1) do\n  some(_) -> ok(7)\n  none -> JSON.decode_as("")\nend','ok alone before decode_as'),
    ('x = Enum.map_every([], 2, fn v -> v end)','map_every over an empty list, without a type'),
    ('x = Enum.max_by([], fn v -> {255, "a"} end)','max_by over an empty list, without a type'),
    ('IO.puts(Float.to_string(Enum.product([]) + 1.5))','a product of an empty list as a left operand'),
    ('x = if true do JSON.decode_as("1") else JSON.decode_as("2") end','decode_as in both branches'),
    ('x = case some(1) do\n  some(_) -> Enum.map_every([], 2, fn v -> v end)\n  none -> Enum.max([])\nend','two arms that each call a function with an empty list'),
]


def verify(compiler):
    with tempfile.TemporaryDirectory(prefix='alchem-inference-') as d:
        root=Path(d)
        def compiled(body):
            return subprocess.run([str(compiler)],input=('defmodule M do\n'+DECLARATIONS+'  def main() do\n'+body+'\nSystem.halt(0) end end').encode(),capture_output=True,env={'PATH':''},timeout=120)
        for body,stdout in ACCEPTED:
            result=compiled(body)
            assert (result.returncode,result.stderr)==(0,b''),(body[:100],result.returncode,result.stderr)
            out=root/'out';out.unlink(missing_ok=True);out.write_bytes(result.stdout);out.chmod(0o700)
            run=subprocess.run([str(out)],capture_output=True,env={'PATH':''},timeout=120)
            assert (run.returncode,run.stdout,run.stderr)==(0,options(stdout),b''),(body[:100],run)
        for body,label in REJECTED:
            result=compiled(body+'\nIO.puts("x")')
            assert (result.returncode,result.stdout)==(65,b''),(label,result.returncode)
    print(f'PASS inference: {len(ACCEPTED)} programs whose values take their types from context, {len(REJECTED)} the pinned compiler cannot type and rejects')


if __name__=='__main__':verify(Path(sys.argv[1]).resolve())
