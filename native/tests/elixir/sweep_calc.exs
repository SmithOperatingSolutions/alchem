defmodule Calc do
  def eval({:num, n}), do: n
  def eval({:add, a, b}), do: eval(a) + eval(b)
  def eval({:mul, a, b}), do: eval(a) * eval(b)
  def eval({:neg, a}), do: -eval(a)
  def show({:num, n}), do: Integer.to_string(n)
  def show({:add, a, b}), do: "(#{show(a)} + #{show(b)})"
  def show({:mul, a, b}), do: "#{show(a)} * #{show(b)}"
  def show({:neg, a}), do: "-#{show(a)}"
end

defmodule SweepCalc do
  def main do
    expr = {:add, {:num, 2}, {:mul, {:num, 3}, {:neg, {:num, 4}}}}
    IO.puts(Calc.show(expr))
    IO.inspect(Calc.eval(expr))
  end
end

SweepCalc.main()
