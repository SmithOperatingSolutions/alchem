defmodule Main do
  # Stream.zip of a list of enumerables gives tuples, the list written in
  # the call or not.
  def main do
    IO.inspect(Stream.zip([[1, 2], [3, 4]]) |> Enum.to_list())
    s = Stream.zip([[1, 2], [3, 4]])
    IO.inspect(Enum.to_list(s))
    l = [[1, 2], [3, 4]]
    IO.inspect(Enum.to_list(Stream.zip(l)))
    IO.inspect(Enum.map(Stream.zip(l), fn x -> x end))
    IO.inspect(Enum.map(Stream.zip(l), fn {a, b} -> a + b end))
    IO.inspect(Enum.take(Stream.zip(l), 1))
    [[1, 2], [3, 4]] |> Stream.zip() |> Enum.to_list() |> IO.inspect()
    l |> Stream.zip() |> Enum.to_list() |> IO.inspect()
    IO.inspect(Enum.to_list(Stream.zip([[1, 2], [3, 4], [5, 6]])))
    IO.inspect(Enum.to_list(Stream.zip([[1, 2], ["a", "b"], [:x, :y]])))
    IO.inspect(Enum.to_list(Stream.zip([[1, 2], [3, 4], [5, 6], 7..9])))
    IO.inspect(Enum.to_list(Stream.zip([[1, 2]])))
    IO.inspect(Enum.to_list(Stream.zip([Stream.cycle([0]), 1..3, ["a", "b"]])))
    IO.inspect(Enum.to_list(Stream.zip([[1, 2], [:a, :b]])))
    IO.inspect(Enum.to_list(Stream.zip([1..3, 4..6])))
    IO.inspect(Enum.to_list(Stream.zip([Stream.map([1, 2], fn x -> x end), [3, 4]])))
    five = [[1, 2], [3, 4], [5, 6], [7, 8], [9, 10]]
    IO.inspect(Enum.to_list(Stream.zip(five)))
    IO.inspect(Enum.to_list(Stream.zip([[1, 2], [3, 4], [5, 6], [7, 8], [9, 10]])))
    IO.inspect(Enum.to_list(Stream.zip([[1, 2, 3], [4]])))
  end
end

Main.main()
