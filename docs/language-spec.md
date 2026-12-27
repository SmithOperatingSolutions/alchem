# Alchem language specification — experimental subset

An Alchem file contains one `defmodule UppercaseName do ... end`, or several, as an Elixir file may. The entry module has exactly one zero-argument `main/0`; imported library modules do not. Relative imports and qualified calls connect modules without global mutable state. See [modules](modules.md). The compiler checks the entire file before it writes the executable, including unused functions and untaken branches.

## Values, bindings and expressions

Primitive types are `integer` (signed 64-bit), `float` (64-bit IEEE 754), `boolean` (`true`/`false`), `atom` and `string` (decoded UTF-8 with Elixir's escapes). `nil` is a value, the atom `:nil`, and `true` and `false` are the atoms `:true` and `:false`, as in Elixir. A string may be written over several lines, a line break in it being part of the text and a backslash before one standing for nothing. Its escapes are `\n`, `\t`, `\r`, `\e`, `\s`, `\a`, `\b`, `\d`, `\f`, `\v`, `\0`, `\\`, `\"` and `\#`, a byte `\xHH`, and a code point `\uHHHH` or `\u{H...}` (one to six hex digits); a backslash before any other character stands for that character, as in Elixir (`"\101"` is `"101"`, and there are no octal escapes). Invalid UTF-8 and a `\x` or `\u` that is not whole are compilation errors. An integer literal outside the 64-bit range is a `BigInt`. A byte escape such as `\x00` or `\xff` writes a byte that cannot be typed, so a literal can hold binary data. String equality compares decoded bytes without Unicode normalization. As in Elixir, `?c` is the integer code of the character `c`: `?a` is 97, `?é` is 233, and after `?` a backslash takes Elixir's escapes (`?\n`, `?\s`, `?\\`, `?\e`, `?\d`, `?\0`); `alchem fmt` keeps it as written.

Bindings use `name = expression`, with optional annotations such as `xs: list[integer] = []`. Destructuring bindings are described below. Names start with a lowercase Unicode letter or underscore and continue with letters, digits or underscores. Keywords such as `do`, `if` and `assert` are reserved. A name may be bound again, as in Elixir: `x = x + 1` makes a new binding, and the earlier value is unchanged wherever it was already used, a closure made before it included. Binding a name inside a branch does not change it outside the branch. Unused bindings are allowed. Names must be defined before use. Each function has its own scope; branch-local bindings do not escape their branch, and separate branches may use the same new name.

```elixir
count = 2 + 3 * 4
ready = count > 0 and not false
assert(ready and count == 14)
count = count + 1
if ready do
  count = 0
  assert(count == 0)
end
assert(count == 15)
```

Operators, from the tightest to the loosest, each row binding as Elixir's do:

| Operators | Behavior |
| --- | --- |
| postfix `[key]`, `(arguments)`, `.(arguments)` | Map access; invocation of a function-valued expression |
| unary `-`, `+`, `not`, `!`, `~~~` | Negation of a number; boolean negation; truthy negation; bitwise complement |
| `**` | Power |
| `*`, `/`, `%` | Multiplication, checked for integers; division, which always gives a float, as Elixir's; integer remainder |
| `+`, `-` | Addition and subtraction, checked for integers |
| `++`, `--`, `<>`, `..`, `..//` | Lists joined and taken away; strings joined; ranges. These group from the right |
| `^^^` | Bitwise exclusive or |
| `in`, `not in` | Membership and its negation |
| `|>`, `<<<`, `>>>` | Insert the left value as the first call argument; shifts |
| `<`, `<=`, `>`, `>=` | Ordering of two values of one type |
| `==`, `!=`, `===`, `!==`, `=~` | Equality of any two values; a text matched by a pattern |
| `and`, `&&`, `&&&` | Conjunction, short-circuits on false; bitwise and |
| `or`, `\|\|`, `\|\|\|` | Disjunction, short-circuits on true; bitwise or |

Operators of one row group from the left, but for those that join lists and strings: `2 ** 3 ** 2` is `64`, and `[1] -- [2] ++ [1]` is `[1] -- ([2] ++ [1])`. Comparisons may be chained as any other operators, `1 < 2 == true` being `(1 < 2) == true`. `not a in b` and `!a in b` are the negation of `a in b`, and an `in` after a `not in` needs brackets. Parentheses group any expression. Unary minus is separate from subtraction, so `n-1` is valid. Leading-zero integer literals are decimal. An `integer` runs from `-9223372036854775808` to `9223372036854775807`; a literal past either end is a `BigInt`.

All integer arithmetic detects overflow and fails with `integer overflow: use a BigInt operand for results outside 64-bit range`; a value of the library's type `BigInt` grows instead. In arithmetic an integer meets a float as a float, as in Elixir: `1 + 1.5` is `2.5`. Compared, with `==`, `!=`, `<`, `>`, `<=` and `>=`, the two are compared by their values, exactly: `1 == 1.0` is true, and `9007199254740993 == 9007199254740992.0` is false, though the integer made a float would be that float. `/` gives a float (`7 / 2` is `3.5`); `div(a, b)` is the integer quotient, truncated toward zero, and `rem(a, b)` or `a % b` the remainder, with the dividend's sign. Zero divisors fail with `bad argument in arithmetic expression`, Elixir's `ArithmeticError`. Minimum integer divided by -1 overflows; its remainder modulo -1 is zero. Conditions are truthy, as in Elixir: `nil` and `false` are false and every other value is true, `0` and `""` included. `and`, `or` and `not` need a boolean on the left and fail on another value; `&&`, `||` and `!` take any value (see Ranges, membership and more operators). There is no implicit conversion between numbers and strings. Untaken branches and short-circuited operands are not evaluated, but are still type-checked. Language-defined runtime failures exit with status 1, as an Elixir script that fails does, and print a source diagnostic.

## Statements and conditionals

Function bodies contain one or more bindings, expressions, `assert(condition)`, returns, conditionals, or `case` statements. Statements run in source order and are separated by whitespace, including newlines. Binary expressions may continue across whitespace, but a line that starts with `(`, `[` or `-` begins a new statement instead of continuing the expression above it; end the previous line with the operator to continue. `IO.puts` writes a string, number or atom plus newline to stdout and gives `:ok`. `assert` takes a boolean or a comparison and is a statement only; a false assertion reports `assertion failed` on stderr and stops execution with status 1.

```elixir
ready = Enum.count([1, 2]) > 1
if ready do
  IO.puts("ready")
else
  IO.puts("waiting")
end
```

```output
ready
```

`else` is optional. Branches may contain nested conditionals. Present blocks must contain a statement. An `if` can also produce a value (see If and case as values).

## Functions

Functions other than `main` take typed parameters and a return type. A type left out is inferred: a return type from the body, a parameter's type from the function's calls, learned across the program. The final expression of a body is its value and `return` exits early (see Implicit returns and function clauses). Zero parameters are allowed, written `def name() do` or, as Elixir writes them, `def name do` (`def name: type do` with a return type). A body may be one expression on the line, `def name(x: integer): integer, do: x + 1`. `return expression` must match the declared type, and all paths must return. Unreachable statements after a guaranteed return are rejected. `main` has no parameters and no return annotation, and cannot use `return`.

```elixir
defmodule Example do
  def factorial(n: integer): integer do
    if n <= 1 do
      return 1
    else
      return n * factorial(n - 1)
    end
  end

  def main() do
    answer = factorial(5)
    assert(answer == 120)
  end
end
```

Functions may call functions declared later, including recursive and mutually recursive calls. Arguments are evaluated left to right and checked for type and arity; an integer is not taken where a `float` parameter is declared. Calls may appear in expressions or as statements that discard their result. A call may be written without brackets, as Elixir allows: `IO.puts "hi"`, `raise MyError, message: "m"`, its arguments running to the end of the line. `main` cannot be called. Functions may emit output and assert.

A call in return position to the function itself, such as `count(rest, seen + 1)` as the value of a branch, or to a function that it is in a cycle of such calls with (`even` that ends in `odd(n - 1)`, and `odd` that ends in `even(n - 1)`, through any number of functions), runs as a loop, as in Elixir: it uses no stack and is not counted against the call depth. This covers a call that is the whole value a function returns, directly or as the last expression of an `if`, `case`, `cond`, `with` or `receive` branch, or as the last operand of `and`, `or`, `&&` or `||`. A call whose result is used further (`n * factorial(n - 1)`), a call through a function value (`f.(x)`), a call at the end of a `fn`, a call inside a `try`, and a call in return position that is in no such cycle are ordinary calls; the last is a jump in Elixir too, and here it keeps the caller in the trace of a failure. Each process may nest at most 100,000 function and closure calls; going deeper fails that process with `call depth exceeded` at the called function's definition, which callers, monitors and supervisors observe like any other failure. This is not a BEAM implementation. Typed local processes and supervision are described in [runtime](runtime.md). Type annotations and `return` are Alchem design choices, not Elixir syntax compatibility.

## Typed lists and tuples

Lists are homogeneous and preserve element order: `[1,2,3]` has type `list[integer]`, and `[1, "a"]` is refused. Tuples have a fixed shape with independently typed positions: `{1,"ok"}` has type `tuple[integer,string]`. Nesting is supported in both values and function parameter/return types, for example `list[tuple[integer,string]]`. The empty tuple `{}` has type `tuple[]`.

```elixir
empty: list[integer] = []
nested: list[list[integer]] = [[],[1,2]]
pair = {[1,2],"ok"}
assert(Enum.at(elem(pair, 0), 1) == 2)
assert(tuple_size(pair) == 2)
assert(length(empty) == 0 and length(nested) == 2)
assert(Enum.at(empty, 0) == nil)
```

An empty list literal takes its element type from a binding annotation, a function parameter/return type, the other elements beside it or the way the list is used later; `[]` alone is an empty list and `length([])` is 0. There are no implicit conversions between collection types; type variables are described under Generics.

A list's elements are read with `Enum.at(list, index)`, from 0, which gives `nil` past the end. A list is not indexed with `[ ]`: Elixir's Access indexes no list (it raises `ArgumentError`), and `alchem` refuses `list[index]` where it is written, naming `Enum.at`. Nor is a tuple: its elements are read with `elem(tuple, index)`, the index a zero-based integer literal in range, checked at compile time. `length(list)` takes a list and `tuple_size(tuple)` a tuple, each evaluating its argument exactly once.

```elixir refused
items = [1, 2, 3]
first = items[0]
# refused: a list is not indexed with [ ], as Elixir's Access indexes no list: write Enum.at(list, index)
```

`==` and `!=` compare collections structurally and recursively. List order and length matter; tuple arity and order matter. Empty lists and empty tails compare equal within the same type. `<`, `<=`, `>` and `>=` order two lists or two tuples of one type element by element. Values cannot be updated or mutated. List tails may share read-only storage. This implementation uses deep equality; it does not promise linked-list complexity or a particular allocation cost. List operations are described below.

## Patterns and case

A list is also built in front of another with `[first | rest]` or `[first, second | rest]`, which shares `rest`.

Bindings may destructure a value using names, `_`, primitive literals, tuples, exact-length lists, and head/tail list patterns:

```elixir
{count,label} = {3,"ok"}
[first | rest] = [1,2,3]
[1,2,3] = [1,2,3]
true = count > 0
_ = rest
assert(first == 1 and rest == [2,3] and label == "ok")
```

A name in a pattern is bound to what it matches, whether or not the name was bound before; a name written twice in the pattern of a `case` arm matches only when both places hold equal values. `_` discards without defining a name. Matching an existing variable uses a pin pattern, described below. Fixed lists match exact lengths. `[a,b | rest]` matches at least two elements, then matches `rest` against the remaining list. Patterns may nest, including in the tail position. Type/tuple-shape mismatches fail compilation. A binding whose literal or list-length pattern fails at runtime with the value that did not match, `no match of right hand side value:` and the value as `inspect` writes it, as Elixir's `MatchError` does. The subject is evaluated once, and names are introduced only after the whole pattern succeeds. Optional binding type annotations apply to the subject and can type nested empty lists.

```elixir
items = [4, 5, 6]
case items do
  [] -> IO.puts("empty")
  [head | tail] -> assert(head == 4 and length(tail) == 2)
end
```

`case` evaluates its subject once, selects the first matching arm in source order, and runs that arm only. Each arm has a nonempty body and its own scope; captures cannot escape the arm, and one named as an outer binding leaves the outer binding as it was. Nested `if`/`case` and returns are supported. A function using a terminal `case` must return from every arm.

A value no arm of a `case` takes fails where the case is, `no case clause matching:` and the value, as Elixir's `CaseClauseError` does, and one no clause of a `fn` takes fails its call (`FunctionClauseError`). The compiler does not ask for a catch-all: a `case` over a boolean, an atom, an integer or a sum type may leave values out. Duplicate branches, branches subsumed by an earlier pattern, and branches after proven complete coverage are rejected (`unreachable case branch`) when the checker can prove them unreachable. Other overlaps retain first-match semantics. Guard conditions are described below, and `case` as a value under If and case as values.

## Pin patterns

`^name` matches only a value equal to the existing binding `name`; it binds nothing. A plain name in a pattern always introduces a new binding, so a pin is how a pattern refers to a value already in scope.

```elixir
expected = 1
pair = {1, "one"}
label = case pair do
  {^expected, label} -> label
  {_, _} -> "other"
end
assert(label == "one")
```

The pinned binding must exist before the pattern begins (a name bound earlier in the same pattern cannot be pinned), must have exactly the type at that position, and that type must support equality. Pins work in bindings, `case` arms, and inside list and tuple patterns and the values of map patterns. A pin can fail to match, so it never makes a `case` complete; a repeated identical pin arm is reported as unreachable. A failed pinned binding fails as any other, naming the pattern's place.

## Pipes

`value |> function(extraArguments)` means `function(value, extraArguments)`. The target must be a call with parentheses, including for zero additional arguments: a named function, a function of a module, or a function value called with a dot, `value |> f.()`. Pipe chains associate left to right, bind less tightly than arithmetic and more tightly than comparisons, and preserve function type/arity checks. The left value is evaluated exactly once, before the remaining arguments. There are no placeholders. `IO.puts` may be a final pipe target as a statement.

```elixir
defmodule Example do
  def add(a: integer, b: integer): integer do
    a + b
  end

  def double(n: integer): integer do
    n * 2
  end

  def main() do
    answer = 1 |> add(2) |> double()
    assert(answer == 6)
    increment = fn n -> n + 1 end
    assert((answer |> increment.()) == 7)
    "ready" |> IO.puts()
  end
end
```

```output
ready
```

## Runtime diagnostics

Assertions, checked arithmetic, failed lookups and failed destructuring emit a diagnostic line on stderr, followed by the frames of the calls that led to it:

```text
program.alc:12:8: bad argument in arithmetic expression
  at Example.main (program.alc:12)
```

The path is the source path given to the command. Lines and columns are one-based; columns count decoded Unicode characters. Arithmetic locations identify the operation and assertion/match locations identify the statement start. Called functions report the failing operation's own source location. A key that `Map.fetch!` does not find and an index that `Enum.fetch!` does not reach use the same location format. Known failures exit with status 1 and give no temporary paths or tracebacks of the build.

## Function values and list operations

`&name` references a declared user function, and `&name/arity` one arity of it; `&Module.name/arity` references a function of a library module. References are typed: `fn[Arg1,Arg2,...,Result]`, with the result type last (`fn[integer]` is a zero-argument function returning integer). References may be bound, passed, returned, or stored in collections. A function value is called with a dot, as Elixir calls it, `callback.(value)`; a callable binding may also be invoked by name, `callback(value)`. Function parameters accept the same `fn[...]` annotations. A direct call by name prefers a declared function over an equally named local binding; a local callable is used when no declared function has that name. Call it with the dot, or choose distinct callback names, to avoid this ambiguity.

Functions of one name with different numbers of parameters are different functions, as in Elixir: `area/1` and `area/2` may both be defined, anywhere in the module, and each call goes to the one that takes its number of arguments, from the module itself or, written `Module.area(...)`, from another. A reference to such a name must give the arity, `&area/2`. A default argument makes a function accept a range of argument counts, and two arities of one name may not both accept the same count. A library function is referenced with its module and arity (`&String.length/1`); `&length/1` and a module function without its arity are refused. Function values, and collections containing them, cannot be compared for equality. Function-valued expressions can be called directly, including `Enum.at(callbacks, 0).(value)` or `make_callback().(value)`.

| Operation | Contract |
| --- | --- |
| `[value \| xs]` | Return a list with `value` before all `xs` elements, leaving `xs` unchanged; the element type must match |
| `Enum.concat(xs, ys)`, `xs ++ ys` | Return a fresh list containing both lists in order; their element types must match |
| `Enum.map(xs, callback)` | Call `fn[T,R]` once per element in order and return `list[R]` |
| `Enum.filter(xs, predicate)` | Call `fn[T,boolean]` once per element in order; retain true elements in their original order |
| `Enum.reduce(xs, initial, callback)` | Left-fold using `fn[T,A,A]`, calling `(element, accumulator)` in order, as Elixir's; return `initial` unchanged for an empty list |

The bare `prepend`, `concat`, `map`, `filter`, `reduce`, `put`, `get` and `has_key` are no functions of Elixir: each is refused where it is called, with the call to write instead. A module's own function of one of these names, an imported one (`import Enum, only: [map: 2]`) and a variable of the name are as any other.

```elixir refused
doubled = map([1, 2], fn n -> n * 2 end)
# refused: map/2 is no function of Elixir: write Enum.map(enumerable, fun)
```

```elixir
defmodule Example do
  def double(n: integer): integer do return n*2 end
  def positive(n: integer): boolean do return n>0 end
  def sum(n: integer,acc: integer): integer do return acc+n end

  def main() do
    total = [-1,0,1,2] |> Enum.map(&double) |> Enum.filter(&positive) |> Enum.reduce(0,&sum)
    assert(total == 6)
    assert(Enum.map([],&double) == [])
    assert([1 | []] == [1])
    assert(Enum.map(["ab", "c"], &String.length/1) == [2, 1])
  end
end
```

Here `[-1,0,1,2] |> Enum.map(&double) |> Enum.filter(&positive) |> Enum.reduce(0,&sum)` evaluates to 6. Callback arguments and results are checked. Empty inputs do not call callbacks. Typed callbacks supply context for empty list literals, e.g. `Enum.map([],&double)`. `[1 | []]` can infer its element type.

Arguments follow normal eager, left-to-right evaluation before the operation. Callback failures preserve their source location and stop execution. Operations never mutate inputs. Costs with the current backend: `[value | xs]` is amortized O(1) when a list is grown one element at a time, so building a list by repeated `[value | xs]` is linear overall; a second `[value | xs]` onto a list that has already been extended copies it once (O(n)) and is then cheap again. Taking a tail with `[head | tail]` or `List.drop`, and `List.take`, are O(1) and share storage with the original. `Enum.at` and `length` are O(1). `Enum.concat` is O(n+m), and `Enum.map`/`Enum.filter`/`Enum.reduce` visit the input once, excluding callback costs. An `Enum.reduce` that builds a map or set updates one map in place, instead of copying a path of it for every element, when its function only looks things up in the accumulator and returns it unchanged or with one `Map.put`, `Map.put_new`, `Map.update` or `MapSet.put`, and makes no function that mentions it; the map it starts from is not changed, and any other function gets the ordinary copying behaviour. Sharing is never observable: no operation changes a list another binding or process can see. A short list taken from a long one keeps the long one's storage alive until it is no longer referenced.

## List and map operations

These operations never mutate their arguments and compose with pipes. `List` joins `IO`, `Map`, `Process` and `Supervisor` as a reserved module name. Elixir's `Enum.reverse`, `Enum.take`, `Enum.drop`, `Enum.member?`, `Enum.sort` and `Enum.zip` are taken as Elixir has them.

| Operation | Result |
| --- | --- |
| `List.reverse(list)` | Elements in reverse order |
| `List.take(list, count)` | The first `count` elements, or the whole list when it is shorter |
| `List.drop(list, count)` | The list without its first `count` elements, or `[]` when it is shorter |
| `List.contains(list, value)` | `true` when an element equals `value` structurally; the element type must support equality |
| `List.sort(list)` | Ascending order for a list of integers, floats or strings (strings compare by bytes) |
| `List.range(from, to)` | `[from, ..., to]` inclusive and ascending; `[]` when `to < from` |
| `List.zip(left, right)` | `list[tuple[A,B]]`, as long as the shorter input |
| `Map.merge(base, updates)` | A map with every entry of both; `updates` wins on equal keys |

`List.take` and `List.drop` fail with `count must be nonnegative` for a negative count. `List.range` fails with `range exceeds 1000000 elements` rather than allocate without bound. Both failures carry the call's source location. `Enum.take` and `Enum.drop` count from the end for a negative count, as Elixir's do.

## Strings, integer conversion and time

`left <> right` concatenates two strings. It binds tighter than comparisons and pipes and looser than arithmetic, so `"n=" <> Integer.to_string(a + b) == expected` reads as written. Strings are UTF-8; `String.length` and `String.slice` count graphemes, as Elixir's do, not bytes.

| Operation | Result |
| --- | --- |
| `String.length(text)` | Number of graphemes |
| `String.slice(text, start, count)` | Up to `count` graphemes beginning at zero-based `start`; shorter or empty when the string ends first |
| `String.contains?(text, part)` | `true` when `part` occurs in `text`; the empty string is always contained |
| `String.split(text, separator)` | `list[string]` of the pieces between separators, including empty pieces |
| `Enum.join(parts, separator)` | The strings of `list[string]` joined with `separator` |
| `String.trim(text)` | `text` without leading and trailing whitespace |
| `String.upcase(text)`, `String.downcase(text)` | Unicode case mapping, as Elixir's (`"ß"` upcases to `"SS"`) |
| `Integer.to_string(number)` | Decimal text |
| `Integer.parse(text)` | As Elixir's: `{value, rest}` for the optionally signed decimal the text starts with, `rest` being what follows it, otherwise `:error`. In a function that returns `result[integer,string]` it is `ok(value)` for a text that is all one integer, otherwise `error(reason)`, where the reason quotes the text, as in `"12a" is not an integer` |
| `Time.monotonic()` | Microseconds since the program started, from a clock that never goes backwards; use it to measure intervals |
| `Time.now()` | Milliseconds since the Unix epoch from the system clock; use it to report when something happened |

`String.slice` fails for a negative count as Elixir's does, a `FunctionClauseError` to a `rescue` (a negative start counts from the end), and `String.split` at an empty separator splits between the graphemes, with an empty text at each end, as Elixir's does; a failure carries the call's source location. `Integer`, `String` and `Time` are reserved module names. There is no implicit conversion: `"n=" <> 1` is a compile error.

## Program input

| Operation | Result |
| --- | --- |
| `System.argv()` | `list[string]` of the command-line arguments after the program name |
| `IO.read_line()` | `option[string]`: the line without its line ending (`\n` or `\r\n`), or `nil` at end of input |
| `IO.read_all()` | The rest of standard input as one string; `""` when nothing remains |
| `File.read(path)` | As Elixir's: `{:ok, contents}`, or `{:error, reason}`, the reason the POSIX error as an atom: `:enoent` for a file that is missing, `:eisdir` for a directory, `:einval` for one that is not UTF-8 text |

Everything read from standard input becomes an ordinary string, so input is bounded and must be valid UTF-8. A line longer than 1 MiB fails with `input line exceeds 1048576 bytes`, standard input beyond 16 MiB read at once fails with `input exceeds 16777216 bytes`, and bytes that are not UTF-8 fail with `input is not valid UTF-8`; each carries the call's source location. `File.read` reports its conditions as an `{:error, reason}` value instead of failing, because a missing or unsuitable file is an expected outcome; `File.read!` fails instead, as Elixir's does. Arguments that are not valid UTF-8 have the invalid bytes replaced with U+FFFD.

Standard input is shared by all processes, and reads are serialized. A read waits in its process until there is input; the other processes run meanwhile, and the program still ends when `main` returns. `IO.read_line` and `IO.read_all` called directly block every process until the operating system returns. `File`, `IO` and `System` are reserved module names. File writing and the other `File`, `System` and `IO` functions are listed in the [standard library](stdlib.md).

## Typed maps

`map[K,V]` is an immutable map. Keys are integers, floats, strings, booleans, atoms or tuples of them; values may be any supported type, including nested collections. A literal uses `%{key => value, ...}`; atom keys may be written as Elixir writes them, `%{name: value}`, with quotes for a key that is not a plain name (`%{"max size": 9}`), and `inspect` writes them so. A literal may hold keys or values of several types, as `%{"a" => 1, "b" => "x"}` does. An empty `%{}` takes its type from context, such as `empty: map[string,integer] = %{}`, a typed parameter/return, or what is later put into it. Keys and values infer left to right when no annotation is supplied.

```elixir
data = %{"count" => 3,"zero" => 0}
changed = data |> Map.put("count",4)
assert(data["count"] == 3 and changed["count"] == 4)
assert(Map.has_key?(data,"zero"))
assert(Map.get(data,"absent",7) == 7)
assert(data["absent"] == nil and Map.get(data,"absent") == nil)
assert(Map.fetch(data,"count") == {:ok, 3} and Map.fetch(data,"absent") == :error)
assert(map_size(data) == 2)
```

| Operation | Contract |
| --- | --- |
| `m[key]`, `Map.get(m,key)` | Return the value, or `nil` for a missing key, as in Elixir |
| `Map.fetch(m,key)`, `Map.fetch!(m,key)` | `{:ok, value}` or `:error`; with `!`, the value, a missing key failing with `key "name" not found in:` and the map, a `KeyError` |
| `m.name` | The value of the atom key `:name`; a missing key fails as `Map.fetch!` does |
| `Map.has_key?(m,key)` | Return whether the key exists, independently of its value |
| `Map.get(m,key,fallback)` | Return the value if present, otherwise the fallback; the fallback is eagerly evaluated even when the key exists |
| `Map.put(m,key,value)` | Insert or replace a key in a new map; the original is unchanged |
| `map_size(m)` | Return the number of entries; `length` takes a list only |

Operations on a map of one key type and one value type check them: `Map.put(m, "b", "x")` is refused for a `map[string,integer]`. Literal construction evaluates each key followed by its value, in source order. Duplicate literal keys are rejected at compile time. When evaluated dynamic key expressions collide, the later entry wins. Map equality is structural and independent of insertion order, subject to the restriction against function-containing equality. Map traversal returns sorted snapshots as described below; raw map storage has no user-visible iteration order. `%{m | key => value}` is a copy with the value of an existing key replaced. Indexed assignment, mutable updates and list- or map-valued keys are unsupported.

Maps are persistent hash tries: `Map.put` copies only the few nodes on the path to the changed key and shares the rest with the original, so it costs O(log n) rather than copying the map, and the original stays valid. Lookup and `Map.has_key?` are O(log n) with a small constant; `map_size` is O(1). Nested immutable values share storage. `Enum.map`, `Enum.filter` and `Enum.reduce` over a map visit its `{key, value}` entries.

## Map patterns and guards

Map patterns match a required subset of literal keys; extra subject keys are allowed. Values may contain any nested pattern. `%{}` is irrefutable for a map. Missing required keys or nonmatching values make a case arm fail; in a destructuring assignment they fail with the map, as any binding. Pattern keys must be unique literals of the map key type (`duplicate map pattern key`). Map captures obey the same scope rules as other captures.

```elixir
changed = %{"count" => 4, "zero" => 0}
case changed do
  %{"count" => n} when n>0 -> assert(n == 4)
  _ -> assert(false)
end
%{"zero" => zero} = changed
assert(zero == 0)
```

A case arm may add `when condition` between its pattern and `->`. The guard can refer to pattern captures and outer bindings. It runs once only after the entire pattern matches. A guard that is false continues to the next arm without running the body, and so does one whose own operation raises, the head of an empty list or a division by zero, as in Elixir; an error in a function a guard calls, which Elixir's guards cannot, fails execution with its own source location. An arm may have several guards, `when a when b`, each tried where the one before it is false or raises. Guards may use ordinary expressions and typed calls, including side effects; this is deliberately broader than Elixir's restricted guard language. `||` and `&&` are not allowed in a guard; write `or` and `and`.

Guarded arms do not complete a `case` or subsume later arms, even for a literal `true` guard. An earlier unguarded pattern can still make a later guarded branch unreachable. Guard/body captures do not escape the selected arm. The compiler type-checks all guards and bodies, including ones that will not run for a particular input.

## Anonymous functions and lexical closures

Anonymous functions may give explicit parameter and return types, consistent with named functions; the form Elixir writes, `fn n -> n * factor end`, is described under Anonymous functions with inferred types:

```elixir
factor = 3
tripled = Enum.map([1,2],fn(n: integer): integer do
  return n*factor
end)
assert(tripled == [3,6])
assert(Enum.map([1,2], fn n -> n * factor end) == [3,6])
```

A closure has the same `fn[parameters...,result]` type as a named function reference. Its body supports bindings, calls, assertions, conditionals, guarded cases, nested closures and explicit returns. Every path of the typed form must return the declared result type. There is no variadic form.

Closures capture the lexical bindings visible when the function expression is created. All captured values are immutable: binding a captured name again afterwards does not change what the closure sees. Collections may share read-only storage; captures do not deep-copy lists or maps. Returned closures retain the values they need after the enclosing call returns. Separate factory or callback invocations retain separate parameter/local bindings. Later bindings are not visible, and self-reference through the name being defined is unsupported. A parameter may have the name of an outer binding, which it hides within the body. Parameter names cannot be reserved keywords. Use named functions for recursion.

```elixir
defmodule Example do
  def adder(offset: integer): fn[integer,integer] do
    return fn(value: integer): integer do return offset+value end
  end

  def main() do
    assert(adder(2).(3) == 5)
    assert(adder(2)(3) == 5)
    assert((fn(): integer do return 7 end).() == 7)
    count = 1
    current = fn -> count end
    count = 2
    assert(current.() == 1 and count == 2)
  end
end
```

Here `adder(2).(3)` evaluates to 5; the dot may be left out, `adder(2)(3)`. Zero-argument closures are supported, for example `(fn(): integer do return 7 end).()`. Closure bodies execute only when called; construction itself does not execute the body. Errors inside a closure report the failed operation's Alchem source location.

Postfix invocation accepts any function-valued expression, checks arity/types, evaluates the callee once before arguments, and evaluates arguments left to right. It supports returned and parenthesized values. Direct named calls retain declared-function precedence; `callback.(value)` or `(callback)(value)` explicitly invokes the lexical binding when a declared function shares the same name. Inline closures can be passed as callback arguments, e.g. `xs |> Enum.map(fn(n: integer): integer do return n+1 end)`.

## Deterministic map traversal and deletion

Map traversal uses the `Map` namespace, preserving ordinary binding names such as `keys` and `values`.

| Operation | Result |
| --- | --- |
| `Map.keys(m)` | `list[K]` of keys in ascending order |
| `Map.values(m)` | `list[V]` aligned with the same sorted key order |
| `Map.entries(m)` | `list[tuple[K,V]]` of sorted key/value pairs |
| `Map.delete(m,key)` | A new `map[K,V]` without the key; absent keys are allowed |

Integer keys sort numerically across the full signed 64-bit range. Strings sort by byte-lexical order, without locale rules or normalization. Boolean keys sort `false` before `true`, and atoms by name. In a map with keys of several types, numbers come before atoms and atoms before strings, as Elixir orders terms. Ordering is independent of insertion order. Map arguments are evaluated once; deletion evaluates the map before its key. Traversal never invokes function-valued entries.

```elixir
data = %{"pear" => 3,"apple" => 2}
assert(Map.keys(data) == ["apple","pear"])
assert(Map.values(data) == [2,3])
assert(Map.entries(data) == [{"apple",2},{"pear",3}])
assert(Map.to_list(data) == Map.entries(data))
changed = data |> Map.delete("pear")
assert(map_size(data) == 2 and map_size(changed) == 1)
assert(Map.delete(data,"absent") == data)
assert(Map.keys(%{10 => "a", -5 => "b", 3 => "c"}) == [-5, 3, 10])
```

Traversal returns a newly allocated list snapshot, including for empty maps. Keys/entries/values remain aligned; nested immutable values may share storage. Deleting a key leaves the original untouched and shares everything it can with it; deleting an absent key returns the same map.

The lists compose with existing operations, for example `m |> Map.entries() |> Enum.filter(predicate)` or `m |> Map.values() |> Enum.reduce(initial,callback)`. Function-containing values remain excluded from equality, even though such maps can be traversed and deleted. A reference to a library function gives its arity, `&Map.keys/1`; `&Map.keys` alone is refused.

The current backend sorts an O(n) key slice, so traversal is O(n log n) with O(n) extra storage, excluding key-comparison costs. Values/entries allocate an additional O(n) result. Deletion is O(log n). `Map.merge` costs O(m log n) for m updates. Traversal results are snapshots, not lazy iterators or mutable views. Key placement uses a hash seeded randomly per run, so traversal goes through the sorted snapshot rather than exposing internal order.

## Modules, process types and tooling

`import "relative.alc"` precedes function declarations and introduces the qualified calls/references of the modules the file defines: all of them, as Elixir's modules of one file are all there, those of several parts (`Tui.Canvas`) and those defined in another (`Shop.Item`) among them. Build, run and check take an entry file; [modules](modules.md) specifies resolution and error behavior.

`pid[T]` and `supervisor[T]` are local runtime capabilities with sendable message type `T`. Message data is immutable and is shared with the receiver rather than copied, which no program can observe; capabilities are explicitly shared, and function-containing messages are rejected. Only a PID's owning process may receive. A process (`pid`, `server`, `supervisor`, `agent`, `task`, `registry`, `dynamic_supervisor`) compares with `==` by identity, as Elixir compares pids, and `inspect` writes it as Elixir does, `#PID<0.N.0>`. [Runtime](runtime.md) specifies all process APIs, monitors/links, restart policies/strategies, intensity and shutdown behavior.

A module that says `use GenServer` is a callback module, as in Elixir: `init/1`, `handle_call/3`, `handle_cast/2`, `handle_info/2`, `handle_continue/2` and `terminate/2` run in a server process that `GenServer.start_link(Module, arg)` starts. The callbacks' parameters are typed as any function's, and give the server its types: `init`'s argument, the state (the last parameter of every `handle_*` and of `terminate`, the same type in each), `handle_call`'s request and its reply, written as the type of its second parameter, `from: GenServer.from[reply]`, `handle_cast`'s request, `handle_info`'s message and `handle_continue`'s value. A callback written without a result type returns GenServer's union of tagged tuples for it: `GenServer.init_result[s, k]` (`{:ok, s}`, `{:ok, s, {:continue, k}}`, `:ignore`, `{:stop, reason}`), `GenServer.call_result[r, s, k]` (`{:reply, r, s}`, `{:reply, r, s, {:continue, k}}`, `{:noreply, s}`, `{:noreply, s, {:continue, k}}`, `{:stop, reason, r, s}`, `{:stop, reason, s}`) and `GenServer.noreply_result[s, k]` (`{:noreply, s}`, `{:noreply, s, {:continue, k}}`, `{:stop, reason, s}`), where `k` is `handle_continue`'s value, `{:continue, k}` may also be a timeout in milliseconds, `:infinity` or `:hibernate`, and a reason is a `GenServer.reason`: an atom, a string or `{:shutdown, reason}`. Within the module `server` is the type of its server and `self()` the server running the callback; another module writes `Counter.server`. `GenServer.start_link` and `GenServer.start` give `GenServer.on_start[server]`: `{:ok, server}`, `:ignore`, or `{:error, reason}`, where a name already taken is `{:already_started, server}`. `GenServer.call(server, request)` waits up to 5000 milliseconds, or the timeout given, for the reply and fails the caller when none comes; `cast`, `send` and `Process.send_after` given a server deliver to `handle_cast` and `handle_info`; `GenServer.reply(from, value)` answers a call that `handle_call` left with `{:noreply, state}`, from the server or another process; `GenServer.stop` runs `terminate` and waits for the server to end. When a timeout a result gave ends with no message, `handle_info(:timeout, state)` runs. Each takes the server, or the module whose name it was started under with `name: Module`, or `{:via, Registry, {Reg, key}}` for a server started with that name, which is registered in the registry under the key. `start_link` links the caller to the server once `init` has succeeded, so a server that stops with a reason other than `:normal` (`:shutdown` too, as Elixir's exit signals) takes the caller with it. `@impl true` above a callback is accepted and kept by `alchem fmt`.

