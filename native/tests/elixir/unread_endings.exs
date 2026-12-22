defmodule UnreadEndings do
  @moduledoc "Each kind of expression as what ends an arm nothing reads."

  def arm0(n) do
    case n do
      1 -> IO.inspect(n)
      _ -> {:q, n, 1}
    end
  end

  def last0(n) do
    if n == 2 do
      {:q, n, 1}
    else
      IO.inspect(n)
    end
  end

  def line0(n), do: if(n == 1, do: IO.inspect(n), else: {:q, n, 1})

  def given0() do
    Enum.each([1, 2], fn n -> if n == 1, do: IO.inspect(n), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> IO.inspect(n)
      end
    end)
  end

  def arm1(n) do
    case n do
      1 -> IO.inspect({:a, n})
      _ -> {:q, n, 1}
    end
  end

  def last1(n) do
    if n == 2 do
      {:q, n, 1}
    else
      IO.inspect({:a, n})
    end
  end

  def line1(n), do: if(n == 1, do: IO.inspect({:a, n}), else: {:q, n, 1})

  def given1() do
    Enum.each([1, 2], fn n -> if n == 1, do: IO.inspect({:a, n}), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> IO.inspect({:a, n})
      end
    end)
  end

  def arm2(n) do
    case n do
      1 -> IO.inspect(n, label: "z")
      _ -> {:q, n, 1}
    end
  end

  def last2(n) do
    if n == 2 do
      {:q, n, 1}
    else
      IO.inspect(n, label: "z")
    end
  end

  def line2(n), do: if(n == 1, do: IO.inspect(n, label: "z"), else: {:q, n, 1})

  def given2() do
    Enum.each([1, 2], fn n -> if n == 1, do: IO.inspect(n, label: "z"), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> IO.inspect(n, label: "z")
      end
    end)
  end

  def arm3(n) do
    case n do
      1 -> IO.inspect([n], limit: 1)
      _ -> {:q, n, 1}
    end
  end

  def last3(n) do
    if n == 2 do
      {:q, n, 1}
    else
      IO.inspect([n], limit: 1)
    end
  end

  def line3(n), do: if(n == 1, do: IO.inspect([n], limit: 1), else: {:q, n, 1})

  def given3() do
    Enum.each([1, 2], fn n -> if n == 1, do: IO.inspect([n], limit: 1), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> IO.inspect([n], limit: 1)
      end
    end)
  end

  def arm4(n) do
    case n do
      1 -> [n] |> IO.inspect()
      _ -> {:q, n, 1}
    end
  end

  def last4(n) do
    if n == 2 do
      {:q, n, 1}
    else
      [n] |> IO.inspect()
    end
  end

  def line4(n), do: if(n == 1, do: [n] |> IO.inspect(), else: {:q, n, 1})

  def given4() do
    Enum.each([1, 2], fn n -> if n == 1, do: [n] |> IO.inspect(), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> [n] |> IO.inspect()
      end
    end)
  end

  def arm5(n) do
    case n do
      1 -> IO.puts("a")
      _ -> {:q, n, 1}
    end
  end

  def last5(n) do
    if n == 2 do
      {:q, n, 1}
    else
      IO.puts("a")
    end
  end

  def line5(n), do: if(n == 1, do: IO.puts("a"), else: {:q, n, 1})

  def given5() do
    Enum.each([1, 2], fn n -> if n == 1, do: IO.puts("a"), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> IO.puts("a")
      end
    end)
  end

  def arm6(n) do
    case n do
      1 -> IO.write("b\n")
      _ -> {:q, n, 1}
    end
  end

  def last6(n) do
    if n == 2 do
      {:q, n, 1}
    else
      IO.write("b\n")
    end
  end

  def line6(n), do: if(n == 1, do: IO.write("b\n"), else: {:q, n, 1})

  def given6() do
    Enum.each([1, 2], fn n -> if n == 1, do: IO.write("b\n"), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> IO.write("b\n")
      end
    end)
  end

  def arm7(n) do
    case n do
      1 -> Enum.each([n], fn x -> IO.inspect(x) end)
      _ -> {:q, n, 1}
    end
  end

  def last7(n) do
    if n == 2 do
      {:q, n, 1}
    else
      Enum.each([n], fn x -> IO.inspect(x) end)
    end
  end

  def line7(n), do: if(n == 1, do: Enum.each([n], fn x -> IO.inspect(x) end), else: {:q, n, 1})

  def given7() do
    Enum.each([1, 2], fn n -> if n == 1, do: Enum.each([n], fn x -> IO.inspect(x) end), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> Enum.each([n], fn x -> IO.inspect(x) end)
      end
    end)
  end

  def arm8(n) do
    case n do
      1 -> Enum.each([n], fn x -> x end)
      _ -> {:q, n, 1}
    end
  end

  def last8(n) do
    if n == 2 do
      {:q, n, 1}
    else
      Enum.each([n], fn x -> x end)
    end
  end

  def line8(n), do: if(n == 1, do: Enum.each([n], fn x -> x end), else: {:q, n, 1})

  def given8() do
    Enum.each([1, 2], fn n -> if n == 1, do: Enum.each([n], fn x -> x end), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> Enum.each([n], fn x -> x end)
      end
    end)
  end

  def arm9(n) do
    case n do
      1 -> Process.sleep(0)
      _ -> {:q, n, 1}
    end
  end

  def last9(n) do
    if n == 2 do
      {:q, n, 1}
    else
      Process.sleep(0)
    end
  end

  def line9(n), do: if(n == 1, do: Process.sleep(0), else: {:q, n, 1})

  def given9() do
    Enum.each([1, 2], fn n -> if n == 1, do: Process.sleep(0), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> Process.sleep(0)
      end
    end)
  end

  def arm10(n) do
    case n do
      1 -> n == 1 && :a
      _ -> {:q, n, 1}
    end
  end

  def last10(n) do
    if n == 2 do
      {:q, n, 1}
    else
      n == 1 && :a
    end
  end

  def line10(n), do: if(n == 1, do: n == 1 && :a, else: {:q, n, 1})

  def given10() do
    Enum.each([1, 2], fn n -> if n == 1, do: n == 1 && :a, else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> n == 1 && :a
      end
    end)
  end

  def arm11(n) do
    case n do
      1 -> n |> Kernel.+(1)
      _ -> {:q, n, 1}
    end
  end

  def last11(n) do
    if n == 2 do
      {:q, n, 1}
    else
      n |> Kernel.+(1)
    end
  end

  def line11(n), do: if(n == 1, do: n |> Kernel.+(1), else: {:q, n, 1})

  def given11() do
    Enum.each([1, 2], fn n -> if n == 1, do: n |> Kernel.+(1), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> n |> Kernel.+(1)
      end
    end)
  end

  def arm12(n) do
    case n do
      1 -> %{"k" => n}
      _ -> {:q, n, 1}
    end
  end

  def last12(n) do
    if n == 2 do
      {:q, n, 1}
    else
      %{"k" => n}
    end
  end

  def line12(n), do: if(n == 1, do: %{"k" => n}, else: {:q, n, 1})

  def given12() do
    Enum.each([1, 2], fn n -> if n == 1, do: %{"k" => n}, else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> %{"k" => n}
      end
    end)
  end

  def arm13(n) do
    case n do
      1 -> <<n>>
      _ -> {:q, n, 1}
    end
  end

  def last13(n) do
    if n == 2 do
      {:q, n, 1}
    else
      <<n>>
    end
  end

  def line13(n), do: if(n == 1, do: <<n>>, else: {:q, n, 1})

  def given13() do
    Enum.each([1, 2], fn n -> if n == 1, do: <<n>>, else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> <<n>>
      end
    end)
  end

  def arm14(n) do
    case n do
      1 -> <<n::16>>
      _ -> {:q, n, 1}
    end
  end

  def last14(n) do
    if n == 2 do
      {:q, n, 1}
    else
      <<n::16>>
    end
  end

  def line14(n), do: if(n == 1, do: <<n::16>>, else: {:q, n, 1})

  def given14() do
    Enum.each([1, 2], fn n -> if n == 1, do: <<n::16>>, else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> <<n::16>>
      end
    end)
  end

  def arm15(n) do
    case n do
      1 -> ?a
      _ -> {:q, n, 1}
    end
  end

  def last15(n) do
    if n == 2 do
      {:q, n, 1}
    else
      ?a
    end
  end

  def line15(n), do: if(n == 1, do: ?a, else: {:q, n, 1})

  def given15() do
    Enum.each([1, 2], fn n -> if n == 1, do: ?a, else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> ?a
      end
    end)
  end

  def arm16(n) do
    case n do
      1 -> :math.sqrt(4)
      _ -> {:q, n, 1}
    end
  end

  def last16(n) do
    if n == 2 do
      {:q, n, 1}
    else
      :math.sqrt(4)
    end
  end

  def line16(n), do: if(n == 1, do: :math.sqrt(4), else: {:q, n, 1})

  def given16() do
    Enum.each([1, 2], fn n -> if n == 1, do: :math.sqrt(4), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> :math.sqrt(4)
      end
    end)
  end

  def arm17(n) do
    case n do
      1 -> if(n == 1, do: 3)
      _ -> {:q, n, 1}
    end
  end

  def last17(n) do
    if n == 2 do
      {:q, n, 1}
    else
      if(n == 1, do: 3)
    end
  end

  def line17(n), do: if(n == 1, do: if(n == 1, do: 3), else: {:q, n, 1})

  def given17() do
    Enum.each([1, 2], fn n -> if n == 1, do: if(n == 1, do: 3), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> if(n == 1, do: 3)
      end
    end)
  end

  def arm18(n) do
    case n do
      1 -> if(n == 1, do: IO.puts("in"))
      _ -> {:q, n, 1}
    end
  end

  def last18(n) do
    if n == 2 do
      {:q, n, 1}
    else
      if(n == 1, do: IO.puts("in"))
    end
  end

  def line18(n), do: if(n == 1, do: if(n == 1, do: IO.puts("in")), else: {:q, n, 1})

  def given18() do
    Enum.each([1, 2], fn n -> if n == 1, do: if(n == 1, do: IO.puts("in")), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> if(n == 1, do: IO.puts("in"))
      end
    end)
  end

  def arm19(n) do
    case n do
      1 -> {:error, "x"}
      _ -> {:q, n, 1}
    end
  end

  def last19(n) do
    if n == 2 do
      {:q, n, 1}
    else
      {:error, "x"}
    end
  end

  def line19(n), do: if(n == 1, do: {:error, "x"}, else: {:q, n, 1})

  def given19() do
    Enum.each([1, 2], fn n -> if n == 1, do: {:error, "x"}, else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> {:error, "x"}
      end
    end)
  end

  def arm20(n) do
    case n do
      1 -> Map.fetch(%{1 => n}, n)
      _ -> {:q, n, 1}
    end
  end

  def last20(n) do
    if n == 2 do
      {:q, n, 1}
    else
      Map.fetch(%{1 => n}, n)
    end
  end

  def line20(n), do: if(n == 1, do: Map.fetch(%{1 => n}, n), else: {:q, n, 1})

  def given20() do
    Enum.each([1, 2], fn n -> if n == 1, do: Map.fetch(%{1 => n}, n), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> Map.fetch(%{1 => n}, n)
      end
    end)
  end

  def arm21(n) do
    case n do
      1 -> n in [1, 2]
      _ -> {:q, n, 1}
    end
  end

  def last21(n) do
    if n == 2 do
      {:q, n, 1}
    else
      n in [1, 2]
    end
  end

  def line21(n), do: if(n == 1, do: n in [1, 2], else: {:q, n, 1})

  def given21() do
    Enum.each([1, 2], fn n -> if n == 1, do: n in [1, 2], else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> n in [1, 2]
      end
    end)
  end

  def arm22(n) do
    case n do
      1 -> ~r/a/
      _ -> {:q, n, 1}
    end
  end

  def last22(n) do
    if n == 2 do
      {:q, n, 1}
    else
      ~r/a/
    end
  end

  def line22(n), do: if(n == 1, do: ~r/a/, else: {:q, n, 1})

  def given22() do
    Enum.each([1, 2], fn n -> if n == 1, do: ~r/a/, else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> ~r/a/
      end
    end)
  end

  def arm23(n) do
    case n do
      1 -> ~D[2024-01-01]
      _ -> {:q, n, 1}
    end
  end

  def last23(n) do
    if n == 2 do
      {:q, n, 1}
    else
      ~D[2024-01-01]
    end
  end

  def line23(n), do: if(n == 1, do: ~D[2024-01-01], else: {:q, n, 1})

  def given23() do
    Enum.each([1, 2], fn n -> if n == 1, do: ~D[2024-01-01], else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> ~D[2024-01-01]
      end
    end)
  end

  def arm24(n) do
    case n do
      1 -> [n] ++ [2]
      _ -> {:q, n, 1}
    end
  end

  def last24(n) do
    if n == 2 do
      {:q, n, 1}
    else
      [n] ++ [2]
    end
  end

  def line24(n), do: if(n == 1, do: [n] ++ [2], else: {:q, n, 1})

  def given24() do
    Enum.each([1, 2], fn n -> if n == 1, do: [n] ++ [2], else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> [n] ++ [2]
      end
    end)
  end

  def arm25(n) do
    case n do
      1 -> File.read("/nope")
      _ -> {:q, n, 1}
    end
  end

  def last25(n) do
    if n == 2 do
      {:q, n, 1}
    else
      File.read("/nope")
    end
  end

  def line25(n), do: if(n == 1, do: File.read("/nope"), else: {:q, n, 1})

  def given25() do
    Enum.each([1, 2], fn n -> if n == 1, do: File.read("/nope"), else: {:q, n, 1} end)

    Enum.each([1, 2], fn n ->
      cond do
        n == 2 -> {:q, n, 1}
        true -> File.read("/nope")
      end
    end)
  end

  def main() do
    Enum.each([1, 2], fn n ->
      arm0(n)
      last0(n)
      line0(n)
      arm1(n)
      last1(n)
      line1(n)
      arm2(n)
      last2(n)
      line2(n)
      arm3(n)
      last3(n)
      line3(n)
      arm4(n)
      last4(n)
      line4(n)
      arm5(n)
      last5(n)
      line5(n)
      arm6(n)
      last6(n)
      line6(n)
      arm7(n)
      last7(n)
      line7(n)
      arm8(n)
      last8(n)
      line8(n)
      arm9(n)
      last9(n)
      line9(n)
      arm10(n)
      last10(n)
      line10(n)
      arm11(n)
      last11(n)
      line11(n)
      arm12(n)
      last12(n)
      line12(n)
      arm13(n)
      last13(n)
      line13(n)
      arm14(n)
      last14(n)
      line14(n)
      arm15(n)
      last15(n)
      line15(n)
      arm16(n)
      last16(n)
      line16(n)
      arm17(n)
      last17(n)
      line17(n)
      arm18(n)
      last18(n)
      line18(n)
      arm19(n)
      last19(n)
      line19(n)
      arm20(n)
      last20(n)
      line20(n)
      arm21(n)
      last21(n)
      line21(n)
      arm22(n)
      last22(n)
      line22(n)
      arm23(n)
      last23(n)
      line23(n)
      arm24(n)
      last24(n)
      line24(n)
      arm25(n)
      last25(n)
      line25(n)
    end)

    given0()
    given1()
    given2()
    given3()
    given4()
    given5()
    given6()
    given7()
    given8()
    given9()
    given10()
    given11()
    given12()
    given13()
    given14()
    given15()
    given16()
    given17()
    given18()
    given19()
    given20()
    given21()
    given22()
    given23()
    given24()
    given25()
    :ok
  end
end

UnreadEndings.main()
