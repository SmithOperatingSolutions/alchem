defmodule Main do
  def unused(x), do: missing(x) * 2

  def main do
    IO.puts("done")
  end
end

Main.main()
