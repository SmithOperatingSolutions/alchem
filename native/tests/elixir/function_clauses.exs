defmodule Clauses do
  def answer do
    42
  end

  def ready? when 1 < 2 do
    true
  end

  defp secret do
    "hidden"
  end

  def positive(n) when n > 0 do
    n
  end

  def describe(0), do: "zero"
  def describe(n) when n < 0, do: "negative"

  def main do
    IO.puts(answer())
    IO.puts(ready?())
    IO.puts(secret())
    IO.puts(positive(3))
    IO.puts(describe(0))
    IO.puts(describe(-4))

    try do
      positive(-1)
    rescue
      _ -> IO.puts("no clause for -1")
    end

    try do
      describe(5)
    rescue
      _ -> IO.puts("no clause for 5")
    end
  end
end

Clauses.main()