Elixir's untyped messages are taken too: `self()`, `spawn(fn -> ... end)`, `spawn_link`, `send(pid, message)` and `receive do pattern -> ... after timeout -> ... end`. The messages a program receives are those its `send` calls give: each shape, a tag and its size (`{:ping, from, n}`, `:stop`) or a type sent without a tag (`"hello"`, `{1, 2}`), holds the types it is first sent with, learned across the program as a name's types are, and a `receive` takes the first message one of its arms matches, leaving the others waiting, or runs `after`'s body when none comes in time.

A failure of the root process prints its diagnostic and Alchem source frames. Worker failures terminate that process and can be monitored, reported or supervised. Formatting, structured compile errors and the target option are specified in [tooling](tooling.md).

## Implicit returns and function clauses

The last expression of a function or closure body is its result. When the body ends in an `if` or `case`, the last expression of each branch is the result, so every branch must end in a value; an `if` without `else` gives `nil` when its condition is false, so it cannot end a body declared to return a type that does not hold nil. `return expression` remains available for early exits. `if` and `case` can also be used as values, described next.

A function may be written as several clauses with the same name and number of parameters. A parameter is a pattern, optionally followed by a type, and a clause may add a guard after the return type:

```elixir
defmodule Example do
  def fact(0): integer do
    1
  end
  def fact(n: integer) when n > 0 do
    n * fact(n - 1)
  end
  def fact(_) do
    -1
  end

  def main() do
    assert(fact(0) == 1 and fact(5) == 120 and fact(-3) == -1)
  end
end
```

