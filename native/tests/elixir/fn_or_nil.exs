defmodule FnOrNil do
  # A function that gives a function for some values and nil for others.
  def scale(1), do: nil
  def scale(n), do: fn x -> x * n end

  def named(name) do
    case name do
      "none" -> nil
      "double" -> fn x -> x * 2 end
      _ -> fn x -> x end
    end
  end

  # With what it gives written, the function may come first.
  @spec step(integer) :: (integer -> integer) | nil
  def step(1), do: fn x -> x + 1 end
  def step(_), do: nil

  @spec adder(integer) :: (integer -> integer) | nil
  def adder(n) do
    if n > 0, do: fn x -> x + n end, else: nil
  end

  @spec greeting(boolean) :: (String.t() -> String.t()) | nil
  def greeting(true), do: fn name -> "hello " <> name end
  def greeting(false), do: nil

  def applied(n) do
    case adder(n) do
      nil -> 0
      f -> f.(10)
    end
  end

  def main do
    f = scale(3)
    IO.inspect(if f, do: f.(2), else: :none)
    IO.inspect({is_nil(scale(1)), is_nil(scale(2))})
    g = named("double")
    IO.inspect(if g, do: g.(21), else: 0)
    IO.inspect({is_nil(named("none")), is_nil(named("same"))})
    s = step(1)
    IO.inspect(if s, do: s.(2), else: 0)
    IO.inspect(is_nil(step(2)))
    IO.inspect({applied(1), applied(0)})
    h = greeting(String.length("ab") == 2)
    IO.puts(if h, do: h.("you"), else: "nothing")
    IO.inspect(is_nil(greeting(String.length("ab") == 3)))
  end
end

FnOrNil.main()
