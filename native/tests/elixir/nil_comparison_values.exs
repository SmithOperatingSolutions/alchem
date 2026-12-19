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
      inspect(Enum.at(l, 3) == nil)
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
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = [true]
      inspect({Enum.at(l, 3), 1})
    end)
    show(fn ->
      l = [true]
      inspect(Enum.filter([1, 2], fn _ -> Enum.at(l, 3) end))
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
      inspect(Enum.join([Enum.at(l, 3), true], ","))
    end)
    show(fn ->
      l = [true]
      true = Enum.at(l, 3)
      inspect(:matched)
    end)
    :ok
  end

  def bool_boolean_at_2() do
    show(fn ->
      l = [true]
      inspect(Enum.split_with([1, 2], fn _ -> Enum.at(l, 3) end))
    end)
    show(fn ->
      l = [true]
      inspect(Enum.drop_while([1, 2], fn _ -> Enum.at(l, 3) end))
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

  def bool_boolean_present() do
    show(fn ->
      l = [true]
      inspect(Enum.at(l, 0) == false)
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
    int_equality_present()
    bool_boolean_present()
  end
end

Main.main()
