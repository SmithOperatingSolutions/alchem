defmodule TailCycles do
  def even(n), do: if(n == 0, do: 1, else: odd(n - 1))
  def odd(n), do: if(n == 0, do: 0, else: even(n - 1))

  def even?(0), do: true
  def even?(n), do: odd?(n - 1)
  defp odd?(0), do: false
  defp odd?(n), do: even?(n - 1)

  # Three functions of different numbers of parameters.
  def one(n, acc) do
    if n == 0 do acc else two(n - 1, acc, 1) end
  end

  def two(n, acc, k) do
    if n == 0 do acc else three(n - 1, acc + k, k, 2) end
  end

  def three(n, acc, k, m) do
    if n == 0 do acc else one(n - 1, acc * m - acc + k) end
  end

  # Every form a call may end a function in.
  def forms(n, acc) do
    case rem(n, 4) do
      0 ->
        cond do
          n == 0 -> acc
          acc > 100 -> others(n - 1, 0)
          true ->
            with {:ok, k} <- given(n) do
              if k > 0, do: others(n - 1, acc + 1), else: forms(n - 1, acc)
            end
        end

      1 -> forms(n - 1, acc)
      _ -> others(n - 1, acc)
    end
  end

  def others(n, acc) do
    unless n <= 0 do
      x = n - 1

      if acc > 50 do
        forms(x, acc + 2)
      else
        x |> forms(acc + 1)
      end
    else
      -acc
    end
  end

  defp given(n), do: {:ok, n}

  def guarded(n) when n <= 0, do: 0
  def guarded(n) when rem(n, 2) == 0, do: with_guard(n - 1, n)
  def guarded(n), do: guarded(n - 1)
  def with_guard(n, m) when m > n and n > 0, do: guarded(n - 1)
  def with_guard(_, _), do: 1

  def defaults(n, acc \\ 0, k \\ 2)
  def defaults(0, acc, _k), do: acc
  def defaults(n, acc, k), do: fewer(n - 1, acc + k)
  def fewer(n, acc \\ 5)
  def fewer(0, acc), do: acc
  def fewer(n, acc), do: defaults(n - 1, acc)

  # The last operand of a logical operator is what the function gives.
  def all_small?(n), do: n == 0 or (n < 1_000_000 and all_large?(n - 1))
  def all_large?(n), do: n == 0 || (n > -1 && all_small?(n - 1))

  def halves(n, x) do
    if n == 0 do x else quarters(n - 1, x + 0.5) end
  end

  def quarters(n, x) do
    if n == 0 do x else halves(n - 1, x + 0.25) end
  end

  def listed(0, acc), do: length(acc)
  def listed(n, acc), do: relisted(n - 1, [n | acc])
  def relisted(0, acc), do: length(acc)
  def relisted(n, acc), do: listed(n - 1, [n * 2 | acc])

  def tuple({n, acc}) do
    if n == 0 do acc else map(%{n: n - 1, acc: acc + 1}) end
  end

  def map(%{n: n, acc: acc}) do
    if n == 0 do acc else tuple({n - 1, acc + 1}) end
  end

  def texts(n, s) do
    if n == 0 do s else shorter(n - 1, "a" <> Integer.to_string(n)) end
  end

  def shorter(n, s) do
    if n == 0 do s else texts(n - 1, String.slice(s, 0, 3) <> "b") end
  end

  # A list read by two functions in turn, as a lexer is written.
  def words([], count), do: count
  def words([c | rest], count) when c == ?a, do: word(rest, count + 1)
  def words([_ | rest], count), do: words(rest, count)
  def word([c | rest], count) when c == ?a, do: word(rest, count)
  def word(rest, count), do: words(rest, count)

  # Calls that are not the whole value stay calls.
  def deep(n) do
    if n == 0 do 0 else 1 + deeper(n - 1) end
  end

  def deeper(n) do
    if n == 0 do 0 else deep(n - 1) end
  end

  # More than six arguments lie on the stack: passed between functions of
  # two, eight and twelve parameters.
  def few(n, x) do
    if n == 0 do x else some(n - 1, x, 1, 2, 3, 4, 5, 6) end
  end

  def some(n, x, p, q, r, s, t, u) do
    if n == 0 do x + p + q * 2 + r * 3 + s * 4 + t * 5 + u * 6 else more(n - 1, u, t, s, r, q, p, x, 1, 2, 3, n) end
  end

  def more(n, u, t, s, r, q, p, x, i, j, k, l) do
    v = rem(x + u * 6 + t * 5 + s * 4 + r * 3 + q * 2 + p + i + j + k + l, 1_000_007)

    cond do
      n == 0 -> v
      rem(n, 5) == 0 -> more(n - 1, v, u, t, s, r, q, p, i, j, k, l)
      rem(n, 7) == 0 -> some(n - 1, v, q, p, t, u, r, s)
      true -> few(n - 1, v)
    end
  end

  # Called as any function is while it is one of a cycle: through a
  # reference, by a fn, and where its value is used further.
  def called() do
    f = &some/8
    g = fn x -> some(x, 1, 2, 3, 4, 5, 6, 7) end
    {f.(110_000, 1, 2, 3, 4, 5, 6, 7), g.(110_001), Enum.map([1, 2, 3, 100_000], g), 1 + some(3, 1, 2, 3, 4, 5, 6, 7) * 2}
  end

  # The arguments are made before any parameter changes.
  def turned(n, a, b, c, d, e, f, g) do
    if n == 0 do {a, b, c, d, e, f, g} else returned(n - 1, g, a, b, c, d, e, f, n) end
  end

  def returned(n, a, b, c, d, e, f, g, last) do
    if n == 0 do {g, f, e, d, c, b, last} else turned(n - 1, b, a, d, c, f, e, g) end
  end

  def main() do
    IO.inspect({even(120_000), even(120_001), odd(120_001)})
    IO.inspect({even?(120_000), even?(120_001)})
    IO.inspect({one(120_000, 0), two(120_001, 5, 7), three(120_002, 1, 2, 3)})
    IO.inspect({forms(120_000, 0), forms(120_001, 5), others(119_999, 2)})
    IO.inspect({guarded(120_000), guarded(120_001), with_guard(120_000, 120_001)})
    IO.inspect({defaults(120_000), defaults(120_001, 1), fewer(120_000)})
    IO.inspect({all_small?(120_000), all_large?(120_001)})
    IO.inspect({halves(120_000, 0.0), quarters(120_001, 1.0)})
    IO.inspect(listed(120_000, []))
    IO.inspect({tuple({120_000, 0}), map(%{n: 120_001, acc: 2})})
    IO.inspect({texts(120_000, ""), texts(120_001, "x")})
    IO.inspect(words(String.to_charlist(String.duplicate("aa b", 60_000)), 0))
    IO.inspect(deep(50_000))
    IO.inspect(Enum.map([0, 1, 2, 3, 4, 5, 6, 7, 120_000, 120_001, 120_002], fn n -> few(n, 3) end))
    IO.inspect(called())
    IO.inspect({turned(120_000, 1, 2, 3, 4, 5, 6, 7), turned(120_001, 1, 2, 3, 4, 5, 6, 7)})
  end
end

TailCycles.main()
