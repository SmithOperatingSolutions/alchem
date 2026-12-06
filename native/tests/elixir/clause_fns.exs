defmodule ClauseFns do
  def main do
    f = fn
      {:a, n}, acc -> acc + n
      {:b, n}, acc when acc > 0 -> acc - n
      _, acc -> acc
    end
    IO.inspect(f.({:a, 2}, 1))
    IO.inspect(f.({:b, 2}, 5))
    IO.inspect(f.({:b, 2}, 0))
    IO.inspect(Enum.reduce([1, 2, 3], 0, fn
      x, acc when rem(x, 2) == 0 -> acc + x
      _, acc -> acc
    end))
  end
end

ClauseFns.main()
