# A rescued exception given out of its arm, matched by the struct of its
# kind, with or without its message.
defmodule Bad do
  defexception [:code, message: "bad thing"]
end

defmodule Main do
  def risky(n) do
    if n == 1, do: raise(Bad, code: 7)
    if n == 2, do: raise(ArgumentError, "arg")
    if n == 3, do: Map.fetch!(%{a: 1}, :c)
    if n == 4, do: raise("plain")
    n
  end

  def tried(n) do
    try do
      {:ok, risky(n)}
    rescue
      e -> {:error, e}
    end
  end

  def described(n) do
    case tried(n) do
      {:ok, v} -> "ok " <> Integer.to_string(v)
      {:error, %ArgumentError{message: m}} -> "arg " <> m
      {:error, %Bad{message: m}} -> "bad " <> m
      {:error, %KeyError{}} -> "key"
      {:error, e} -> "other " <> Exception.message(e)
    end
  end

  def kind_of(n) do
    try do
      risky(n)
      "none"
    rescue
      e ->
        case e do
          %RuntimeError{message: m} -> "runtime " <> m
          %ArgumentError{} -> "argument"
          _ -> "other"
        end
    end
  end

  def main() do
    Enum.each(0..3, fn n -> IO.puts(described(n)) end)
    Enum.each(0..4, fn n -> IO.puts(kind_of(n)) end)
  end
end

Main.main()
