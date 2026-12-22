defmodule BlocksAnywhere do
  # Statements in brackets, arms after do: and a case or an if piped into,
  # where an expression may stand.
  def main() do
    blocks()
    arms(1)
    pipes([1, 2, 3])
    IO.inspect({one(1), several(2), counted(3, 0), named(4)})
    IO.puts("a#{(x = 1; x + 1)}b")
    IO.puts("a#{y = x + 1
    y * 2}b#{x}")
    IO.inspect(y)
  end

  def blocks() do
    r = (a = 1; b = a + 1; a + b)
    IO.inspect({r, a, b})

    r = (
      a = 5
      # Why; = and ( are only text here.
      b = a + 1

      a * b
    )

    IO.inspect({r, a, b})
    (c = 1; d = 2)
    IO.inspect({c, d})
    IO.inspect(pair((a = 1; a + 1), (a = 2; a * 2)))
    IO.inspect(a)
    IO.inspect({(e = 1; e + 1) * 2, 10 - (e = 2; e + 1), [(f = 3; f) | [f = 4]], %{k: (g = 5; g)}})
    IO.inspect({e, f, g})
    x = 1
    IO.inspect({(x = 2; x + 1) + x, x})
    IO.inspect((IO.puts("first"); IO.puts("second"); :third))
    IO.inspect(true && (h = 1; h > 0))
    IO.inspect(if x == 1, do: (i = 1; i + 1), else: (i = 2; i))
    IO.inspect(Enum.map([1, 2], fn n -> (m = n; m * 2) end))
    IO.inspect(for n <- [1, 2], do: (m = n; m * 3))
    IO.inspect(with {:ok, n} <- {:ok, 1}, do: (m = n; m + 1))
    IO.inspect((x = 1; y = (x = x + 1; x * 10); {x, y}))
  end

  def pair(a, b), do: {a, b}

  def arms(n) do
    IO.inspect(case(n, do: (1 -> :one; _ -> :other)))
    r = case n + 1, do: (1 -> 1; k when k > 1 -> (m = k; m * 2); _ -> 0)
    IO.inspect(r)
    IO.inspect(cond(do: (n > 5 -> 1; true -> 2)))
    r = cond do: (n > 5 -> 1; n > 0 -> 2; true -> 3)
    IO.inspect(r)
    IO.inspect(try(do: String.to_integer("x"), rescue: (_ -> 0)))
    r = try do: n + 1, rescue: (_ -> 0)
    IO.inspect(r)

    r =
      try(do: String.to_integer("y"),
        rescue: (
          e in ArgumentError ->
            IO.puts("caught")
            byte_size(e.message)

          _ -> 0
        ),
        after: (IO.puts("a"); IO.puts("b"))
      )

    IO.inspect(r > 0)
    IO.inspect(try(do: throw(5), catch: (x -> x + 1)))
    IO.inspect(try(do: n, rescue: (_ -> 0), else: (1 -> :one; _ -> :more)))
    IO.inspect(if(n == 1, do: case(n, do: (1 -> 5; _ -> 6)), else: 0))
    IO.inspect(if n == 1, do: for(x <- [1, 2], do: x), else: [])
    r = with {:ok, v} when v > 1 <- {:ok, n}, do: v, else: ({:ok, v} -> v * 100)
    IO.inspect(r)
  end

  def pipes(list) do
    list |> length() |> case do
      0 -> IO.puts("empty")
      n -> IO.inspect(n)
    end

    r =
      list
      |> Enum.sum()
      # Twice, or as it is.
      |> case do
        6 -> 12
        n -> n
      end
      |> Kernel.+(1)

    IO.inspect(r)

    r =
      (length(list) > 5)
      |> if do
        :many
      else
        :few
      end

    IO.inspect(r)
    IO.inspect((length(list) > 1) |> if(do: 1, else: 2))
    IO.inspect(length(list) |> case(do: (3 -> :three; _ -> :other)))
    IO.inspect(1 + (hd(list) |> case do 1 -> 5; _ -> 6 end))
    IO.inspect((length(list) > 5) |> unless do 1 else 2 end)
  end

  def one(n), do: (m = n; m + 1)

  def several(n),
    do: (
      m = n
      m * 10
    )

  def counted(0, acc), do: acc
  def counted(n, acc), do: (m = n - 1; counted(m, acc + n))

  def named(n) do
    (
      m = n
      {m, m}
    )
  end
end

BlocksAnywhere.main()
