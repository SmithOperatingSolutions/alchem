# A value that may be nil where a value of one of several kinds is taken:
# looked for in a written list of several kinds (in, not in, Enum.member?),
# taken out of one, added to one, compared with each, and given to a
# function of a clause for each kind. nil is the atom it is in Elixir: in no
# list that does not hold it, and taken by the clause for an atom. Each kind
# of value (a string, an integer, an atom, a float, a boolean), written as a
# call, a name, a map's field, Map.get and List.first; with the value there
# and with nil.

defmodule Main do
  def text(n), do: Map.get(%{1 => "x"}, n)
  def count(n), do: Map.get(%{1 => 5}, n)
  def tag(n), do: Map.get(%{1 => :other}, n)
  def ratio(n), do: Map.get(%{1 => 1.5}, n)
  def flag(n), do: Map.get(%{1 => true}, n)
  def kind(v) when is_binary(v), do: "text"
  def kind(v) when is_integer(v), do: "number"
  def kind(v) when is_float(v), do: "ratio"
  def kind(v) when is_boolean(v), do: "flag"
  def kind(v) when is_atom(v), do: "atom"

  # text_call-in-plain
  def go_1(n) do
    text(n) in [:other, "x", 5, 1.5, true]
  end

  # text_call-not_in-plain
  def go_2(n) do
    text(n) not in [:other, "x", 5, 1.5, true]
  end

  # text_call-member-plain
  def go_3(n) do
    Enum.member?([:other, "x", 5, 1.5, true], text(n))
  end

  # text_call-delete-plain
  def go_4(n) do
    List.delete([:other, "x", 5, 1.5, true], text(n))
  end

  # text_call-added-plain
  def go_5(n) do
    [:other, "x", 5, 1.5, true] ++ [text(n)]
  end

  # text_call-index-plain
  def go_6(n) do
    Enum.find_index([:other, "x", 5, 1.5, true], fn x -> x == text(n) end)
  end

  # text_call-clauses-plain
  def go_7(n) do
    {kind(1), kind("s"), kind(:a), kind(2.5), kind(false), kind(text(n))}
  end

  # count_call-in-plain
  def go_8(n) do
    count(n) in [:other, "x", 5, 1.5, true]
  end

  # count_call-not_in-plain
  def go_9(n) do
    count(n) not in [:other, "x", 5, 1.5, true]
  end

  # count_call-member-plain
  def go_10(n) do
    Enum.member?([:other, "x", 5, 1.5, true], count(n))
  end

  # count_call-delete-plain
  def go_11(n) do
    List.delete([:other, "x", 5, 1.5, true], count(n))
  end

  # count_call-added-plain
  def go_12(n) do
    [:other, "x", 5, 1.5, true] ++ [count(n)]
  end

  # count_call-index-plain
  def go_13(n) do
    Enum.find_index([:other, "x", 5, 1.5, true], fn x -> x == count(n) end)
  end

  # count_call-clauses-plain
  def go_14(n) do
    {kind(1), kind("s"), kind(:a), kind(2.5), kind(false), kind(count(n))}
  end

  # tag_call-in-plain
  def go_15(n) do
    tag(n) in [:other, "x", 5, 1.5, true]
  end

  # tag_call-not_in-plain
  def go_16(n) do
    tag(n) not in [:other, "x", 5, 1.5, true]
  end

  # tag_call-member-plain
  def go_17(n) do
    Enum.member?([:other, "x", 5, 1.5, true], tag(n))
  end

  # tag_call-delete-plain
  def go_18(n) do
    List.delete([:other, "x", 5, 1.5, true], tag(n))
  end

  # tag_call-added-plain
  def go_19(n) do
    [:other, "x", 5, 1.5, true] ++ [tag(n)]
  end

  # tag_call-index-plain
  def go_20(n) do
    Enum.find_index([:other, "x", 5, 1.5, true], fn x -> x == tag(n) end)
  end

  # tag_call-clauses-plain
  def go_21(n) do
    {kind(1), kind("s"), kind(:a), kind(2.5), kind(false), kind(tag(n))}
  end

  # ratio_call-in-plain
  def go_22(n) do
    ratio(n) in [:other, "x", 5, 1.5, true]
  end

  # ratio_call-not_in-plain
  def go_23(n) do
    ratio(n) not in [:other, "x", 5, 1.5, true]
  end

  # ratio_call-member-plain
  def go_24(n) do
    Enum.member?([:other, "x", 5, 1.5, true], ratio(n))
  end

  # ratio_call-delete-plain
  def go_25(n) do
    List.delete([:other, "x", 5, 1.5, true], ratio(n))
  end

  # ratio_call-added-plain
  def go_26(n) do
    [:other, "x", 5, 1.5, true] ++ [ratio(n)]
  end

  # ratio_call-index-plain
  def go_27(n) do
    Enum.find_index([:other, "x", 5, 1.5, true], fn x -> x == ratio(n) end)
  end

  # ratio_call-clauses-plain
  def go_28(n) do
    {kind(1), kind("s"), kind(:a), kind(2.5), kind(false), kind(ratio(n))}
  end

  # flag_call-in-plain
  def go_29(n) do
    flag(n) in [:other, "x", 5, 1.5, true]
  end

  # flag_call-not_in-plain
  def go_30(n) do
    flag(n) not in [:other, "x", 5, 1.5, true]
  end

  # flag_call-member-plain
  def go_31(n) do
    Enum.member?([:other, "x", 5, 1.5, true], flag(n))
  end

  # flag_call-delete-plain
  def go_32(n) do
    List.delete([:other, "x", 5, 1.5, true], flag(n))
  end

  # flag_call-added-plain
  def go_33(n) do
    [:other, "x", 5, 1.5, true] ++ [flag(n)]
  end

  # flag_call-index-plain
  def go_34(n) do
    Enum.find_index([:other, "x", 5, 1.5, true], fn x -> x == flag(n) end)
  end

  # flag_call-clauses-plain
  def go_35(n) do
    {kind(1), kind("s"), kind(:a), kind(2.5), kind(false), kind(flag(n))}
  end

  # text_named-in-plain
  def go_36(n) do
    v = text(n)
    v in [:other, "x", 5, 1.5, true]
  end

  # count_named-added-plain
  def go_37(n) do
    v = count(n)
    [:other, "x", 5, 1.5, true] ++ [v]
  end

  # tag_named-clauses-plain
  def go_38(n) do
    v = tag(n)
    {kind(1), kind("s"), kind(:a), kind(2.5), kind(false), kind(v)}
  end

  # count_field-in-plain
  def go_39(n) do
    m = %{a39: count(n), b: 1}
    m.a39 in [:other, "x", 5, 1.5, true]
  end

  # tag_field-added-plain
  def go_40(n) do
    m = %{a40: tag(n), b: 1}
    [:other, "x", 5, 1.5, true] ++ [m.a40]
  end

  # ratio_field-clauses-plain
  def go_41(n) do
    m = %{a41: ratio(n), b: 1}
    {kind(1), kind("s"), kind(:a), kind(2.5), kind(false), kind(m.a41)}
  end

  # tag_got-in-plain
  def go_42(n) do
    Map.get(%{1 => :other}, n) in [:other, "x", 5, 1.5, true]
  end

  # ratio_got-added-plain
  def go_43(n) do
    [:other, "x", 5, 1.5, true] ++ [Map.get(%{1 => 1.5}, n)]
  end

  # flag_got-clauses-plain
  def go_44(n) do
    {kind(1), kind("s"), kind(:a), kind(2.5), kind(false), kind(Map.get(%{1 => true}, n))}
  end

  # ratio_first-in-plain
  def go_45(n) do
    List.first(if n == 1, do: [1.5], else: []) in [:other, "x", 5, 1.5, true]
  end

  # flag_first-added-plain
  def go_46(n) do
    [:other, "x", 5, 1.5, true] ++ [List.first(if n == 1, do: [true], else: [])]
  end

  # text_first-clauses-plain
  def go_47(n) do
    {kind(1), kind("s"), kind(:a), kind(2.5), kind(false), kind(List.first(if n == 1, do: ["x"], else: []))}
  end

  # text_call-in-two
  def go_48(n) do
    text(n) in [:other, "x"]
  end

  # text_call-in-nil
  def go_49(n) do
    text(n) in [nil, "x"]
  end

  # text_call-delete-two
  def go_50(n) do
    List.delete([:other, "x"], text(n))
  end

  # text_call-delete-nil
  def go_51(n) do
    List.delete([nil, "x"], text(n))
  end

  # tag_call-in-two
  def go_52(n) do
    tag(n) in [:other, "x"]
  end

  def main() do
    IO.inspect({"go_1", go_1(1), go_1(2)})
    IO.inspect({"go_2", go_2(1), go_2(2)})
    IO.inspect({"go_3", go_3(1), go_3(2)})
    IO.inspect({"go_4", go_4(1), go_4(2)})
    IO.inspect({"go_5", go_5(1), go_5(2)})
    IO.inspect({"go_6", go_6(1), go_6(2)})
    IO.inspect({"go_7", go_7(1), go_7(2)})
    IO.inspect({"go_8", go_8(1), go_8(2)})
    IO.inspect({"go_9", go_9(1), go_9(2)})
    IO.inspect({"go_10", go_10(1), go_10(2)})
    IO.inspect({"go_11", go_11(1), go_11(2)})
    IO.inspect({"go_12", go_12(1), go_12(2)})
    IO.inspect({"go_13", go_13(1), go_13(2)})
    IO.inspect({"go_14", go_14(1), go_14(2)})
    IO.inspect({"go_15", go_15(1), go_15(2)})
    IO.inspect({"go_16", go_16(1), go_16(2)})
    IO.inspect({"go_17", go_17(1), go_17(2)})
    IO.inspect({"go_18", go_18(1), go_18(2)})
    IO.inspect({"go_19", go_19(1), go_19(2)})
    IO.inspect({"go_20", go_20(1), go_20(2)})
    IO.inspect({"go_21", go_21(1), go_21(2)})
    IO.inspect({"go_22", go_22(1), go_22(2)})
    IO.inspect({"go_23", go_23(1), go_23(2)})
    IO.inspect({"go_24", go_24(1), go_24(2)})
    IO.inspect({"go_25", go_25(1), go_25(2)})
    IO.inspect({"go_26", go_26(1), go_26(2)})
    IO.inspect({"go_27", go_27(1), go_27(2)})
    IO.inspect({"go_28", go_28(1), go_28(2)})
    IO.inspect({"go_29", go_29(1), go_29(2)})
    IO.inspect({"go_30", go_30(1), go_30(2)})
    IO.inspect({"go_31", go_31(1), go_31(2)})
    IO.inspect({"go_32", go_32(1), go_32(2)})
    IO.inspect({"go_33", go_33(1), go_33(2)})
    IO.inspect({"go_34", go_34(1), go_34(2)})
    IO.inspect({"go_35", go_35(1), go_35(2)})
    IO.inspect({"go_36", go_36(1), go_36(2)})
    IO.inspect({"go_37", go_37(1), go_37(2)})
    IO.inspect({"go_38", go_38(1), go_38(2)})
    IO.inspect({"go_39", go_39(1), go_39(2)})
    IO.inspect({"go_40", go_40(1), go_40(2)})
    IO.inspect({"go_41", go_41(1), go_41(2)})
    IO.inspect({"go_42", go_42(1), go_42(2)})
    IO.inspect({"go_43", go_43(1), go_43(2)})
    IO.inspect({"go_44", go_44(1), go_44(2)})
    IO.inspect({"go_45", go_45(1), go_45(2)})
    IO.inspect({"go_46", go_46(1), go_46(2)})
    IO.inspect({"go_47", go_47(1), go_47(2)})
    IO.inspect({"go_48", go_48(1), go_48(2)})
    IO.inspect({"go_49", go_49(1), go_49(2)})
    IO.inspect({"go_50", go_50(1), go_50(2)})
    IO.inspect({"go_51", go_51(1), go_51(2)})
    IO.inspect({"go_52", go_52(1), go_52(2)})
  end
end

Main.main()
