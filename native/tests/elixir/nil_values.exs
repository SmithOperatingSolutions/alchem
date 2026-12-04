defmodule NilValues do
  def main do
    m = %{a: "x", n: 2}
    first = String.at("hello", 0)
    IO.puts(first <> "!")
    IO.puts(String.upcase(String.first("abc")))
    name = Map.get(%{a: "ann", c: "cat"}, :b) || "anon"
    IO.puts(name)
    IO.puts("got #{Map.get(%{a: "ann"}, :a)} and #{Map.get(%{a: "ann"}, :z)}.")
    if Map.get(%{a: "ann"}, :a) do
      IO.puts("present")
    end
    if Enum.find([1, 2, 3], fn x -> x > 5 end) do
      IO.puts("found")
    else
      IO.puts("not found")
    end
    count = (Map.get(%{a: 1}, :a) || 0) + 1
    IO.inspect(count)
    IO.inspect(is_nil(List.first([3])))
    IO.inspect(Map.get(%{a: 1}, :b) == nil)
    v = Enum.at([10, 20], 1)
    IO.inspect(v * 2)
    IO.inspect(m)
  end
end

NilValues.main()
