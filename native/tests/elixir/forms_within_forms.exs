defmodule FormsWithinForms do
  # if, case, with, for, raise and a capture within one another, in the
  # brackets without which each would take what follows it.
  def main() do
    for n <- 0..3 do
      a = if n > 0, do: (if n > 1, do: 2), else: 9
      b = if n > 0, do: (if n > 1, do: 2, else: 0), else: 9
      c = if n > 0, do: (unless n > 1, do: 2, else: 0), else: 9
      d = if n > 0, do: (case n do 1 -> :a; _ -> :b end), else: :c
      e = if n > 0, do: (with 1 <- n, do: 5), else: 9
      f = if n > 0, do: (for x <- [n], do: x), else: [9]
      IO.inspect({a, b, c, d, e, f})
      IO.inspect([(if n > 1, do: 2, else: 0), 5])
      IO.inspect({(for x <- [n], x > 1, do: x), %{a: (if n > 1, do: 1, else: 2), b: 3}.a})
      IO.inspect(if n > 0, do: (a = if n > 1, do: 2, else: 3), else: 4)
      IO.puts("#{(if n > 1, do: "x", else: "y")}#{case n do 1 -> "one"; _ -> "other" end}")
    end

    IO.inspect(joined(2))
    IO.inspect({chosen(1), chosen(2), listed(1), listed(2)})
    IO.inspect(Enum.map([1, 2], (if joined(2) == [], do: &(&1 + 1), else: &(&1 * 2))))
    IO.inspect(String.length("a" <> (if joined(1) == [], do: "bc", else: "d") <> "e"))

    r =
      try do
        if joined(3) == [], do: 1, else: (raise ArgumentError, message: "third")
      rescue
        e in ArgumentError -> e.message
      end

    IO.puts(r)
    IO.inspect(given(1))
    IO.inspect(1 - (case joined(2) do [] -> 5; _ -> 6 end) - 1)
    IO.inspect({taken(1), taken(2), denied(1), denied(2), halved(4), halved(0)})
    IO.inspect(given (1 + 1), 7)
    IO.inspect(Enum.map [1, 2], fn x -> x + 1 end)
    IO.inspect(match?({:ok, _}, {:ok, 1}) == !:never)
  end

  # A - and a not before a form of do ... end, which are of all that goes on
  # after its end as well.
  def taken(n) do
    -case n do
      1 -> 1
      _ -> 2
    end + 5
  end

  def denied(n) do
    not if n > 1 do
      true
    else
      false
    end or n > 5
  end

  def halved(n) do
    x = 10 - -try do
      div(8, n)
    rescue
      _ -> 1
    end * 2

    x
  end

  def joined(n), do: (for x <- 1..n, x > 1, do: (if x > 2, do: x * 2, else: x))

  # A form with its brackets, and a block, that begin a statement an
  # operator goes on from.
  def chosen(n) do
    if(n > 1, do: true, else: false) and n < 5
  end

  def listed(n) do
    case n do
      1 -> 5
      _ -> 6
    end in [5, 7]
  end

  def given(n, more \\ (if true, do: 2, else: 3)), do: {n, more}
end

FormsWithinForms.main()
