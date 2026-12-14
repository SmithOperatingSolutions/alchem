defmodule ZipComputed do
  def rows(n), do: Enum.map(1..n, fn i -> [i, i * 10, i * 100] end)

  def main do
    IO.inspect(Enum.zip(rows(2)))
    IO.inspect(List.zip(rows(3)))
    IO.inspect(rows(1) |> Enum.zip())
    IO.inspect(List.zip(Enum.take(rows(3), 0)))
    pairs = Enum.zip(Enum.map(1..2, fn i -> Enum.map(1..3, fn j -> i * j end) end))
    Enum.each(pairs, fn {a, b} -> IO.puts(a - b) end)
    IO.inspect(pairs == [{1, 2}, {2, 4}, {3, 6}])
    for t <- Enum.zip(rows(2)), do: IO.inspect(Tuple.to_list(t))
    IO.inspect(Enum.map(Enum.zip(rows(4)), &tuple_size/1))
    IO.inspect(Enum.map(Enum.zip(rows(2)), fn t -> elem(t, 1) end))
    case hd(Enum.zip(rows(2))) do
      {a, b} -> IO.puts("two: #{a + b}")
      _ -> IO.puts("other")
    end
    IO.inspect(rows(2) |> Enum.zip() |> Enum.map(&Tuple.to_list/1))
    wide = Enum.map(1..40, fn i -> [i, i + 1] end)
    IO.inspect(wide |> Enum.zip() |> Enum.map(&Tuple.to_list/1) |> Enum.map(&Enum.sum/1))
  end
end

ZipComputed.main()
