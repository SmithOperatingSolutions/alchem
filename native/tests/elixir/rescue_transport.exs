defmodule Source do
  def tried(key) do
    try do
      {:ok, Map.fetch!(%{a: 1}, key)}
    rescue
      e -> {:error, e}
    end
  end
end

defmodule Main do

  def main() do
    case Source.tried(:b) do
      {:error, %KeyError{key: key, term: term}} -> IO.inspect({key, term})
      _ -> IO.puts("ok")
    end
  end
end

Main.main()
