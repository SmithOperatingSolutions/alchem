defmodule NilMixes do
  # An atom that may be nil && a value that may be nil.
  def flag(1), do: :on
  def flag(_), do: nil
  def name(1), do: "v"
  def name(_), do: nil
  def count(1), do: 7
  def count(_), do: nil
  def ratio(1), do: 2.5
  def ratio(_), do: nil
  def sure(1), do: true
  def sure(_), do: nil

  def both do
    IO.inspect({flag(1) && name(1), flag(2) && name(1), flag(1) && name(2)})
    IO.inspect({flag(1) && count(1), flag(2) && count(1), flag(1) && count(2)})
    IO.inspect({flag(1) && ratio(1), flag(2) && ratio(1), flag(1) && ratio(2)})
    IO.inspect({flag(1) && sure(1), flag(2) && sure(1), flag(1) && sure(2)})
    x = flag(1) && name(1)
    y = flag(2) && name(1)
    IO.puts(if x, do: "set", else: "unset")
    IO.puts(if y, do: "set", else: "unset")
    IO.inspect({is_nil(x), is_nil(y)})
  end

  # Lists of plain values of several types, nil among them.
  def lists do
    IO.inspect([1, "a", nil, 2.5])
    IO.inspect([nil, 1, "a"])
    IO.inspect(["a", nil, :b])
    IO.inspect([1, nil, 2.5])
    list = [1, "a", nil, 2.5]
    IO.inspect(list)
    IO.inspect(length(list))
    IO.inspect(Enum.count(list, &is_nil/1))
    IO.inspect(Enum.reject(list, &is_nil/1))
    IO.inspect(Enum.map(list, fn v -> if is_nil(v), do: 0, else: 1 end))
    IO.inspect(Enum.filter(list, fn v -> v == nil end))
  end

  # Bound to a name, with no nil: as one written where it is used.
  def bound do
    plain = [1, "a", 2.5]
    IO.inspect(plain)
    named = [1, "a", :b, 2.5]
    IO.inspect(named)
    IO.inspect(Enum.count(named, &is_atom/1))
    IO.inspect(Enum.reject(named, &is_atom/1))
    IO.inspect(Enum.map(plain, fn v -> if is_binary(v), do: "text", else: "number" end))
    # (What already held: one type among nils, tagged values, atoms.)
    IO.inspect([1, nil, 3])
    tagged = [{:ok, 1}, {:error, "x"}]
    IO.inspect(tagged)
    atoms = [:a, :b, nil]
    IO.inspect(atoms)
  end

  def main do
    both()
    lists()
    bound()
  end
end

NilMixes.main()
