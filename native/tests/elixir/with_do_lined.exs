# A with whose do: is a keyword, in each layout Elixir takes: all on one
# line, the do: on a line of its own under the clauses, the value on the
# line after its do:, and in brackets over several lines. For a clause of a
# tuple, of a fetch, of a value that may be nil, of an atom and of a
# binding, with a guard and without, one clause and two, with an else and
# without; as a function's value, bound to a name, given to a function and
# as the value of a def written with do:.

defmodule Main do
  def get(n), do: if(n > 2, do: {:error, n}, else: {:ok, n})
  def status(n), do: if(n > 1, do: :error, else: :ok)

  # tuple-plain-last-value_next
  def go_1(n) do
    with {:ok, v} <- get(n),
         do:
           v
  end

  # tuple-else-last-lined
  def go_2(n) do
    with {:ok, v} <- get(n),
         do: v,
         else: (_ -> :other)
  end

  # tuple-else-named-do_next
  def go_3(n) do
    r = with {:ok, v} <- get(n),
             do: v, else: (_ -> :other)
    r
  end

  # tuple-else-named-bracketed
  def go_4(n) do
    r = with(
          {:ok, v} <- get(n),
          do: v,
          else: (_ -> :other)
        )
    r
  end

  # tuple_guard-plain-last-do_next
  def go_5(n) do
    with {:ok, v} when v > 1 <- get(n),
         do: v
  end

  # tuple_guard-else-last-value_next
  def go_6(n) do
    with {:ok, v} when v > 1 <- get(n),
         do:
           v,
         else: (_ -> :other)
  end

  # tuple_guard-else-named-lined
  def go_7(n) do
    r = with {:ok, v} when v > 1 <- get(n),
             do: v,
             else: (_ -> :other)
    r
  end

  # tuple_guard-else-keyword-bracketed
  def go_8(n),
    do:
      (with(
         {:ok, v} when v > 1 <- get(n),
         do: v,
         else: (_ -> :other)
       ))

  # fetch-plain-last-lined
  def go_9(n) do
    with {:ok, v} <- Map.fetch(%{1 => "x", 2 => "y"}, n),
         do: v
  end

  # fetch-plain-named-do_next
  def go_10(n) do
    r = with {:ok, v} <- Map.fetch(%{1 => "x", 2 => "y"}, n),
             do: v
    r
  end

  # fetch-else-last-value_next
  def go_11(n) do
    with {:ok, v} <- Map.fetch(%{1 => "x", 2 => "y"}, n),
         do:
           v,
         else: (_ -> :other)
  end

  # fetch-else-keyword-bracketed
  def go_12(n),
    do:
      (with(
         {:ok, v} <- Map.fetch(%{1 => "x", 2 => "y"}, n),
         do: v,
         else: (_ -> :other)
       ))

  # fetch_guard-plain-last-bracketed
  def go_13(n) do
    with(
      {:ok, v} when v != "x" <- Map.fetch(%{1 => "x", 2 => "y"}, n),
      do: v
    )
  end

  # fetch_guard-pair-last-value_next
  def go_14(n) do
    with {:ok, v} when v != "x" <- Map.fetch(%{1 => "x", 2 => "y"}, n),
         do:
           {:got, v}
  end

  # fetch_guard-else-last-lined
  def go_15(n) do
    with {:ok, v} when v != "x" <- Map.fetch(%{1 => "x", 2 => "y"}, n),
         do: v,
         else: (_ -> :other)
  end

  # fetch_guard-else-named-do_next
  def go_16(n) do
    r = with {:ok, v} when v != "x" <- Map.fetch(%{1 => "x", 2 => "y"}, n),
             do: v, else: (_ -> :other)
    r
  end

  # maybe-plain-last-value_next
  def go_17(n) do
    with v when is_binary(v) <- Map.get(%{1 => "x", 2 => "y"}, n),
         do:
           v
  end

  # maybe-plain-last-bracketed
  def go_18(n) do
    with(
      v when is_binary(v) <- Map.get(%{1 => "x", 2 => "y"}, n),
      do: v
    )
  end

  # maybe-pair-last-do_next
  def go_19(n) do
    with v when is_binary(v) <- Map.get(%{1 => "x", 2 => "y"}, n),
         do: {:got, v}
  end

  # maybe-else-last-lined
  def go_20(n) do
    with v when is_binary(v) <- Map.get(%{1 => "x", 2 => "y"}, n),
         do: v,
         else: (_ -> :other)
  end

  # maybe_map-plain-last-bracketed
  def go_21(n) do
    with(
      %{a: v} <- Map.get(%{1 => %{a: 1}, 2 => %{a: 2}}, n),
      do: v
    )
  end

  # maybe_map-pair-last-value_next
  def go_22(n) do
    with %{a: v} <- Map.get(%{1 => %{a: 1}, 2 => %{a: 2}}, n),
         do:
           {:got, v}
  end

  # maybe_map-else-last-lined
  def go_23(n) do
    with %{a: v} <- Map.get(%{1 => %{a: 1}, 2 => %{a: 2}}, n),
         do: v,
         else: (_ -> :other)
  end

  # maybe_map-else-named-do_next
  def go_24(n) do
    r = with %{a: v} <- Map.get(%{1 => %{a: 1}, 2 => %{a: 2}}, n),
             do: v, else: (_ -> :other)
    r
  end

  # two_fetch-plain-named-lined
  def go_25(n) do
    r = with {:ok, m} <- Map.fetch(%{1 => %{a: "x"}, 2 => %{b: "y"}}, n),
             {:ok, v} <- Map.fetch(m, :a),
             do: v
    r
  end

  # two_fetch-plain-keyword-bracketed
  def go_26(n),
    do:
      (with(
         {:ok, m} <- Map.fetch(%{1 => %{a: "x"}, 2 => %{b: "y"}}, n),
         {:ok, v} <- Map.fetch(m, :a),
         do: v
       ))

  # two_fetch-else-last-do_next
  def go_27(n) do
    with {:ok, m} <- Map.fetch(%{1 => %{a: "x"}, 2 => %{b: "y"}}, n), {:ok, v} <- Map.fetch(m, :a),
         do: v, else: (_ -> :other)
  end

  # two_fetch-else-named-value_next
  def go_28(n) do
    r = with {:ok, m} <- Map.fetch(%{1 => %{a: "x"}, 2 => %{b: "y"}}, n),
             {:ok, v} <- Map.fetch(m, :a),
             do:
               v,
             else: (_ -> :other)
    r
  end

  # two_guard_last-plain-last-bracketed
  def go_29(n) do
    with(
      {:ok, m} <- Map.fetch(%{1 => %{a: "x"}, 2 => %{a: "y"}}, n),
      {:ok, v} when v != "x" <- Map.fetch(m, :a),
      do: v
    )
  end

  # two_guard_last-pair-last-value_next
  def go_30(n) do
    with {:ok, m} <- Map.fetch(%{1 => %{a: "x"}, 2 => %{a: "y"}}, n),
         {:ok, v} when v != "x" <- Map.fetch(m, :a),
         do:
           {:got, v}
  end

  # two_guard_last-else-last-lined
  def go_31(n) do
    with {:ok, m} <- Map.fetch(%{1 => %{a: "x"}, 2 => %{a: "y"}}, n),
         {:ok, v} when v != "x" <- Map.fetch(m, :a),
         do: v,
         else: (_ -> :other)
  end

  # two_guard_last-else-named-do_next
  def go_32(n) do
    r = with {:ok, m} <- Map.fetch(%{1 => %{a: "x"}, 2 => %{a: "y"}}, n), {:ok, v} when v != "x" <- Map.fetch(m, :a),
             do: v, else: (_ -> :other)
    r
  end

  # two_guard_first-else-last-lined
  def go_33(n) do
    with {:ok, k} when k > 1 <- get(n),
         {:ok, v} <- Map.fetch(%{1 => "x", 2 => "y"}, k),
         do: v,
         else: (_ -> :other)
  end

  # two_guard_first-else-last-value_next
  def go_34(n) do
    with {:ok, k} when k > 1 <- get(n),
         {:ok, v} <- Map.fetch(%{1 => "x", 2 => "y"}, k),
         do:
           v,
         else: (_ -> :other)
  end

  # two_guard_first-else-named-do_next
  def go_35(n) do
    r = with {:ok, k} when k > 1 <- get(n), {:ok, v} <- Map.fetch(%{1 => "x", 2 => "y"}, k),
             do: v, else: (_ -> :other)
    r
  end

  # two_guard_first-else-named-bracketed
  def go_36(n) do
    r = with(
          {:ok, k} when k > 1 <- get(n),
          {:ok, v} <- Map.fetch(%{1 => "x", 2 => "y"}, k),
          do: v,
          else: (_ -> :other)
        )
    r
  end

  # value_guard-plain-last-value_next
  def go_37(n) do
    with v when v > 1 <- n,
         do:
           v
  end

  # value_guard-plain-named-bracketed
  def go_38(n) do
    r = with(
          v when v > 1 <- n,
          do: v
        )
    r
  end

  # value_guard-else-last-lined
  def go_39(n) do
    with v when v > 1 <- n,
         do: v,
         else: (_ -> :other)
  end

  # value_guard-else-named-do_next
  def go_40(n) do
    r = with v when v > 1 <- n,
             do: v, else: (_ -> :other)
    r
  end

  # atom-else-named-lined
  def go_41(n) do
    r = with :ok <- status(n),
             do: n,
             else: (_ -> :other)
    r
  end

  # atom-else-named-do_next
  def go_42(n) do
    r = with :ok <- status(n),
             do: n, else: (_ -> :other)
    r
  end

  # atom-else-named-value_next
  def go_43(n) do
    r = with :ok <- status(n),
             do:
               n,
             else: (_ -> :other)
    r
  end

  # atom-else-named-bracketed
  def go_44(n) do
    r = with(
          :ok <- status(n),
          do: n,
          else: (_ -> :other)
        )
    r
  end

  # bound-plain-last-lined
  def go_45(n) do
    with {:ok, k} <- get(n),
         v = k * 2,
         do: v
  end

  # bound-plain-last-bracketed
  def go_46(n) do
    with(
      {:ok, k} <- get(n),
      v = k * 2,
      do: v
    )
  end

  # bound-else-last-do_next
  def go_47(n) do
    with {:ok, k} <- get(n), v = k * 2,
         do: v, else: (_ -> :other)
  end

  # bound-else-named-value_next
  def go_48(n) do
    r = with {:ok, k} <- get(n),
             v = k * 2,
             do:
               v,
             else: (_ -> :other)
    r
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
    IO.inspect({"go_36", go_36(1), go_36(2), go_36(3)})
    IO.inspect({"go_37", go_37(1), go_37(2), go_37(3)})
    IO.inspect({"go_38", go_38(1), go_38(2), go_38(3)})
    IO.inspect({"go_39", go_39(1), go_39(2), go_39(3)})
    IO.inspect({"go_40", go_40(1), go_40(2), go_40(3)})
    IO.inspect({"go_41", go_41(1), go_41(2), go_41(3)})
    IO.inspect({"go_42", go_42(1), go_42(2), go_42(3)})
    IO.inspect({"go_43", go_43(1), go_43(2), go_43(3)})
    IO.inspect({"go_44", go_44(1), go_44(2), go_44(3)})
    IO.inspect({"go_45", go_45(1), go_45(2), go_45(3)})
    IO.inspect({"go_46", go_46(1), go_46(2), go_46(3)})
    IO.inspect({"go_47", go_47(1), go_47(2), go_47(3)})
    IO.inspect({"go_48", go_48(1), go_48(2), go_48(3)})
  end
end

Main.main()
