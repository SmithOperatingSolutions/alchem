defmodule Main do
  def main do
    try do
      IO.inspect(Map.fetch!(%{a: 2}, :b))
    rescue
      e in KeyError -> IO.inspect({e.key, e.term})
    end

    try do
      {:ok, value} = Enum.fetch([10], 2)
      IO.inspect(value)
    rescue
      e in MatchError -> IO.inspect(e.term)
    end
  end
end

Main.main()