Clauses are tried in source order and must be adjacent. A parameter's type is written in at least one clause (a literal pattern supplies its own) or inferred from the calls, and so is the return type. An argument no clause takes fails the call where it is made, `no function clause matching in Module.name/arity`, as Elixir's `FunctionClauseError` does. A clause that can never be reached is rejected. `main` cannot have clauses. Clause parameters accept every pattern form, including lists, tuples, maps, structs and variants.

### Functions for arguments of several types

A clause that declares a parameter with another type than the clauses before it begins another form of the function: the same name and number of parameters, for arguments of other types.

```elixir
defmodule Example do
  def show(n: integer): string do
    "integer " <> Integer.to_string(n)
  end
  def show(""): string do
    "empty"
  end
  def show(text: string): string do
    "text " <> text
  end
  def area(side: float): float do
    side * side
  end
  def area(sides: list[float]): float do
    Enum.product(sides)
  end

  def main() do
    assert(show(3) == "integer 3" and show("") == "empty" and show("x") == "text x")
    assert(area(2.0) == 4.0 and area([2.0, 3.0]) == 6.0)
    assert(Enum.map(["a"], &show/1) == ["text a"])
    describe: fn[integer, string] = &show/1
    assert(describe.(1) == "integer 1")
  end
end
```

`show` has two forms, the second with two clauses, and `area` has two that return the same type; forms may also return different types. Each call takes the first form, in source order, whose parameters its arguments fit, so `show(3)` and `show("x")` call different bodies, chosen when the program is compiled. A function written in place (`fn`, `&(...)`, `&name/2`) is told by its number of parameters. Calls that fit no form are the compile error `show takes (integer) or (string), not (float)`.

