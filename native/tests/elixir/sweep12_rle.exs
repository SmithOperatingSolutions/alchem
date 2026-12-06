defmodule Rle do
  def encode(s) do
    s |> String.graphemes() |> Enum.chunk_by(& &1) |> Enum.map(fn g -> "#{length(g)}#{hd(g)}" end) |> Enum.join()
  end
  def decode(s) do
    Regex.scan(~r/(\d+)(\D)/, s) |> Enum.map(fn [_, n, c] -> String.duplicate(c, String.to_integer(n)) end) |> Enum.join()
  end
end

defmodule Sweep12Rle do
  def main do
    e = Rle.encode("aaabccdddd")
    IO.puts(e)
    IO.puts(Rle.decode(e))
  end
end

Sweep12Rle.main()
