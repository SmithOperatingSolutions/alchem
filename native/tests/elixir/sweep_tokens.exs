defmodule Tokens do
  def tokenize(s), do: s |> String.split(~r/\s+/, trim: true) |> Enum.map(&classify/1)
  defp classify(t) do
    cond do
      t in ["+", "-", "*", "/"] -> {:op, t}
      Regex.match?(~r/^\d+$/, t) -> {:num, String.to_integer(t)}
      true -> {:word, t}
    end
  end
  def eval([{:num, a}, {:op, op}, {:num, b}]) do
    case op do
      "+" -> a + b
      "-" -> a - b
      "*" -> a * b
      "/" -> div(a, b)
    end
  end
end

defmodule SweepTokens do
  def main do
    IO.inspect(Tokens.tokenize("3 + 4"))
    IO.inspect(Tokens.tokenize("x * 10"))
    IO.inspect(Tokens.eval(Tokens.tokenize("6 * 7")))
  end
end

SweepTokens.main()