- Each form is complete in itself, and it has its own return type; an argument its clauses do not take fails the call, as Elixir's `FunctionClauseError` does.
- Two forms may not declare the same parameter types (`show is defined twice for (integer)`), and the forms of one function are all `def` or all `defp`.
- A reference `&show/1` is the form the expected function type names, as in `Enum.map(names, &show/1)` or `f: fn[integer, string] = &show/1`; where nothing says, the compiler asks for the type.
- Forms and arities combine: `size(text)`, `size(items)` and `size(text, extra)` are three functions.
- The functions of a `defimpl` have one form. A protocol is what gives one function to types that are not known where it is written.

Coverage is worked out structurally for booleans, lists, tuples, structs and sum types, including combinations such as a tuple of a boolean and a list, and is what finds a clause or branch that cannot be reached. Clauses that leave values out are accepted; a value none of them takes fails when it arrives.

## Assignments and blocks as values

An assignment is a value wherever an expression may stand: an argument, an element of a list, an operand, a condition. What it binds is bound for what follows in the same scope; what stands beside it in the same expression reads the name as it was, and each value is taken once, from left to right. `pattern = value` gives the value. A function, a `fn` or an arm that ends in one gives it.

Statements in brackets, over one line or several, are one expression: the value of the last. What they bind is bound after them.

