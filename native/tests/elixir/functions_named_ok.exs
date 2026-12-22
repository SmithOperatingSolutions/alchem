# Functions a program names ok, error and some, which Alchem's own language
# has as words: each is the function, where it is called, piped into or
# referred to, and {:ok, v} within it is the tuple.
defmodule Checks do
  def ok(n) when n > 0, do: {:ok, n}
  def ok(_), do: {:error, :small}

  def error(n) when n > 9, do: {:ok, n}
  def error(_), do: {:error, "small"}

  def some(n) when n > 0, do: n
  def some(_), do: nil

  def ok(n, by), do: ok(n - by)

  def both(n) do
    with {:ok, a} <- ok(n), {:ok, b} <- n |> ok(1) do
      {:ok, a + b}
    end
  end

  def each(list), do: Enum.map(list, &ok/1)
end

defmodule Main do
  def main() do
    IO.inspect(Checks.ok(1))
    IO.inspect(Checks.ok(0))
    IO.inspect(Checks.ok(3, 1))
    IO.inspect(Checks.error(10))
    IO.inspect(Checks.error(1))
    IO.inspect(Checks.some(4))
    IO.inspect(Checks.some(0))
    IO.inspect(Checks.both(2))
    IO.inspect(Checks.both(1))
    IO.inspect(Checks.each([1, 0]))
    IO.inspect(Enum.map([5, 0], &Checks.some/1))
    IO.puts(told(Checks.ok(7)))
    IO.puts(told(Checks.ok(-7)))
  end

  def told({:ok, n}), do: "ok #{n}"
  def told({:error, why}), do: "error #{why}"
end

Main.main()
