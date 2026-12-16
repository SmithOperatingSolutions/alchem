defmodule M do
  def main() do
    r = try do {:ok, Map.fetch!(%{a: 1}, :c)} rescue e -> {:error, e} end
    case r do
      {:error, %KeyError{key: k}} -> IO.inspect(k)
      {:ok, _} -> :ok
    end
  end
end

M.main()
