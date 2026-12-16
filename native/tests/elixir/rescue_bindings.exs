defmodule Main do
  def pair(n) do
    IO.inspect(n)
    {n, n + 1}
  end

  def main() do
    for n <- [1, 3] do
      try do
        {1, value} = pair(n)
        IO.inspect(value)
      rescue
        e in MatchError -> IO.inspect(e.term)
      end
    end
    try do
      [head | tail] = Enum.take([1], 0)
      IO.inspect({head, tail})
    rescue
      e in MatchError ->
        IO.puts(inspect(e))
        IO.inspect({e.__struct__, e.term})
    end
    :ok
  end
end

Main.main()
