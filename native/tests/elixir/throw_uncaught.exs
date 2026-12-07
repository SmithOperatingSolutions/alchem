defmodule Main do
  def main() do
    IO.puts("before")
    throw(1)
  end
end

Main.main()
