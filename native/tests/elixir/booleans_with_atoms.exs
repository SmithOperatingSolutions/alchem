defmodule BooleansWithAtoms do
  def f(x) when not x, do: :no
  def f(_), do: :yes

  def g(x) when x, do: :truthy
  def g(_), do: :other

  def name(x), do: Atom.to_string(x)

  def told(true), do: 1
  def told(:maybe), do: 2
  def told(_), do: 3

  def trues(xs), do: Enum.count(xs, fn x -> x == true end)

  def main() do
    IO.inspect({f(true), f(:a), f(false)})
    IO.inspect({g(:a), g(true), g(false)})
    IO.inspect({name(true), name(:ok)})
    IO.inspect({told(true), told(:maybe), told(false)})
    IO.inspect({trues([true, false, true]), trues([:a, true])})
  end
end

BooleansWithAtoms.main()
