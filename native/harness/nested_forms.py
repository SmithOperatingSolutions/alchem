"""Forms within forms: each place an expression may stand (OUTER) with each
form that reads what follows it as its own (INNER), for the formatter's
checks (harness/check_format.py).

if c, do: a, for x <- l, do: x, raise "x" and the other calls written
without brackets take the comma, the else: or the do after them; & takes the
operator. One of them within another stands in brackets, or is written with
its own, if(c, do: a). alchem fmt dropped those: if c, do: (if d, do: a),
else: b came out as a program in which the else is the inner if's, and
[(if d, do: a), 1] as one Elixir refuses.
"""

INNER = {
    'if1': 'if n > 1, do: 2',
    'if2': 'if n > 1, do: 2, else: 0',
    'unless2': 'unless n > 1, do: 2, else: 0',
    'ifdo': 'if n > 1 do 2 else 0 end',
    'ifc': 'if(n > 1, do: 2, else: 0)',
    'casedo': 'case n do 1 -> :a; _ -> :b end',
    'casekw': 'case n, do: (1 -> :a; _ -> :b)',
    'conddo': 'cond do n > 1 -> 1; true -> 2 end',
    'condkw': 'cond do: (n > 1 -> 1; true -> 2)',
    'with1': 'with 1 <- n, do: 5',
    'with2': 'with 1 <- n, do: 5, else: (_ -> 6)',
    'withdo': 'with 1 <- n do 5 else _ -> 6 end',
    'for1': 'for x <- [n], do: x',
    'forinto': 'for x <- [n], into: [], do: x',
    'fordo': 'for x <- [n] do x end',
    'trydo': 'try do n rescue _ -> 2 end',
    'trykw': 'try do: n, rescue: (_ -> 2)',
    'recv': 'receive do m -> m after 0 -> 1 end',
    'bare1': 'f n',
    'bare2': 'f n, 1',
    'barekw': 'f n, k: 1, j: 2',
    'remote': 'IO.inspect n, label: "a"',
    'bareopt': 'f n, fn a -> a end',
    'raise': 'raise "x"',
    'raise2': 'raise ArgumentError, message: "x"',
    'callkw': 'f(n, k: 1)',
    'nestedif': 'if n > 1, do: 2, else: (if n < 0, do: 1)',
    'ifif': 'if c, do: (if n > 1, do: 2, else: 3)',
    'assign': 'a = n',
    'assignif': 'a = if n > 1, do: 2, else: 3',
    'ifassign': 'if a = n, do: a, else: 0',
    'block': '(a = n; a)',
    'pipe': 'n |> f()',
    'pipecase': 'n |> case do 1 -> 2; m -> m end',
    'pipeif': 'c |> if do 1 else 2 end',
    'pipeifkw': 'c |> if(do: 1, else: 2)',
    'opcase': '1 + case n do 1 -> 1; _ -> 2 end',
    'caseop': 'case n do 1 -> 1; _ -> 2 end + 1',
    'opif': '1 + if n > 1, do: 2, else: 0',
    'negif': '!if c, do: true, else: false',
    'notcase': 'not case n do 1 -> true; _ -> false end',
    'inif': 'n in if c, do: [1], else: [2]',
    'listif': '[(if n > 1, do: 2), 1]',
    'callif': 'f((if n > 1, do: 2), 1)',
    'fieldif': '(if n > 1, do: l, else: c).a',
    'strif': '"a#{if c, do: 1, else: 2}"',
    'strcase': '"a#{case n do 1 -> 1; _ -> 2 end}"',
    'fn1': 'fn a -> a end',
    'fnif': 'fn a -> if a, do: 1, else: 2 end',
    'fncase': 'fn a -> case a do 1 -> 1; _ -> 2 end end',
    'capt': '&(&1 + 1)',
    'fref': '&f/1',
    'constant': '@z',
    'range': '1..n',
    'not': 'not c',
    'notin': 'n not in [1]',
    'and': 'n and c',
    'negative': '-1',
    'bits': '<<n>>',
    'sigil': '~c"i"',
    'heredoc': 'f("""\n    a\n    """)',
    'keywords': '[a: 1, b: 2]',
}

