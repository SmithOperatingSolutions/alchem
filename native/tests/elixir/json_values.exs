defmodule User do
  @derive JSON.Encoder
  defstruct name: nil, tags: [], age: nil
end

defmodule Main do
  def main() do
    IO.puts(JSON.encode!(%User{name: "ada", tags: [:admin]}))
    IO.puts(JSON.encode!(%{"a" => [1, 2], "b" => [3]}))
    IO.puts(JSON.encode!(%{1 => true}))
    IO.puts(JSON.encode!(%User{name: "b", tags: [], age: 3}))
    IO.puts(JSON.encode!(1.0 / 3.0))
  end
end

Main.main()
