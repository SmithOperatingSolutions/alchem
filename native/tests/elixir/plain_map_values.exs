defmodule Main do
  def main() do
    row = %{"n" => 1.5, "s" => "t"}
    IO.inspect(row)
    IO.inspect(Map.fetch!(row, "n"))
    IO.inspect(Map.get(row, "s"))
    IO.inspect(%{"label" => "on", "enabled" => true, "count" => 2})
  end
end

Main.main()
