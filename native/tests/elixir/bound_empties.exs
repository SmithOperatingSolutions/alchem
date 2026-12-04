defmodule Main do
  def main do
    m = %{}
    m = Map.put(m, :a, 1)
    m = Map.put(m, :b, 2)
    IO.inspect(Enum.sort(Map.to_list(m)))
    acc = []
    acc = [1 | acc]
    acc = acc ++ [2]
    IO.inspect(acc)
    counts = Enum.reduce(["a", "b", "a"], %{}, fn w, seen -> Map.update(seen, w, 1, &(&1 + 1)) end)
    IO.inspect(counts)
    names = Enum.reduce([1, 2], [], fn n, done -> ["n#{n}" | done] end)
    IO.inspect(names)
    people = %{}
    people = Map.put(people, "name", "ann")
    IO.inspect(people)
    letters = []
    letters = ["x" | letters]
    IO.inspect(letters)
    seen = []
    seen = seen ++ [:a, :b]
    IO.inspect(seen)
  end
end

Main.main()
