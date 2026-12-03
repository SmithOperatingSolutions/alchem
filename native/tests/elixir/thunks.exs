defmodule Thunks do
  def main() do
    IO.inspect((fn -> 6 * 7 end).())
    base = 10
    later = fn -> base + 1 end
    IO.inspect(later.())
    pair = fn ->
      word = "ok"
      {String.upcase(word), String.length(word)}
    end
    IO.inspect(pair.())
    lists = fn -> Enum.map([1, 2, 3], fn x -> x * x end) end
    IO.inspect(lists.())
  end
end

Thunks.main()
