defmodule Date2 do
  def leap?(y), do: rem(y, 4) == 0 and (rem(y, 100) != 0 or rem(y, 400) == 0)
  def days(m, y) when m in [4, 6, 9, 11], do: 30
  def days(2, y), do: if(leap?(y), do: 29, else: 28)
  def days(_, _), do: 31
  def format({y, m, d}), do: "#{y}-#{pad(m)}-#{pad(d)}"
  defp pad(n), do: n |> Integer.to_string() |> String.pad_leading(2, "0")
end

defmodule SweepDates do
  def main do
    IO.inspect(Enum.map([1900, 2000, 2024, 2023], &Date2.leap?/1))
    IO.inspect(Date2.days(2, 2024))
    IO.inspect(Date2.days(4, 2023))
    IO.puts(Date2.format({2024, 3, 7}))
    d = ~D[2024-03-07]
    IO.puts(Date.to_string(Date.add(d, 30)))
    IO.inspect(Date.day_of_week(d))
    IO.inspect(Date.diff(~D[2024-12-25], d))
  end
end

SweepDates.main()
