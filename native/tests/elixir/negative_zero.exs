defmodule Main do
  # A zero below zero keeps its sign: read, written and worked with.
  def part_1 do
    IO.inspect(Float.parse("-0.0"))
    IO.inspect(Float.parse("-0"))
    IO.inspect(Float.parse("-0.0e5"))
    IO.inspect(Float.parse("-0.00x"))
    IO.inspect(Float.parse("+0.0"))
    IO.inspect(Float.parse("-1.0e-400"))
    IO.inspect(Float.parse("-0e0"))
    IO.inspect(Float.parse("-0abc"))
    IO.inspect(String.to_float("-0.0"))
    IO.inspect(String.to_float("-0.0e0"))
    IO.inspect(String.to_float("-1.0e-400"))
    IO.inspect(List.to_float(~c"-0.0"))
    IO.inspect(JSON.decode("[-0.0, -0, -0e0, -0.0e1]"))
    IO.inspect(Float.to_string(-0.0))
    IO.inspect(to_string(-0.0))
    IO.inspect("#{-0.0}")
    IO.inspect(Float.round(-0.0))
    IO.inspect(Float.round(-0.4))
    IO.inspect(Float.round(-0.04, 1))
    IO.inspect(Float.ceil(-0.5))
    IO.inspect(Float.floor(-0.0))
    IO.inspect(Float.ceil(-0.04, 1))
    IO.inspect(Float.round(-0.0, 3))
    IO.inspect(round(-0.4))
    IO.inspect(trunc(-0.4))
  end

  def part_2 do
    IO.inspect(ceil(-0.5))
    IO.inspect(abs(-0.0))
    x = -0.0
    IO.inspect(-x)
    x = -0.0
    IO.inspect(x + 0.0)
    x = -0.0
    IO.inspect(x * 1.0)
    x = -0.0
    IO.inspect(x * -1)
    x = -0.0
    IO.inspect(x - 0.0)
    x = 0.0
    IO.inspect(x * -1)
    x = 0
    IO.inspect(x * -1.0)
    x = -0.0
    IO.inspect(x == 0.0)
    x = -0.0
    IO.inspect(x === 0.0)
    x = -0.0
    IO.inspect(x == 0)
    x = -0.0
    IO.inspect(x < 0.0)
    IO.inspect(max(-0.0, 0.0))
    IO.inspect(min(0.0, -0.0))
    IO.inspect(JSON.encode!(-0.0))
    IO.inspect(JSON.encode!([-0.0]))
    IO.inspect(Enum.join([-0.0], ","))
    IO.inspect(Float.ratio(-0.0))
    IO.inspect(:math.sqrt(-0.0))
    IO.inspect(:math.sin(-0.0))
    IO.inspect(:math.pow(-0.0, 3.0))
    IO.inspect(-0.0 ** 3)
    IO.inspect(Enum.sum([-0.0]))
    IO.inspect(Enum.max([-0.0, 0.0]))
  end

  def part_3 do
    IO.inspect(Enum.min([0.0, -0.0]))
    IO.inspect(Enum.sort([0.0, -0.0]))
    IO.inspect(Float.to_string(Float.parse("-0.0") |> elem(0)))
    IO.inspect({0.0} == {-0.0})
    IO.inspect(:math.sin(-0.0))
    IO.inspect(:math.tan(-0.0))
    IO.inspect(:math.asin(-0.0))
    IO.inspect(:math.atan(-0.0))
    IO.inspect(:math.sinh(-0.0))
    IO.inspect(:math.tanh(-0.0))
    IO.inspect(:math.asinh(-0.0))
    IO.inspect(:math.atanh(-0.0))
    IO.inspect(:math.erf(-0.0))
    IO.inspect(:math.floor(-0.0))
    IO.inspect(:math.ceil(-0.5))
    IO.inspect(:math.sqrt(-0.0))
    IO.inspect(:math.fmod(-0.0, 1.0))
    IO.inspect(:math.fmod(-4.0, 2.0))
    IO.inspect(:math.atan2(-0.0, 1.0))
    IO.inspect(:math.atan2(-0.0, -1.0))
    IO.inspect(:math.atan2(0.0, -1.0))
    IO.inspect(:math.atan2(0.0, -0.0))
    IO.inspect(:math.pow(-0.0, 3))
    IO.inspect(:math.pow(-0.0, 2))
    IO.inspect(:math.cos(-0.0))
  end

  def part_4 do
    IO.inspect(:math.exp(-0.0))
    IO.inspect(:math.erfc(-0.0))
    IO.inspect(Float.pow(-0.0, 3.0))
    IO.inspect(-0.0 / 1)
    IO.inspect(0 / -5)
    IO.inspect(0.0 / -5)
    IO.inspect(div(0, -5))
    IO.inspect(-1.0 * 0)
    IO.inspect(abs(-0.0))
    IO.inspect(Kernel.abs(-0.0))
    IO.inspect(Float.floor(-0.0, 2))
    IO.inspect(Float.ceil(-0.001, 2))
    IO.inspect(Float.round(-0.001, 2))
    IO.inspect(Float.ratio(-0.0))
    IO.inspect(Enum.map([-0.0], &abs/1))
    IO.inspect(Enum.sum([-0.0, -0.0]))
    IO.inspect(Enum.product([-0.0, 1.0]))
    IO.inspect(Enum.min_max([0.0, -0.0]))
    IO.inspect(Enum.max([0.0, -0.0]))
    IO.inspect(Enum.join([-0.0, 1.5], " "))
    IO.inspect(Float.parse("-0.0") == {0.0, ""})
    IO.inspect(Integer.parse("-0"))
    IO.inspect(String.to_integer("-0"))
    IO.inspect(JSON.encode!(%{x: -0.0}))
  end

  def main do
    part_1()
    part_2()
    part_3()
    part_4()
  end
end

Main.main()
