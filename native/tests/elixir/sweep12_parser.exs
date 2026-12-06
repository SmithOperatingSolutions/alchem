defmodule Parser do
  def parse(cmd) do
    case String.split(cmd) do
      ["add", a, b] -> {:add, String.to_integer(a), String.to_integer(b)}
      ["neg", a] -> {:neg, String.to_integer(a)}
      ["quit"] -> :quit
      _ -> {:error, cmd}
    end
  end
  def run({:add, a, b}), do: a + b
  def run({:neg, a}), do: -a
  def run(:quit), do: :bye
  def run({:error, c}), do: "bad: " <> c
end

defmodule Sweep12Parser do
  def main do
    for c <- ["add 2 3", "neg 7", "quit", "mul 2"] do
      IO.inspect(c |> Parser.parse() |> Parser.run())
    end
  end
end

Sweep12Parser.main()
