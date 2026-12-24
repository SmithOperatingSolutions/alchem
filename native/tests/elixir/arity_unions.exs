defmodule ArityUnions do
  # Functions of one name and two arities, where the clauses of one take
  # values of several shapes: atoms, tagged tuples, and a result of two
  # shapes.
  def kind(n), do: kind(n, :plain)
  def kind(n, :plain), do: n
  def kind(n, :neg), do: -n

  def area(s), do: area(s, 1)
  def area({:sq, a}, k), do: a * a * k
  def area({:rect, a, b}, k), do: a * b * k

  def find(n), do: find(n, 0)
  def find(n, k) do
    if n > k do {:ok, n} else :none end
  end

  # Both arities take atoms.
  def step(:up), do: 1
  def step(:down), do: -1
  def step(:up, n), do: n + 1
  def step(:down, n), do: n - 1

  # Private ones.
  def turn(d), do: turned(d)
  defp turned(d), do: turned(d, 1)
  defp turned(:left, n), do: -n
  defp turned(:right, n), do: n

  def main do
    IO.inspect({kind(3), kind(3, :plain), kind(3, :neg)})
    IO.inspect({area({:sq, 2}), area({:rect, 2, 3}), area({:sq, 2}, 3), area({:rect, 2, 3}, 2)})
    IO.inspect({find(1), find(0), find(1, 2), find(5, 2)})
    IO.inspect({step(:up), step(:down), step(:up, 5), step(:down, 5)})
    IO.inspect({turn(:left), turn(:right)})
    IO.inspect(Enum.map([:up, :down], fn d -> step(d, 1000) end))
    case find(3) do
      {:ok, n} -> IO.puts("found #{n}")
      :none -> IO.puts("none")
    end
  end
end

ArityUnions.main()
