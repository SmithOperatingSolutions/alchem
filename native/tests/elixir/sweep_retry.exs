defmodule Retry2 do
  def attempt(n) when n >= 3, do: {:ok, "done after #{n}"}
  def attempt(n), do: {:error, n}
  def until_ok(n \\ 0) do
    case attempt(n) do
      {:ok, msg} -> msg
      {:error, k} -> until_ok(k + 1)
    end
  end
end

defmodule SweepRetry do
  def main do
    IO.puts(Retry2.until_ok())
  end
end

SweepRetry.main()
