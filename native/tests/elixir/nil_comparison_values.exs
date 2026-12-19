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
      inspect(Enum.at(l, 5) <= 2)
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
      inspect(Enum.at(l, 5) and true)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) or true)
    end)
    show(fn ->
      l = [1, 2]
      inspect(if is_nil(Enum.at(l, 5)) do 0 else Enum.at(l, 5) + 1 end)
    end)
    show(fn ->
      l = [1, 2]
      inspect((Enum.at(l, 5) || 5) + 1)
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
      inspect((Enum.at(l, 3) || "d") <> "x")
    end)
    show(fn ->
      l = ["a"]
      inspect(if Enum.at(l, 3) do Enum.at(l, 3) <> "x" else "none" end)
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
      inspect(false and Enum.at(l, 3))
    end)
    show(fn ->
      l = [true]
      inspect(true or Enum.at(l, 3))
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
      inspect(to_string(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [true]
      inspect(inspect(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 3) do true -> 1
        false -> 2
        nil -> 3 end)
    end)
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
      inspect(Enum.filter([1, 2], fn _ -> Enum.at(l, 3) end))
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
      inspect(Enum.at(l, 3) === true)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.join([Enum.at(l, 3), true], ","))
    end)
    :ok
  end

  def bool_boolean_at_2() do
    show(fn ->
      l = [true]
      inspect(Map.get(%{true => 1}, Enum.at(l, 3)))
    end)
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 3) do x when x -> 1
        _ -> 2 end)
    end)
    show(fn ->
      l = [true]
      true = Enum.at(l, 3)
      inspect(:matched)
    end)
    show(fn ->
      l = [true]
      inspect(Enum.split_with([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    :ok
  end

  def sw_switch_at() do
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:missing] > 2)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:missing] < 2)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:missing] >= 2)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:missing] <= 2)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(2 < kw[:missing])
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:missing] + 1)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:missing] == 3)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:missing] == nil)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:missing] || 0)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(if kw[:missing] do 1 else 2 end)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(to_string(kw[:missing]))
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect("#{kw[:missing]}")
    end)
    :ok
  end

  def swp_switch_at() do
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:size] > 2)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:size] < 2)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:size] >= 2)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:size] <= 2)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(2 < kw[:size])
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:size] + 1)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:size] == 3)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:size] == nil)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(kw[:size] || 0)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(if kw[:size] do 1 else 2 end)
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect(to_string(kw[:size]))
    end)
    show(fn ->
      kw = [name: "x", size: 3]
      inspect("#{kw[:size]}")
    end)
    :ok
  end

  def int_equality_present() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) === 2)
    end)
    :ok
  end

  def str_comparison_present() do
    show(fn ->
      l = ["a"]
      inspect("a" == Enum.at(l, 0))
    end)
    :ok
  end

  def bool_boolean_present() do
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) in [true, false])
    end)
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) === true)
    end)
    show(fn ->
      l = [true]
      inspect(Map.get(%{true => 1}, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [true]
      inspect(case Enum.at(l, 0) do x when x -> 1
        _ -> 2 end)
    end)
    :ok
  end

  def main() do
    int_comparison_at()
    int_boolean_at()
    str_comparison_at()
    str_boolean_at()
    bool_boolean_at_1()
    bool_boolean_at_2()
    sw_switch_at()
    swp_switch_at()
    int_equality_present()
    str_comparison_present()
    bool_boolean_present()
  end
end

Main.main()
