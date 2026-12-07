defmodule Stop do
  import ExUnit.Assertions

  def main() do
    message = "before"
    IO.puts(message)
    assert(false)
    IO.puts("unreachable")
  end
end

Stop.main()
