defmodule SmallForms do
  def run, do: IO.puts("hi")

  def two do
    IO.puts("a")
    IO.puts("b")
  end

  def n(items), do: length(items)

  def each(items) do
    Enum.each(items, fn i -> IO.puts(i) end)
    IO.puts("done")
  end

  def all(xs) do
    for x <- xs, do: x * 2
  end

  def main do
    IO.inspect(run())
    x = two()
    IO.inspect(x)
    :ok = run()
    IO.inspect(List.first([]))
    IO.inspect(List.last([]))
    IO.inspect(Enum.at([], 0))
    IO.inspect(length([]))
    IO.inspect(Enum.reverse([]))
    IO.inspect([] ++ [1])
    IO.inspect(Enum.sum([]))
    IO.inspect(Enum.join([], ","))
    IO.inspect(Enum.count([]))
    IO.inspect(Enum.empty?([]))
    IO.puts(n([]))
    each([])
    for i <- [3], j <- [1, 2], i > j, do: IO.puts(i + j)
    for i <- [4], do: IO.puts("v#{i}")
    IO.inspect(all([1]))
    m = %{"a" => 1}
    IO.puts(if m["a"] == 1, do: "one", else: "other")
    IO.puts(if 1 == m["a"], do: "one", else: "other")
    IO.puts(if m["z"] == nil, do: 1, else: 2)
    IO.puts(m["b"] || 7)
    IO.inspect([~c"ab", ~c"\n"])
    IO.inspect(length(~c"a\tb"))
    IO.puts(~s(a "b"\tc))
    try do
      Path.wildcard("{")
      IO.puts("no failure")
    rescue
      _ -> IO.puts("malformed")
    end
    IO.inspect(Path.join("a/b", "../c"))
    IO.inspect(OptionParser.to_argv(name: "ada", debug: "true"))
  end
end

SmallForms.main()
IO.puts("after main")
