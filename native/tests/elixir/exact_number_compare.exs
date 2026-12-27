defmodule ExactNumberCompare do
  # An integer compared with a float is compared by their values, exactly,
  # where the integer made a float would be rounded: past 2^53.
  def big, do: 9007199254740993
  def near, do: 9007199254740992.0
  def top, do: 9223372036854775807
  def over, do: 9223372036854775808.0
  def low, do: -9223372036854775808
  def under, do: -9223372036854775808.0
  def mixed(true), do: [9007199254740993, 9007199254740992.0, 2.5]
  def mixed(false), do: [9007199254740992.0, 9007199254740993, 2.5]

  def in_lists(x, y), do: {[x] == [y], [x, 1] == [y, 1.0], [x - 1] == [y]}
  def in_tuples(x, y), do: {{x, 1} == {y, 1}, {"k", x} != {"k", y}, {x - 1, "a"} == {y, "a"}}

  def above(a, b) when a > b, do: :above
  def above(a, b) when a == b, do: :alike
  def above(_, _), do: :below
  def pick(n) when n >= 2.5, do: "high"
  def pick(_), do: "low"
  def first(list), do: List.first(list)

  def main do
    a = big()
    b = near()
    IO.inspect({a == b, a != b, a < b, a <= b, a > b, a >= b})
    IO.inspect({b == a, b != a, b < a, b <= a, b > a, b >= a})
    IO.inspect({-a == -b, -a < -b, -a > -b, -b < -a, -b > -a})
    IO.inspect({a - 1 == b, a - 1 < b, a - 1 >= b, b <= a - 1, b > a - 1})
    IO.inspect({top() == over(), top() < over(), top() >= over(), over() > top(), over() <= top()})
    IO.inspect({low() == under(), low() < under(), low() >= under(), under() <= low()})
    IO.inspect({3 == 3.0, 3 < 3.5, 4 > 3.5, 3.5 < 4, 3.5 > 3, 3 <= 3.0, 3.0 >= 3, -3 < -2.5, -2.5 > -3})
    IO.inspect(in_lists(a, b))
    IO.inspect(in_tuples(a, b))
    IO.inspect({max(a, b), min(a, b), max(b, a), min(b, a)})
    IO.inspect({a in [b], b in [a], Enum.member?([b], a)})
    IO.inspect(Enum.sort([a, b]))
    IO.inspect(Enum.sort([b, a]))
    IO.inspect(Enum.sort(mixed(true)))
    IO.inspect(Enum.sort(mixed(false), :desc))
    IO.inspect({Enum.max(mixed(true)), Enum.min(mixed(false)), Enum.max(mixed(false))})
    [x, y, _] = mixed(true)
    IO.inspect({x == y, x != y, x < y, x > y, x <= y, x >= y})
    IO.inspect({x == b, x > b, y == a, y < a, a == y, a > y, b == x, b < x})
    IO.inspect(Enum.sort_by([{a, "big"}, {b, "near"}], fn {n, _} -> n end))
    IO.inspect(Enum.filter(mixed(true), fn n -> n > b end))
    IO.inspect(Enum.filter(mixed(true), fn n -> n == b end))
    IO.inspect(Enum.filter(mixed(true), fn n -> n >= a end))
    IO.inspect(Enum.dedup([a, b, b]))
    IO.inspect({above(a, b), above(b, a), above(a - 1, b), above(3, 2.5), above(2.5, 3)})
    IO.inspect({pick(3), pick(2)})
    IO.inspect({first([a]) > b, first([a]) <= b, b < first([a]), b >= first([a]), first([]) > b, b < first([])})
    IO.inspect({first([b]) < a, first([b]) >= a, a > first([b]), a <= first([b])})
    IO.inspect(Enum.count([a, a - 1, a + 1], fn n -> n > b end))
    IO.inspect(Enum.find_index([b, 1.5], fn v -> v == a - 1 end))
    IO.inspect({a - b, a + 0.0 == b, a * 1.0 > b})
  end
end

ExactNumberCompare.main()
