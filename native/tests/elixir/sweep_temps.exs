defmodule Temp do
  def convert({:c, t}), do: {:f, t * 9 / 5 + 32}
  def convert({:f, t}), do: {:c, (t - 32) * 5 / 9}
  def show({unit, t}), do: "#{Float.round(t * 1.0, 1)}#{unit}"
end

defmodule SweepTemps do
  def main do
    IO.puts(Temp.show(Temp.convert({:c, 100})))
    IO.puts(Temp.show(Temp.convert({:f, 32})))
    IO.inspect(Temp.convert({:c, 0}))
    temps = [{:c, 20}, {:f, 68}]
    IO.inspect(Enum.map(temps, &Temp.convert/1))
  end
end

SweepTemps.main()
