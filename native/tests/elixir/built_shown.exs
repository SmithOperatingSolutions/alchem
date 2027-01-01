defmodule BuiltShown do
  # Lists of two element types or two depths, and tuples of two sizes, in
  # one list.
  def main do
    IO.inspect([[1], ["a"]])
    IO.inspect([1, [2], [[3]]])
    IO.inspect([{1, 2}, {1, 2, 3}])
    pairs = [{1, 2}, {1, 2, 3}]
    IO.inspect(Enum.map(pairs, &tuple_size/1))
    IO.inspect(Enum.map([[1], ["a"]], fn l -> is_list(l) end))
    IO.inspect(Enum.count([[1], ["a"], 3], &is_list/1))
  end
end

BuiltShown.main()
