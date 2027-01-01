defmodule AnsiNested do
  def shown(text), do: IO.puts(text)

  def main do
    name = "n"
    shown(IO.ANSI.format([[:red, "a"], "b"], true))
    shown(IO.ANSI.format([:bright, [:red, "a", [:underline, name]], "b"], true))
    shown(IO.ANSI.format(["x", [:green, name]], false))
    shown(IO.ANSI.format(["plain", ["er", ["est"]]], true))
    shown(IO.ANSI.format([[:red, "a"], [:blue, "b"]], true))
    shown(IO.ANSI.format([:red, name], true))
    shown(IO.ANSI.format([[:red, "a"], "b"], false))
    IO.puts(IO.ANSI.format([["a", [:green, "b"]], "c"], false))
  end
end

AnsiNested.main()
