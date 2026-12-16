defmodule Bad do
  defexception [:code, message: "bad"]
end

defmodule Source do
  def tried(n) do
    try do
      if n == 0, do: raise(Bad, code: 7)
      {:ok, Map.fetch!(%{a: 1}, :b)}
    rescue
      e -> {:error, e}
    end
  end
end

defmodule Main do
  def report(n) do
    case Source.tried(n) do
      {:error, %Bad{code: code}} -> IO.inspect(code)
      {:error, %KeyError{key: key, term: term}} -> IO.inspect({key, term})
      _ -> IO.puts("ok")
    end
  end

  def main do
    report(0)
    report(1)
  end
end

Main.main()
