defmodule T do
  def main() do
    l = [{1, 2}, {3, 4}]
    for({a, _} <- l, do: IO.puts("x"))
    IO.puts("e")
  end
end

T.main()
