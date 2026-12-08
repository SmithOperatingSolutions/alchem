defmodule PatternsHeld do
  def first([a: x]), do: x
  def first(_), do: :none

  def era(d) do
    case d do
      ~D[2024-01-02] -> "that day"
      ~D[-0005-03-01] -> "long ago"
      _ -> "another day"
    end
  end

  def clock(t) do
    case t do
      ~T[10:00:00] -> "ten"
      ~T[10:00:00.250] -> "ten and a quarter"
      _ -> "another time"
    end
  end

  def size(opts), do: Keyword.get(opts, :size, 0) * 2

  def main do
    kw = [a: 1, b: 2]
    [a: x, b: y] = kw
    IO.inspect({x, y})
    case kw do
      [a: 1, b: z] -> IO.inspect(z)
      _ -> IO.puts("no")
    end
    IO.inspect(first([a: 5]))
    IO.inspect(first([b: 5]))
    for [name: n] <- [[name: "ann"], [name: "bo"]], do: IO.puts(n)
    IO.puts(era(~D[2024-01-02]))
    IO.puts(era(Date.new!(-5, 3, 1)))
    IO.puts(era(~D[2024-01-03]))
    IO.puts(clock(~T[10:00:00]))
    IO.puts(clock(~T[10:00:00.250]))
    IO.puts(clock(~T[10:00:00.25]))
    case ~N[2024-01-02 10:00:00] do
      ~N[2024-01-02 10:00:00] -> IO.puts("naive")
      _ -> IO.puts("no")
    end
    case ~U[2024-01-02T10:00:00Z] do
      ~U[2024-01-02 10:00:00Z] -> IO.puts("utc")
      _ -> IO.puts("no")
    end
    ops = %{"add" => fn a, b -> a + b end, "mul" => fn a, b -> a * b end}
    IO.inspect(ops["add"].(2, 3))
    IO.inspect(Map.fetch!(ops, "mul").(2, 3))
    steps = [fn a -> a * 2 end, fn a -> a + 1 end]
    IO.inspect(Enum.map(steps, fn f -> f.(5) end))
    held = {fn a -> a * 3 end}
    IO.inspect(elem(held, 0).(2))
    IO.inspect(size(size: 3))
    IO.inspect(size([]))
  end
end

PatternsHeld.main()
