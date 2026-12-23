# x in list and x not in list, where the list is written and its literals
# are of several kinds, or nil is among them: Elixir compares x with each,
# and one of another kind than x is never equal to it. For a name of each
# plain type, one that may be nil, and an atom that may be true or false;
# with the value in the list, not in it, and nil. Each list has a line: in,
# not in and not (x in). The first list of a name has three more ways to
# write not in.
defmodule Main do
  def pick(1), do: true
  def pick(2), do: :error
  def pick(_), do: false

  def integer(n) do
    x = n * 5
    IO.inspect({x in [nil, 5], x not in [nil, 5], not (x in [nil, 5])})
    IO.inspect({not x in [nil, 5], (if x not in [nil, 5], do: 1, else: 2), Enum.filter([1], fn _ -> x not in [nil, 5] end)})
    IO.inspect({x in [5, "a"], x not in [5, "a"], not (x in [5, "a"])})
    IO.inspect({x in [5, :a], x not in [5, :a], not (x in [5, :a])})
    IO.inspect({x in [5, 5.0], x not in [5, 5.0], not (x in [5, 5.0])})
    IO.inspect({x in [nil], x not in [nil], not (x in [nil])})
    IO.inspect({x in [5, nil, 10], x not in [5, nil, 10], not (x in [5, nil, 10])})
    IO.inspect({x in ["a", :b], x not in ["a", :b], not (x in ["a", :b])})
    IO.inspect({x in [5, true], x not in [5, true], not (x in [5, true])})
    IO.inspect({x in [5, 10], x not in [5, 10], not (x in [5, 10])})
  end

  def maybe_integer(n) do
    x = Enum.at([5, 6], n - 1)
    IO.inspect({x in [nil, 5], x not in [nil, 5], not (x in [nil, 5])})
    IO.inspect({not x in [nil, 5], (if x not in [nil, 5], do: 1, else: 2), Enum.filter([1], fn _ -> x not in [nil, 5] end)})
    IO.inspect({x in [5, "a"], x not in [5, "a"], not (x in [5, "a"])})
    IO.inspect({x in [nil], x not in [nil], not (x in [nil])})
    IO.inspect({x in [5, nil, 10], x not in [5, nil, 10], not (x in [5, nil, 10])})
    IO.inspect({x in ["a", :b], x not in ["a", :b], not (x in ["a", :b])})
    IO.inspect({x in [5, 6], x not in [5, 6], not (x in [5, 6])})
    IO.inspect({x in [nil, "a"], x not in [nil, "a"], not (x in [nil, "a"])})
  end

  def string(n) do
    x = Enum.at(["a", "", "c"], n - 1, "z")
    IO.inspect({x in [nil, "a"], x not in [nil, "a"], not (x in [nil, "a"])})
    IO.inspect({not x in [nil, "a"], (if x not in [nil, "a"], do: 1, else: 2), Enum.filter([1], fn _ -> x not in [nil, "a"] end)})
    IO.inspect({x in ["a", 5], x not in ["a", 5], not (x in ["a", 5])})
    IO.inspect({x in [nil, ""], x not in [nil, ""], not (x in [nil, ""])})
    IO.inspect({x in ["", :a], x not in ["", :a], not (x in ["", :a])})
    IO.inspect({x in [nil], x not in [nil], not (x in [nil])})
    IO.inspect({x in ["a", ""], x not in ["a", ""], not (x in ["a", ""])})
  end

  def maybe_string(n) do
    x = Enum.at(["a", ""], n - 1)
    IO.inspect({x in [nil, "a"], x not in [nil, "a"], not (x in [nil, "a"])})
    IO.inspect({not x in [nil, "a"], (if x not in [nil, "a"], do: 1, else: 2), Enum.filter([1], fn _ -> x not in [nil, "a"] end)})
    IO.inspect({x in [nil, ""], x not in [nil, ""], not (x in [nil, ""])})
    IO.inspect({x in ["a", 5], x not in ["a", 5], not (x in ["a", 5])})
    IO.inspect({x in [nil], x not in [nil], not (x in [nil])})
    IO.inspect({x in ["a", ""], x not in ["a", ""], not (x in ["a", ""])})
  end

  def atom(n) do
    x = Enum.at([:a, :b, :c], n - 1, :z)
    IO.inspect({x in [nil, :a], x not in [nil, :a], not (x in [nil, :a])})
    IO.inspect({not x in [nil, :a], (if x not in [nil, :a], do: 1, else: 2), Enum.filter([1], fn _ -> x not in [nil, :a] end)})
    IO.inspect({x in [:a, 5], x not in [:a, 5], not (x in [:a, 5])})
    IO.inspect({x in [:a, "a"], x not in [:a, "a"], not (x in [:a, "a"])})
    IO.inspect({x in [nil], x not in [nil], not (x in [nil])})
    IO.inspect({x in [:a, true], x not in [:a, true], not (x in [:a, true])})
    IO.inspect({x in [:a, :b], x not in [:a, :b], not (x in [:a, :b])})
  end

  def boolean(n) do
    x = n == 1
    IO.inspect({x in [nil, true], x not in [nil, true], not (x in [nil, true])})
    IO.inspect({not x in [nil, true], (if x not in [nil, true], do: 1, else: 2), Enum.filter([1], fn _ -> x not in [nil, true] end)})
    IO.inspect({x in [true, 5], x not in [true, 5], not (x in [true, 5])})
    IO.inspect({x in [nil, false], x not in [nil, false], not (x in [nil, false])})
    IO.inspect({x in [nil], x not in [nil], not (x in [nil])})
    IO.inspect({x in [true, :a], x not in [true, :a], not (x in [true, :a])})
    IO.inspect({x in [true, false], x not in [true, false], not (x in [true, false])})
    IO.inspect({x in [false], x not in [false], not (x in [false])})
  end

  def maybe_boolean(n) do
    x = Enum.at([true, false], n - 1)
    IO.inspect({x in [nil, true], x not in [nil, true], not (x in [nil, true])})
    IO.inspect({not x in [nil, true], (if x not in [nil, true], do: 1, else: 2), Enum.filter([1], fn _ -> x not in [nil, true] end)})
    IO.inspect({x in [nil, false], x not in [nil, false], not (x in [nil, false])})
    IO.inspect({x in [nil], x not in [nil], not (x in [nil])})
    IO.inspect({x in [true, 5], x not in [true, 5], not (x in [true, 5])})
  end

  def float(n) do
    x = n * 1.5
    IO.inspect({x in [nil, 1.5], x not in [nil, 1.5], not (x in [nil, 1.5])})
    IO.inspect({not x in [nil, 1.5], (if x not in [nil, 1.5], do: 1, else: 2), Enum.filter([1], fn _ -> x not in [nil, 1.5] end)})
    IO.inspect({x in [1.5, "a"], x not in [1.5, "a"], not (x in [1.5, "a"])})
    IO.inspect({x in [1.5, 3], x not in [1.5, 3], not (x in [1.5, 3])})
    IO.inspect({x in [nil], x not in [nil], not (x in [nil])})
    IO.inspect({x in [1.5, 3.0], x not in [1.5, 3.0], not (x in [1.5, 3.0])})
  end

  def true_or_atom(n) do
    x = pick(n)
    IO.inspect({x in [true], x not in [true], not (x in [true])})
    IO.inspect({not x in [true], (if x not in [true], do: 1, else: 2), Enum.filter([1], fn _ -> x not in [true] end)})
    IO.inspect({x in [true, false], x not in [true, false], not (x in [true, false])})
    IO.inspect({x in [true, :error], x not in [true, :error], not (x in [true, :error])})
    IO.inspect({x in [nil, true], x not in [nil, true], not (x in [nil, true])})
    IO.inspect({x in [:error, 5], x not in [:error, 5], not (x in [:error, 5])})
    IO.inspect({x in [false, nil], x not in [false, nil], not (x in [false, nil])})
  end

  def main() do
    for n <- [1, 2, 3] do
      IO.puts("integer #{n}")
      integer(n)
      IO.puts("maybe_integer #{n}")
      maybe_integer(n)
      IO.puts("string #{n}")
      string(n)
      IO.puts("maybe_string #{n}")
      maybe_string(n)
      IO.puts("atom #{n}")
      atom(n)
      IO.puts("boolean #{n}")
      boolean(n)
      IO.puts("maybe_boolean #{n}")
      maybe_boolean(n)
      IO.puts("float #{n}")
      float(n)
      IO.puts("true_or_atom #{n}")
      true_or_atom(n)
    end
  end
end

Main.main()
