defmodule Clock2 do
  def format(seconds) do
    h = div(seconds, 3600)
    m = div(rem(seconds, 3600), 60)
    s = rem(seconds, 60)
    [h, m, s] |> Enum.map(&String.pad_leading(Integer.to_string(&1), 2, "0")) |> Enum.join(":")
  end
end

defmodule Sweep13Clock do
  def main do
    IO.puts(Clock2.format(3725))
    IO.puts(Clock2.format(59))
  end
end

Sweep13Clock.main()
