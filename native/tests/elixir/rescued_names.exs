defmodule RescuedNames do
  def checked(n) do
    try do
      if n > 2, do: raise("too many: #{n}")
      n
    rescue
      e -> String.length(e.message)
    end
  end

  def main() do
    try do
      raise "boom"
    rescue
      e ->
        IO.puts(e.message)
        IO.inspect(e)
        IO.puts(inspect(e))
        IO.puts("failed: #{inspect(e)} #{e.message}")
        IO.puts(Exception.message(e))
    end
    try do
      raise "bad \"arg\""
    rescue
      e -> IO.puts(e.message <> "!")
    end
    try do
      String.to_integer("x")
    rescue
      e in ArgumentError -> IO.puts(String.length(e.message) > 0)
    end
    r = try do
      raise "kept"
    rescue
      e -> {:error, e.message}
    end
    IO.inspect(r)
    IO.inspect(Enum.map([1, 5], fn n -> checked(n) end))
  end
end

RescuedNames.main()
