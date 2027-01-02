defmodule FlatNils do
  def rows(flag) do
    if flag do [1, 2] else nil end
  end

  def main do
    x = [nil, [1, 2], nil, [3]]
    IO.inspect(List.flatten(x))
    IO.inspect(length(List.flatten(x)))
    IO.inspect(List.flatten(Enum.reverse([nil, [1]])))
    IO.inspect(List.flatten([[1], nil], [9]))
    y = [["a"], nil]
    IO.inspect(List.flatten(y, ["z", nil]))
    IO.inspect(List.flatten(Enum.map([true, false, true], fn f -> rows(f) end)))
    IO.inspect(Enum.reject(List.flatten(x), &is_nil/1))
    IO.inspect(Enum.count(List.flatten(x), &is_nil/1))
  end
end

FlatNils.main()
