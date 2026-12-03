defmodule BracketedIfs do
  def sign(n) do
    if(n < 0, do: "negative", else: "not negative")
  end

  def main() do
    IO.puts(sign(-3))
    IO.puts(if 2 > 1, do: "keyword in a call", else: "no")
    IO.inspect([if(true, do: 1, else: 2), unless(true, do: 3, else: 4)])
    if(1 > 0) do
      IO.puts("a block after a bracket")
    end
    if(sign(1) == "not negative", do: IO.puts("a statement"))
    IO.inspect(String.to_existing_atom("ok"))
  end
end

BracketedIfs.main()
