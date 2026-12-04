defmodule Main do
  def labels(acc, n) do
    if n == 0 do
      acc
    else
      labels(["x#{n}" | acc], n - 1)
    end
  end

  def counted(seen, []), do: seen
  def counted(seen, [word | rest]), do: counted(Map.put(seen, word, Map.get(seen, word, 0) + 1), rest)

  def tell(parent, n) do
    send(parent, {:told, n})
  end

  def relay(parent) do
    receive do
      {:told, n} -> send(parent, {:relayed, n * 2})
    end

    relay(parent)
  end

  def main do
    IO.inspect(labels([], 3))
    IO.inspect(counted(%{}, ["a", "b", "a"]))
    parent = self()
    relayer = spawn(fn -> relay(parent) end)
    tell(relayer, 4)
    tell(relayer, 5)

    receive do
      {:relayed, n} -> IO.puts(n)
    end

    receive do
      {:relayed, n} -> IO.puts(n)
    end
  end
end

Main.main()
