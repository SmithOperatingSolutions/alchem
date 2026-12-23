# Patterns

The self-hosted compiler matches patterns as the pinned language does: in
`case` arms, in bindings, and in the parameters of named functions and of
`fn p -> ... end`.

## Forms

- `_` matches anything; a name matches anything and binds it; `^name` matches
  the value of an existing binding (any type `==` can compare).
- Integer and string literals, `true` and `false` match themselves.
- `{p, q}` matches a tuple; `%Name{field: p}` a struct, fields not listed being
  ignored; `Name.variant(p, q)` and `Module.Name.variant(p)` a sum variant;
  `some(p)`, `none`, `ok(p)` and `error(p)` options and results.
- `[]`, `[p, q]`, `[head | tail]` and `[p, q | tail]` match lists. A tail that is
  named or matched further is the list from that element on: nothing is copied.
- `%{key => p}` matches a map holding every listed key with a matching value;
  `%{}` matches any map.
- Patterns nest to any depth, and a name may be bound once per pattern.

## Where they stand

- `case value do pattern -> body ... end` works for a value of any type. An arm
  may have a guard, `pattern when condition -> body`. The arms must match every
  value: integers, strings and maps need a catch-all, while booleans, options,
  results, sum types, lists and their combinations are complete when every
  shape is covered, for example `{true, n}` and `{false, n}`. An arm that no
  value can reach is rejected, as is a case whose only cover is guarded.
- `pattern = value` binds the names of a pattern that need not match every
  value; a value that does not match stops the program with status 1 and, on
  standard error, its place, `no match of right hand side value:` and the
  value ("What a failed match says" below), and the active calls
  (`spec/alchem-traces.md`).
- A parameter of a named function may be a pattern, `def f({a, b}: tuple[integer, integer])`.
  The clauses of a function together must match every value
  (`spec/alchem-clauses.md`). A parameter of `fn {a, b} -> ... end`
  may be any pattern and fails like a binding when it does not match.

## What a failed match says

Elixir's message, with the value as `inspect` writes it at its defaults,
laid out at 80 columns and set in by four:

| Fails | Message | Made by |
| --- | --- | --- |
| `pattern = value`, a `fn some(x) -> ...` | `no match of right hand side value:` and the value | `ni_matched` |
| `case` | `no case clause matching:` and the value | the arm the front end adds, `Kernel._unmatched` |
| `with ... else` | `no with clause matching:` and the value | `ni_failing` (`wc_arms`), or the arm the front end adds |
| `try ... else` | `no try clause matching:` and the value | `ty_unmatched` |
| the clauses of a function or a `fn` | `no function clause matching in M.f/2`; where nothing rescues it, the arguments too | the clause the front end adds, `Kernel._unclaused` |

A binding keeps its value on the stack while it is matched, one push and
one add for a match that succeeds. The code of its failure stands behind
the test: the value, the address of its type's description, and a call of
the printing routine (`ins_message` in `spec/integer-parse-x86_64.s`),
which makes the message; the trace routine takes it from there. That is
about 50 bytes and the description. A pattern that takes every value of its
type has no such code.

The printing routine comes with a program that has a match that can fail
though nothing in it says `inspect` (`na_shared`), and without its tables
where it can need none of them: 19 KB hold Elixir's rules for atoms beyond
ASCII, which a program has only where its text holds such a character or
it makes atoms as it runs, and 4 KB what `Integer.parse` quotes.

A value whose type mentions a type variable needs its twin
(`spec/alchem-json.md`, "Type variables"), so a generic function that
matches one is described. Still said as `pattern match failed`, without
the value: a failure inside a library function, and a binding of a map
whose keys are of several types (`spec/alchem-mixed-keys.md`), whose held
form no message may show.

## How it is compiled

A pattern is parsed against the type it matches into a small tree: anything,
a name's slot, or a constructor with its sub-patterns, the number of
constructors its type has (none for integers, strings and maps), and how its
value is tested and its parts found. Matching code takes the value in RAX and
leaves 1 or 0 in AL: a constructor tests its tag, keeps the value on the stack
and matches each part in turn, skipping the rest at the first failure. Literals
and pins compare with the code `==` uses. A list's tail and a map's value are
found at run time; a tail is the address of the list's second pair
(`np_tail`, `alchem-lists.md`) and takes no memory.

Exhaustiveness and unreachable arms use the usual matrix test on those trees: a
row of patterns is useful when it can match a value no earlier row matches,
found by specializing on each constructor when the earlier rows name all of a
type's constructors and by dropping the column otherwise.

The cases with one arm per constructor of an option, result or sum type keep
their direct code; every other case goes through the matcher.

## Native limits

- Annotated lambdas take plain names, as upstream requires.

`harness/patterns.py` checks these against the pinned upstream outcomes.
