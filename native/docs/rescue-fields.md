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

Each `IO.inspect` returns its argument. Both callers discard the result
of `report`, so its branches can print different types. When a caller
uses the result, give every branch one return type, for example by
ending `report` with `:ok`. The two examples run in
[rescue_terms](../tests/elixir/rescue_terms.alc) and
[rescue_returned](../tests/elixir/rescue_returned.alc).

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
