# Numbers beside nil, ordered as Elixir orders terms: every number before
# nil.
defmodule Main do
  def main() do
    IO.inspect(Enum.min([2, nil, 1]))
    IO.inspect(Enum.max([2, nil, 1]))
    IO.inspect(Enum.min([nil, nil]))
    IO.inspect(Enum.max([3, 9223372036854775807]))
    IO.inspect(Enum.min([9223372036854775807, nil]))
    IO.inspect(Enum.sort([2, nil, 1]))
    IO.inspect(Enum.min_max([2, nil, 1]))
    IO.inspect(Enum.min([2.5, nil, -1.5]))
    IO.inspect(Enum.sort([nil, 1.5, -2.0, nil]))
    IO.inspect(Enum.max([2.5, -1.0]))
    IO.inspect(Enum.max([2.5, nil]))
    IO.inspect(Enum.min_max([1.5, nil, -0.5]))
    IO.inspect(Enum.min([List.first([4]), List.first([])]))
  end
end

Main.main()
