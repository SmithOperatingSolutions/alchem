defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def int_arithmetic_at() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) + 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect(abs(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.to_string(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.digits(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.pow(Enum.at(l, 5), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.gcd(Enum.at(l, 5), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) ** 2)
    end)
    :ok
  end

  def float_arithmetic_at_1() do
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) + 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(abs(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.round(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.floor(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.ceil(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.to_string(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(trunc(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) ** 2)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) > 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) < 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect("#{Enum.at(l, 3)}")
    end)
    show(fn ->
      l = [1.5]
      inspect(to_string(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(inspect(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.ratio(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.max([Enum.at(l, 3), 1.0]))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.sort([Enum.at(l, 3), 1.0]))
    end)
    show(fn ->
      l = [1.5]
      inspect([Enum.at(l, 3)])
    end)
    show(fn ->
      l = [1.5]
      inspect({Enum.at(l, 3), 1.0})
    end)
    show(fn ->
      l = [1.5]
      inspect(if Enum.at(l, 3) do 1 else 2 end)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) || 0.0)
    end)
    :ok
  end

  def float_arithmetic_at_2() do
    show(fn ->
      l = [1.5]
      inspect((Enum.at(l, 3) || 0.0) + 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(case Enum.at(l, 3) do x when x > 1.0 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) |> Float.round(1))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.join([Enum.at(l, 3), 1.0], ","))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.pow(2.0, Enum.at(l, 3)))
    end)
    :ok
  end

  def float_arithmetic_present() do
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) / 2)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) + 1)
    end)
    :ok
  end

  def main() do
    int_arithmetic_at()
    float_arithmetic_at_1()
    float_arithmetic_at_2()
    float_arithmetic_present()
  end
end

Main.main()
