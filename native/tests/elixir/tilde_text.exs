# text =~ text is whether the left holds the right, as String.contains?;
# text =~ ~r/.../ still matches the pattern.
defmodule Main do
  def holds(text, part), do: text =~ part

  def main() do
    IO.inspect("hello world" =~ "world")
    IO.inspect("hello" =~ "z")
    IO.inspect("abc" =~ "")
    part = "lo w"
    IO.inspect("hello world" =~ part)
    IO.inspect("hello world" =~ "#{part}or")
    IO.inspect(holds("élan", "la"))
    IO.inspect("hello" =~ ~r/l+/)
    IO.inspect("hello" =~ ~r/^z/)
    IO.inspect(Enum.filter(["a=1", "b", "=c"], fn s -> s =~ "=" end))
  end
end

Main.main()
