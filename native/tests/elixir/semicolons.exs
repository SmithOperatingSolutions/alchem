defmodule Semicolons do
  def main do
    a = 1; b = 2
    case a + b do
      3 -> c = 4; IO.puts("#{a + b + c}")
      _ -> IO.puts("other")
    end
    IO.puts("a;b"); IO.puts("done")
  end
end

Semicolons.main()
