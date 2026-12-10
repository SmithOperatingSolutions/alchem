defmodule IoLines do
  def main() do
    IO.inspect(IO.gets("p> "))
    IO.inspect(IO.read(:line))
    IO.inspect(IO.binread(:line))
    IO.inspect(Enum.map(["a> ", "b> "], &IO.gets/1))
    IO.inspect(IO.gets(:stdio, "e> "))
    IO.puts(String.trim(IO.gets(:stdio, "f> ")))
    IO.inspect(IO.read(:eof))
    IO.inspect(IO.gets("d> "))
  end
end

IoLines.main()
