# Carrying fields through a rescue

## Programs to keep

In a typed arm, a declared exception already keeps its value. The
`raised_options` program reads `e.code` and `e.where` in `e in Bad`. A
runtime failure has a different path. This example prints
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

The value must survive leaving the rescue arm. This example prints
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

Both programs still fail checking. Each field has a single type at its
use here and should be inferred. A catch-all arm that returns a key
that can be either a string or an integer needs a declared union or a
case that distinguishes them.

## Where values are lost

* A raised struct reaches a typed arm as a value with its type
  (see [try and exceptions](../spec/alchem-try.md)). When the arm
  returns a general exception, AlchemTagged.raised_arm keeps the kind,
  message and display text. The struct itself is lost.
* A failed lookup has the collection and key in Kernel._fetch_ or
  Kernel._fetch_keyed. Only the formatted error leaves the helper.
* A failed binding can lose its right-hand side before the handler
  starts. The message alone cannot recover the term.

## Proposed change

1. Carry the original value and its concrete type with the failure.
   Reuse the raised-value path where it already exists. Give lookup
   failures both the key and the collection. Save the failed binding's
   value before entering the handler, without evaluating it again.
2. Keep that payload alive in an escaped exception. Give the collector a
   type describing its references. A raw stack address would outlive its
   frame. A per-process last failure would change after a nested rescue.
   Parsing display text loses function values, truncated data and types.
3. Narrow by exception kind and payload type before exposing fields.
   Use the same projection for field access and patterns. Preserve raw
   message arms, rethrows, unmatched arms and after blocks. Check the
   examples again with a second failure and a collection between raising
   and matching. Include a function in a map and call it after rescue.
4. Check all targets against the existing compiler first. If the compiler
   changes its own output, follow the convergence and release procedure
   in [the native build guide](../README.md) before moving the pin.
