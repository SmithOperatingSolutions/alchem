defmodule Main do
  # An if without an else beside operators that group as Elixir's do.
  def f(n), do: n * 2

  def main do
    a = 1
    list = [1, 4]
    IO.inspect(if not a in list, do: :absent)
    IO.inspect(if not a in [9], do: :absent)
    IO.inspect(if a |> f() == 2, do: :twice)
    IO.inspect(if (a |> f()) in list, do: :held)
    IO.inspect(if 1 < 2 == true, do: 2 ** 3 ** 2)
    IO.inspect(if 1 < 2 == false, do: 2 ** 3 ** 2)
    x = if a == 2, do: [1] ++ [2] -- [2]
    IO.inspect(x)
    IO.inspect({if(a not in list, do: 1), if(!(a in list), do: 2), 3})
    IO.inspect(is_nil(if a > 5, do: a) == true)
    IO.inspect(Enum.map(list, fn n -> if n > 1 and not (n in [9]), do: n |> f() end))

    send(self(), <<7, 8>>)

    receive do
      <<n, _::binary>> -> IO.inspect(if n == 7, do: n)
    end

    send(self(), %{k: 1})

    receive do
      %{k: v} -> IO.inspect(if v == 2, do: v)
    end

    IO.inspect(if a == 1 != false, do: "a" <> "b" in ["ab"])
  end
end

Main.main()
