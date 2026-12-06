

defmodule SweepResults do
  def main do
    parse = fn text ->
      case Integer.parse(text) do
        {n, ""} -> {:ok, n}
        {_, rest} -> {:error, "trailing #{rest}"}
        :error -> {:error, "not a number"}
      end
    end
    IO.inspect(parse.("12"))
    IO.inspect(parse.("12x"))
    IO.inspect(parse.("x"))
    results = Enum.map(["1", "2", "z"], parse)
    {oks, errors} = Enum.split_with(results, &match?({:ok, _}, &1))
    IO.inspect(Enum.map(oks, fn {:ok, n} -> n end))
    IO.inspect(length(errors))
  end
end

SweepResults.main()
