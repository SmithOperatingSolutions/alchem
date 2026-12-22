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
    return found
