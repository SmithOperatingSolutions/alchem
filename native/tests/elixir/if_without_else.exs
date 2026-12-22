defmodule IfWithoutElse do
  @moduledoc "An if without an else gives nil wherever it stands: #605."

  def nested(n) do
    x = if n > 0, do: if(n == 1, do: "one")
    IO.inspect(x)
    y = if n > 0, do: Enum.map([1, 2], fn k -> if k == n, do: k end), else: []
    IO.inspect(y)
    z = if n == 1, do: nil, else: n
    IO.inspect([4, z])
  end

  def last(n) do
    if n == 1, do: Enum.sum([n, 2])
  end

  def go1(n) do
    x = if(n == 1, do: n * 2)
    IO.inspect(x)
    :ok
  end

  def go2(n) do
    x = if n == 1 do
      Enum.map([1], fn x -> x + n end)
    end
    IO.inspect(x)
    :ok
  end

  def go3(n) do
    x = unless(n == 2, do: "s#{n}")
    IO.inspect(x)
    :ok
  end

  def go4(n) do
    x = if n == 1, do: IO.puts("p#{n}")
    IO.inspect(x)
    :ok
  end

  def go5(n) do
    x = if(n == 1, do: {n, :t})
    IO.inspect(x)
    :ok
  end

  def go6(n) do
    x = if n == 1 do
      [n] |> Enum.sum()
    end
    IO.inspect(x)
    :ok
  end

  def go7(n) do
    x = unless(n == 2, do: Enum.map([1], fn x ->
        x + n
      end))
    IO.inspect(x)
    :ok
  end

  def go8(n) do
    IO.inspect(if n == 1 do
      n * 2
    end)
    :ok
  end

  def go9(n) do
    IO.inspect(unless(n == 2, do: Enum.map([1], fn x -> x + n end)))
    :ok
  end

  def go10(n) do
    IO.inspect(if(n == 1, do: "s#{n}"))
    :ok
  end

  def go11(n) do
    IO.inspect(if(n == 1, do: IO.puts("p#{n}")))
    :ok
  end

  def go12(n) do
    IO.inspect(if n == 1 do
      {n, :t}
    end)
    :ok
  end

  def go13(n) do
    IO.inspect(unless(n == 2, do: [n] |> Enum.sum()))
    :ok
  end

  def go14(n) do
    IO.inspect(if(n == 1, do: Enum.map([1], fn x ->
        x + n
      end)))
    :ok
  end

  def go15(n) do
    IO.inspect([unless(n == 2, do: n * 2)])
    :ok
  end

  def go16(n) do
    IO.inspect([if(n == 1, do: Enum.map([1], fn x -> x + n end))])
    :ok
  end

  def go17(n) do
    IO.inspect([if(n == 1, do: "s#{n}")])
    :ok
  end

  def go18(n) do
    IO.inspect([if n == 1 do
      IO.puts("p#{n}")
    end])
    :ok
  end

  def go19(n) do
    IO.inspect([unless(n == 2, do: {n, :t})])
    :ok
  end

  def go20(n) do
    IO.inspect([if(n == 1, do: [n] |> Enum.sum())])
    :ok
  end

  def go21(n) do
    IO.inspect([if(n == 1, do: Enum.map([1], fn x ->
        x + n
      end))])
    :ok
  end

  def go22(n) do
    IO.inspect([7, if(n == 1, do: n * 2)])
    :ok
  end

  def go23(n) do
    IO.inspect([[7], if(n == 1, do: Enum.map([1], fn x -> x + n end))])
    :ok
  end

  def go24(n) do
    IO.inspect(["z", if n == 1 do
      "s#{n}"
    end])
    :ok
  end

  def go25(n) do
    IO.inspect([:z, unless(n == 2, do: IO.puts("p#{n}"))])
    :ok
  end

  def go26(n) do
    IO.inspect([{7, :t}, if(n == 1, do: {n, :t})])
    :ok
  end

  def go27(n) do
    IO.inspect([7, if(n == 1, do: [n] |> Enum.sum())])
    :ok
  end

  def go28(n) do
    IO.inspect([[7], if n == 1 do
      Enum.map([1], fn x ->
        x + n
      end)
    end])
    :ok
  end

  def go29(n) do
    IO.inspect({if(n == 1, do: n * 2), 5})
    :ok
  end

  def go30(n) do
    IO.inspect({if n == 1 do
      Enum.map([1], fn x -> x + n end)
    end, 5})
    :ok
  end

  def go31(n) do
    IO.inspect({unless(n == 2, do: "s#{n}"), 5})
    :ok
  end

  def go32(n) do
    IO.inspect({if(n == 1, do: IO.puts("p#{n}")), 5})
    :ok
  end

  def go33(n) do
    IO.inspect({if(n == 1, do: {n, :t}), 5})
    :ok
  end

  def go34(n) do
    IO.inspect({if n == 1 do
      [n] |> Enum.sum()
    end, 5})
    :ok
  end

  def go35(n) do
    IO.inspect({unless(n == 2, do: Enum.map([1], fn x ->
        x + n
      end)), 5})
    :ok
  end

  def go36(n) do
    IO.inspect(%{a: if n == 1 do
      n * 2
    end})
    :ok
  end

  def go37(n) do
    IO.inspect(%{a: unless(n == 2, do: Enum.map([1], fn x -> x + n end))})
    :ok
  end

  def go38(n) do
    IO.inspect(%{a: if(n == 1, do: "s#{n}")})
    :ok
  end

  def go39(n) do
    IO.inspect(%{a: if(n == 1, do: IO.puts("p#{n}"))})
    :ok
  end

  def go40(n) do
    IO.inspect(%{a: if n == 1 do
      {n, :t}
    end})
    :ok
  end

  def go41(n) do
    IO.inspect(%{a: unless(n == 2, do: [n] |> Enum.sum())})
    :ok
  end

  def go42(n) do
    IO.inspect(%{a: if(n == 1, do: Enum.map([1], fn x ->
        x + n
      end))})
    :ok
  end

  def go43(n) do
    if n == 1 do
      n * 2
    end |> IO.inspect()
    :ok
  end

  def go44(n) do
    if n == 1 do
      Enum.map([1], fn x -> x + n end)
    end |> IO.inspect()
    :ok
  end

  def go45(n) do
    if n == 1 do
      "s#{n}"
    end |> IO.inspect()
    :ok
  end

  def go46(n) do
    if n == 1 do
      IO.puts("p#{n}")
    end |> IO.inspect()
    :ok
  end

  def go47(n) do
    if n == 1 do
      {n, :t}
    end |> IO.inspect()
    :ok
  end

  def go48(n) do
    if n == 1 do
      [n] |> Enum.sum()
    end |> IO.inspect()
    :ok
  end

  def go49(n) do
    if n == 1 do
      Enum.map([1], fn x ->
        x + n
      end)
    end |> IO.inspect()
    :ok
  end

  def go50(n) do
    r = case n do
      1 -> if n == 1, do: n * 2
      _ -> 7
    end
    IO.inspect(r)
    :ok
  end

  def go51(n) do
    r = case n do
      1 -> if(n == 1, do: Enum.map([1], fn x -> x + n end))
      _ -> [7]
    end
    IO.inspect(r)
    :ok
  end

  def go52(n) do
    r = case n do
      1 -> if n == 1 do
      "s#{n}"
    end
      _ -> "z"
    end
    IO.inspect(r)
    :ok
  end

  def go53(n) do
    r = case n do
      1 -> unless(n == 2, do: IO.puts("p#{n}"))
      _ -> :z
    end
    IO.inspect(r)
    :ok
  end

  def go54(n) do
    r = case n do
      1 -> if n == 1, do: {n, :t}
      _ -> {7, :t}
    end
    IO.inspect(r)
    :ok
  end

  def go55(n) do
    r = case n do
      1 -> if(n == 1, do: [n] |> Enum.sum())
      _ -> 7
    end
    IO.inspect(r)
    :ok
  end

  def go56(n) do
    r = case n do
      1 -> if n == 1 do
      Enum.map([1], fn x ->
        x + n
      end)
    end
      _ -> [7]
    end
    IO.inspect(r)
    :ok
  end

  def go57(n) do
    r = cond do
      n == 1 -> if(n == 1, do: n * 2)
      true -> 7
    end
    IO.inspect(r)
    :ok
  end

  def go58(n) do
    r = cond do
      n == 1 -> if n == 1 do
      Enum.map([1], fn x -> x + n end)
    end
      true -> [7]
    end
    IO.inspect(r)
    :ok
  end

  def go59(n) do
    r = cond do
      n == 1 -> unless(n == 2, do: "s#{n}")
      true -> "z"
    end
    IO.inspect(r)
    :ok
  end

  def go60(n) do
    r = cond do
      n == 1 -> if n == 1, do: IO.puts("p#{n}")
      true -> :z
    end
    IO.inspect(r)
    :ok
  end

  def go61(n) do
    r = cond do
      n == 1 -> if(n == 1, do: {n, :t})
      true -> {7, :t}
    end
    IO.inspect(r)
    :ok
  end

  def go62(n) do
    r = cond do
      n == 1 -> if n == 1 do
      [n] |> Enum.sum()
    end
      true -> 7
    end
    IO.inspect(r)
    :ok
  end

  def go63(n) do
    r = cond do
      n == 1 -> unless(n == 2, do: Enum.map([1], fn x ->
        x + n
      end))
      true -> [7]
    end
    IO.inspect(r)
    :ok
  end

  def go64(n) do
    f = fn -> if n == 1 do
      n * 2
    end end
    IO.inspect(f.())
    :ok
  end

  def go65(n) do
    f = fn -> unless(n == 2, do: Enum.map([1], fn x -> x + n end)) end
    IO.inspect(f.())
    :ok
  end

  def go66(n) do
    f = fn -> if n == 1, do: "s#{n}" end
    IO.inspect(f.())
    :ok
  end

  def go67(n) do
    f = fn -> if(n == 1, do: IO.puts("p#{n}")) end
    IO.inspect(f.())
    :ok
  end

  def go68(n) do
    f = fn -> if n == 1 do
      {n, :t}
    end end
    IO.inspect(f.())
    :ok
  end

  def go69(n) do
    f = fn -> unless(n == 2, do: [n] |> Enum.sum()) end
    IO.inspect(f.())
    :ok
  end

  def go70(n) do
    f = fn -> if n == 1, do: Enum.map([1], fn x ->
        x + n
      end) end
    IO.inspect(f.())
    :ok
  end

  def go71(n) do
    r = try do
      unless(n == 2, do: n * 2)
    rescue
      _ -> 7
    end
    IO.inspect(r)
    :ok
  end

  def go72(n) do
    r = try do
      if n == 1, do: Enum.map([1], fn x -> x + n end)
    rescue
      _ -> [7]
    end
    IO.inspect(r)
    :ok
  end

  def go73(n) do
    r = try do
      if(n == 1, do: "s#{n}")
    rescue
      _ -> "z"
    end
    IO.inspect(r)
    :ok
  end

  def go74(n) do
    r = try do
      if n == 1 do
      IO.puts("p#{n}")
    end
    rescue
      _ -> :z
    end
    IO.inspect(r)
    :ok
  end

  def go75(n) do
    r = try do
      unless(n == 2, do: {n, :t})
    rescue
      _ -> {7, :t}
    end
    IO.inspect(r)
    :ok
  end

  def go76(n) do
    r = try do
      if n == 1, do: [n] |> Enum.sum()
    rescue
      _ -> 7
    end
    IO.inspect(r)
    :ok
  end

  def go77(n) do
    r = try do
      if(n == 1, do: Enum.map([1], fn x ->
        x + n
      end))
    rescue
      _ -> [7]
    end
    IO.inspect(r)
    :ok
  end

  def go78(n) do
    r = if n == 3 do
      7
    else
      if n == 1, do: n * 2
    end
    IO.inspect(r)
    :ok
  end

  def go79(n) do
    r = if n == 3 do
      [7]
    else
      if(n == 1, do: Enum.map([1], fn x -> x + n end))
    end
    IO.inspect(r)
    :ok
  end

  def go80(n) do
    r = if n == 3 do
      "z"
    else
      if n == 1 do
      "s#{n}"
    end
    end
    IO.inspect(r)
    :ok
  end

  def go81(n) do
    r = if n == 3 do
      :z
    else
      unless(n == 2, do: IO.puts("p#{n}"))
    end
    IO.inspect(r)
    :ok
  end

  def go82(n) do
    r = if n == 3 do
      {7, :t}
    else
      if n == 1, do: {n, :t}
    end
    IO.inspect(r)
    :ok
  end

  def go83(n) do
    r = if n == 3 do
      7
    else
      if(n == 1, do: [n] |> Enum.sum())
    end
    IO.inspect(r)
    :ok
  end

  def go84(n) do
    r = if n == 3 do
      [7]
    else
      if n == 1 do
      Enum.map([1], fn x ->
        x + n
      end)
    end
    end
    IO.inspect(r)
    :ok
  end

  def main() do
    Enum.each([1, 2], fn n ->
      nested(n)
      IO.inspect(last(n))
      go1(n)
      go2(n)
      go3(n)
      go4(n)
      go5(n)
      go6(n)
      go7(n)
      go8(n)
      go9(n)
      go10(n)
      go11(n)
      go12(n)
      go13(n)
      go14(n)
      go15(n)
      go16(n)
      go17(n)
      go18(n)
      go19(n)
      go20(n)
      go21(n)
      go22(n)
      go23(n)
      go24(n)
      go25(n)
      go26(n)
      go27(n)
      go28(n)
      go29(n)
      go30(n)
      go31(n)
      go32(n)
      go33(n)
      go34(n)
      go35(n)
      go36(n)
      go37(n)
      go38(n)
      go39(n)
      go40(n)
      go41(n)
      go42(n)
      go43(n)
      go44(n)
      go45(n)
      go46(n)
      go47(n)
      go48(n)
      go49(n)
      go50(n)
      go51(n)
      go52(n)
      go53(n)
      go54(n)
      go55(n)
      go56(n)
      go57(n)
      go58(n)
      go59(n)
      go60(n)
      go61(n)
      go62(n)
      go63(n)
      go64(n)
      go65(n)
      go66(n)
      go67(n)
      go68(n)
      go69(n)
      go70(n)
      go71(n)
      go72(n)
      go73(n)
      go74(n)
      go75(n)
      go76(n)
      go77(n)
      go78(n)
      go79(n)
      go80(n)
      go81(n)
      go82(n)
      go83(n)
      go84(n)
    end)

    :ok
  end
end

IfWithoutElse.main()