OUTER = {
    'ifthen': 'if c, do: (X), else: 9',
    'ifelse': 'if c, do: 1, else: (X)',
    'ifonly': 'if c, do: (X)',
    'ifcalled': 'if(c, do: (X), else: 9)',
    'unlessthen': 'unless c, do: (X), else: 9',
    'condition': 'if (X), do: 1, else: 2',
    'ifbody': 'if c do (X) else 1 end',
    'subject': 'case (X) do _ -> 1 end',
    'casearm': 'case n do 1 -> (X); _ -> 1 end',
    'condguard': 'cond do (X) -> 1; true -> 2 end',
    'trybody': 'try do (X) rescue _ -> 1 end',
    'trythen': 'try do: (X), rescue: (_ -> 1)',
    'forvalue': 'for y <- (X), y > 1, do: y',
    'forfilter': 'for y <- l, (X), do: y',
    'forinto': 'for y <- l, into: (X), do: y',
    'forbody': 'for y <- l, do: (X)',
    'withvalue': 'with {:ok, z} <- (X), y <- 2, do: z',
    'withbody': 'with {:ok, z} <- l, do: (X)',
    'withthen': 'with {:ok, z} <- l, do: (X), else: (_ -> 1)',
    'argument': 'f((X), 1)',
    'argument2': 'f(1, (X))',
    'argumentkw': 'f((X), k: 1)',
    'bareargument': 'f 1, (X)',
    'barekeyword': 'f 1, k: (X), j: 2',
    'keyword': 'f(k: (X), j: 2)',
    'dotcall': 'l.((X), 1)',
    'raised': 'raise (X)',
    'list': '[(X), 5]',
    'list2': '[5, (X)]',
    'listhead': '[(X) | l]',
    'listtail': '[1 | (X)]',
    'tuple': '{(X), 5}',
    'tuple2': '{5, (X)}',
    'map': '%{a: (X), b: 1}',
    'mapkey': '%{(X) => 1, 2 => 3}',
    'mapvalue': '%{1 => (X), 2 => 3}',
    'mapupdate': '%{l | a: (X), b: 1}',
    'keywords': '[a: (X), b: 1]',
    'bits': '<<(X), 1>>',
    'left': '(X) + 1',
    'right': '1 + (X)',
    'andleft': '(X) and c',
    'andright': 'c && (X)',
    'joined': '"a" <> (X) <> "b"',
    'compared': '(X) == 1',
    'inleft': '(X) in [1]',
    'added': '(X) ++ [1]',
    'range': '1..(X)',
    'negated': '!(X)',
    'denied': 'not (X)',
    'field': '(X).a',
    'index': '(X)[0]',
    'piped': '(X) |> f()',
    'pipeargument': 'n |> f((X), 2)',
    'pipestage': 'n |> f() |> g((X))',
    'pipethen': '(X) |> then(fn y -> y end)',
    'string': '"a#{(X)}b#{n}"',
    'function': 'fn y -> (X) end',
    'functionarg': 'f(fn y -> (X) end, 1)',
    'clauses': 'fn (y) when y > 1 -> (X); _ -> 1 end',
    'capture': '&f(&1, (X))',
    'captureop': '&(&1 + (X))',
    'bound': 'r = (X)',
    'boundpair': '{q, _} = (X)',
    'first': '(X)\n    1',
    'last': 'n\n    (X)',
}

# A default and a function's one value, which stand in no body.
HEADS = {
    'default': 'def h(q, p \\\\ (X)), do: {p, q}',
    'value': 'def h(n, c), do: (X)',
    'guarded': 'def h(n, c) when c, do: (X)',
}

# & within &, which Elixir compiles neither.
UNREAD = {('capture', 'capt'), ('captureop', 'capt')}


# Statements the parser reads for the checker as something else than they
# are, or that ended elsewhere than Elixir ends them: each stays what it is.
ALONE = [
    'n =~ cond do\n n -> c\n true -> l\nend', 'case n do\n 1 -> l\n _ -> c\nend =~ c', 'String.match?(n, c)',
    'assert first_line_of_the_answer(n, c) =~ "a text that is long enough to stand on a line of its own"',
    'n |> assert()', 'n |> f() |> assert()', 'n |> IO.puts()', 'n |> refute()', 'assert n', 'assert(n)',
    'match?(1, n)', 'x = match?({:ok, _}, n)', 'Enum.filter(l, &match?({:ok, _}, &1))', 'assert match?(^c, n)',
    'case n do\n ~w(a b) -> 1\n ~s(abc) -> 2\n "a" <> b -> b\nend', '[?a, 97, 0x61, 1_000, 1.0e3]',
    'n && c || l', 'n and c or l', 'not n and !c', 'x = !:k', '(n\n!c)', '(n\n-c)', '(n\nc)',
    'n <> (n..c//n)', 'n + (1..c//2)', 'n..(1..2)//3', 'n..1..2//3', '(1..2//3)..n', 'if n..(n..n//n)//n, do: n',
    '(n <> c) <> l', 'n <> (c <> l)', '(n ++ (c ++ l)) ++ n', 'n ++ (c ++ l) ++ n', '(n -- c) -- l', '&(&1 <> "!") <> "?"',
    'raise g ("#{n}"), k: n', 'g ([]), k: n', 'g (n), 1', 'g (n).a', 'g (n)[0]', 'g (g n, 1), 2', 'g (n + 1) * 2',
    'spawn fn -> n end', 'g fn -> n end, 1', 'g &f/1', 'g & &1, 1', 'g nil', 'g true, 1', 'g not n', 'g @x', "g 'a'", 'g [1], 2',
    '(n).(1)', 'n.(1).(2)', 'n.a.(1)', '(n.a).(1)', 'n.(1)', 'n(1)', '-(1)[n]', '-1[n]', '(-1)[n]', '-(-1)',
    '-case n do 1 -> 1; _ -> 2 end + 5', '-(case n do 1 -> 1; _ -> 2 end) + 5', 'not if n do c else l end and c',
    '-try do n rescue _ -> 0 end * 2', '-(try do n rescue _ -> 0 end) * 2', '!for x <- l do x end == l', '2 * -case n do 1 -> 1 end + 1',
    '"a#{(l\n-n)}b"', '"a#{fn -> l\n[n] end}b"', '"a#{if n do\nl\n-n end}b"', '"a#{n\n|> f()}b"',
    # (What mix format knows to take no brackets, short and too long.)
    'assert_receive {:DOWN, ^n, :process, _, :killed}', 'refute_received ^n', 'g ^n', r'x = "\d \e \u00e9 \x41"',
    'assert_receive n', 'assert_receive {:ok, _}, 100', 'assert_received n', 'refute_receive :x', 'refute_received n, "m"',
    'assert_raise A, fn -> n end', 'x = assert_raise A, "m", fn -> n end', 'f(assert_raise A, fn -> n end)', 'assert_raise A, fn ->\nn\nc\nend',
    'assert_in_delta 1, 2, 3', 'reraise n, c, l', 'alias M.N', 'alias M, as: N', 'import M, only: [f: 1]', 'require M', 'use M, a: 1',
    'assert_raise ArgumentError, "a message that is quite long for the line it stands on, too long", fn -> n end',
    'raise ArgumentError, message: "a message that is quite long for the line it stands on, too long for it all, really"',
    'raise "a message that is quite long for the line it stands on, too long for it all, really" <> n <> "and more of it"',
    'import M, only: [aaaaaaaaaaaaaaaaaaaaaaaaaa: 1, bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb: 2, ccccccccccccccccccc: 3]',
    'fn\n 1 -> cond do\n l[n] -> n\n true -> c\n end\nend', 'g(1, %{\na: 1\n}, k: n)',
]
# And those alchem fmt does not take, whose name alone would be a statement
# and the rest another.
UNTAKEN = ['@x [1]', '@doc false', 'n.g c', 'n when c', 'M."f"(1)', 'alias M.{N, O}']


