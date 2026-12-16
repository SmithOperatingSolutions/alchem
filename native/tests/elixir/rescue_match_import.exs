defmodule Read do
  def get(n) do
    {1, value} = {n, n + 1}
    value
  end
end

defmodule Main do
  def main() do
    try do
      IO.inspect(Read.get(2))
    rescue
      e in MatchError -> IO.inspect(e.term)
    end
  end
end

Main.main()