```elixir
if (total = 2 + 3) > 4, do: assert(total == 5)
assert(total == 5)
pair = {total = 1, total}
assert(pair == {1, 5} and total == 1)
sum = (a = 2; b = a + 1; a + b)
assert(sum == 5 and b == 3)
```

The arms of a `case`, a `cond` or a `try` may follow `do:` and `rescue:` in brackets, `case(n, do: (1 -> :one; _ -> :other))`, and a value may be piped into a `case` or an `if`, `value |> case do ... end`.

## If and case as values

An `if` or `case` may stand wherever an expression is expected: on the right of a binding, as an argument, as an operand or inside interpolation. Its value is the last expression of the branch that runs.

```elixir
count = 3
items = [4, 5]
label = if count > 0 do "some" else "none" end
total = case items do
  [] -> 0
  [first | _] -> first * 2
end
assert(label == "some" and total == 8)
size = if count > 5, do: "big", else: "small"
assert(size == "small")
missing = if count > 5 do "big" end
assert(missing == nil)
```

Each branch ends in a value. Where the branches end in values of different types the result may be any of them, and it must fit what the context expects. A branch that only partly fixes a type, such as `ok(n)` or `error("missing")` for a `result`, is completed by the others: `case parse(x) do ok(n) -> ok(n * 2); error(_) -> error("bad") end` is a `result[integer, string]` without an annotation. `if condition, do: value, else: value` is the same `if` on one line, and `unless` has the same form. An `if` without an `else` gives `nil` when the condition is false, as in Elixir, and a `case` fails on a value no arm takes. Branches may contain bindings and other statements before their final expression; those bindings are not visible outside. `return` cannot be used inside an `if` or `case` that produces a value. At the start of a statement, `if` and `case` remain statements whose branches need not produce values.

## Floats

`float` literals need digits on both sides of the point and may carry an exponent: `1.5`, `0.25`, `1.0e21`, `1.5e-7`. `+`, `-`, `*`, `/` and unary minus work on floats and integers; an integer that meets a float is taken as a float, so `1 + 1.5` is `2.5`, as in Elixir. Float division by zero fails as an integer's does. `%` is integer-only. Floats compare with `==` and the ordering operators, with an integer by their values exactly, can be literal patterns and map keys, and sort with `Enum.sort`. A float result too large for a float (an infinity or a NaN, as from `1.0e308 * 10.0`, a sum, a product, `**` or `Float.pow`) fails with `bad argument in arithmetic expression`, an `ArithmeticError`, as Elixir's does; one too small to be told from zero is `0.0`.

## Strings

`left <> right` concatenates two strings. A string literal may interpolate expressions with `#{expression}`; each must be a string, integer, float, boolean or atom and is rendered as `Integer.to_string`, `Float.to_string` or the atom's name would render it; a float is its shortest text, in exponent form when that is strictly shorter or the value is at least 2**53, so `1000.0` is `1.0e3` and `1250.0` is `1250.0`, as in Elixir (`inspect` keeps plain digits below `1.0e16`). A list of code points or of strings, and a list of such lists, is interpolated as the text it holds, `"#{[104, 105]}"` as `"hi"`, and `to_string` gives that text (chardata, as in Elixir). Any other list, a tuple or a map is not interpolated; write `inspect(value)`. Interpolated expressions may contain nested strings. Write `\#{` for a literal `#{`. Strings order lexicographically by bytes with `<`, `<=`, `>` and `>=`. The `String`, `Integer` and `Float` functions are listed in [standard library](stdlib.md).

`<<segment, ...>>` builds a string of its segments' bytes and, as a pattern, takes one apart. A segment is a value and what follows its `::`: `integer` (the default, 8 bits), `float` (64 or 32 bits), `binary` or `bytes` (bytes), `bits`, `utf8`, `utf16` or `utf32`, with `size(n)` or a bare number for its size in units, `unit(u)`, `signed` and `little` (or `native`). In a pattern a segment is a name, `_`, or a literal integer or string, a size may be a number, a name bound by a segment before it, or a name bound outside the pattern (`size(^n)`), and a `binary` segment without a size comes last. Each name is bound to an integer, a float or a string as its segment's type says. `"prefix" <> rest` is a pattern too: a string that starts with the prefix, `rest` bound to what follows it. Such patterns are taken in `case` arms, a function's clauses and bindings, and they match some strings, never all. A value is a whole number of bytes: `<<1::4>>` alone fails with `a binary is a whole number of bytes`.

## Atoms and keyword lists

`:name` is an atom: a name used as a value, of type `atom`. `nil` is the atom `:nil`, as in Elixir, in an expression, a pattern or a `@type` union, `@type found :: {:ok, integer} | nil`, and `true` and `false` are atoms too. A value that may be absent has the type `option[T]`: the value itself, or `nil`. Atoms are compared with `==` and the ordering operators, match as literal patterns, may be map keys, interpolate as their name, and may be sent between processes. A colon is the start of an atom unless it directly follows a name, a number or a closing bracket, where it introduces a type annotation or a value, so `x: integer` and `[key: value]` are unaffected. Every atom has the one type `atom`: a `case` over atoms that leaves one out fails on it when it arrives, and a fixed set of alternatives that the compiler should know is a sum type.

`[name: value, other: value]` is a keyword list: the list `[{:name, value}, {:other, value}]`, of type `list[tuple[atom, T]]` when its values share one type; the values may also be of several types, as in `[name: "ann", age: 5]`. It keeps its order and may repeat a key. The `Keyword` module reads and changes one, and `inspect` writes it back in the keyword form.

A call may end with a keyword list written without brackets, as Elixir's calls do: `f(x, name: value, other: value)` is `f(x, [name: value, other: value])`. Such options come after every other argument, and `alchem fmt` writes them back unbracketed.

## Protocols

```elixir
defmodule Example do
  defprotocol Describe do
    def describe(value): string
  end

  defimpl Describe, for: integer do
    def describe(n): string do
      "the number #{n}"
    end
  end

  defimpl Describe, for: list[a] do
    def describe(items): string do
      "a list of #{length(items)}"
    end
  end

  def main() do
    assert(Describe.describe(5) == "the number 5")
    assert(Describe.describe([1, 2]) == "a list of 2")
  end
end
```

`defprotocol` declares functions without bodies. `defimpl Protocol, for: Type` defines all of them for one type, which may be a builtin type, a struct or sum type from any module, or a generic type such as `list[a]`; the first parameter is the value of that type and needs no annotation. Both are written in a module, beside its functions, or at the top of a file as Elixir writes them, where the type may have Elixir's name (`for: Integer`, `for: BitString`). A protocol is known by its own name throughout the program, and an implementation may live in any module.

A call `Describe.describe(value)` is resolved when the program is compiled, to the implementation for the type of its first argument. Nothing is looked up while the program runs. The type must therefore be known where the call is written: calling a protocol function on a value of a type variable is a compile error, as is calling it on a type with no implementation (`Describe is not implemented for string`). An implementation must define every function of the protocol with the declared number of arguments and result type.

## Macros

```elixir
defmodule Example do
  defmacro unless_empty(items, do: body) do
    quote do
      if unquote(items) != [] do
        unquote(body)
      end
    end
  end

  defmacro twice(value) do
    quote do
      unquote(value) + unquote(value)
    end
  end

  def main() do
    unless_empty([1]) do
      IO.puts("not empty")
    end
    assert(twice(3) == 6)
  end
end
```

```output
not empty
```

A macro is a template. `defmacro name(parameters) do quote do ... end end` is written in a module, and its body is one `quote` block. A call `name(arguments)` is replaced by a copy of the quoted code in which each `unquote(parameter)` has become the argument given for it. A last parameter written `do: name` takes the `do ... end` block that follows the call. From another module a macro is called `Module.name(...)`.