# Modules whose declarations and comments stand in an order of their own:
# each keeps its Elixir tree and its comments, or is left as it is.
ORDERED = [
    'defmodule M do\n  @moduledoc false\n\n  use Mix.Task\n\n  def f(x), do: x\nend\n',
    'defmodule M do\n  use Mix.Task\n\n  @shortdoc "a"\n  @recursive true\n\n  @moduledoc """\n  text\n  """\n\n  def f(x), do: x\nend\n',
    'defmodule A do\n  @moduledoc false\n  @limit 3\n\n  @doc false\n  def limit(), do: @limit\n\n  def main(), do: IO.inspect(limit())\nend\n',
    'defmodule T do\n  use ExUnit.Case\n  @moduletag :a\n\n  @tag :slow\n  @tag timeout: 50, kind: :b\n  test "a" do\n    assert 1 == 1\n  end\nend\n',
    'defmodule T do\n  use ExUnit.Case\n\n  describe "d" do\n    @describetag :x\n    @tag "y"\n    test "a" do\n      assert 1 == 1\n    end\n  end\nend\n',
    'defmodule M do\n  @moduledoc "a \\d \\e"\n\n  @doc "b \\d+ and \\\\d"\n  def f(x), do: x\nend\n',
    'defmodule M do\n  @doc false\n  @deprecated "no"\n  def f(x), do: x\nend\n',
    'defmodule M do\n  @doc "a"\n  @doc since: "1.0"\n  @spec f(any) :: any\n  def f(x), do: x\nend\n',
    'defmodule M do\n  def f(x) do\n    [\n      1,\n      # two\n      2\n    ]\n    |> g(x)\n  end\nend\n',
    'defmodule M do\n  def f(x) do\n    if x == 1 or\n         # two\n         x == 2 do\n      3\n    end\n  end\nend\n',
    '# one\ndefmodule M do\n  # two\n  @a 1\n  # three\n  def f(x), do: x + @a # four\n  # five\nend\n# six\n',
]


def alone(statement):
    return f'defmodule M do\n  def go(n, c, l) do\n    {statement}\n  end\nend\n'


def cases(brackets=True):
    """Each as a file: its name and its text; without the brackets of (X)
    where they are asked away."""
    def within(place, form):
        return place.replace('(X)', f'({form})' if brackets else form)
    found = {}
    for outer, place in OUTER.items():
        for inner, form in INNER.items():
            if (outer, inner) not in UNREAD:
                found[f'{outer}__{inner}'] = f'defmodule M do\n  def go(n, c, l) do\n    {within(place, form)}\n  end\nend\n'
    for outer, place in HEADS.items():
        for inner, form in INNER.items():
            found[f'{outer}__{inner}'] = f'defmodule M do\n  {within(place, form)}\n  def go(n), do: n\nend\n'
    if brackets:
        found.update({f'alone__{number}': alone(statement) for number, statement in enumerate(ALONE)})
    return found
