defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def keywords() do
    show(fn ->
      inspect([{:a, 1}, {true, 2}])
    end)
    show(fn ->
      inspect([{true, 1}, {:a, 2}])
    end)
    show(fn ->
      inspect([{nil, 1}])
    end)
    show(fn ->
      inspect([{false, 1}])
    end)
    show(fn ->
      inspect([{nil, 1}, {:a, 2}])
    end)
    show(fn ->
      inspect([{true, [{nil, 1}]}])
    end)
    show(fn ->
      inspect([{:a, [{false, 1}]}])
    end)
    show(fn ->
      inspect([{true, 1}, {false, 2}, {nil, 3}])
    end)
    show(fn ->
      inspect(%{k: [{true, 1}]})
    end)
    show(fn ->
      inspect({[{nil, 1}]})
    end)
    show(fn ->
      inspect([{:a, 1}, {true, 2}, {nil, 3}])
    end)
    show(fn ->
      inspect([{true, 1}, {nil, 2}])
    end)
  end

  def keywords_2() do
    show(fn ->
      inspect([{:a, 1}, {String, 2}, {true, 3}])
    end)
    show(fn ->
      inspect([{:a, 1}, {true, 2}, {"s", 3}])
    end)
    show(fn ->
      inspect([{:"a b", 1}, {true, 2}])
    end)
    show(fn ->
      inspect([{:a, [{false, 1}, {:b, 2}]}])
    end)
    show(fn ->
      inspect({:ok, [{:a, 1}, {true, 2}]})
    end)
    show(fn ->
      inspect(%{k: [{true, 1}, {:a, 2}]})
    end)
    show(fn ->
      inspect([[{:a, 1}, {true, 2}]])
    end)
    show(fn ->
      l = [{:a, 1}, {true, 2}]
      inspect(Enum.take(l, 1))
    end)
    show(fn ->
      l = [{:a, 1}, {true, 2}]
      inspect(Enum.take(l, 0))
    end)
    show(fn ->
      inspect([{:a, "x"}, {false, "y"}])
    end)
  end

  def functions() do
    show(fn ->
      m = %{a: fn x -> x + 1 end}
      inspect(m[:b])
    end)
    show(fn ->
      m = %{a: fn x -> x + 1 end}
      inspect(m[:a].(1))
    end)
    show(fn ->
      m = %{a: fn x -> x + 1 end}
      inspect(m[:b].(1))
    end)
    show(fn ->
      m = %{a: &String.upcase/1}
      inspect(m[:a].("x"))
    end)
    show(fn ->
      m = %{a: fn -> 1 end}
      inspect(is_nil(m[:b]))
    end)
    show(fn ->
      m = %{a: fn -> 1 end}
      inspect(m[:a].())
    end)
    show(fn ->
      m = %{a: fn -> 1 end}
      inspect((m[:b] || fn -> 5 end).())
    end)
    show(fn ->
      m = %{a: fn x -> x end}
      inspect(Enum.map([1, 2], m[:a]))
    end)
    show(fn ->
      m = %{a: fn x -> x end}
      inspect(case m[:b] do nil -> 0; f -> f.(3) end)
    end)
    show(fn ->
      m = %{a: fn x -> x end}
      inspect(case m[:a] do nil -> 0; f -> f.(3) end)
    end)
    show(fn ->
      m = %{a: fn x -> x end}
      inspect(is_function(m[:b]))
    end)
    show(fn ->
      k = [f: fn x -> x * 2 end]
      inspect(k[:f].(2))
    end)
  end

  def functions_2() do
    show(fn ->
      m = %{a: fn x -> x > 0 end}
      inspect(Enum.filter([1], m[:a]))
    end)
    show(fn ->
      fs = [fn x -> x + 1 end]
      inspect(Enum.map([1], List.first(fs)))
    end)
  end

  def defaults() do
    show(fn ->
      l = [1, 2]
      inspect(Map.get(%{a: 1}, :b, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [:a, :b]
      inspect(Map.take(%{a: 1}, [Enum.at(l, 5)]))
    end)
    show(fn ->
      l = [:a, :b]
      inspect(Map.drop(%{a: 1}, [Enum.at(l, 5)]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.get(%{a: 1}, :a, Enum.at(l, 5)))
    end)
    show(fn ->
      v = 3
      inspect(with x when x > 2 <- v, do: x * 2)
    end)
    show(fn ->
      v = 1
      inspect(with x when x > 2 <- v do x * 2 else _ -> 0 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first([7], Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, Enum.at(l, 5), fn x -> x > 1 end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, IO.inspect(Enum.at(l, 5)), fn x -> IO.inspect(x) > 1 end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.get(%{a: 1}, :b, Enum.at(l, 5)) || 9)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.get(%{a: 1}, :b, Enum.at(l, 5)) + 1)
    end)
    show(fn ->
      l = ["a", "b"]
      inspect(Map.take(%{"a" => 1}, [Enum.at(l, 0), Enum.at(l, 5)]))
    end)
  end

  def defaults_2() do
    show(fn ->
      l = ["a", "b"]
      inspect(Map.drop(%{"a" => 1, "b" => 2}, [Enum.at(l, 0), Enum.at(l, 5)]))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Map.take(%{1 => 1}, [Enum.at(l, 0), Enum.at(l, 5)]))
    end)
    show(fn ->
      l = [:a, :b]
      inspect(Map.take(%{nil: 1, a: 2}, [Enum.at(l, 5)]))
    end)
    show(fn ->
      l = [:a, :b]
      inspect(Map.drop(%{nil: 1, a: 2}, [Enum.at(l, 5)]))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.get(%{"a" => "x"}, "b", List.first(l)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Map.get(%{"a" => "x"}, "b", Enum.at(l, 4)) |> is_nil())
    end)
  end

  def withs() do
    show(fn ->
      v = 3
      inspect(with x when x > 2 <- v do x * 2 end)
    end)
    show(fn ->
      v = 1
      inspect(with x when x > 2 <- v do x * 2 end)
    end)
    show(fn ->
      v = 1
      inspect(with x when x > 2 <- v do x * 2 else _ -> 0 end)
    end)
    show(fn ->
      v = 3
      inspect(with x when x > 2 <- v, y when y > 3 <- x + 1 do x + y end)
    end)
    show(fn ->
      v = 3
      inspect(with x when x > 2 <- v, y when y > 9 <- x + 1 do x + y end)
    end)
    show(fn ->
      v = 3
      inspect(with x when x > 2 <- v, y when y > 9 <- x + 1 do x + y else n -> n * 100 end)
    end)
    show(fn ->
      v = {:ok, 3}
      inspect(with {:ok, x} when x > 2 <- v do {:ok, x + 1} end)
    end)
    show(fn ->
      v = {:ok, 1}
      inspect(with {:ok, x} when x > 2 <- v do {:ok, x + 1} end)
    end)
    show(fn ->
      v = "ab"
      inspect(with s when byte_size(s) > 1 <- v do String.upcase(s) end)
    end)
    show(fn ->
      v = "a"
      inspect(with s when byte_size(s) > 1 <- v do String.upcase(s) end)
    end)
    show(fn ->
      v = 3
      inspect(with x when is_integer(x) <- v do IO.inspect(x); x + 1 end)
    end)
    show(fn ->
      v = 5
      inspect(with x when x > 2 <- v do with y when y > 4 <- x do y * 3 end end)
    end)
  end

  def main() do
    keywords()
    keywords_2()
    functions()
    functions_2()
    defaults()
    defaults_2()
    withs()
  end
end

Main.main()
