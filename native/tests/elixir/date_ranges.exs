defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def made() do
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03]))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-10], 3))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-10], ~D[2024-01-01], -3))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03], 0))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-03], ~D[2024-01-01]))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03]) |> Enum.count())
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03]) |> Enum.to_list())
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03]) |> Enum.map(fn d -> d.day end))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03]) |> Enum.member?(~D[2024-01-02]))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03]) |> Enum.reverse())
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-10]) |> Enum.slice(2, 3))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-10]) |> Enum.at(4))
    end)
  end

  def made_2() do
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-10]) |> Enum.take(2))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-03], ~D[2024-01-01], 1) |> Enum.to_list())
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03]).first)
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03]).last)
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-03]).step)
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-05]) |> Stream.map(fn d -> d.day end) |> Enum.to_list())
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-05]) |> Enum.reduce(0, fn d, a -> a + d.day end))
    end)
    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-05]) |> Enum.empty?())
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-10], 3)
      inspect({r.first, r.last, r.step})
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-10], 3)
      inspect(Enum.to_list(r))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-10], ~D[2024-01-01], -3)
      inspect(Enum.to_list(r))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-10], ~D[2024-01-01], -3)
      inspect(Enum.count(r))
    end)
  end

  def made_3() do
    show(fn ->
      r = Date.range(~D[2024-01-10], ~D[2024-01-01])
      inspect(Enum.count(r))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-10])
      inspect(Enum.at(r, -1))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-10])
      inspect(Enum.at(r, 20))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-10])
      inspect(Enum.slice(r, 8, 5))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-10])
      inspect(Enum.filter(r, fn d -> rem(d.day, 5) == 0 end))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-10])
      inspect(Enum.map(r, &Date.to_string/1) |> Enum.take(2))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.each(r, fn d -> IO.inspect(d) end))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.with_index(r) |> Enum.at(1))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.zip(r, [1, 2, 3]) |> hd())
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.map_join(r, " ", fn d -> d.day end))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.reduce(r, [], fn d, a -> [d.day | a] end))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.find(r, fn d -> d.day == 2 end))
    end)
  end

  def made_4() do
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.count(r, fn d -> d.day > 1 end))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect([r, r])
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect({:ok, r})
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(%{r: r})
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(inspect(r))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(r.__struct__)
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.chunk_every(r, 2))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.drop(r, 1))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.sum(Enum.map(r, fn d -> d.day end)))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.flat_map(r, fn d -> [d.day, d.month] end))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.group_by(r, fn d -> rem(d.day, 2) end) |> Map.keys())
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.min_max_by(r, fn d -> d.day end))
    end)
  end

  def made_5() do
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.split(r, 1))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.take_every(r, 2))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.map_reduce(r, 0, fn d, a -> {d.day, a + 1} end))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.intersperse(r, ~D[2000-01-01]) |> length())
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(for d <- r, x <- [1, 2], do: d.day * x)
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(for d <- r, into: %{}, do: {d.day, d})
    end)
  end

  def main() do
    made()
    made_2()
    made_3()
    made_4()
    made_5()
  end
end

Main.main()
