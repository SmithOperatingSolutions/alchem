defmodule AssignmentsAnywhere do
  # An assignment where an expression may stand: its value, the name it
  # binds for what follows, and the order things are evaluated in.
  def main() do
    beside()
    operators()
    conditions()
    clauses()
    functions()
    ordered(1)
    shadowed(1)
    last_of_all()
  end

  def beside() do
    IO.inspect(a = 1)
    b = c = a + 1
    IO.inspect({a, b, c})
    list = [d = b + 1, 2, e = 5]
    IO.inspect({list, d, e})
    x = 1
    # What stands beside an assignment reads the name before it.
    r = {{x = 2, x}, x}
    IO.inspect({r, x})
    r = {x, x = 3, x, "#{x = 4}#{x}", [x | [x]]}
    IO.inspect({r, x})
    m = %{a: 1}
    r = {m.a, m = %{a: 7}, m.a, m[:a]}
    IO.inspect({elem(r, 0), elem(r, 2), elem(r, 3), m.a})
    n = 1
    r = {n = n + 1, n = n + 2}
    IO.inspect({r, n})
    {p, q} = {q = 1, p = 2}
    IO.inspect({p, q})
    {:ok, v} = w = {:ok, 5}
    IO.inspect({v, w, {:ok, u} = {:ok, 6}, u = 7})
    IO.inspect(u)
    IO.inspect(length([h | t] = [1, 2, 3]))
    IO.inspect({h, t})
  end

  def operators() do
    IO.inspect(1 + (k = 2) * (j = 3))
    IO.inspect({k, j, -(i = 4), not (yes = true), (o = 5) in [4, 5]})
    IO.inspect({i, yes, o})
    IO.inspect((s = "a") <> (t = "b") <> s2(s = "c"))
    IO.inspect({s, t})
    z = 9
    # What is not evaluated always binds for itself alone.
    IO.inspect({true && (z = 3), z})
    IO.inspect({(z = Enum.at([1], 5)) || (z = 4), z})
    IO.inspect((z = 5) && z)
    IO.inspect(z)
  end

  def s2(s), do: s

  def conditions() do
    if (m = 1 + 1) > 1, do: IO.inspect(m)
    if first = Enum.at([7, 8], 0), do: IO.inspect(first), else: IO.puts("none")
    r = if first = Enum.at([7], 3), do: first, else: 0
    IO.inspect({r, first})
    r = unless none = Enum.at([1], 5), do: 0, else: none
    IO.inspect(r)

    if x = Enum.at([1], 5) do
      IO.inspect(x)
    else
      if y = Enum.at([6], 0) do
        IO.inspect(y)
      end
    end

    x = 1
    if true, do: x = 2, else: x = 3
    IO.inspect(x)
    r = if x == 1, do: y = [x], else: [0]
    IO.inspect(r)

    case x = x + 4 do
      5 -> IO.inspect({:five, x})
      _ -> IO.inspect({:other, x})
    end

    r =
      cond do
        (x = 1) > 5 -> x
        x > 9 -> 0
        (y = x * 2) > 9 -> y + (x = 100)
        true -> 1
      end

    IO.inspect({r, x})
  end

  def clauses() do
    x = 9

    r =
      with {:ok, a} <- fetched(2), b = a + 1, {c, d} = {b, x = b * 2}, {:ok, e} <- fetched(d) do
        a + b + c + d + e
      else
        :error -> 0
      end

    IO.inspect({r, x})
    IO.inspect(for a <- [1, 2, 3], b = a * 2, b > 2, do: {a, b})
    IO.inspect(for a <- [1, 2, 3], (b = a * 2) > 2, {c, d} = {a, b}, do: c * d)
    IO.inspect(for m <- [%{a: 1}, %{b: 2}], v = m[:a], do: v)
    IO.inspect({for(a <- x = [1, 2], do: {a, is_list(x)}), x})
  end

  def fetched(n), do: if(n > 1, do: {:ok, n}, else: :error)

  def functions() do
    f = fn n -> m = n + 1 end
    IO.inspect(f.(1))
    x = 1
    IO.inspect(taking(fn -> x end, x = 2))
    IO.inspect(x)
    IO.inspect(Enum.map([1, 2], fn n -> n + (x = 10) end))
    IO.inspect(x)
    IO.inspect(Enum.map([1, 2], &(y = &1 * 2)))
    IO.inspect(counted(5, 0))
  end

  def taking(f, y), do: {f.(), y}

  def counted(n, acc), do: if((m = n - 1) >= 0, do: counted(m, acc + m), else: acc)

  def seen(x) do
    IO.puts("seen #{x}")
    x
  end

  def ordered(n) do
    r = three(seen(n), a = seen(2), seen(3))
    IO.inspect({r, a})
    IO.inspect(seen(1) + (a = seen(2)) * seen(3))
    {r1, r2, r3} = {seen(1), [seen(2), b = seen(3)], %{k: seen(4), l: c = seen(5)}}
    IO.inspect({r1, r2, r3.k, r3.l, a, b, c})

    r =
      seen(1)
      |> three(
        # The second.
        d = seen(2),
        seen(3)
      )

    IO.inspect({r, d})
    if seen(0) == (e = seen(0)), do: IO.inspect(e)
    IO.puts("#{seen(1)}#{f = seen(2)}#{seen(3)}")
    IO.inspect(f)
  end

  def three(a, b, c), do: {a, b, c}

  # The name as it was before, within forms that bind it for themselves.
  def shadowed(x) do
    r = {x = 5, for(y <- [x], x = y + 1, do: x), (z = x; {z, x = 9, x}), x}
    IO.inspect({r, x, z})

    r =
      {x = 5,
       cond do
         (x = x + 1) > 12 -> x
         (x = x * 2) > 12 -> {x, x + 1} |> elem(1)
         true -> x * 10
       end, "#{x}#{x = 8}", if(x = x + 1, do: (x = x + 1; x), else: 0), x}

    IO.inspect({r, x})

    r =
      {x,
       receive do
         _ -> 0
       after
         x = x - 7 -> x * 10
       end, Enum.map([1, 2], fn y -> {x, x = y, x} end), x}

    IO.inspect({r, x})
    IO.inspect({[x | rest] = [x, 2], {x, rest = [x]}, x})
    IO.inspect(rest)
  end

  def last_of_all() do
    IO.inspect({ended(1), ended_in(3), ended_in(0), taken(4)})
  end

  def ended(n) do
    m = n + 1
  end

  def ended_in(n) do
    if n > 0 do
      m = n * 2
    else
      0
    end
  end

  def taken(n) do
    {:ok, m} = {:ok, n}
  end
end

AssignmentsAnywhere.main()
