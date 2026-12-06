defmodule Chain do
  def run(input) do
    with {:ok, n} <- parse(input),
         {:ok, n} <- positive(n),
         {:ok, root} <- sqrt(n) do
      {:ok, root}
    end
  end
  defp parse(s) do
    case Integer.parse(s) do
      {n, ""} -> {:ok, n}
      _ -> {:error, :not_a_number}
    end
  end
  defp positive(n) when n > 0, do: {:ok, n}
  defp positive(_), do: {:error, :not_positive}
  defp sqrt(n), do: {:ok, :math.sqrt(n)}
end

defmodule SweepChain do
  def main do
    IO.inspect(Chain.run("16"))
    IO.inspect(Chain.run("-4"))
    IO.inspect(Chain.run("x"))
  end
end

SweepChain.main()
