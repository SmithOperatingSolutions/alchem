defmodule ExitInteger do
  def main() do
    IO.puts("before")
    exit(5)
  end
end

ExitInteger.main()
