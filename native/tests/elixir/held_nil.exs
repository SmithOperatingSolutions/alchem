# The nil that is held among atoms, or among values of several kinds
# ([mode: nil, level: :high] and [a: 1, b: "x", c: nil]), as it is found:
# opts[:c], m["c"], Keyword.get, Map.get, List.last, List.first, Enum.at,
# Keyword.pop and Map.pop. It is nil as where there is no such key: == nil,
# != nil, is_nil, a nil arm of a case, a clause for nil, cond, and what is
# kept by Enum.reject(&is_nil/1) all find it, as Elixir's do. Each with the
# nil that is held, a value, and no such key.

defmodule Main do
  def opts(), do: [a: 1, b: "x", c: nil]
  def key(1), do: :c
  def key(2), do: :b
  def key(_), do: :zz
  def several(), do: [1, "x"] ++ [nil]
  def held(), do: Map.new([{"a", 1}, {"b", "x"}] ++ [{"c", nil}])
  def name(1), do: "c"
  def name(2), do: "b"
  def name(_), do: "zz"
  def modes(), do: [a: :one, b: :x, c: nil]
  def taken(1), do: 3
  def taken(2), do: 2
  def taken(_), do: 0
  def place(1), do: 2
  def place(2), do: 1
  def place(_), do: 9
  def told(nil), do: "nil"
  def told(_), do: "other"
  def asked(v) when is_nil(v), do: "nil"
  def asked(_), do: "other"
  def named(nil), do: "nil"
  def named(_), do: "other"
  def queried(v) when is_nil(v), do: "nil"
  def queried(_), do: "other"
  def got(n), do: Keyword.get(opts(), key(n))

  # kw_idx-eq
  def go_1(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        opts[:c] == nil
      2 ->
        opts[:b] == nil
      _ ->
        opts[:zz] == nil
    end
  end

  # kw_idx-ne
  def go_2(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        opts[:c] != nil
      2 ->
        opts[:b] != nil
      _ ->
        opts[:zz] != nil
    end
  end

  # kw_idx-eq_flipped
  def go_3(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        nil == opts[:c]
      2 ->
        nil == opts[:b]
      _ ->
        nil == opts[:zz]
    end
  end

  # kw_idx-is_nil
  def go_4(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        is_nil(opts[:c])
      2 ->
        is_nil(opts[:b])
      _ ->
        is_nil(opts[:zz])
    end
  end

  # kw_idx-eq_atom
  def go_5(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        opts[:c] == :nil
      2 ->
        opts[:b] == :nil
      _ ->
        opts[:zz] == :nil
    end
  end

  # kw_idx-eq_text
  def go_6(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        opts[:c] == "x"
      2 ->
        opts[:b] == "x"
      _ ->
        opts[:zz] == "x"
    end
  end

  # kw_idx-case_nil
  def go_7(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        case opts[:c] do
          nil -> "nil"
          _ -> "other"
        end
      2 ->
        case opts[:b] do
          nil -> "nil"
          _ -> "other"
        end
      _ ->
        case opts[:zz] do
          nil -> "nil"
          _ -> "other"
        end
    end
  end

  # kw_idx-case_guard
  def go_8(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        case opts[:c] do
          v when is_binary(v) -> v
          nil -> "nil"
          _ -> "other"
        end
      2 ->
        case opts[:b] do
          v when is_binary(v) -> v
          nil -> "nil"
          _ -> "other"
        end
      _ ->
        case opts[:zz] do
          v when is_binary(v) -> v
          nil -> "nil"
          _ -> "other"
        end
    end
  end

  # kw_idx-cond
  def go_9(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        cond do
          opts[:c] == nil -> "nil"
          true -> "other"
        end
      2 ->
        cond do
          opts[:b] == nil -> "nil"
          true -> "other"
        end
      _ ->
        cond do
          opts[:zz] == nil -> "nil"
          true -> "other"
        end
    end
  end

  # kw_idx-clause
  def go_10(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        told(opts[:c])
      2 ->
        told(opts[:b])
      _ ->
        told(opts[:zz])
    end
  end

  # kw_idx-clause_guard
  def go_11(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        asked(opts[:c])
      2 ->
        asked(opts[:b])
      _ ->
        asked(opts[:zz])
    end
  end

  # kw_idx-if
  def go_12(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        if opts[:c], do: "yes", else: "no"
      2 ->
        if opts[:b], do: "yes", else: "no"
      _ ->
        if opts[:zz], do: "yes", else: "no"
    end
  end

  # kw_idx-not
  def go_13(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        if !opts[:c], do: "yes", else: "no"
      2 ->
        if !opts[:b], do: "yes", else: "no"
      _ ->
        if !opts[:zz], do: "yes", else: "no"
    end
  end

  # kw_idx-or
  def go_14(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        inspect(opts[:c] || "d")
      2 ->
        inspect(opts[:b] || "d")
      _ ->
        inspect(opts[:zz] || "d")
    end
  end

  # kw_idx-and
  def go_15(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        inspect(opts[:c] && 1)
      2 ->
        inspect(opts[:b] && 1)
      _ ->
        inspect(opts[:zz] && 1)
    end
  end

  # kw_idx-inspect
  def go_16(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        inspect(opts[:c])
      2 ->
        inspect(opts[:b])
      _ ->
        inspect(opts[:zz])
    end
  end

  # kw_idx-interpolated
  def go_17(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        "<#{opts[:c]}>"
      2 ->
        "<#{opts[:b]}>"
      _ ->
        "<#{opts[:zz]}>"
    end
  end

  # kw_idx-reject
  def go_18(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        length(Enum.reject([opts[:c]], &is_nil/1))
      2 ->
        length(Enum.reject([opts[:b]], &is_nil/1))
      _ ->
        length(Enum.reject([opts[:zz]], &is_nil/1))
    end
  end

  # kw_idx-filter
  def go_19(n) do
    opts = [a: 1, b: "x", c: nil]
    case n do
      1 ->
        length(Enum.filter([opts[:c]], fn v -> v != nil end))
      2 ->
        length(Enum.filter([opts[:b]], fn v -> v != nil end))
      _ ->
        length(Enum.filter([opts[:zz]], fn v -> v != nil end))
    end
  end

  # atoms_idx-is_nil
  def go_20(n) do
    opts = [a: :one, b: :x, c: nil]
    case n do
      1 ->
        is_nil(opts[:c])
      2 ->
        is_nil(opts[:b])
      _ ->
        is_nil(opts[:zz])
    end
  end

  # atoms_idx-clause
  def go_21(n) do
    opts = [a: :one, b: :x, c: nil]
    case n do
      1 ->
        named(opts[:c])
      2 ->
        named(opts[:b])
      _ ->
        named(opts[:zz])
    end
  end

  # atoms_idx-clause_guard
  def go_22(n) do
    opts = [a: :one, b: :x, c: nil]
    case n do
      1 ->
        queried(opts[:c])
      2 ->
        queried(opts[:b])
      _ ->
        queried(opts[:zz])
    end
  end

  # atoms_idx-cond
  def go_23(n) do
    opts = [a: :one, b: :x, c: nil]
    case n do
      1 ->
        cond do
          opts[:c] == nil -> "nil"
          true -> "other"
        end
      2 ->
        cond do
          opts[:b] == nil -> "nil"
          true -> "other"
        end
      _ ->
        cond do
          opts[:zz] == nil -> "nil"
          true -> "other"
        end
    end
  end

  # atoms_idx-filter
  def go_24(n) do
    opts = [a: :one, b: :x, c: nil]
    case n do
      1 ->
        length(Enum.filter([opts[:c]], fn v -> v != nil end))
      2 ->
        length(Enum.filter([opts[:b]], fn v -> v != nil end))
      _ ->
        length(Enum.filter([opts[:zz]], fn v -> v != nil end))
    end
  end

  # kw_get-eq
  def go_25(n) do
    Keyword.get(opts(), key(n)) == nil
  end

  # kw_get-case_nil
  def go_26(n) do
    case Keyword.get(opts(), key(n)) do
      nil -> "nil"
      _ -> "other"
    end
  end

  # kw_named-eq
  def go_27(n) do
    v = Keyword.get(opts(), key(n))
    v == nil
  end

  # kw_named-case_nil
  def go_28(n) do
    v = Keyword.get(opts(), key(n))
    case v do
      nil -> "nil"
      _ -> "other"
    end
  end

  # kw_local-eq
  def go_29(n) do
    opts = [a: 1, b: "x", c: nil]
    Keyword.get(opts, key(n)) == nil
  end

  # kw_local-case_nil
  def go_30(n) do
    opts = [a: 1, b: "x", c: nil]
    case Keyword.get(opts, key(n)) do
      nil -> "nil"
      _ -> "other"
    end
  end

  # kw_fn-eq
  def go_31(n) do
    got(n) == nil
  end

  # kw_fn-case_nil
  def go_32(n) do
    case got(n) do
      nil -> "nil"
      _ -> "other"
    end
  end

  # list_last-eq
  def go_33(n) do
    List.last(Enum.take(several(), taken(n))) == nil
  end

  # list_last-case_nil
  def go_34(n) do
    case List.last(Enum.take(several(), taken(n))) do
      nil -> "nil"
      _ -> "other"
    end
  end

  # list_at-eq
  def go_35(n) do
    Enum.at(several(), place(n)) == nil
  end

  # list_at-case_nil
  def go_36(n) do
    case Enum.at(several(), place(n)) do
      nil -> "nil"
      _ -> "other"
    end
  end

  # list_first-eq
  def go_37(n) do
    List.first(Enum.drop(several(), place(n))) == nil
  end

  # list_first-case_nil
  def go_38(n) do
    case List.first(Enum.drop(several(), place(n))) do
      nil -> "nil"
      _ -> "other"
    end
  end

  # map_get-eq
  def go_39(n) do
    Map.get(held(), name(n)) == nil
  end

  # map_get-case_nil
  def go_40(n) do
    case Map.get(held(), name(n)) do
      nil -> "nil"
      _ -> "other"
    end
  end

  # map_idx-eq
  def go_41(n) do
    m = held()
    case n do
      1 ->
        m["c"] == nil
      2 ->
        m["b"] == nil
      _ ->
        m["zz"] == nil
    end
  end

  # map_idx-case_nil
  def go_42(n) do
    m = held()
    case n do
      1 ->
        case m["c"] do
          nil -> "nil"
          _ -> "other"
        end
      2 ->
        case m["b"] do
          nil -> "nil"
          _ -> "other"
        end
      _ ->
        case m["zz"] do
          nil -> "nil"
          _ -> "other"
        end
    end
  end

  # kw_pop-eq
  def go_43(n) do
    {v, _} = Keyword.pop(opts(), key(n))
    v == nil
  end

  # kw_pop-case_nil
  def go_44(n) do
    {v, _} = Keyword.pop(opts(), key(n))
    case v do
      nil -> "nil"
      _ -> "other"
    end
  end

  # map_pop-eq
  def go_45(n) do
    {v, _} = Map.pop(held(), name(n))
    v == nil
  end

  # map_pop-case_nil
  def go_46(n) do
    {v, _} = Map.pop(held(), name(n))
    case v do
      nil -> "nil"
      _ -> "other"
    end
  end

  # atoms_get-eq
  def go_47(n) do
    Keyword.get(modes(), key(n)) == nil
  end

  # atoms_get-case_nil
  def go_48(n) do
    case Keyword.get(modes(), key(n)) do
      nil -> "nil"
      _ -> "other"
    end
  end

  # atoms_named-eq
  def go_49(n) do
    v = Keyword.get(modes(), key(n))
    v == nil
  end

  # atoms_named-case_nil
  def go_50(n) do
    v = Keyword.get(modes(), key(n))
    case v do
      nil -> "nil"
      _ -> "other"
    end
  end

  # atoms_idx-eq
  def go_51(n) do
    opts = [a: :one, b: :x, c: nil]
    case n do
      1 ->
        opts[:c] == nil
      2 ->
        opts[:b] == nil
      _ ->
        opts[:zz] == nil
    end
  end

  # atoms_idx-case_nil
  def go_52(n) do
    opts = [a: :one, b: :x, c: nil]
    case n do
      1 ->
        case opts[:c] do
          nil -> "nil"
          _ -> "other"
        end
      2 ->
        case opts[:b] do
          nil -> "nil"
          _ -> "other"
        end
      _ ->
        case opts[:zz] do
          nil -> "nil"
          _ -> "other"
        end
    end
  end

  # atoms_map_idx-eq
  def go_53(n) do
    m = %{"a" => :one, "b" => :x, "c" => nil}
    case n do
      1 ->
        m["c"] == nil
      2 ->
        m["b"] == nil
      _ ->
        m["zz"] == nil
    end
  end

  # atoms_map_idx-case_nil
  def go_54(n) do
    m = %{"a" => :one, "b" => :x, "c" => nil}
    case n do
      1 ->
        case m["c"] do
          nil -> "nil"
          _ -> "other"
        end
      2 ->
        case m["b"] do
          nil -> "nil"
          _ -> "other"
        end
      _ ->
        case m["zz"] do
          nil -> "nil"
          _ -> "other"
        end
    end
  end

  # atoms_pop-eq
  def go_55(n) do
    {v, _} = Keyword.pop(modes(), key(n))
    v == nil
  end

  # atoms_pop-case_nil
  def go_56(n) do
    {v, _} = Keyword.pop(modes(), key(n))
    case v do
      nil -> "nil"
      _ -> "other"
    end
  end

  # atoms_last-eq
  def go_57(n) do
    List.last(Enum.take([:one, :x, nil], taken(n))) == nil
  end

  # atoms_last-case_nil
  def go_58(n) do
    case List.last(Enum.take([:one, :x, nil], taken(n))) do
      nil -> "nil"
      _ -> "other"
    end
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
    IO.inspect({"go_49", go_49(1), go_49(2), go_49(3)})
    IO.inspect({"go_50", go_50(1), go_50(2), go_50(3)})
    IO.inspect({"go_51", go_51(1), go_51(2), go_51(3)})
    IO.inspect({"go_52", go_52(1), go_52(2), go_52(3)})
    IO.inspect({"go_53", go_53(1), go_53(2), go_53(3)})
    IO.inspect({"go_54", go_54(1), go_54(2), go_54(3)})
    IO.inspect({"go_55", go_55(1), go_55(2), go_55(3)})
    IO.inspect({"go_56", go_56(1), go_56(2), go_56(3)})
    IO.inspect({"go_57", go_57(1), go_57(2), go_57(3)})
    IO.inspect({"go_58", go_58(1), go_58(2), go_58(3)})
  end
end

Main.main()
