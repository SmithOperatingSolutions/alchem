defmodule Csv do
  def parse(text) do
    [header | rows] = text |> String.trim() |> String.split("\n") |> Enum.map(&String.split(&1, ","))
    Enum.map(rows, fn row -> header |> Enum.zip(row) |> Map.new() end)
  end
  def column(records, name), do: Enum.map(records, &Map.get(&1, name))
  def total(records, name), do: records |> column(name) |> Enum.map(&String.to_integer/1) |> Enum.sum()
end

defmodule SweepCsv do
  def main do
    data = "name,qty,price\npen,3,2\nbook,1,12\n"
    records = Csv.parse(data)
    IO.inspect(length(records))
    IO.inspect(Csv.column(records, "name"))
    IO.inspect(Csv.total(records, "qty"))
    IO.inspect(hd(records)["price"])
  end
end

SweepCsv.main()
