defmodule Main do
  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  @spec label(BigInt.t()) :: atom()
  def label(0x1_0000_0000_0000_0000), do: :wide
  def label(_), do: :other

  def main do
    IO.inspect({label(18446744073709551616), label(big(0))})
    a = big(2) ** 80
    IO.inspect({0x1_0000_0000_0000_0000_0000, -0xA_BCDE_FFFF_FFFF_FFFF})
    IO.inspect({0o200000000000000000000000000, 0b10000000000000000000000000000000000000000000000000000000000000000})
    IO.inspect(case a do
      1208925819614629174706175 -> :wrong
      0x1_0000_0000_0000_0000_0000 -> :hex
      _ -> :missing
    end)
    IO.inspect(case -a do
      -1_208_925_819_614_629_174_706_176 -> :negative
      _ -> :missing
    end)
  end
end

Main.main()
