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
      m = %{a: %{b: 1}}
      inspect(m.a.b)
    end)
    show(fn ->
      m = %{x: %{a: %{b: 1}}}
      inspect(Map.get(m, :x).a.b)
    end)
    show(fn ->
      m = %{x: %{a: %{b: 1}}}
      inspect(Map.get(m, :y).a.b)
    end)
    show(fn ->
      m = %{x: %{a: %{b: 1}}}
      inspect(Map.get(m, :y).a)
    end)
    show(fn ->
      m = %{x: %{a: %{b: 1}}}
      inspect(m[:y].a.b)
    end)
    show(fn ->
      m = %{x: %{a: %{b: 1}}}
      inspect(m[:x].a.b)
    end)
    show(fn ->
      m = %{x: %{a: %{b: 1}}}
      inspect(m[:y].a)
    end)
    show(fn ->
      m = %{x: %{a: %{b: 1}}}
      z = m[:y]
      inspect(z.a.b)
    end)
    show(fn ->
      m = %{x: %{a: %{b: 1}}}
      z = Map.get(m, :y)
      inspect(z.a)
    end)
    show(fn ->
      l = [%{a: %{b: 1}}]
      inspect(Enum.at(l, 5).a.b)
    end)
    :ok
  end

  def part2() do
    show(fn ->
      l = [%{a: %{b: 1}}]
      inspect(Enum.at(l, 0).a.b)
    end)
    show(fn ->
      l = [%{a: %{b: %{c: 2}}}]
      z = Enum.at(l, 0)
      inspect(z.a.b.c)
    end)
    show(fn ->
      l = [%{a: %{b: %{c: 2}}}]
      inspect(Enum.at(l, 4).a.b.c)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      inspect(m["y"].a.b)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      inspect(m["x"].a.b)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z.a.b + 1)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: "s"}}}
      z = Map.get(m, "q")
      inspect("#{z.a.b}")
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "q")
      w = z.a
      inspect(w.b)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "q")
      inspect(if z do z.a.b else 0 end)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "q")
      inspect(z && z.a.b)
    end)
    :ok
  end

  def part3() do
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "q")
      inspect(z && z.a)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(if z do z.a else %{b: 0} end)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(if z != nil do z.a.b else 0 end)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(if is_nil(z) do 0 else z.a.b end)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(case z do nil -> 0; w -> w.a.b end)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      inspect((Map.get(m, "x").a.b))
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      inspect(((Map.get(m, "q").a).b))
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      inspect([Map.get(m, "x").a.b, 2])
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      inspect(Enum.map(["x"], fn k -> m[k].a.b end))
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      inspect(Enum.map(["x", "y"], fn k -> Map.get(m, k).a.b end))
    end)
    :ok
  end

  def part4() do
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      inspect(m |> Map.get("x") |> then(fn v -> v.a.b end))
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      inspect(Map.get(m, "x").a.b |> to_string())
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(to_string(z.a.b))
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z.a[:b])
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z[:a].b)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z[:a][:b])
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z.a.c)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z.q.b)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z && z[:a])
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z && (z.a))
    end)
    :ok
  end

  def part5() do
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z && Map.keys(z.a))
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(z && 1 + z.a.b)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "q")
      inspect((z || %{a: %{b: 2}}).a.b)
    end)
    show(fn ->
      m = %{"x" => %{a: %{b: 1}}}
      z = Map.get(m, "x")
      inspect(cond do z -> z.a.b; true -> 0 end)
    end)
    :ok
  end

  def main() do
    part1()
    part2()
    part3()
    part4()
    part5()
  end
end

Main.main()
