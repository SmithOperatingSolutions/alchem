# A fetch's result beside a fetch's or :error, and a calendar function's
# result beside a calendar function's, in the arms of one if, case or with:
# each kept as Elixir writes it.
defmodule Main do
  def pick(n, m) do
    case n do
      0 -> Map.fetch(m, :a)
      1 -> Keyword.fetch([b: 2], :b)
      _ -> :error
    end
  end

  def day(text) do
    if text == "" do
      Date.new(2000, 2, 30)
    else
      Date.from_iso8601(text)
    end
  end

  def moment(text) do
    case String.length(text) do
      8 -> Time.from_iso8601(text)
      _ -> Time.from_iso8601(text <> ":00")
    end
  end

  def main() do
    m = Map.new([{:a, 1}])
    IO.inspect(Enum.map([0, 1, 2], fn n -> pick(n, m) end))
    IO.inspect(Enum.map(["", "2024-02-29", "x"], fn t -> day(t) end))
    IO.inspect(Enum.map(["10:20:30", "10:20", "25:00"], fn t -> moment(t) end))
    found = with {:ok, v} <- Map.fetch(m, :a),
                 {:ok, w} <- Keyword.fetch([w: v], :w) do
      Map.fetch(%{1 => "x"}, w)
    else
      _ -> Base.decode64("!!")
    end
    IO.inspect(found)
    seen = case Map.fetch(m, :b) do
      {:ok, v} -> v
      :error -> 0
    end
    IO.inspect(seen)
    tried = if map_size(m) > 1, do: Base.decode16("zz"), else: Base.decode16("4142")
    IO.inspect(tried)
  end
end
Main.main()
