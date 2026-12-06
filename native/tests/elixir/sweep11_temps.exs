defmodule Temp do
  def convert(value, :c, :f), do: value * 9 / 5 + 32
  def convert(value, :f, :c), do: (value - 32) * 5 / 9
  def convert(value, same, same), do: value
end

defmodule Sweep11Temps do
  def main do
    IO.inspect(Temp.convert(100, :c, :f))
    IO.inspect(Temp.convert(212, :f, :c))
    IO.inspect(Temp.convert(5, :c, :c))
  end
end

Sweep11Temps.main()
