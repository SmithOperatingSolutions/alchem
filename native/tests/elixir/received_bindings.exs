defmodule Main do
  import ExUnit.Assertions
  def main() do
    send(self(), {:count, 1})
    send(self(), {:count, 3})
    assert_received({:count, n} when n > 2)
    IO.inspect(n)
    refute_received({:missing, _})
    assert_received({:count, first})
    IO.inspect(first)
  end
end

Main.main()
