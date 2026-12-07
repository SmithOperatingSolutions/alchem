defmodule Closures do
  def check(true), do: :ok
  def check(false), do: raise("assertion failed")

  def adder(offset) do
    fn value -> offset + value end
  end

  def observed() do
    IO.puts("callee-once")
    fn value -> value end
  end

  def argument() do
    IO.puts("argument-once")
    7
  end

  def main() do
    factor = 3
    check(Enum.map([1, 2], fn n -> n * factor end) == [3, 6])
    check(Enum.filter([-1, 0, 1], fn n -> n > 0 end) == [1])
    check(Enum.reduce([1, 2, 3], 0, fn n, acc -> acc * 10 + n end) == 123)
    check(adder(2).(3) == 5)
    check(adder(10).(3) == 13)
    check((fn -> 9 end).() == 9)
    funcs = Enum.map([1, 2], fn n ->
      fn value -> value + n end
    end)
    check(Enum.at(funcs, 0).(10) == 11 and Enum.at(funcs, 1).(10) == 12)
    data = %{"n" => 4}
    capture = fn -> data["n"] end
    changed = Map.put(data, "n", 99)
    check(capture.() == 4 and changed["n"] == 99)
    callbacks = %{"run" => adder(4)}
    check(callbacks["run"].(2) == 6)
    check(observed().(argument()) == 7)
    zero = fn -> [] end
    check(zero.() == [])
    classify = fn n ->
      case n do
        value when value > 0 -> "positive"
        _ -> "other"
      end
    end
    check(classify.(1) == "positive" and classify.(-1) == "other")
    closures = Enum.map([1], fn n -> fn -> n end end)
    check(Enum.at(closures, 0).() == 1)
    flag_of = fn flag -> flag end
    case {3, true} do
      {captured, flag} ->
        if flag_of.(flag) do
          kept = fn -> captured end
          check(kept.() == 3)
        else
          check(false)
        end
    end
    IO.puts("closures ready")
  end
end

Closures.main()
