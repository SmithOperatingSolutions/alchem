defmodule Main do
  def main() do
    e = try do
      raise("broken")
    rescue
      m -> m
    end
    IO.inspect(e.message)
    IO.inspect(e)
  end
end
Main.main()
