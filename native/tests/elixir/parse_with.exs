defmodule P do
  def double(text) do
    with {n, _} <- Integer.parse(text), do: n * 2
  end
  def strict(text) do
    with {n, ""} <- Integer.parse(text) do
      {:ok, n}
    else
      _ -> {:error, "bad #{text}"}
    end
  end
end

defmodule ParseWith do
  def main do
    IO.inspect(P.double("21"))
    IO.inspect(P.double("x"))
    IO.inspect(P.strict("7"))
    IO.inspect(P.strict("7x"))
  end
end

ParseWith.main()
