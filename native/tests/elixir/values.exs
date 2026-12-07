defmodule Values do
  defmodule Box do
    defstruct [:value]
  end

  def check(true), do: :ok
  def check(false), do: raise("assertion failed")

  def sign(n) do
    label = if (n > 0) do
      "positive"
    else
      if (n == 0) do
        "zero"
      else
        "negative"
      end
    end
    "#{n} is #{label}"
  end

  def size(xs) do
    count = case xs do
      [] ->
        0
      [_] ->
        1
      [_, _ | rest] ->
        (2 + length(rest))
    end
    case count do
      0 ->
        "empty"
      n when (n > 2) ->
        "many"
      _ ->
        "few"
    end
  end

  def member([], _) do
    false
  end

  def member([head | tail], wanted) do
    ((head == wanted) or member(tail, wanted))
  end

  def has(xs, wanted) do
    member(xs, wanted)
  end

  def same(left, right) do
    (left == right)
  end

  def index_of(xs, wanted) do
    case xs do
      [] ->
        nil
      [^wanted | _] ->
        0
      [_ | tail] ->
        case index_of(tail, wanted) do
          nil ->
            nil
          i ->
            (i + 1)
        end
    end
  end

  def main() do
    check((((sign(3) == "3 is positive") and (sign(0) == "0 is zero")) and (sign(-2) == "-2 is negative")))
    check(((size([1]) == "few") and (size(["a", "b", "c"]) == "many")))
    empty = []
    check((size(empty) == "empty"))
    total = (10 + if true do
      1
    else
      2
    end)
    check((total == 11))
    words = Enum.map([1, 2, 3], fn n ->
      if (rem(n, 2) == 0) do
        "even"
      else
        "odd"
      end
    end)
    check((words == ["odd", "even", "odd"]))
    picked = case {total, words} do
      {11, [first | _]} ->
        prefix = "got "
        (prefix <> first)
      _ ->
        "nothing"
    end
    check((picked == "got odd"))
    check((member([1, 2, 3], 2) and (not member(["a"], "b"))))
    check((member([%Box{value: 1}], %Box{value: 1}) and has([[1.5], [2.5]], [2.5])))
    check((same({1, "a"}, {1, "a"}) and (not same(1, nil))))
    check(((index_of(["a", "b", "c"], "c") == 2) and (index_of([1], 9) == nil)))
    IO.puts(if Enum.member?(words, "even") do
      "values ready"
    else
      "broken"
    end)
  end
end

Values.main()