Expansion happens before the program is typed and runs no code; the compiler has no way to run code while it compiles. The result is checked like any other code, and a problem in it is reported at the call. A macro whose template is a single expression, or a single `if` or `case`, may be used as a value; one with several statements is used as a statement.

The template is kept apart from the code around it. A name the template binds is a different name in each expansion, so it cannot clash with one at the call, and a function the template calls is the one in the macro's own module wherever the macro is used. An argument is evaluated wherever it is unquoted: unquoting it twice evaluates it twice.

A macro named `__using__` holds function definitions instead of statements. `use Module, option: value` adds them to the module that says so, with each option put where the template unquotes the parameter of that name.

Macros cannot inspect their arguments, compute at compile time, or define types.

## Structs

```elixir
defmodule Example do
  struct Account do
    owner: string
    balance: integer
  end

  def main() do
    account = %Account{owner: "ada", balance: 10}
    richer = %Account{account | balance: 25}
    assert(account.balance == 10 and richer.balance == 25)
    %Account{balance: amount} = richer
    assert(amount == 25)
    assert(account == %Account{owner: "ada", balance: 10})
  end
end
```

A struct is declared in a module, before or between its functions, and names a type. `%Account{owner: "ada", balance: 10}` builds a value and must give every field exactly once. `%Account{account | balance: 25}` copies `account` with the listed fields replaced. `account.balance` reads a field. The pattern `%Account{balance: amount}` matches any `Account` and binds or matches the listed fields; unlisted fields are ignored. Structs are immutable values compared structurally. A struct may not contain itself directly or through other structs and tuples; put the recursion behind a list, `option` or sum type.

Elixir's `defstruct` is taken too: `defstruct name: "", age: 0` or `defstruct [:name, age: 0]` in a module makes the module a struct, built as `%User{name: "ann"}` (or `%__MODULE__{...}` within it) and matched as `%User{name: n}`; `%User{user | age: 1}` and `%{user | age: 1}` update one. A field's type is the one `@type t :: %__MODULE__{field: type}` gives it, else that of its default, else the type of the values the program gives it, learned across the program; a field written `:name` defaults to `nil`, so `%User{}` has `name: nil`. `User` names the struct as a type, as does `t()` within the module. `defexception message: "...", field: default` makes a module an exception the same way, raised with `raise Module` or `raise Module, field: value` and rescued with `e in Module`.

## Sum types

```elixir
defmodule Example do
  type Shape do
    circle(radius: float)
    rect(width: float, height: float)
    empty
  end

  def area(shape: Shape): float do
    case shape do
      Shape.circle(r) -> 3.0 * r * r
      Shape.rect(w, h) -> w * h
      Shape.empty -> 0.0
    end
  end

  def main() do
    assert(area(Shape.circle(2.0)) == 12.0 and area(Shape.rect(2.0, 3.0)) == 6.0)
    assert(area(Shape.empty) == 0.0 and inspect(Shape.empty) == "Shape.empty")
  end
end
```

A sum type lists its variants; each has zero or more typed fields. `Shape.circle(2.0)` and `Shape.empty` build values, and the same forms are patterns: `Shape.circle(r)`, `Shape.empty`. A `case` or set of function clauses over a sum type that leaves a variant out fails on it as on any other value they do not take (`no case clause matching:` and `Shape.empty`). Sum types may be recursive.

A sum type may also be written as Elixir writes a union of atoms and tagged tuples:

```elixir
defmodule Example do
  @type request :: :read | {:add, integer} | {:add, integer, String.t()}

  def handle(:read, total: integer): integer do
    total
  end
  def handle({:add, n}: request, total: integer) do
    total + n
  end
  def handle({:add, n, _note}, total) do
    total + n
  end

  def main() do
    request: request = {:add, 5}
    assert(handle(request, 1) == 6 and handle(:read, 1) == 1)
    assert(handle({:add, 2, "note"}, 1) == 3)
    assert(inspect(request) == "{:add, 5}")
  end
end
```

Each atom, and each tuple that starts with an atom, is a variant whose fields are the rest of the tuple; a tag may appear with tuples of different sizes. Where a value of the type is expected, from an annotation, a parameter, a return type, a field or the other side of a comparison, `:read` and `{:add, 5}` build its values, and against a value of the type they are patterns; elsewhere they remain an atom and a tuple. Function clauses may match them as Elixir's do, `def handle(:read, total: integer)` beside `def handle({:add, n}: request, total: integer)`: one clause names the type, and a clause that matches an atom in that place takes it. A variant is written only as its atom or tuple, never `request.add(5)`. `inspect` writes the values as the atoms and tuples they are written as. `@typep` and `@opaque` declare the same way. The name is lowercase, as Elixir's are, and may be written `request` or `request()`. `@type count :: integer`, with one type that is not an atom or tagged tuple, makes `count` stand for that type within the module. Where a `result` or another sum type is expected, the same forms build and match its variants: `{:ok, value}` is `ok(value)` and `{:error, reason}` is `error(reason)`.

Inside the declaring module a type is written `Shape`; other modules that import it write `Geometry.Shape`, `Geometry.Shape.circle(2.0)` and `%Geometry.Size{...}`.

## Option and result

`option[T]` is the type of a value that may be absent: a `T`, or `nil`. `some(value)` is the value itself and `none` is `nil`, so `some(5) == 5` and `none == nil`, and either spelling may be written in an expression or a pattern. `result[T,E]` is `ok(value)` or `error(reason)`, which are Elixir's `{:ok, value}` and `{:error, reason}`: `inspect(ok(2))` is `{:ok, 2}`, and where a `result` is expected the tuples build and match it. The library gives Elixir's values, `{:ok, v}` or `:error` from a fetch, the value or `nil` from `Map.get` and `Enum.at`. These constructors are written unqualified. `ok`, `error` and `some` are constructors only when applied; as bare names they remain ordinary bindings, and `none` is a constructor wherever no binding of that name is in scope. A constructor that does not determine every type argument, such as `none` or `ok(1)`, needs an expected type from a binding annotation, a parameter, a return type or the other side of a comparison.

```elixir
defmodule Example do
  def halve(n: integer): result[integer, string] do
    if n % 2 == 0 do
      ok(div(n, 2))
    else
      error("#{n} is odd")
    end
  end

  def first(items: list[integer]): option[integer] do
    Enum.at(items, 0)
  end

  def main() do
    assert(halve(10) == ok(5) and halve(10) == {:ok, 5})
    assert(halve(3) == {:error, "3 is odd"})
    assert(first([7, 8]) == 7 and first([]) == nil)
    assert((first([]) || 0) == 0)
    label = case first([7]) do
      nil -> "none"
      n -> "found #{n}"
    end
    assert(label == "found 7")
  end
end
```

## Generics

A lowercase name in a type that is not a builtin type is a type variable. A function is generic in the type variables of its parameters, and its return type may only use those:

```elixir
defmodule Example do
  def fold([]: list[a], acc: b, _: fn[b, a, b]): b do
    acc
  end
  def fold([head | tail], acc, f) do
    fold(tail, f(acc, head), f)
  end

  struct Pair[a, b] do
    first: a
    second: b
  end

  def swap(pair: Pair[a, b]): Pair[b, a] do
    %Pair{first: pair.second, second: pair.first}
  end

  def main() do
    assert(fold([1, 2, 3], 0, fn acc, n -> acc + n end) == 6)
    assert(fold(["a", "b"], "", fn acc, s -> acc <> s end) == "ab")
    pair: Pair[integer, string] = %Pair{first: 1, second: "one"}
    assert(swap(pair).first == "one")
  end
end
```

Each call chooses the types from its arguments, and from the expected result type when the arguments leave one open. Inside the function a type variable is opaque: its values can be bound, passed, returned, stored and compared for equality, but not used as map keys, used in arithmetic or sent to a process. Comparing values of a type variable, whether with `==`, `!=`, a pin pattern or `List.contains`, makes equality a requirement of that variable: every call must then choose a type that supports equality, so passing a function where the variable is compared is the compile error `member needs equality for a, which fn[integer,integer] does not support`. The requirement carries through generic callers. `==` or `!=` of a value of one type variable and a value of another, or of a type the function names, is Elixir's `==` of any two values: false for values of two kinds, numbers by their value (`1 == 1.0`), in lists and tuples too. Every call must then choose, for those variables, numbers, strings, atoms, booleans, values that may be `nil`, or lists and tuples of them, so `same?(1, %{a: 1})` of `def same?(x: a, y: b): boolean do x == y end` is refused at the call; such a comparison is not written in a guard. A type variable whose name starts with `ord` has an order as well: its values are compared with `<`, `<=`, `>` and `>=` and given to `max`, `min` and the sorting functions of `Enum`, and every call must choose a type that has one (integers, floats, strings, booleans, atoms, and tuples and lists of them), so `larger(%{a: 1}, %{a: 2})` of `def larger(a: ord, b: ord): ord` is the compile error `larger needs values with an order`. A parameter written without a type whose values the body orders takes such a variable where its calls give it several types. A reference to a generic function (`&identity/1`) needs an expected function type. Structs and sum types take type parameters in brackets, `struct Pair[a, b]` and `type Tree[t]`, and are instantiated as `Pair[integer, string]`; literals and constructors infer the arguments, and a variant without fields (`Tree.leaf`) alone needs an annotation. Because any unknown lowercase type name is a type variable, a misspelled builtin type in a parameter is reported where the value is first used.

## Anonymous functions with inferred types

`fn x, y -> body end` is a function whose parameter and result types come from where it is used: an argument position, an annotated binding, a return, or the calls made of the name it is bound to. `fn -> body end` takes no parameters. A parameter may be a pattern, `fn {key, value} -> ... end`, which fails as a function clause that does not match (`no function clause matching in anonymous fn/1`) if it does not match; that includes a variant of a sum type or a union, `fn {:ok, v} -> v end`. The body's last expression is the result; a body that ends in a statement without a value, such as `IO.puts`, gives `:ok`, as Elixir's does. What is written of a function says what it gives and never changes it: one that ends so where the empty tuple is asked for (`fn[..., tuple[]]`) is refused by `alchem` with the type to write, `fn[..., atom]`, or ends with `{}`. A parameter may have the name of an existing binding, which it hides within the body.

