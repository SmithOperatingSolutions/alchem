defmodule ExitShutdownCode do
  def main() do
    IO.puts("before")
    exit({:shutdown, 3})
  end
end

ExitShutdownCode.main()
