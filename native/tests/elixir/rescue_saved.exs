defmodule Main do
  def tried(k) do
    try do
      {:ok, Map.fetch!(%{a: &Integer.to_string/1}, k)}
    rescue
      e -> {:error, e}
    end
  end
  def main() do
    saved = tried(:b)
    _ = tried(:c)
    case saved do
      {:error, %KeyError{key: k, term: m}} ->
        IO.inspect(k)
        f = Map.fetch!(m, :a)
        IO.puts(f.(42))
      _ -> IO.puts("ok")
    end
  end
end

Main.main()