A capture is the short form: `&(&1 + &2)`, `&(&1.name)` and `&String.length(&1)` are functions of as many parameters as the highest `&N` they mention. Captures cannot be nested. `&name` without arguments remains a reference to a named function.

Where nothing says what the parameters are, as for a function that is bound and never called, the types cannot be inferred; write the annotated form `fn(x: integer): integer do ... end`.

```elixir
add = fn x, y -> x + y end
assert(add.(1, 2) == 3)
assert(Enum.map([{1, 2}], fn {key, value} -> key + value end) == [3])
assert(Enum.map([1, 2], &(&1 * 2)) == [2, 4])
assert(Enum.map(["ab"], &String.length(&1)) == [2])
quiet = fn -> IO.puts("called") end
assert(quiet.() == :ok)
```

## Ranges, membership and more operators

`first..last` is the integers from `first` to `last` inclusive, counting down when `first > last`; `first..last//step` uses the given step and is empty when the step points away from `last`. A zero step fails, as Elixir's does. A range is a lazy `stream[integer]`.

`value in enumerable` is true when the list, map, set, range or stream contains the value; the element type must support equality. For a map the elements are its `{key, value}` entries. `value not in enumerable` is its negation, `not (value in enumerable)`, and binds as `in` does. The enumerable is computed before the value.

`left ++ right` concatenates two lists and `left -- right` removes, for each element of `right`, its first occurrence in `left`. `base ** exponent` raises integers (checked for overflow; a negative exponent fails with `bad argument in arithmetic expression`) or floats. `&&`, `||` and a prefix `!` are Elixir's truthy operators: `nil` and `false` are false and any other value true; `a || b` gives `a` when it is true, else `b`; `a && b` gives `a` when it is false, else `b`; the right side runs only when the left does not decide. A value that may be nil on the left gives a value that may be nil (`x && y`) or the value (`x || default`); where the left is a name, the right reads its value (`user && user.name`). `and`, `or` and `not` take a boolean on the left, as Elixir's do: `true and 5` is `5`, and a left side that is not a boolean, nil included, fails when it runs, `expected a boolean on left-side of "and"`, Elixir's `BadBooleanError`. `||` and `&&` are not allowed in a guard. `if` takes any value as `!` does. `..`, `++`, `--` and `<>` bind alike, below arithmetic and above `in`, `|>` and comparison, and group from the right; `**` binds tighter than `*` and groups from the left.

```elixir
assert(Enum.to_list(1..3) == [1, 2, 3] and Enum.to_list(3..1) == [3, 2, 1])
assert(Enum.to_list(1..10//3) == [1, 4, 7, 10] and Enum.to_list(1..3//-1) == [])
assert(2 in 1..3 and 5 not in 1..3 and {"a", 1} in %{"a" => 1})
assert([1, 2] ++ [3] == [1, 2, 3] and [1, 2, 3, 2] -- [2] == [1, 3, 2])
assert(2 ** 10 == 1024 and 2 ** 3 ** 2 == 64)
assert((nil || 5) == 5 and (1 || 2) == 1 and (1 && 2) == 2 and (nil && 2) == nil)
assert(!nil and !false and not !0)
assert((true and 5) == 5)
found = Enum.at([10, 20], 5) || 0
assert(found == 0)
```

Function names may end in `?` or `!`: `def empty?(xs: list[a]): boolean`.

## Default arguments and function clauses in fn

```elixir
defmodule Example do
  @timeout 60 * 1000

  def greet(name: string, greeting: string \\ "hello"): string do
    "#{greeting}, #{name}"
  end

  def main() do
    assert(greet("ada") == "hello, ada" and greet("ada", "hi") == "hi, ada")
    assert(@timeout == 60000)
  end
end
```

`@name value` declares a module constant, and `@name` anywhere in the same module stands for the value: `@timeout 60 * 1000`. The value is built from literals, lists, tuples, maps, operators and earlier constants; it cannot call functions or read bindings. Each use is replaced by the value when the module is compiled, so a constant has no cost at run time. A name is defined once per module and is not visible from other modules. `@doc`, `@moduledoc`, `@typedoc`, `@tag`, `@describetag` and `@moduletag` keep their own meanings.

`name: type \\ value` gives a parameter a default value, which a call may leave out: `greet("ada")` is `greet("ada", "hello")`. Only trailing parameters may have one, and in a function with several clauses they are written in the first. The value is usually a constant: literals, lists, tuples and maps of them, `none`, `some(...)`, `ok(...)` or `error(...)`. A function still has one number of parameters; a reference `&greet` is to the function with all of them.

An anonymous function written with its clauses on the lines after `fn` takes one argument and tries the clauses in order, each `pattern -> body` with an optional guard:

```elixir
label = fn
  0 -> "zero"
  n when n < 0 -> "negative"
  _ -> "positive"
end
assert(Enum.map([0, -1, 5], label) == ["zero", "negative", "positive"])
```

Its types are inferred from where it is used, like any `fn`; match a tuple to take several values.

## cond and raise

```elixir
n = Enum.count([1, 2])
label = cond do
  n < 0 -> "negative"
  n == 0 -> "zero"
  true -> "positive"
end
assert(label == "positive")
size = unless n > 5 do "small" else "big" end
assert(size == "small")
```

`unless condition do ... end` is an `if` on the opposite condition: its body runs when the condition is false, it may have an `else`, and it is a statement or a value.

`cond` runs the body of the first condition that is true (any value but `nil` and `false`), as a statement or as a value. Without a final `true ->` arm, a `cond` in which nothing matches fails with `no cond clause evaluated to a truthy value`.

`raise(message)`, or `raise message`, fails the current process with the message, a `RuntimeError` to a `rescue`. It never returns, so it is accepted wherever any type is expected, including as the value of a branch.

## Streams and sets

`stream[T]` is a lazy sequence: building one runs nothing, and consuming it with an `Enum` function runs only as much as that function needs. Streams may be infinite. A stream holds the functions that produce it, so it cannot be compared.

`set[T]` is an immutable set of integers, floats, strings, booleans, atoms or tuples of them, built with `MapSet.new`. Sets compare structurally and enumerate in ascending order.

`step[T]` is the answer a `Enum.reduce_while` callback gives: `cont(accumulator)` to go on or `halt(accumulator)` to stop, which may be written as Elixir writes them, `{:cont, accumulator}` and `{:halt, accumulator}`.

```elixir
doubled = Stream.map(1..1000000000, &(&1 * 2))
assert(Enum.take(doubled, 2) == [2, 4])
members = MapSet.new([3, 1, 2, 3])
assert(Enum.to_list(members) == [1, 2, 3] and members == MapSet.new([1, 2, 3]))
sum = Enum.reduce_while([1, 2, 3], 0, fn n, acc ->
  if n > 2 do {:halt, acc} else {:cont, acc + n} end
end)
assert(sum == 3)
```

## Comments

`#` starts a comment that runs to the end of the line. `alchem fmt` keeps comments: one on its own line stays where it is, and one written after code on the same line moves to the line below it. Inside a string, `#` is ordinary text and `#{` starts an interpolation.

## Documentation

```elixir
defmodule Temperature do
  @moduledoc """
  Temperature conversion.
  """

  @doc """
  Converts Celsius to Fahrenheit.

      alx> Temperature.to_fahrenheit(100.0)
      212.0
  """
  def to_fahrenheit(celsius: float): float do
    celsius * 9.0 / 5.0 + 32.0
  end
end
```

`@moduledoc` documents the module, `@doc` the function that follows and `@typedoc` the struct or type that follows. Each takes a string, usually a heredoc, or `false`. The clauses of a function share the documentation of the first documented one. Documentation is kept by `alchem fmt`, printed by `alchem doc file.alc`, and its `alx>` examples are run by `doctest Module` (see [testing Alchem programs](unit-testing.md)). Documentation with nothing declared after it is an error; `@doc false` is allowed anywhere.

A heredoc is a string that starts with `"""` at the end of a line and ends at the first later line that begins with `"""`. The expression it is part of may go on after the closing quotes, so a heredoc can be an argument: `String.trim("""` ... `""")`. The indentation of the closing quotes is removed from every line, and the text ends with a newline. As in a string, escapes apply and `#{...}` interpolates. `~S"""` starts a heredoc that is taken literally, as documentation whose examples contain backslashes is written; `~s"""` is the same as `"""`, and any other sigil letter applies that sigil to the heredoc's text. `alchem fmt` writes documentation as `~S"""` when its text holds a backslash or `#{`.

## try, rescue and after

```elixir
defmodule Example do
  def risky(divisor: integer): integer do
    div(10, divisor)
  end

  def cleanup(): atom do
    IO.puts("cleanup")
  end

  def main() do
    value = try do
      risky(Enum.count([]))
    rescue
      "bad argument in arithmetic expression" -> 0
      message when String.contains?(message, "timeout") -> -1
    after
      cleanup()
    end
    assert(value == 0)
    reason = try do
      risky(Enum.count([]))
    rescue
      e in ArithmeticError -> e.message
    end
    assert(reason == "bad argument in arithmetic expression")
  end
end
```

```output
cleanup
```

`try` runs its body. If the body fails, the failure is matched against the `rescue` arms in order, with optional guards; the first that matches supplies the value. A failure no arm matches continues to propagate, as does a request to stop the process, which cannot be rescued. The `after` block runs on every way out, after any arm, and its value is discarded. A `try` needs a `rescue`, a `catch`, an `after`, or a combination. A function may have these parts of its own, `def read(text) do ... rescue ... end`: its body is that of a `try`.

