defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def str_collection_at() do
    show(fn ->
      l = ["a"]
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = ["a"]
      inspect([Enum.at(l, 3), "a"])
    end)
    show(fn ->
      l = ["a"]
      inspect({Enum.at(l, 3), "a"})
    end)
    show(fn ->
      l = ["a"]
      inspect(%{"k" => Enum.at(l, 3)})
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.uniq([Enum.at(l, 3), Enum.at(l, 3)]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.filter([Enum.at(l, 3), "a"], fn x -> x end))
    end)
    :ok
  end

  def str_match_at() do
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do x when is_binary(x) -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      "a" = Enum.at(l, 3)
      inspect(:matched)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do "" -> 0
        nil -> -1
        _ -> 1 end)
    end)
    show(fn ->
      l = ["a"]
      {x, y} = {Enum.at(l, 3), "b"}
      inspect(x <> y)
    end)
    show(fn ->
      l = ["a"]
      inspect(cond do Enum.at(l, 3) == "a" -> 1
        Enum.at(l, 3) == nil -> 0
        true -> 2 end)
    end)
    :ok
  end

  def str_match_idx() do
    show(fn ->
      m = %{"a" => "x"}
      inspect(cond do m["b"] == "a" -> 1
        m["b"] == nil -> 0
        true -> 2 end)
    end)
    :ok
  end

  def str_match_find() do
    show(fn ->
      l = ["a"]
      inspect(cond do Enum.find(l, fn x -> x == "z" end) == "a" -> 1
        Enum.find(l, fn x -> x == "z" end) == nil -> 0
        true -> 2 end)
    end)
    :ok
  end

  def str_collection_present() do
    show(fn ->
      l = ["a"]
      inspect(Enum.uniq([Enum.at(l, 0), Enum.at(l, 0)]))
    end)
    :ok
  end

  def main() do
    str_collection_at()
    str_match_at()
    str_match_idx()
    str_match_find()
    str_collection_present()
  end
end

Main.main()
