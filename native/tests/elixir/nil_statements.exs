defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried1() do
    try do
      m = Enum.at([%{a: 1}], 3)
      m.a
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried2() do
    try do
      m = Enum.at([%{a: 1}], 0)
      m.a
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried3() do
    try do
      l = [%{a: 1}]
      Enum.at(l, 3).a
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried4() do
    try do
      f = Enum.at([fn -> 1 end], 3)
      f.()
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried5() do
    try do
      f = Enum.at([fn -> 1 end], 0)
      f.()
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried6() do
    try do
      l = [fn -> 1 end]
      Enum.at(l, 3).()
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried7() do
    try do
      m = Map.get(%{k: %{a: 1}}, :z)
      m.a
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried8() do
    try do
      m = Enum.find([%{a: 1}], fn x -> x.a > 5 end)
      m.a
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried9() do
    try do
      m = Enum.at([%{f: fn -> 1 end}], 3)
      m.f.()
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried10() do
    try do
      m = Enum.at([%{f: fn -> 1 end}], 0)
      m.f.()
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried11() do
    try do
      m = Enum.at([%{a: 1}], 3)
      if true do m.a end
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried12() do
    try do
      n = Enum.at([1], 3)
      n + 1
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def tried13() do
    try do
      l = Enum.at([[1]], 3)
      hd(l)
      IO.puts("done")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def shown() do
    show(fn ->
      m = Enum.at([%{a: 1}], 3)
      m.a
      "done"
    end)
    show(fn ->
      m = Enum.at([%{a: 1}], 0)
      m.a
      "done"
    end)
    show(fn ->
      l = [%{a: 1}]
      Enum.at(l, 3).a
      "done"
    end)
    show(fn ->
      f = Enum.at([fn -> 1 end], 3)
      f.()
      "done"
    end)
    show(fn ->
      f = Enum.at([fn -> 1 end], 0)
      f.()
      "done"
    end)
    show(fn ->
      l = [fn -> 1 end]
      Enum.at(l, 3).()
      "done"
    end)
    :ok
  end

  def main() do
    tried1()
    tried2()
    tried3()
    tried4()
    tried5()
    tried6()
    tried7()
    tried8()
    tried9()
    tried10()
    tried11()
    tried12()
    tried13()
    shown()
  end
end

Main.main()
