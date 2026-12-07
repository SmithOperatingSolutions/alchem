defmodule Bindings do
  import ExUnit.Assertions

  def main() do
    count = -2
    copied = count
    text = "first"
    ready = true
    _unused = 4
    IO.puts(text)
    assert(copied < 0)
    assert(ready)
    IO.puts("second")
  end
end

Bindings.main()
