defmodule Fizz do
  def say(n) when rem(n, 15) == 0, do: "FizzBuzz"
  def say(n) when rem(n, 3) == 0, do: "Fizz"
  def say(n) when rem(n, 5) == 0, do: "Buzz"
  def say(n), do: n
end

defmodule SweepFizz do
  def main do
    1..15 |> Enum.map(&Fizz.say/1) |> Enum.each(&IO.puts/1)
    IO.inspect(Enum.map(1..5, &Fizz.say/1))
  end
end

SweepFizz.main()
