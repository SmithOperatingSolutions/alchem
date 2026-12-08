defmodule ExitShutdownReason do
  def main() do
    IO.puts("before")
    exit({:shutdown, :done})
  end
end

ExitShutdownReason.main()
