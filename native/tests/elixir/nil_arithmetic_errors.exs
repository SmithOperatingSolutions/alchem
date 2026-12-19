defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def int_arithmetic_at_1() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) + 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect(1 + Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) - 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect(1 - Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) * 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) / 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 / Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(-Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(div(Enum.at(l, 5), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(div(2, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(rem(Enum.at(l, 5), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(abs(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) + Enum.at(l, 5))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) * 1.5)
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
      inspect(Integer.pow(2, Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.floor_div(Enum.at(l, 5), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.mod(Enum.at(l, 5), 2))
    end)
    :ok
  end

  def int_arithmetic_at_2() do
    show(fn ->
      l = [1, 2]
      inspect(Integer.gcd(Enum.at(l, 5), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.to_string(Enum.at(l, 5), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Float.round(Enum.at(l, 5) * 1.0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(:math.sqrt(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(:math.pow(Enum.at(l, 5), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Bitwise.band(Enum.at(l, 5), 1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 5) ** 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sum([1, 2]) + Enum.at(l, 5))
    end)
    :ok
  end

  def int_arithmetic_idx() do
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] + 1)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(m["b"] / 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(div(2, m["b"]))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Integer.digits(m["b"]))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Integer.gcd(m["b"], 2))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Bitwise.band(m["b"], 1))
    end)
    :ok
  end

  def int_arithmetic_get() do
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") + 1)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Map.get(m, "b") / 2)
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(div(2, Map.get(m, "b")))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Integer.digits(Map.get(m, "b")))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Integer.gcd(Map.get(m, "b"), 2))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Bitwise.band(Map.get(m, "b"), 1))
    end)
    :ok
  end

  def int_arithmetic_kw() do
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] + 1)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(kw[:b] / 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(div(2, kw[:b]))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Integer.digits(kw[:b]))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Integer.gcd(kw[:b], 2))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Bitwise.band(kw[:b], 1))
    end)
    :ok
  end

  def int_arithmetic_kwget() do
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) + 1)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Keyword.get(kw, :b) / 2)
    end)
    show(fn ->
      kw = [a: 1]
      inspect(div(2, Keyword.get(kw, :b)))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Integer.digits(Keyword.get(kw, :b)))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Integer.gcd(Keyword.get(kw, :b), 2))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Bitwise.band(Keyword.get(kw, :b), 1))
    end)
    :ok
  end

  def int_arithmetic_find() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) + 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.find(l, fn x -> x > 5 end) / 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(div(2, Enum.find(l, fn x -> x > 5 end)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.digits(Enum.find(l, fn x -> x > 5 end)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.gcd(Enum.find(l, fn x -> x > 5 end), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Bitwise.band(Enum.find(l, fn x -> x > 5 end), 1))
    end)
    :ok
  end

  def int_arithmetic_first() do
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) + 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect(List.first(Enum.drop(l, 5)) / 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(div(2, List.first(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.digits(List.first(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.gcd(List.first(Enum.drop(l, 5)), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Bitwise.band(List.first(Enum.drop(l, 5)), 1))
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
      inspect(1.0 + Enum.at(l, 3))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) - 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) * 2)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) / 2)
    end)
    show(fn ->
      l = [1.5]
      inspect(2 / Enum.at(l, 3))
    end)
    show(fn ->
      l = [1.5]
      inspect(-Enum.at(l, 3))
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
      inspect(Float.round(Enum.at(l, 3), 1))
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
      inspect(round(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(trunc(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(floor(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(ceil(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(:math.sqrt(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(:math.pow(Enum.at(l, 3), 2))
    end)
    show(fn ->
      l = [1.5]
      inspect(:math.floor(Enum.at(l, 3)))
    end)
    :ok
  end

  def float_arithmetic_at_2() do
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
      inspect(Enum.at(l, 3) >= 1)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) == 1.5)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) != 1.5)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) == nil)
    end)
    show(fn ->
      l = [1.5]
      inspect(is_float(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(is_number(Enum.at(l, 3)))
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
      inspect(Float.parse(Float.to_string(Enum.at(l, 3))))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.sum([Enum.at(l, 3), 1.0]))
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
    :ok
  end

  def float_arithmetic_at_3() do
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) || 0.0)
    end)
    show(fn ->
      l = [1.5]
      inspect((Enum.at(l, 3) || 0.0) + 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(case Enum.at(l, 3) do nil -> 0.0
        x -> x * 2 end)
    end)
    show(fn ->
      l = [1.5]
      inspect(case Enum.at(l, 3) do x when x > 1.0 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) + 1)
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.to_string(Enum.at(l, 3)) <> "x")
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 3) |> Float.round(1))
    end)
    show(fn ->
      l = [1.5]
      f = fn x -> x * 2.0 end
      inspect(f.(Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.join([Enum.at(l, 3), 1.0], ","))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.min_finite() + Enum.at(l, 3))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.pow(2.0, Enum.at(l, 3)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.round(1.25, round(Enum.at(l, 3))))
    end)
    :ok
  end

  def float_arithmetic_idx() do
    show(fn ->
      m = %{"a" => 1.5}
      inspect(m["b"] + 1.0)
    end)
    show(fn ->
      m = %{"a" => 1.5}
      inspect(Float.round(m["b"], 1))
    end)
    show(fn ->
      m = %{"a" => 1.5}
      inspect(:math.pow(m["b"], 2))
    end)
    show(fn ->
      m = %{"a" => 1.5}
      inspect(Enum.sum([m["b"], 1.0]))
    end)
    show(fn ->
      m = %{"a" => 1.5}
      inspect(case m["b"] do x when x > 1.0 -> :big
        _ -> :small end)
    end)
    show(fn ->
      m = %{"a" => 1.5}
      inspect(Enum.join([m["b"], 1.0], ","))
    end)
    :ok
  end

  def int_arithmetic_present_1() do
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) + 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect(1 + Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) - 1)
    end)
    show(fn ->
      l = [1, 2]
      inspect(1 - Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) * 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) / 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(2 / Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(-Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(div(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(div(2, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(rem(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(abs(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) + Enum.at(l, 0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) * 1.5)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.digits(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.pow(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.pow(2, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.floor_div(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.mod(Enum.at(l, 0), 2))
    end)
    :ok
  end

  def int_arithmetic_present_2() do
    show(fn ->
      l = [1, 2]
      inspect(Integer.gcd(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Integer.to_string(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Float.round(Enum.at(l, 0) * 1.0))
    end)
    show(fn ->
      l = [1, 2]
      inspect(:math.sqrt(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(:math.pow(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Bitwise.band(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.at(l, 0) ** 2)
    end)
    show(fn ->
      l = [1, 2]
      inspect(Enum.sum([1, 2]) + Enum.at(l, 0))
    end)
    :ok
  end

  def float_arithmetic_present_1() do
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) + 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(1.0 + Enum.at(l, 0))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) - 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) * 2)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) / 2)
    end)
    show(fn ->
      l = [1.5]
      inspect(2 / Enum.at(l, 0))
    end)
    show(fn ->
      l = [1.5]
      inspect(-Enum.at(l, 0))
    end)
    show(fn ->
      l = [1.5]
      inspect(abs(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.round(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.round(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.floor(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.ceil(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(round(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(trunc(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(floor(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(ceil(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(:math.sqrt(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(:math.pow(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = [1.5]
      inspect(:math.floor(Enum.at(l, 0)))
    end)
    :ok
  end

  def float_arithmetic_present_2() do
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) ** 2)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) > 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) < 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) >= 1)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) == 1.5)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) != 1.5)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) == nil)
    end)
    show(fn ->
      l = [1.5]
      inspect(is_float(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(is_number(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect("#{Enum.at(l, 0)}")
    end)
    show(fn ->
      l = [1.5]
      inspect(to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(inspect(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.ratio(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.parse(Float.to_string(Enum.at(l, 0))))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.sum([Enum.at(l, 0), 1.0]))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.max([Enum.at(l, 0), 1.0]))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.sort([Enum.at(l, 0), 1.0]))
    end)
    show(fn ->
      l = [1.5]
      inspect([Enum.at(l, 0)])
    end)
    show(fn ->
      l = [1.5]
      inspect({Enum.at(l, 0), 1.0})
    end)
    show(fn ->
      l = [1.5]
      inspect(if Enum.at(l, 0) do 1 else 2 end)
    end)
    :ok
  end

  def float_arithmetic_present_3() do
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) || 0.0)
    end)
    show(fn ->
      l = [1.5]
      inspect((Enum.at(l, 0) || 0.0) + 1.0)
    end)
    show(fn ->
      l = [1.5]
      inspect(case Enum.at(l, 0) do nil -> 0.0
        x -> x * 2 end)
    end)
    show(fn ->
      l = [1.5]
      inspect(case Enum.at(l, 0) do x when x > 1.0 -> :big
        _ -> :small end)
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) + 1)
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.to_string(Enum.at(l, 0)) <> "x")
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.at(l, 0) |> Float.round(1))
    end)
    show(fn ->
      l = [1.5]
      f = fn x -> x * 2.0 end
      inspect(f.(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Enum.join([Enum.at(l, 0), 1.0], ","))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.min_finite() + Enum.at(l, 0))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.pow(2.0, Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1.5]
      inspect(Float.round(1.25, round(Enum.at(l, 0))))
    end)
    :ok
  end

  def main() do
    int_arithmetic_at_1()
    int_arithmetic_at_2()
    int_arithmetic_idx()
    int_arithmetic_get()
    int_arithmetic_kw()
    int_arithmetic_kwget()
    int_arithmetic_find()
    int_arithmetic_first()
    float_arithmetic_at_1()
    float_arithmetic_at_2()
    float_arithmetic_at_3()
    float_arithmetic_idx()
    int_arithmetic_present_1()
    int_arithmetic_present_2()
    float_arithmetic_present_1()
    float_arithmetic_present_2()
    float_arithmetic_present_3()
  end
end

Main.main()
