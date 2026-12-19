defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def int_comparison_at() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) > 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) < 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) >= 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) <= 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 > Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 < Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) > Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) > 2.5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) < 2.5)
    end)
    :ok
  end

  def int_equality_at() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) == 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) != 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) === 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) !== 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 == Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) == nil)
    end)
    show(fn ->
      l = [1, 2]
      inspect(nil == Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) != nil)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) == Enum.at(l, 5))
    end)
    :ok
  end

  def int_boolean_at() do
    show(fn ->
      l = [1, 2]
      inspect(if Enum.at(l, 5) do 1 else 2 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(unless Enum.at(l, 5) do 1 else 2 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) || 5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) && 5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(!Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) and true)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) or true)
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_nil(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_integer(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_atom(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_number(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(cond do Enum.at(l, 5) -> 1
        true -> 2 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(if is_nil(Enum.at(l, 5)) do 0 else Enum.at(l, 5) + 1 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(if Enum.at(l, 5) != nil do Enum.at(l, 5) + 1 else 0 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(if Enum.at(l, 5) do Enum.at(l, 5) + 1 else 0 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect((Enum.at(l, 5) || 5) + 1)
    end)
    :ok
  end

  def int_comparison_idx() do
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] > 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] < 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] >= 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] <= 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(2 > m["b"])
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(2 < m["b"])
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] > m["b"])
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] > 2.5)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] < 2.5)
    end)
    :ok
  end

  def int_equality_idx() do
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] == 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] != 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] === 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] !== 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(2 == m["b"])
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] == nil)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(nil == m["b"])
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] != nil)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] == m["b"])
    end)
    :ok
  end

  def int_boolean_idx() do
    show(fn ->
      m = %{"a" => 1}
      inspect(if m["b"] do 1 else 2 end)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] && 5)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] and true)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(is_nil(m["b"]))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(is_number(m["b"]))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(if m["b"] != nil do m["b"] + 1 else 0 end)
    end)
    :ok
  end

  def int_comparison_get() do
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") > 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") < 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") >= 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") <= 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(2 > Map.get(m, "b"))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(2 < Map.get(m, "b"))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") > Map.get(m, "b"))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") > 2.5)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") < 2.5)
    end)
    :ok
  end

  def int_equality_get() do
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") == 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") != 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") === 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") !== 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(2 == Map.get(m, "b"))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") == nil)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(nil == Map.get(m, "b"))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") != nil)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") == Map.get(m, "b"))
    end)
    :ok
  end

  def int_boolean_get() do
    show(fn ->
      m = %{"a" => 1}
      inspect(if Map.get(m, "b") do 1 else 2 end)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") && 5)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") and true)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(is_nil(Map.get(m, "b")))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(is_number(Map.get(m, "b")))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(if Map.get(m, "b") != nil do Map.get(m, "b") + 1 else 0 end)
    end)
    :ok
  end

  def int_comparison_kw() do
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] > 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] < 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] >= 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] <= 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(2 > kw[:b])
    end)
    show(fn ->
      kw = [a: 1]
      inspect(2 < kw[:b])
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] > kw[:b])
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] > 2.5)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] < 2.5)
    end)
    :ok
  end

  def int_equality_kw() do
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] == 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] != 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] === 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] !== 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(2 == kw[:b])
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] == nil)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(nil == kw[:b])
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] != nil)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] == kw[:b])
    end)
    :ok
  end

  def int_boolean_kw() do
    show(fn ->
      kw = [a: 1]
      inspect(if kw[:b] do 1 else 2 end)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] && 5)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] and true)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(is_nil(kw[:b]))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(is_number(kw[:b]))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(if kw[:b] != nil do kw[:b] + 1 else 0 end)
    end)
    :ok
  end

  def int_comparison_kwget() do
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) > 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) < 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) >= 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) <= 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(2 > Keyword.get(kw, :b))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(2 < Keyword.get(kw, :b))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) > Keyword.get(kw, :b))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) > 2.5)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) < 2.5)
    end)
    :ok
  end

  def int_equality_kwget() do
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) == 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) != 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) === 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) !== 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(2 == Keyword.get(kw, :b))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) == nil)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(nil == Keyword.get(kw, :b))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) != nil)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) == Keyword.get(kw, :b))
    end)
    :ok
  end

  def int_boolean_kwget() do
    show(fn ->
      kw = [a: 1]
      inspect(if Keyword.get(kw, :b) do 1 else 2 end)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) && 5)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) and true)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(is_nil(Keyword.get(kw, :b)))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(is_number(Keyword.get(kw, :b)))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(if Keyword.get(kw, :b) != nil do Keyword.get(kw, :b) + 1 else 0 end)
    end)
    :ok
  end

  def int_comparison_find() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) > 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) < 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) >= 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) <= 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 > Enum.find(l, fn x -> x > 5 end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 < Enum.find(l, fn x -> x > 5 end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) > Enum.find(l, fn x -> x > 5 end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) > 2.5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) < 2.5)
    end)
    :ok
  end

  def int_equality_find() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) == 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) != 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) === 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) !== 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 == Enum.find(l, fn x -> x > 5 end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) == nil)
    end)
    show(fn ->
      l = [1, 2]
      inspect(nil == Enum.find(l, fn x -> x > 5 end))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) != nil)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) == Enum.find(l, fn x -> x > 5 end))
    end)
    :ok
  end

  def int_boolean_find() do
    show(fn ->
      l = [1, 2]
      inspect(if Enum.find(l, fn x -> x > 5 end) do 1 else 2 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) && 5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) and true)
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_nil(Enum.find(l, fn x -> x > 5 end)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_number(Enum.find(l, fn x -> x > 5 end)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(if Enum.find(l, fn x -> x > 5 end) != nil do Enum.find(l, fn x -> x > 5 end) + 1 else 0 end)
    end)
    :ok
  end

  def int_comparison_first() do
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) > 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) < 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) >= 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) <= 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 > List.first(Enum.drop(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 < List.first(Enum.drop(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) > List.first(Enum.drop(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) > 2.5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) < 2.5)
    end)
    :ok
  end

  def int_equality_first() do
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) == 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) != 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) === 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) !== 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 == List.first(Enum.drop(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) == nil)
    end)
    show(fn ->
      l = [1, 2]
      inspect(nil == List.first(Enum.drop(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) != nil)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) == List.first(Enum.drop(l, 5)))
    end)
    :ok
  end

  def int_boolean_first() do
    show(fn ->
      l = [1, 2]
      inspect(if List.first(Enum.drop(l, 5)) do 1 else 2 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) && 5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) and true)
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_nil(List.first(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_number(List.first(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = [1, 2]
      inspect(if List.first(Enum.drop(l, 5)) != nil do List.first(Enum.drop(l, 5)) + 1 else 0 end)
    end)
    :ok
  end

  def int_comparison_var() do
    show(fn ->
      x = nil
      inspect(x > x)
    end)
    :ok
  end

  def int_equality_var() do
    show(fn ->
      x = nil
      inspect(x == 2)
    end)
    show(fn ->
      x = nil
      inspect(x != 2)
    end)
    show(fn ->
      x = nil
      inspect(x === 2)
    end)
    show(fn ->
      x = nil
      inspect(x !== 2)
    end)
    show(fn ->
      x = nil
      inspect(2 == x)
    end)
    show(fn ->
      x = nil
      inspect(x == nil)
    end)
    show(fn ->
      x = nil
      inspect(nil == x)
    end)
    show(fn ->
      x = nil
      inspect(x != nil)
    end)
    show(fn ->
      x = nil
      inspect(x == x)
    end)
    :ok
  end

  def int_boolean_var() do
    show(fn ->
      x = nil
      inspect(if x do 1 else 2 end)
    end)
    show(fn ->
      x = nil
      inspect(x && 5)
    end)
    show(fn ->
      x = nil
      inspect(x and true)
    end)
    show(fn ->
      x = nil
      inspect(is_nil(x))
    end)
    show(fn ->
      x = nil
      inspect(is_number(x))
    end)
    :ok
  end

  def int_comparison_lit() do
    show(fn ->
      inspect(nil > nil)
    end)
    :ok
  end

  def int_equality_lit() do
    show(fn ->
      inspect(nil == 2)
    end)
    show(fn ->
      inspect(nil != 2)
    end)
    show(fn ->
      inspect(nil === 2)
    end)
    show(fn ->
      inspect(nil !== 2)
    end)
    show(fn ->
      inspect(2 == nil)
    end)
    show(fn ->
      inspect(nil == nil)
    end)
    show(fn ->
      inspect(nil != nil)
    end)
    :ok
  end

  def int_boolean_lit() do
    show(fn ->
      inspect(if nil do 1 else 2 end)
    end)
    show(fn ->
      inspect(nil && 5)
    end)
    show(fn ->
      inspect(nil and true)
    end)
    show(fn ->
      inspect(is_nil(nil))
    end)
    show(fn ->
      inspect(is_number(nil))
    end)
    :ok
  end

  def str_comparison_at() do
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) > "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) < "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) >= "a")
    end)
    show(fn ->
      l = ["a"]
      inspect("a" < Enum.at(l, 3))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) == "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) != "a")
    end)
    show(fn ->
      l = ["a"]
      inspect("a" == Enum.at(l, 3))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) == nil)
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) === nil)
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) == "")
    end)
    :ok
  end

  def str_boolean_at() do
    show(fn ->
      l = ["a"]
      inspect(if Enum.at(l, 3) do 1 else 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) || "d")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) && "d")
    end)
    show(fn ->
      l = ["a"]
      inspect(!Enum.at(l, 3))
    end)
    show(fn ->
      l = ["a"]
      inspect(is_nil(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(is_binary(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect((Enum.at(l, 3) || "d") <> "x")
    end)
    show(fn ->
      l = ["a"]
      inspect(if Enum.at(l, 3) do Enum.at(l, 3) <> "x" else "none" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(if Enum.at(l, 3) == nil do "none" else Enum.at(l, 3) <> "x" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(not is_nil(Enum.at(l, 3)))
    end)
    :ok
  end

  def str_comparison_idx() do
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] > "a")
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] >= "a")
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] == "a")
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect("a" == m["b"])
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] === nil)
    end)
    :ok
  end

  def str_boolean_idx() do
    show(fn ->
      m = %{"a" => "x"}
      inspect(if m["b"] do 1 else 2 end)
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] || "d")
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] && "d")
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(!m["b"])
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(is_nil(m["b"]))
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(is_binary(m["b"]))
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect((m["b"] || "d") <> "x")
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(if m["b"] do m["b"] <> "x" else "none" end)
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(if m["b"] == nil do "none" else m["b"] <> "x" end)
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(not is_nil(m["b"]))
    end)
    :ok
  end

  def str_comparison_find() do
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) > "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) >= "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) == "a")
    end)
    show(fn ->
      l = ["a"]
      inspect("a" == Enum.find(l, fn x -> x == "z" end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) === nil)
    end)
    :ok
  end

  def str_boolean_find() do
    show(fn ->
      l = ["a"]
      inspect(if Enum.find(l, fn x -> x == "z" end) do 1 else 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) || "d")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) && "d")
    end)
    show(fn ->
      l = ["a"]
      inspect(!Enum.find(l, fn x -> x == "z" end))
    end)
    show(fn ->
      l = ["a"]
      inspect(is_nil(Enum.find(l, fn x -> x == "z" end)))
    end)
    show(fn ->
      l = ["a"]
      inspect(is_binary(Enum.find(l, fn x -> x == "z" end)))
    end)
    show(fn ->
      l = ["a"]
      inspect((Enum.find(l, fn x -> x == "z" end) || "d") <> "x")
    end)
    show(fn ->
      l = ["a"]
      inspect(if Enum.find(l, fn x -> x == "z" end) do Enum.find(l, fn x -> x == "z" end) <> "x" else "none" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(if Enum.find(l, fn x -> x == "z" end) == nil do "none" else Enum.find(l, fn x -> x == "z" end) <> "x" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(not is_nil(Enum.find(l, fn x -> x == "z" end)))
    end)
    :ok
  end

  def str_comparison_last() do
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) > "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) >= "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) == "a")
    end)
    show(fn ->
      l = ["a"]
      inspect("a" == List.last(Enum.drop(l, 5)))
    end)
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) === nil)
    end)
    :ok
  end

  def str_boolean_last() do
    show(fn ->
      l = ["a"]
      inspect(if List.last(Enum.drop(l, 5)) do 1 else 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) || "d")
    end)
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) && "d")
    end)
    show(fn ->
      l = ["a"]
      inspect(!List.last(Enum.drop(l, 5)))
    end)
    show(fn ->
      l = ["a"]
      inspect(is_nil(List.last(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = ["a"]
      inspect(is_binary(List.last(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = ["a"]
      inspect((List.last(Enum.drop(l, 5)) || "d") <> "x")
    end)
    show(fn ->
      l = ["a"]
      inspect(if List.last(Enum.drop(l, 5)) do List.last(Enum.drop(l, 5)) <> "x" else "none" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(if List.last(Enum.drop(l, 5)) == nil do "none" else List.last(Enum.drop(l, 5)) <> "x" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(not is_nil(List.last(Enum.drop(l, 5))))
    end)
    :ok
  end

  def bool_boolean_at_1() do
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) and true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) or true)
    end)
    show(fn ->
      l = [true]
      inspect(true and Enum.at(l, 3))
    end)
    show(fn ->
      l = [true]
      inspect(false or Enum.at(l, 3))
    end)
    show(fn ->
      l = [true]
      inspect(false and Enum.at(l, 3))
    end)
    show(fn ->
      l = [true]
      inspect(true or Enum.at(l, 3))
    end)
    show(fn ->
      l = [true]
      inspect(!Enum.at(l, 3))
    end)
    show(fn ->
      l = [true]
      inspect(if Enum.at(l, 3) do 1 else 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(unless Enum.at(l, 3) do 1 else 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) == true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) == false)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) != true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) == nil)
    end)
    show(fn ->
      l = [true]
      inspect(is_boolean(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [true]
      inspect(is_nil(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [true]
      inspect(to_string(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [true]
      inspect("#{Enum.at(l, 3)}")
    end)
    show(fn ->
      l = [true]
      inspect(inspect(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [true]
      inspect(cond do Enum.at(l, 3) -> 1
        true -> 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 3) do true -> 1
        false -> 2
        nil -> 3 end)
    end)
    :ok
  end

  def bool_boolean_at_2() do
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 3) do true -> 1
        false -> 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 3) do true -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = [true]
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = [true]
      inspect({Enum.at(l, 3), 1})
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) in [true, false])
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) > true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.filter([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.find([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.all?([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.reject([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.count([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.take_while([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = [true]
      inspect(if Enum.at(l, 3) == true do 1 else 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(if not is_nil(Enum.at(l, 3)) and Enum.at(l, 3) do 1 else 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) and Enum.at(l, 3))
    end)
    show(fn ->
      l = [true]
      x = if Enum.at(l, 3), do: 1
      inspect(x)
    end)
    show(fn ->
      l = [true]
      inspect((Enum.at(l, 3) || false) and true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 3) === true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.join([Enum.at(l, 3), true], ","))
    end)
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 3) do x when x -> 1
        _ -> 2 end)
    end)
    :ok
  end

  def bool_boolean_at_3() do
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 3) do x when x == true -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = [true]
      true = Enum.at(l, 3)
      inspect(:matched)
    end)
    show(fn ->
      l = [true]
      while = Enum.at(l, 3)
      inspect(if while, do: 1, else: 2)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.split_with([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.drop_while([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.any?([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    :ok
  end

  def bool_boolean_idx() do
    show(fn ->
      m = %{"a" => true}
      inspect(m["b"] and true)
    end)
    show(fn ->
      m = %{"a" => true}
      inspect(if m["b"] do 1 else 2 end)
    end)
    show(fn ->
      m = %{"a" => true}
      inspect(inspect(m["b"]))
    end)
    show(fn ->
      m = %{"a" => true}
      inspect(m["b"] > true)
    end)
    show(fn ->
      m = %{"a" => true}
      inspect(if not is_nil(m["b"]) and m["b"] do 1 else 2 end)
    end)
    :ok
  end

  def int_comparison_present() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) > 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) < 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) >= 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) <= 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 > Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 < Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) > Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) > 2.5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) < 2.5)
    end)
    :ok
  end

  def int_equality_present() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) == 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) != 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) === 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) !== 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 == Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) == nil)
    end)
    show(fn ->
      l = [1, 2]
      inspect(nil == Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) != nil)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) == Enum.at(l, 0))
    end)
    :ok
  end

  def int_boolean_present() do
    show(fn ->
      l = [1, 2]
      inspect(if Enum.at(l, 0) do 1 else 2 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(unless Enum.at(l, 0) do 1 else 2 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) || 5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) && 5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(!Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) and true)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) or true)
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_nil(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_integer(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_atom(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(is_number(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(cond do Enum.at(l, 0) -> 1
        true -> 2 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(if is_nil(Enum.at(l, 0)) do 0 else Enum.at(l, 0) + 1 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(if Enum.at(l, 0) != nil do Enum.at(l, 0) + 1 else 0 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect(if Enum.at(l, 0) do Enum.at(l, 0) + 1 else 0 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect((Enum.at(l, 0) || 5) + 1)
    end)
    :ok
  end

  def str_comparison_present() do
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) > "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) < "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) >= "a")
    end)
    show(fn ->
      l = ["a"]
      inspect("a" < Enum.at(l, 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) == "a")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) != "a")
    end)
    show(fn ->
      l = ["a"]
      inspect("a" == Enum.at(l, 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) == nil)
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) === nil)
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) == "")
    end)
    :ok
  end

  def str_boolean_present() do
    show(fn ->
      l = ["a"]
      inspect(if Enum.at(l, 0) do 1 else 2 end)
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) || "d")
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) && "d")
    end)
    show(fn ->
      l = ["a"]
      inspect(!Enum.at(l, 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(is_nil(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(is_binary(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect((Enum.at(l, 0) || "d") <> "x")
    end)
    show(fn ->
      l = ["a"]
      inspect(if Enum.at(l, 0) do Enum.at(l, 0) <> "x" else "none" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(if Enum.at(l, 0) == nil do "none" else Enum.at(l, 0) <> "x" end)
    end)
    show(fn ->
      l = ["a"]
      inspect(not is_nil(Enum.at(l, 0)))
    end)
    :ok
  end

  def bool_boolean_present_1() do
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) and true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) or true)
    end)
    show(fn ->
      l = [true]
      inspect(true and Enum.at(l, 0))
    end)
    show(fn ->
      l = [true]
      inspect(false or Enum.at(l, 0))
    end)
    show(fn ->
      l = [true]
      inspect(false and Enum.at(l, 0))
    end)
    show(fn ->
      l = [true]
      inspect(true or Enum.at(l, 0))
    end)
    show(fn ->
      l = [true]
      inspect(!Enum.at(l, 0))
    end)
    show(fn ->
      l = [true]
      inspect(if Enum.at(l, 0) do 1 else 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(unless Enum.at(l, 0) do 1 else 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) == true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) == false)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) != true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) == nil)
    end)
    show(fn ->
      l = [true]
      inspect(is_boolean(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [true]
      inspect(is_nil(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [true]
      inspect(to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [true]
      inspect("#{Enum.at(l, 0)}")
    end)
    show(fn ->
      l = [true]
      inspect(inspect(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [true]
      inspect(cond do Enum.at(l, 0) -> 1
        true -> 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 0) do true -> 1
        false -> 2
        nil -> 3 end)
    end)
    :ok
  end

  def bool_boolean_present_2() do
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 0) do true -> 1
        false -> 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 0) do true -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = [true]
      inspect([Enum.at(l, 0)])
    end)
    show(fn ->
      l = [true]
      inspect({Enum.at(l, 0), 1})
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) in [true, false])
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) > true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.filter([1, 2], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.find([1, 2], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.all?([1, 2], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.reject([1, 2], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.count([1, 2], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.take_while([1, 2], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = [true]
      inspect(if Enum.at(l, 0) == true do 1 else 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(if not is_nil(Enum.at(l, 0)) and Enum.at(l, 0) do 1 else 2 end)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) and Enum.at(l, 0))
    end)
    show(fn ->
      l = [true]
      x = if Enum.at(l, 0), do: 1
      inspect(x)
    end)
    show(fn ->
      l = [true]
      inspect((Enum.at(l, 0) || false) and true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) === true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.join([Enum.at(l, 0), true], ","))
    end)
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 0) do x when x -> 1
        _ -> 2 end)
    end)
    :ok
  end

  def bool_boolean_present_3() do
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 0) do x when x == true -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = [true]
      true = Enum.at(l, 0)
      inspect(:matched)
    end)
    show(fn ->
      l = [true]
      while = Enum.at(l, 0)
      inspect(if while, do: 1, else: 2)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.split_with([1, 2], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.drop_while([1, 2], fn _ -> Enum.at(l, 0) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.any?([1, 2], fn _ -> Enum.at(l, 0) end))
    end)
    :ok
  end

  def main() do
    int_comparison_at()
    int_equality_at()
    int_boolean_at()
    int_comparison_idx()
    int_equality_idx()
    int_boolean_idx()
    int_comparison_get()
    int_equality_get()
    int_boolean_get()
    int_comparison_kw()
    int_equality_kw()
    int_boolean_kw()
    int_comparison_kwget()
    int_equality_kwget()
    int_boolean_kwget()
    int_comparison_find()
    int_equality_find()
    int_boolean_find()
    int_comparison_first()
    int_equality_first()
    int_boolean_first()
    int_comparison_var()
    int_equality_var()
    int_boolean_var()
    int_comparison_lit()
    int_equality_lit()
    int_boolean_lit()
    str_comparison_at()
    str_boolean_at()
    str_comparison_idx()
    str_boolean_idx()
    str_comparison_find()
    str_boolean_find()
    str_comparison_last()
    str_boolean_last()
    bool_boolean_at_1()
    bool_boolean_at_2()
    bool_boolean_at_3()
    bool_boolean_idx()
    int_comparison_present()
    int_equality_present()
    int_boolean_present()
    str_comparison_present()
    str_boolean_present()
    bool_boolean_present_1()
    bool_boolean_present_2()
    bool_boolean_present_3()
  end
end

Main.main()
