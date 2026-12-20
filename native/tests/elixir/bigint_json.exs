defmodule Main do
  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  def main do
    a = big(2) ** 120
    IO.puts(JSON.encode!(a))
    IO.puts(JSON.encode!(-a))
    IO.puts(JSON.encode!([big(-1), big(0), a]))
    IO.puts(JSON.encode!(%{"values" => [a, -a]}))
    IO.puts(JSON.encode!(%{a => "value"}))
  end
end

Main.main()
