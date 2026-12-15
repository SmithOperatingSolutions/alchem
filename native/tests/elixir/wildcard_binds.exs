defmodule WildcardBinds do
  # _ = value evaluates the value and binds nothing, as often as it is
  # written and of any type.
  def twice(x) do
    _ = x
    _ = x + 1
    x * 2
  end

  def main() do
    _ = 1; _ = "s"
    _ = IO.puts("a")
    _ = IO.puts("b")
    IO.puts(twice(4))
    f = fn y ->
      _ = y
      _ = [y]
      y + 1
    end
    IO.puts(f.(1))
    r = case twice(1) do
      2 ->
        _ = :two
        _ = 2.5
        "two"
      _ -> "other"
    end
    IO.puts(r)
  end
end

WildcardBinds.main()
