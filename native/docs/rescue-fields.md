# Carrying fields through a rescue

## Reading a field

In a typed arm, a declared exception already keeps its value. The
`raised_options` program reads `e.code` and `e.where` in `e in Bad`. For
a failed lookup or a failed match, the checker can infer the field types
from the operation that raised. This example prints
`{:b, %{a: 2}}` and `:error` in Elixir 1.20.

```elixir
defmodule Main do
  def main do
    try do
      IO.inspect(Map.fetch!(%{a: 2}, :b))
    rescue
      e in KeyError -> IO.inspect({e.key, e.term})
    end

    try do
      {:ok, value} = Enum.fetch([10], 2)
      IO.inspect(value)
    rescue
      e in MatchError -> IO.inspect(e.term)
    end
  end
end

Main.main()
```

```output
{:b, %{a: 2}}
:error
```

## Matching a returned exception

The value survives leaving the rescue arm. This example prints
`7` and `{:b, %{a: 1}}` in Elixir 1.20.

```elixir
defmodule Bad do
  defexception [:code, message: "bad"]
end

defmodule Main do
  def tried(n) do
    try do
      if n == 0, do: raise(Bad, code: 7)
      {:ok, Map.fetch!(%{a: 1}, :b)}
    rescue
      e -> {:error, e}
    end
  end

  def report(n) do
    case tried(n) do
      {:error, %Bad{code: code}} -> IO.inspect(code)
      {:error, %KeyError{key: key, term: term}} -> IO.inspect({key, term})
      _ -> IO.puts("ok")
    end
  end

  def main do
    report(0)
    report(1)
  end
end
Main.main()
```

```output
7
{:b, %{a: 1}}
```

Each `IO.inspect` returns its argument. Both callers discard the result
of `report`, so its branches can print different types. When a caller
uses the result, give every branch one return type, for example by
ending `report` with `:ok`. The two examples run in
[rescue_terms](../tests/elixir/rescue_terms.alc) and
[rescue_returned](../tests/elixir/rescue_returned.alc).

## Fields told from the message

A failure carries its kind and its message, nothing more. The fields of
Elixir's exceptions that those two tell are read from them where the
field is read. This example prints
`{:enoent, "/nonexistent/zz", "read file"}`, `4` and
`{String, :slice, 3}` in Elixir 1.20.

```elixir
defmodule Main do
  def main do
    try do
      File.read!("/nonexistent/zz")
    rescue
      e in File.Error -> IO.inspect({e.reason, e.path, e.action})
    end

    try do
      JSON.decode!("[1, x]")
    rescue
      e in JSON.DecodeError -> IO.inspect(e.offset)
    end

    try do
      String.slice("abc", -7, -7)
    rescue
      e in FunctionClauseError -> IO.inspect({e.module, e.function, e.arity})
    end
  end
end

Main.main()
```

```output
{:enoent, "/nonexistent/zz", "read file"}
4
{String, :slice, 3}
```

They are `reason`, `path` and `action` of `File.Error`; `reason`,
`source`, `destination` and `action` of `File.CopyError` and
`File.RenameError`; `reason`, `existing`, `new` and `action` of
`File.LinkError`; `env` of `System.EnvError`; `offset` of
`JSON.DecodeError`; `index` of `Enum.OutOfBoundsError`; `module`,
`function` and `arity` of `FunctionClauseError`; `term` of `BadMapError`,
which is `nil` (a value of another type is no map when compiling);
`operator` of `BadBooleanError`; `protocol` of `Protocol.UndefinedError`;
`version` and `requirement` of the `Version` errors; `action`, `reason`
and `part` of `URI.Error`. [raised_fields](../tests/elixir/raised_fields.alc)
reads each.

A bare arm reads a field whose type is the same in every exception that
has it (`e.reason`, an atom). `action` is a string in `File.Error` and
an atom in `URI.Error`: read it in a named arm. A field the rescued
exception has not fails as Elixir's read does, with `KeyError`.

**Write a type.** A field that is a value of the program's, or that the
message does not hold, is not carried: `data` of `JSON.DecodeError`,
`enumerable` of `Enum.OutOfBoundsError`, `term` of `WithClauseError`.
Reading one is refused where it is read. Keep the value in a name before
the call that fails.

## What is inferred

The checked command retries a file that asks for a field the ordinary
exception cannot hold. The second walk checks a typed exception, using
the same rules as a declared `defexception`. Its fields hold the values
passed to the operation. The compiler and collector already know the
types of the struct and the sum that carries it out of the arm.

* `Map.fetch!` and `Keyword.fetch!` give a named `KeyError` arm the key
  and the collection. The helper takes both arguments once, calls the
  original lookup and uses the failure for its message.
* A named `MatchError` arm can read the right hand side of a failed
  binding as `term`. The expression runs once on either path.
  [rescue_bindings](../tests/elixir/rescue_bindings.alc) checks a
  tuple pattern and a nonempty list pattern in independent arms.
* A named `CaseClauseError` arm can read the value no arm of a `case`
  took as `term`. The case is given one more arm, which takes the value
  and raises with it; a case whose last arm takes any value is left as
  it is. [raised_fields](../tests/elixir/raised_fields.alc) reads an
  integer's, a tuple's, a list's and a map's.
* A bare arm returning `e` or `{:error, e}` can carry declared exceptions
  and lookup failures to a case in the caller. Each exception
  pattern selects one variant. Other failures use `Kernel.Raised`.
  [rescue_saved](../tests/elixir/rescue_saved.alc) calls a function from
  the saved map after a second failure. [rescue_nested](../tests/elixir/rescue_nested.alc)
  checks argument evaluation and a nested handler.

## Scope and types

A top-level script uses the same rules as a function body.
[rescue_script](../tests/elixir/rescue_script.exs) reads both a missing
key and the value that failed to match.

Independent handlers can infer different key, collection and matched
value types. [rescue_shapes](../tests/elixir/rescue_shapes.alc) reads
both atom and string keys and checks the public name in `inspect(e)`
and `e.__struct__`.
The failing operation can be in an import, as in
[rescue_import](../tests/elixir/rescue_import.alc) and
[rescue_match_import](../tests/elixir/rescue_match_import.alc).
[rescue_transport](../tests/elixir/rescue_transport.alc) matches the
fields of an exception returned from an imported module.

**Write a type.** If a single handler receives incompatible values for
the same field, give the operations a common type or handle them in
separate arms. Match the exception kind before reading fields of a
returned exception. A general failure may have no key.

When several imports perform lookups, the checked command uses calls
in the protected body or the subject of a case to identify the producer.
Each handler needs one identifiable source for its field types.
[rescue_stores](../tests/elixir/rescue_stores.alc) uses separate handlers
for lookups from two modules, one with string keys and one with atom keys.
The standalone compiler keeps its existing runtime failure representation.
