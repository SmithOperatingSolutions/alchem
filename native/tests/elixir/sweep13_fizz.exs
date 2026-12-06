defmodule Fizz do
  def say(n) do
    cond do
      rem(n, 15) == 0 -> "FizzBuzz"
      rem(n, 3) == 0 -> "Fizz"
      rem(n, 5) == 0 -> "Buzz"
      true -> Integer.to_string(n)
    end
  end
end

defmodule Sweep13Fizz do
  def main do
    1..15 |> Enum.map(&Fizz.say/1) |> Enum.join(" ") |> IO.puts()
  end
end

Sweep13Fizz.main()
