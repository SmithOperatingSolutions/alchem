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
      inspect(Enum.at(l, 3) in ["a", "b"])
    end)
    show(fn ->
      l = ["a"]
      inspect([Enum.at(l, 3) | ["a"]])
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.count([Enum.at(l, 3), "a"]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.uniq([Enum.at(l, 3), Enum.at(l, 3)]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.filter([Enum.at(l, 3), "a"], fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map([Enum.at(l, 3), "a"], fn x -> String.upcase(x) end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map([Enum.at(l, 3), "a"], fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.into([{"k", Enum.at(l, 3)}], %{}))
    end)
    show(fn ->
      l = ["a"]
      inspect(for x <- [Enum.at(l, 3), "a"], x != nil, do: x)
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.reject([Enum.at(l, 3), "a"], &is_nil/1))
    end)
    show(fn ->
      l = ["a"]
      inspect(List.first([Enum.at(l, 3), "a"]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.get(%{"a" => "x"}, "z", Enum.at(l, 3)))
    end)
    :ok
  end

  def str_match_at() do
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do nil -> "none"
        x -> x <> "!" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do x when is_binary(x) -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do x when byte_size(x) > 0 -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      "a" = Enum.at(l, 3)
      inspect(:matched)
    end)
    show(fn ->
      l = ["a"]
      y = Enum.at(l, 3)
      inspect(y <> "!")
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
      inspect(case Enum.at(l, 3) do x when x == "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 3) do x when x != nil -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(cond do Enum.at(l, 3) == "a" -> 1
        Enum.at(l, 3) == nil -> 0
        true -> 2 end)
    end)
    :ok
  end

  def str_call_at() do
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) |> String.upcase())
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) |> String.upcase() |> String.length())
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) |> to_string())
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) |> Kernel.<>("b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) |> String.split(",") |> length())
    end)
    show(fn ->
      l = ["a"]
      f = fn x -> x <> "!" end
      inspect(f.(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      f = fn x -> x end
      inspect(f.(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(then(Enum.at(l, 3), fn x -> x <> "!" end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map(["x"], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map(["x"], fn y -> y <> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.upcase(Enum.at(l, 3)) <> String.downcase(Enum.at(l, 3)))
    end)
    :ok
  end

  def str_collection_idx() do
    show(fn ->
      m = %{"a" => "x"}
      inspect([m["b"]])
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] in ["a", "b"])
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(Enum.uniq([m["b"], m["b"]]))
    end)
    :ok
  end

  def str_match_idx() do
    show(fn ->
      m = %{"a" => "x"}
      inspect(case m["b"] do "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(case m["b"] do nil -> "none"
        x -> x <> "!" end)
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(case m["b"] do x when byte_size(x) > 0 -> x
        _ -> "no" end)
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(case m["b"] do "" -> 0
        nil -> -1
        _ -> 1 end)
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(case m["b"] do x when x == "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(cond do m["b"] == "a" -> 1
        m["b"] == nil -> 0
        true -> 2 end)
    end)
    :ok
  end

  def str_call_idx() do
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] |> String.upcase())
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] |> to_string())
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] |> String.split(",") |> length())
    end)
    show(fn ->
      m = %{"a" => "x"}
      f = fn x -> x end
      inspect(f.(m["b"]))
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(Enum.map(["x"], fn y -> y <> m["b"] end))
    end)
    :ok
  end

  def str_collection_find() do
    show(fn ->
      l = ["a"]
      inspect([Enum.find(l, fn x -> x == "z" end)])
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) in ["a", "b"])
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.uniq([Enum.find(l, fn x -> x == "z" end), Enum.find(l, fn x -> x == "z" end)]))
    end)
    :ok
  end

  def str_match_find() do
    show(fn ->
      l = ["a"]
      inspect(case Enum.find(l, fn x -> x == "z" end) do "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.find(l, fn x -> x == "z" end) do nil -> "none"
        x -> x <> "!" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.find(l, fn x -> x == "z" end) do x when byte_size(x) > 0 -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.find(l, fn x -> x == "z" end) do "" -> 0
        nil -> -1
        _ -> 1 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.find(l, fn x -> x == "z" end) do x when x == "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(cond do Enum.find(l, fn x -> x == "z" end) == "a" -> 1
        Enum.find(l, fn x -> x == "z" end) == nil -> 0
        true -> 2 end)
    end)
    :ok
  end

  def str_call_find() do
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) |> String.upcase())
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) |> to_string())
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) |> String.split(",") |> length())
    end)
    show(fn ->
      l = ["a"]
      f = fn x -> x end
      inspect(f.(Enum.find(l, fn x -> x == "z" end)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map(["x"], fn y -> y <> Enum.find(l, fn x -> x == "z" end) end))
    end)
    :ok
  end

  def str_collection_last() do
    show(fn ->
      l = ["a"]
      inspect([List.last(Enum.drop(l, 5))])
    end)
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) in ["a", "b"])
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.uniq([List.last(Enum.drop(l, 5)), List.last(Enum.drop(l, 5))]))
    end)
    :ok
  end

  def str_match_last() do
    show(fn ->
      l = ["a"]
      inspect(case List.last(Enum.drop(l, 5)) do "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case List.last(Enum.drop(l, 5)) do nil -> "none"
        x -> x <> "!" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case List.last(Enum.drop(l, 5)) do x when byte_size(x) > 0 -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case List.last(Enum.drop(l, 5)) do "" -> 0
        nil -> -1
        _ -> 1 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case List.last(Enum.drop(l, 5)) do x when x == "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(cond do List.last(Enum.drop(l, 5)) == "a" -> 1
        List.last(Enum.drop(l, 5)) == nil -> 0
        true -> 2 end)
    end)
    :ok
  end

  def str_call_last() do
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) |> String.upcase())
    end)
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) |> to_string())
    end)
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) |> String.split(",") |> length())
    end)
    show(fn ->
      l = ["a"]
      f = fn x -> x end
      inspect(f.(List.last(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map(["x"], fn y -> y <> List.last(Enum.drop(l, 5)) end))
    end)
    :ok
  end

  def str_collection_present() do
    show(fn ->
      l = ["a"]
      inspect([Enum.at(l, 0)])
    end)
    show(fn ->
      l = ["a"]
      inspect([Enum.at(l, 0), "a"])
    end)
    show(fn ->
      l = ["a"]
      inspect({Enum.at(l, 0), "a"})
    end)
    show(fn ->
      l = ["a"]
      inspect(%{"k" => Enum.at(l, 0)})
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) in ["a", "b"])
    end)
    show(fn ->
      l = ["a"]
      inspect([Enum.at(l, 0) | ["a"]])
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.count([Enum.at(l, 0), "a"]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.uniq([Enum.at(l, 0), Enum.at(l, 0)]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.filter([Enum.at(l, 0), "a"], fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map([Enum.at(l, 0), "a"], fn x -> String.upcase(x) end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map([Enum.at(l, 0), "a"], fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.into([{"k", Enum.at(l, 0)}], %{}))
    end)
    show(fn ->
      l = ["a"]
      inspect(for x <- [Enum.at(l, 0), "a"], x != nil, do: x)
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.reject([Enum.at(l, 0), "a"], &is_nil/1))
    end)
    show(fn ->
      l = ["a"]
      inspect(List.first([Enum.at(l, 0), "a"]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.get(%{"a" => "x"}, "z", Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.zip([Enum.at(l, 0)], [1]))
    end)
    :ok
  end

  def str_match_present() do
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 0) do "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 0) do nil -> "none"
        x -> x <> "!" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 0) do x when is_binary(x) -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 0) do x when byte_size(x) > 0 -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      "a" = Enum.at(l, 0)
      inspect(:matched)
    end)
    show(fn ->
      l = ["a"]
      y = Enum.at(l, 0)
      inspect(y <> "!")
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 0) do "" -> 0
        nil -> -1
        _ -> 1 end)
    end)
    show(fn ->
      l = ["a"]
      {x, y} = {Enum.at(l, 0), "b"}
      inspect(x <> y)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 0) do x when x == "a" -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(case Enum.at(l, 0) do x when x != nil -> x
        _ -> "no" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(cond do Enum.at(l, 0) == "a" -> 1
        Enum.at(l, 0) == nil -> 0
        true -> 2 end)
    end)
    :ok
  end

  def str_call_present() do
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) |> String.upcase())
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) |> String.upcase() |> String.length())
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) |> to_string())
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) |> Kernel.<>("b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) |> String.split(",") |> length())
    end)
    show(fn ->
      l = ["a"]
      f = fn x -> x <> "!" end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      f = fn x -> x end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(then(Enum.at(l, 0), fn x -> x <> "!" end))
    end)
    show(fn ->
      l = ["a"]
      f = &String.upcase/1
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map(["x"], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map(["x"], fn y -> y <> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.upcase(Enum.at(l, 0)) <> String.downcase(Enum.at(l, 0)))
    end)
    :ok
  end

  def main() do
    str_collection_at()
    str_match_at()
    str_call_at()
    str_collection_idx()
    str_match_idx()
    str_call_idx()
    str_collection_find()
    str_match_find()
    str_call_find()
    str_collection_last()
    str_match_last()
    str_call_last()
    str_collection_present()
    str_match_present()
    str_call_present()
  end
end

Main.main()
