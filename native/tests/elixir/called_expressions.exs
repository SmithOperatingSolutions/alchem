# The function an expression gives, called where it stands: (expr).(args)
# of an if, a case, a capture, a function written there, a list's head, a
# map's field and a function's result, as Elixir calls it.
defmodule Main do
  def pick(n) do
    case n do
      1 -> fn x -> x + 1 end
      _ -> fn x -> x * 10 end
    end
  end

  def main() do
    f = fn x -> x + 1 end
    g = fn x -> x * 2 end
    c = Enum.count([1, 2]) == 2
    IO.inspect((if c, do: f, else: g).(1))
    IO.inspect((if c, do: g, else: f).(5))
    IO.inspect((if c, do: fn x -> x - 1 end, else: fn x -> x * 3 end).(10))
    IO.inspect((if c, do: &String.upcase/1, else: &String.downcase/1).("aB"))
    n = Enum.count([1, 2, 3])
    r = (case n do
      1 -> fn x -> x end
      _ -> fn x -> x * 100 end
    end).(3)
    IO.inspect(r)
    IO.inspect((&(&1 + 1)).(1))
    IO.inspect((&String.upcase/1).("x"))
    IO.inspect((&(&1 <> &2)).("a", "b"))
    IO.inspect((fn a, b -> a <> b end).("x", "y"))
    fs = [fn x -> x + 1 end, fn x -> x * 2 end]
    IO.inspect((hd(fs)).(2))
    IO.inspect((Enum.at(fs, 1)).(7))
    IO.inspect(Enum.map(fs, fn h -> h.(4) end))
    m = %{inc: fn x -> x + 1 end}
    IO.inspect((m.inc).(1))
    IO.inspect(m.inc.(41))
    IO.inspect((pick(1)).(5))
    IO.inspect(pick(2).(5))
    t = {fn x -> x * x end, 0}
    IO.inspect((elem(t, 0)).(9))
    IO.inspect((fn -> fn x -> x * 3 end end).().(3))
    rec = %{n: 1, s: "a", f: fn x -> x * 7 end}
    IO.inspect(Map.get(rec, :n) + 1)
    IO.inspect(Map.fetch!(rec, :s) <> "b")
    IO.inspect((Map.get(rec, :f)).(6))
    IO.inspect(Map.get(rec, :f).(2))
  end
end
Main.main()
