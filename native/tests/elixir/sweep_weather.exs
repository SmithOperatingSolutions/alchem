defmodule Temperature do
  def to_f(c), do: c * 9 / 5 + 32
  def describe(c) when c < 0, do: :freezing
  def describe(c) when c < 15, do: :cold
  def describe(c) when c < 25, do: :mild
  def describe(_), do: :hot
end

defmodule SweepWeather do
  def main do
    readings = [-5, 10, 20, 30]
    Enum.each(readings, fn c -> IO.puts("#{c}C = #{Temperature.to_f(c)}F (#{Temperature.describe(c)})") end)
    IO.inspect(Enum.map(readings, &Temperature.describe/1) |> Enum.frequencies() |> Enum.sort())
  end
end

SweepWeather.main()
