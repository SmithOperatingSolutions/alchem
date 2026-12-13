# Definitions a semicolon parts are read as those a line parts, main among
# them.
defmodule Main do
  def f(n) do n * 2 end; def g(n) do n + 1 end
  def h(n) do n - 1 end; def main() do IO.puts(f(g(1))); IO.puts(g(f(1))); IO.puts(h(5)) end
end

Main.main()
