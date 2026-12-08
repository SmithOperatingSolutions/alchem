defmodule ExitTerm do
  def main() do
    IO.puts("before")
    exit({:error, :failed})
  end
end

ExitTerm.main()
