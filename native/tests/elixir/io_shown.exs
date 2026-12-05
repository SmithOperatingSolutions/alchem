defmodule IoShown do
  def main do
    m = %{a: 1}
    IO.puts(Map.get(m, :a))
    IO.puts(Map.get(m, :c))
    IO.puts("after")
    IO.puts(m[:a])
    IO.puts(m[:a] + 1)
    IO.puts(-m[:a])
    names = ["q"]
    IO.puts(List.first(names))
    IO.puts(Enum.at(names, 4))
    IO.puts(to_string(Enum.at(names, 0)) <> "!")
    IO.puts(to_string(Enum.at(names, 9)) <> "!")
    IO.puts(to_string(Map.get(m, :zz)) <> "|" <> to_string(Map.get(m, :a)))
    IO.puts(:stdio, 12)
    IO.puts(:stdio, 1.5)
    IO.write(:stdio, 7)
    IO.puts("")
    IO.puts(:stdio, :ok)
    IO.puts(:stdio, 3 > 2)
    n = 4
    IO.puts(:stdio, n * 2)
  end
end

IoShown.main()
