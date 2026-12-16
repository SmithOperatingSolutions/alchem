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
    :ok
  end

  def main do
    report(0)
    report(1)
  end
end
Main.main()

```

The final `:ok` gives `report` one return type. Each `IO.inspect` returns
its argument, so without it the branches would return an integer, a tuple
and an atom. The two examples run in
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
* For `{:ok, name} = call(...)` a named `MatchError` arm can read
  the failed result as `term`. The call runs once on either path.
* A bare arm returning `e` or `{:error, e}` can carry declared exceptions
  and lookup failures to a case in the same module. Each exception
  pattern selects one variant. Other failures use `Kernel.Raised`.
  [rescue_saved](../tests/elixir/rescue_saved.alc) calls a function from
  the saved map after a second failure. [rescue_nested](../tests/elixir/rescue_nested.alc)
  checks argument evaluation and a nested handler.

## Limits

One inferred field must have one type across the rewritten calls in a
file. For incompatible keys or collections, separate the operations or
give them one explicit type. Match the exception kind before reading
fields of a returned exception. A general failure may have no key.

This covers the checked source forms above. Arbitrary failed patterns,
lookups and handlers in separate files, and payloads that require
different types for the same field still need a more general representation.
The standalone compiler keeps its existing runtime failure representation.
