# Zipping a written list of one list gives one-element tuples, as of
# several lists it gives tuples of several.
defmodule Main do
  def main() do
    IO.inspect(Enum.zip([[1, 2]]))
    IO.inspect(Enum.zip([[9223372036854775807, 9223372036854775807]]))
    IO.inspect(Enum.zip([["a", "b", "c"]]))
    IO.inspect(Enum.zip([[]]))
    IO.inspect(Enum.zip([[1, 2], [3, 4]]))
    IO.inspect(Enum.zip([[1, 2], [3, 4], [5, 6]]))
  end
end

Main.main()
