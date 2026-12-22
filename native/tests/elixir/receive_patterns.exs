defmodule P do
  defstruct x: 0
end

defmodule Main do
  # Each kind of value sent to a process, taken by each kind of pattern: a
  # string's by its bytes, a map's and a struct's by its keys, a list's.
  def part_0 do
    send(self(), "abc")

    receive do
      <<n::8, _::binary>> -> IO.inspect(n)
    after
      0 -> IO.puts("none")
    end

    send(self(), "abc")

    receive do
      "a" <> r -> IO.inspect(r)
    after
      0 -> IO.puts("none")
    end

    send(self(), "abc")

    receive do
      <<"a", r::binary>> -> IO.inspect(r)
    after
      0 -> IO.puts("none")
    end

    send(self(), "abc")

    receive do
      <<a::binary-size(2), r::binary>> -> IO.inspect({a, r})
    after
      0 -> IO.puts("none")
    end

    send(self(), "abc")

    receive do
      "abc" -> IO.inspect(1)
    after
      0 -> IO.puts("none")
    end

    send(self(), "abc")

    receive do
      s when is_binary(s) and byte_size(s) == 3 -> IO.inspect(s)
    after
      0 -> IO.puts("none")
    end

    send(self(), "abc")

    receive do
      <<n::8, _::binary>> = s -> IO.inspect({n, s})
    after
      0 -> IO.puts("none")
    end

    send(self(), "abc")

    receive do
      s = "a" <> _ -> IO.inspect(s)
    after
      0 -> IO.puts("none")
    end

    send(self(), <<1, 2>>)

    receive do
      <<1, x>> -> IO.inspect(x)
    after
      0 -> IO.puts("none")
    end

    send(self(), "")

    receive do
      <<>> -> IO.inspect(0)
    after
      0 -> IO.puts("none")
    end

    send(self(), 7)

    receive do
      7 -> IO.inspect(1)
    after
      0 -> IO.puts("none")
    end

    send(self(), 7)

    receive do
      n when is_integer(n) and n > 3 -> IO.inspect(n)
    after
      0 -> IO.puts("none")
    end
  end

  def part_1 do
    send(self(), 7)

    receive do
      n when is_integer(n) -> IO.inspect(n)
    after
      0 -> IO.puts("none")
    end

    send(self(), 2.5)

    receive do
      2.5 -> IO.inspect(1)
    after
      0 -> IO.puts("none")
    end

    send(self(), 2.5)

    receive do
      f when is_float(f) -> IO.inspect(f)
    after
      0 -> IO.puts("none")
    end

    send(self(), :a)

    receive do
      :a -> IO.inspect(1)
    after
      0 -> IO.puts("none")
    end

    send(self(), true)

    receive do
      true -> IO.inspect(1)
    after
      0 -> IO.puts("none")
    end

    send(self(), nil)

    receive do
      nil -> IO.inspect(1)
    after
      0 -> IO.puts("none")
    end

    send(self(), [1, 2])

    receive do
      [h | t] -> IO.inspect({h, t})
    after
      0 -> IO.puts("none")
    end

    send(self(), [1, 2])

    receive do
      [a, b] -> IO.inspect({a, b})
    after
      0 -> IO.puts("none")
    end

    send(self(), [1, 2])

    receive do
      [1 | r] -> IO.inspect(r)
    after
      0 -> IO.puts("none")
    end

    send(self(), [1, 2])

    receive do
      l when is_list(l) -> IO.inspect(l)
    after
      0 -> IO.puts("none")
    end
  end

  def part_2 do
    send(self(), {1, 2})

    receive do
      {a, b} -> IO.inspect({a, b})
    after
      0 -> IO.puts("none")
    end

    send(self(), {:a, {:b, 3}})

    receive do
      {:a, {:b, n}} -> IO.inspect(n)
    after
      0 -> IO.puts("none")
    end

    send(self(), {:a, [1, 2]})

    receive do
      {:a, [h | _]} -> IO.inspect(h)
    after
      0 -> IO.puts("none")
    end

    send(self(), {:a, %{k: 1}})

    receive do
      {:a, %{k: v}} -> IO.inspect(v)
    after
      0 -> IO.puts("none")
    end

    send(self(), {:a, "xy"})

    receive do
      {:a, <<c, _::binary>>} -> IO.inspect(c)
    after
      0 -> IO.puts("none")
    end

    send(self(), %{a: 1})

    receive do
      %{a: x} -> IO.inspect(x)
    after
      0 -> IO.puts("none")
    end

    send(self(), %{"k" => 1})

    receive do
      %{"k" => x} -> IO.inspect(x)
    after
      0 -> IO.puts("none")
    end

    send(self(), %{a: 1})

    receive do
      %{a: x} = m -> IO.inspect({x, m})
    after
      0 -> IO.puts("none")
    end

    send(self(), %P{x: 5})

    receive do
      %P{x: x} -> IO.inspect(x)
    after
      0 -> IO.puts("none")
    end
  end

  def part_3 do
    send(self(), %P{x: 5})

    receive do
      %P{} = p -> IO.inspect(p.x)
    after
      0 -> IO.puts("none")
    end

    send(self(), %P{x: 5})

    receive do
      %P{x: 5} -> IO.inspect(1)
    after
      0 -> IO.puts("none")
    end

    send(self(), {:p, %P{x: 5}})

    receive do
      {:p, %P{x: x}} -> IO.inspect(x)
    after
      0 -> IO.puts("none")
    end

    send(self(), {:v, 1.5})

    receive do
      {:v, f} when f > 1 -> IO.inspect(f)
    after
      0 -> IO.puts("none")
    end

    send(self(), {:w, nil})

    receive do
      {:w, nil} -> IO.inspect(1)
    after
      0 -> IO.puts("none")
    end

    send(self(), {:b, true})

    receive do
      {:b, b} -> IO.inspect(b)
    after
      0 -> IO.puts("none")
    end

    send(self(), ~c"ab")

    receive do
      ~c"ab" -> IO.inspect(1)
    after
      0 -> IO.puts("none")
    end

    send(self(), ~c"ab")

    receive do
      [?a | r] -> IO.inspect(r)
    after
      0 -> IO.puts("none")
    end

    send(self(), {:o, {:ok, 3}})

    receive do
      {:o, {:ok, n}} -> IO.inspect(n)
    after
      0 -> IO.puts("none")
    end

    send(self(), {:e, {:error, "w"}})

    receive do
      {:e, {:error, "w" <> r}} -> IO.inspect(r)
    after
      0 -> IO.puts("none")
    end
  end

  def main do
    part_0()
    part_1()
    part_2()
    part_3()
  end
end

Main.main()
