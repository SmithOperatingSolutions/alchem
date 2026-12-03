defmodule WithUnmatched do
  @type parsed :: {:ok, integer} | {:error, String.t()}

  def parse(text) do
    case Integer.parse(text) do
      {n, ""} -> {:ok, n}
      _ -> {:error, "not a number: " <> text}
    end
  end

  def positive(n) do
    if n > 0, do: {:ok, n}, else: {:error, "not positive"}
  end

  def double(text) do
    with {:ok, n} <- parse(text),
         {:ok, m} <- positive(n) do
      m * 2
    end
  end

  def lookup(table, key) do
    with {:ok, v} <- Map.fetch(table, key) do
      String.upcase(v)
    end
  end

  def short(text) do
    with {:ok, n} <- parse(text), do: n + 1
  end

  def zero(text) do
    with {:ok, 0} <- parse(text) do
      "zero"
    end
  end

  def main do
    IO.inspect(double("21"))
    IO.inspect(double("x"))
    IO.inspect(double("-3"))
    IO.inspect(lookup(%{a: "hi"}, :a))
    IO.inspect(lookup(%{a: "hi"}, :b))
    case double("5") do
      n when is_integer(n) -> IO.puts("number #{n}")
      {:error, why} -> IO.puts("failed: " <> why)
    end
    case double("y") do
      n when is_integer(n) -> IO.puts("number #{n}")
      {:error, why} -> IO.puts("failed: " <> why)
    end
    IO.inspect(short("4"))
    IO.inspect(short("z"))
    IO.inspect(zero("0"))
    IO.inspect(zero("1"))
    IO.inspect(zero("q"))
  end
end

WithUnmatched.main()
