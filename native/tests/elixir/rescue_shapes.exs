defmodule Main do
  def main() do
    try do
      IO.inspect(Map.fetch!(%{a: 1}, :b))
    rescue
      e in KeyError ->
        IO.inspect(e)
        IO.inspect({e.__struct__, e.key, e.term})
    end

    try do
      IO.inspect(Map.fetch!(%{"a" => "tea"}, "b"))
    rescue
      e in KeyError ->
        IO.inspect(e)
        IO.inspect({e.__struct__, e.key, e.term})
    end
  end
end

Main.main()