A rescue arm is one of:

- `e in NotFound`, which matches an exception of that type and binds it; the type may be one of Elixir's (`e in ArithmeticError`, `e in KeyError`, `e in RuntimeError`) or a list of the runtime's failures, `e in [KeyError, ArithmeticError]`;
- a struct pattern of an exception type, such as `%NotFound{id: id}`;
- a string literal, which matches the message of any failure: of `raise("message")`, of an exception (its `message` field), or of a runtime failure such as `bad argument in arithmetic expression`;
- a name or `_`, with an optional guard, which takes any failure. The name is bound to the exception (`inspect` writes `%RuntimeError{message: "boom"}`) and stands for its message where a string is used, as in `String.contains?(message, "timeout")`.

An exception is a struct with a kind, a message and its fields. One is declared with `defexception`, like a struct, and must have a `message: string` field, or as Elixir declares one, a module with `defexception message: "...", field: default` (see Structs):

```elixir
defmodule Example do
  defexception NotFound do
    message: string
    id: integer
  end

  def find(id: integer): integer do
    raise(%NotFound{message: "no item", id: id})
  end

  def main() do
    by_type = try do
      find(7)
    rescue
      e in NotFound -> e.id
    end
    by_pattern = try do
      find(8)
    rescue
      %NotFound{id: id} -> id
    end
    again = try do
      try do
        find(9)
      rescue
        e in NotFound -> raise(e)
      end
    rescue
      "no item" -> "raised again"
    end
    assert(by_type == 7 and by_pattern == 8 and again == "raised again")
  end
end
```

`raise(%NotFound{message: "no item", id: 7})` raises it, and `raise(e)` in a rescue arm raises it again. Uncaught, it ends the program with its message, `no item`, and the frames of its calls.

`throw(value)` unwinds to the nearest enclosing `try` with a `catch` arm for the value's type, and is how a loop such as `Enum.each` is left early. The catch arms of one `try` take values of one type, unless each arm writes its own: the type of the values thrown in its body, or the type of the arm's pattern when it is a literal or struct, or a type written in the arm, as in `catch value: integer -> value`. A throw passes through `rescue` arms. One that no `catch` takes fails the process with `uncaught throw`.

`else` arms, after `rescue` and `catch`, match the body's value when nothing was raised or thrown, and their value is the value of the `try`. A failure inside an `else` arm is not rescued by the same `try`; a value that no `else` arm matches fails with `no try clause matching:` and the value, as Elixir's `TryClauseError`.

```elixir
text = "12 apples"
count = try do
  Integer.parse(text)
rescue
  _ -> 0
else
  {n, _rest} -> n
  :error -> -1
end
assert(count == 12)
early = try do
  Enum.each([1, 2, 3], fn n -> if n == 2 do throw(n) end end)
  0
catch
  value -> value
end
assert(early == 2)
```

As a value, the body (or, with `else`, every `else` arm) and every `rescue` and `catch` arm end in the value of the `try`. As a statement, their values are ignored. `return` cannot be used inside a `try`.

## with

```elixir
defmodule Example do
  def parse(text: string) do
    with [name, age_text] <- String.split(text, ":"),
         {age, ""} <- Integer.parse(age_text) do
      {:ok, "#{name} is #{age}"}
    else
      :error -> {:error, "bad age"}
      {_, rest} -> {:error, "bad age: #{rest} follows it"}
      parts -> {:error, "expected name:age, got #{length(parts)} parts"}
    end
  end

  def main() do
    assert(parse("ann:5") == {:ok, "ann is 5"})
    assert(parse("ann:x") == {:error, "bad age"})
    assert(parse("ann") == {:error, "expected name:age, got 1 parts"})
  end
end
```

Each clause matches a pattern against an expression; bindings are visible to later clauses and the body. When every clause matches, the body runs. The first value that does not match its pattern ends the `with`:

- **With `else`**, that value is matched against the else arms. The clauses may produce different types; for each clause only the arms whose pattern fits its type apply, in order, and it is a compile error if none can. A value that no applicable arm matches fails at run time with `no with clause matching:` and the value, as Elixir's `WithClauseError`.
- **Without `else`**, that value becomes the result, as in Elixir: `with {:ok, a} <- Map.fetch(m, key) do a + 1 end` is `:error` for a missing key. The `with` gives either value wherever it stands when both are a number, a string, a boolean or an atom, and any shapes as the result of a function; elsewhere values of no one type, such as a list and `:error`, are a compile error, and an `else` says what to give. Where the body is a `result`, an `error(reason)` of another `result` with the same reason type fits it, which is what lets `with ok(a) <- f(), ok(b) <- g(a) do ok(a + b) end` chain functions returning different `result` types.

`with` is a statement or a value, like `case`.

## for

```elixir
squares = for(n <- 1..5, do: n * n)

pairs = for x <- [1, 2, 3], y <- [1, 2, 3], x < y do
  {x, y}
end
assert(squares == [1, 4, 9, 16, 25])
assert(pairs == [{1, 2}, {1, 3}, {2, 3}])
fetched = [{:ok, 1}, :error, {:ok, 3}]
assert((for {:ok, n} <- fetched, do: n) == [1, 3])
```

A comprehension has generators, `pattern <- enumerable`, and filters, which are conditions; the first item must be a generator. Later items see the bindings of earlier ones. The body runs for every combination that passes the filters, and the values it ends in are collected into a list. An element that does not match a generator's pattern is skipped, so `for {:ok, n} <- fetched, do: n` keeps only the values that were found. The one-line form ends in `, do: expression` and may be parenthesized; the block form uses `do ... end`. As a statement, a `for` is run for its effects. 

One option may follow the generators and filters. `into: collectable` adds the values to a map (from `{key, value}` tuples), a set, a list or a string instead of building a list; an empty `%{}`, `[]` or `MapSet.new()` takes its type from the values. `uniq: true` drops values already produced. `reduce: initial` threads an accumulator: the block is then one or more `accumulator -> body` arms, the value of the body is the next accumulator, and the last accumulator is the value of the `for`.

```elixir
squares = for n <- 1..3, into: %{}, do: {n, n * n}
total = for x <- [1, 2, 3], x != 2, reduce: 0 do
  acc -> acc + x
end
assert(squares == %{1 => 1, 2 => 4, 3 => 9} and total == 4)
assert((for x <- [1, 1, 2], uniq: true, do: x) == [1, 2])
assert((for letter <- ["a", "b"], into: "", do: letter) == "ab")
```

## Sigils and the match operator

| Sigil | Value |
| --- | --- |
| `~r/pattern/` | a `regex`, checked when the program is compiled; modifiers such as `i`, `m`, `s` and `u` may follow |
| `~w(one two three)` | `list[string]` of the whitespace-separated words |
| `~s(text)`, `~S(text)` | a `string` that may contain double quotes without escaping |
| `~h"<p>#{name}</p>"`, `~H(<br>)` | `Markup`: HTML whose interpolated values are escaped; see below |
| `~D[2026-01-05]` | a `Date` |
| `~T[13:04:05]` | a `Time` |
| `~N[2026-01-05 13:04:05]` | a `NaiveDateTime` |
| `~U[2026-01-05T13:04:05Z]` | a `DateTime` |

The delimiters may be `/ /`, `| |`, `" "`, `' '`, `( )`, `[ ]`, `{ }` or `< >`; a backslash escapes the closing one. `~s`, `~c`, `~w`, `~r` and `~h` interpolate `#{expression}`, and `~S`, `~C`, `~W` and `~H` never do; `~s`, `~c` and `~w` read the escapes of a string, and a backslash before any other character gives that character, so `\#{` is no interpolation; an interpolation is an expression like any other, so strings in it may hold the delimiter, as in `~h"<a href=#{path("x")}>"`; a `~r` that interpolates is compiled when it runs instead of being checked when the program is compiled. A sigil may span lines, its line breaks part of the text, and may be written as a heredoc (`~h"""`). Calendar sigils are checked when the program is compiled.

`~h` is an HTML template. Its own text is markup as written, and each interpolated value is converted by its type: a `string` is escaped (`&`, `<`, `>`, `"` and `'` become character references), `Markup` goes in unchanged, so templates nest, an `integer`, `float` or `atom` is written as text, and a `list[Markup]` is joined. Any other type is a compile error. The result is a `Markup` value, a struct whose `html` field holds the text; `Markup.to_string` returns it. Escaping makes a value safe inside an element or a quoted attribute value, so attribute values belong in quotes.

`~c(text)` is a charlist: the code points of its text as a `list[integer]`, which `inspect` writes back as `~c"text"`. In single quotes, `'text'`, it is the same charlist, with escapes and `#{expression}`, as Elixir still reads it; `alchem fmt` keeps it as written. `~w(text)` is the words of its text, atoms with the modifier `a` and charlists with `c`; `~W` is `~w` without escapes or interpolation.

Any other sigil letter belongs to the program. `~x(text)mods` is the call `sigil_x("text", ~c"mods")`, as in Elixir: a function of the text, a string, and the modifier letters, a charlist (`list[integer]`), or a string where its second parameter is written `string`, defined in the module that uses the sigil or in one it imports. Its result may be of any type. `~x` interpolates, but keeps its escapes as written (`\#{` is no interpolation), and `~X`, which calls `sigil_X`, does neither.

`text =~ regex` is true when the regex matches somewhere in the string.

```elixir
assert("order 42" =~ ~r/\d+/ and "ADA" =~ ~r/ada/i)
assert(~w(one two three) == ["one", "two", "three"])
assert(~s(say "hi") == "say \"hi\"" and ~c(ab) == [97, 98])
day = ~D[2026-01-05]
assert(day.year == 2026 and inspect(day) == "~D[2026-01-05]")
name = "<b>"
assert(Markup.to_string(~h"<p>#{name}</p>") == "<p>&lt;b&gt;</p>")
```
