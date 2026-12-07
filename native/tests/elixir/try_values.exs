defmodule TryValues do
  def checked(x) do
    if x < 0, do: raise("negative"), else: x * 2
  end

  # A try whose body gives an integer and whose rescue gives the message,
  # as Elixir's may (#351).
  def tried(x) do
    try do
      checked(x)
    rescue
      e -> Exception.message(e)
    end
  end

  def main() do
    IO.inspect(tried(-1))
    IO.inspect(tried(4))
    result =
      try do
        checked(-5)
      rescue
        e -> String.upcase(Exception.message(e))
      end
    IO.inspect(result)
    # A rescued name that a binding before the try used, for a value of
    # another type: the arm's own (#355).
    <<a::little-32, e::little-32>> = <<1::little-32, 2::little-32>>
    IO.inspect(a + e)
    again =
      try do
        raise "no"
      rescue
        e -> Exception.message(e)
      end
    IO.inspect(again)
    IO.inspect(e)
  end
end

TryValues.main()
