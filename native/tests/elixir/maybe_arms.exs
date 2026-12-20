defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def part1() do
    show(fn ->
      l = [1, 2, 3]
      inspect([(case l do [] -> 1.5; [_, _ | _] -> Enum.at([1.5, 100.0], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect((case l do [] -> 1.5; [_, _ | _] -> Enum.at([1.5, 100.0], 5) end))
    end)
    show(fn ->
      l = [1, 2, 3]
      x = (case l do [] -> 1.5; [_, _ | _] -> Enum.at([1.5, 100.0], 5) end)
      inspect(x)
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(case l do [] -> Enum.sum([1.5]); _ -> Enum.at([1.5, 100.0], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(if l == [] do 1.5 else Enum.at([1.5, 100.0], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(if l == [] do Enum.sum([1.5]) else Enum.at([1.5, 100.0], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(if l != [] do Enum.at([1.5, 100.0], 5) else Enum.sum([1.5]) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(cond do l == [] -> Enum.sum([1.5]); true -> Enum.at([1.5, 100.0], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(try do Enum.sum([1.5]) rescue _ -> Enum.at([1.5, 100.0], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(try do Enum.at([1.5, 100.0], 5) rescue _ -> 2.5 end)])
    end)
    :ok
  end

  def part2() do
    show(fn ->
      l = [1, 2, 3]
      inspect([(try do raise "x" rescue _ -> Enum.at([1.5, 100.0], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(with [_ | _] <- l do Enum.at([1.5, 100.0], 5) else _ -> 2.5 end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(with [_ | _] <- l do 2.5 else _ -> Enum.at([1.5, 100.0], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(with [] <- l do 2.5 else _ -> Enum.at([1.5, 100.0], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect({(case l do [] -> Enum.sum([1.5]); _ -> Enum.at([1.5, 100.0], 5) end), 1})
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect(%{a: (case l do [] -> Enum.sum([1.5]); _ -> Enum.at([1.5, 100.0], 5) end)})
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect(inspect((case l do [] -> Enum.sum([1.5]); _ -> Enum.at([1.5, 100.0], 5) end)))
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(case l do [] -> "a"; _ -> Enum.at(["b"], 5) end)])
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect(Enum.map(l, fn x -> if x == 1 do 1.5 else Enum.at([1.5], 5) end end))
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect([(try do String.to_integer("x") rescue _ -> Enum.at([1], 5) end)])
    end)
    :ok
  end

  def part3() do
    show(fn ->
      l = [1, 2, 3]
      inspect({(try do String.to_integer("700") rescue _ -> Enum.at(l, 5) end), 1})
    end)
    show(fn ->
      l = [1, 2, 3]
      inspect(Enum.map(l, fn x -> if x == 1 do 1.5 else Enum.at([1.5], 5) end end))
    end)
    show(fn ->
      l = [1, 2, 3]
      f = fn x -> case x do 1 -> "a"; 2 -> Enum.at(["b"], 0); _ -> Enum.at(["b"], 5) end end
      inspect(Enum.map(l, f))
    end)
    :ok
  end

  def main() do
    part1()
    part2()
    part3()
  end
end

Main.main()
