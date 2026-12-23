# The atoms :none and :some and the tuple {:some, 5} where a value that may
# be nil is expected: an atom and a tuple like any other, as Elixir has
# them, never nil and never the value. In the arm of a case, of an if and
# of a with's else, after ||, given to a function, in a list and in a
# tuple, and as the pattern of a case, a with, a function's clause and a
# match; each with the value there, nil, and not asked for.

defmodule Main do
  def text(n), do: Map.get(%{1 => "x"}, n)
  def count(n), do: Map.get(%{1 => 5}, n)
  def shown(v), do: if(v == nil, do: "nil", else: inspect(v))

  # text-case_arm-none
  def go_1(n) do
    case n do
      1 -> "x"
      2 -> nil
      _ -> :none
    end
  end

  # text-case_arm-some
  def go_2(n) do
    case n do
      1 -> "x"
      2 -> nil
      _ -> :some
    end
  end

  # text-case_arm_first-none
  def go_3(n) do
    case n do
      1 -> :none
      2 -> nil
      _ -> "x"
    end
  end

  # text-case_arm_first-some
  def go_4(n) do
    case n do
      1 -> :some
      2 -> nil
      _ -> "x"
    end
  end

  # text-if_else-none
  def go_5(n) do
    if n > 1, do: :none, else: text(n)
  end

  # text-if_else-some
  def go_6(n) do
    if n > 1, do: :some, else: text(n)
  end

  # text-if_then-none
  def go_7(n) do
    if n > 1, do: text(n), else: :none
  end

  # text-if_then-some
  def go_8(n) do
    if n > 1, do: text(n), else: :some
  end

  # text-with_else-none
  def go_9(n) do
    with v when is_binary(v) <- text(n), do: v, else: (_ -> :none)
  end

  # text-with_else-some
  def go_10(n) do
    with v when is_binary(v) <- text(n), do: v, else: (_ -> :some)
  end

  # text-in_list-none
  def go_11(n) do
    [text(n), :none]
  end

  # text-in_list-some
  def go_12(n) do
    [text(n), :some]
  end

  # text-in_tuple-none
  def go_13(n) do
    {text(n), :none}
  end

  # text-in_tuple-some
  def go_14(n) do
    {text(n), :some}
  end

  # count-case_arm-none
  def go_15(n) do
    case n do
      1 -> 5
      2 -> nil
      _ -> :none
    end
  end

  # count-case_arm-some
  def go_16(n) do
    case n do
      1 -> 5
      2 -> nil
      _ -> :some
    end
  end

  # count-case_arm-some_t
  def go_17(n) do
    case n do
      1 -> 5
      2 -> nil
      _ -> {:some, 5}
    end
  end

  # count-case_arm_first-none
  def go_18(n) do
    case n do
      1 -> :none
      2 -> nil
      _ -> 5
    end
  end

  # count-case_arm_first-some
  def go_19(n) do
    case n do
      1 -> :some
      2 -> nil
      _ -> 5
    end
  end

  # count-case_arm_first-some_t
  def go_20(n) do
    case n do
      1 -> {:some, 5}
      2 -> nil
      _ -> 5
    end
  end

  # count-if_else-none
  def go_21(n) do
    if n > 1, do: :none, else: count(n)
  end

  # count-if_else-some
  def go_22(n) do
    if n > 1, do: :some, else: count(n)
  end

  # count-if_else-some_t
  def go_23(n) do
    if n > 1, do: {:some, 5}, else: count(n)
  end

  # count-if_then-none
  def go_24(n) do
    if n > 1, do: count(n), else: :none
  end

  # count-if_then-some
  def go_25(n) do
    if n > 1, do: count(n), else: :some
  end

  # count-if_then-some_t
  def go_26(n) do
    if n > 1, do: count(n), else: {:some, 5}
  end

  # count-with_else-none
  def go_27(n) do
    with v when is_integer(v) <- count(n), do: v, else: (_ -> :none)
  end

  # count-with_else-some
  def go_28(n) do
    with v when is_integer(v) <- count(n), do: v, else: (_ -> :some)
  end

  # count-with_else-some_t
  def go_29(n) do
    with v when is_integer(v) <- count(n), do: v, else: (_ -> {:some, 5})
  end

  # count-in_list-none
  def go_30(n) do
    [count(n), :none]
  end

  # count-in_list-some
  def go_31(n) do
    [count(n), :some]
  end

  # count-in_list-some_t
  def go_32(n) do
    [count(n), {:some, 5}]
  end

  # count-in_tuple-none
  def go_33(n) do
    {count(n), :none}
  end

  # count-in_tuple-some
  def go_34(n) do
    {count(n), :some}
  end

  # count-in_tuple-some_t
  def go_35(n) do
    {count(n), {:some, 5}}
  end

  def main() do
    IO.inspect({"go_1", go_1(1), go_1(2), go_1(3)})
    IO.inspect({"go_2", go_2(1), go_2(2), go_2(3)})
    IO.inspect({"go_3", go_3(1), go_3(2), go_3(3)})
    IO.inspect({"go_4", go_4(1), go_4(2), go_4(3)})
    IO.inspect({"go_5", go_5(1), go_5(2), go_5(3)})
    IO.inspect({"go_6", go_6(1), go_6(2), go_6(3)})
    IO.inspect({"go_7", go_7(1), go_7(2), go_7(3)})
    IO.inspect({"go_8", go_8(1), go_8(2), go_8(3)})
    IO.inspect({"go_9", go_9(1), go_9(2), go_9(3)})
    IO.inspect({"go_10", go_10(1), go_10(2), go_10(3)})
    IO.inspect({"go_11", go_11(1), go_11(2), go_11(3)})
    IO.inspect({"go_12", go_12(1), go_12(2), go_12(3)})
    IO.inspect({"go_13", go_13(1), go_13(2), go_13(3)})
    IO.inspect({"go_14", go_14(1), go_14(2), go_14(3)})
    IO.inspect({"go_15", go_15(1), go_15(2), go_15(3)})
    IO.inspect({"go_16", go_16(1), go_16(2), go_16(3)})
    IO.inspect({"go_17", go_17(1), go_17(2), go_17(3)})
    IO.inspect({"go_18", go_18(1), go_18(2), go_18(3)})
    IO.inspect({"go_19", go_19(1), go_19(2), go_19(3)})
    IO.inspect({"go_20", go_20(1), go_20(2), go_20(3)})
    IO.inspect({"go_21", go_21(1), go_21(2), go_21(3)})
    IO.inspect({"go_22", go_22(1), go_22(2), go_22(3)})
    IO.inspect({"go_23", go_23(1), go_23(2), go_23(3)})
    IO.inspect({"go_24", go_24(1), go_24(2), go_24(3)})
    IO.inspect({"go_25", go_25(1), go_25(2), go_25(3)})
    IO.inspect({"go_26", go_26(1), go_26(2), go_26(3)})
    IO.inspect({"go_27", go_27(1), go_27(2), go_27(3)})
    IO.inspect({"go_28", go_28(1), go_28(2), go_28(3)})
    IO.inspect({"go_29", go_29(1), go_29(2), go_29(3)})
    IO.inspect({"go_30", go_30(1), go_30(2), go_30(3)})
    IO.inspect({"go_31", go_31(1), go_31(2), go_31(3)})
    IO.inspect({"go_32", go_32(1), go_32(2), go_32(3)})
    IO.inspect({"go_33", go_33(1), go_33(2), go_33(3)})
    IO.inspect({"go_34", go_34(1), go_34(2), go_34(3)})
    IO.inspect({"go_35", go_35(1), go_35(2), go_35(3)})
  end
end

Main.main()
