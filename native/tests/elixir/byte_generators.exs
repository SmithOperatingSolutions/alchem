defmodule ByteGenerators do
  def main do
    IO.inspect(for <<c <- "abc">>, do: c * 3)
    IO.inspect(for <<c::utf8 <- "héllo">>, c > 200, do: c)
    s = "xyz"
    IO.puts(for(<<c <- s <> "!">>, into: "", do: <<c + 1>>))
    IO.inspect(for <<b <- "hi">>, <<d <- "ab">>, do: {b, d})
  end
end

ByteGenerators.main()
