defmodule Csv do
  def rows(text) do
    text
    |> String.split("\n", trim: true)
    |> Enum.map(&String.split(&1, ","))
  end
  def to_maps([header | rows]) do
    keys = Enum.map(header, &String.to_atom/1)
    Enum.map(rows, fn r -> keys |> Enum.zip(r) |> Map.new() end)
  end
end

defmodule Sweep11Csv do
  def main do
    maps = "name,age\nann,30\nbob,25\n" |> Csv.rows() |> Csv.to_maps()
    IO.inspect(Enum.map(maps, & &1.name))
    IO.inspect(maps |> Enum.map(&String.to_integer(&1.age)) |> Enum.sum())
  end
end

Sweep11Csv.main()
