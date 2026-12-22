defmodule WrittenAsElixir do
  # Charlists between single quotes, lists put into strings, lists that end
  # in name: value, functions that arms give, and statements a ; parts.
  def main() do
    charlists("b")
    chardata([1, 2, 3])
    mixed()
    within_texts(2, Enum.at([7], 0))
    given(1)
    parted(2)
  end

  def charlists(s) do
    IO.inspect('abc')
    IO.inspect('a#{s}c "quoted" it\'s\n')
    IO.inspect(length('é\\') + length(''))

    case ~c"ab" do
      'ab' -> IO.puts("matched")
      _ -> IO.puts("not")
    end

    IO.puts('text' ++ [?!])

    IO.inspect('''
    a
      b
    ''')

    IO.puts("in #{'a"b'} and #{"it's"}")
  end

  def chardata(list) do
    IO.puts("x#{[104, 105]}y#{~c"z"}#{[]}.")
    IO.puts("a#{for n <- list, do: "#{n},"}b#{Enum.map(list, fn n -> [n + 64] end)}")
    IO.puts("#{[["a", "b"], ["c"]]} #{to_string([233, 8364])} #{to_string(["one", "two"])}")
    [72, 105] |> to_string() |> String.upcase() |> IO.puts()
    IO.inspect(Enum.map([[97], [98, 99]], &to_string/1))
    r = try do: "#{[-1]}", rescue: (e -> Exception.message(e))
    IO.puts(r)
  end

  # What stands in a #{...} of a text over several lines and of a sigil.
  def within_texts(n, o) do
    IO.puts("""
    é #{o || 5} \#{no} #{for x <- [104, 105], do: x}
      #{total = n * 2} #{case o do
      nil -> 0
      m -> m + n
    end}
    """)

    IO.puts(total)

    IO.puts("a \"é\" #{o == nil}
  b #{o || 1} #{first = n + 1}")

    IO.puts(first)
    IO.puts(~s(é "q" #{o || 5} \#{no} #{[104, 105]} #{(k = n; k * 3)}))
    IO.inspect({~c(é\n#{o || 5}#{o == nil}), ~w(a#{o || 5} b), k})
    at = Enum.count([1])

    r =
      try do
        """
        line
        #{div(n, at - 1)}
        """
      rescue
        e in ArithmeticError -> e.message
      end

    IO.puts(r)
  end

  def mixed() do
    IO.inspect(["plain", 1, k: 2])
    options = [:a, 1, k: 2, j: "x"]
    IO.inspect(options)
    IO.inspect(length(options))
    IO.inspect([{:a, 1}, {"b", 2}, c: :d, e: x = 3])
    IO.inspect(x)
  end

  def given(n) do
    f =
      case n do
        1 -> fn -> n end
        _ -> fn -> 0 end
      end

    IO.inspect(f.())

    g =
      case n do
        1 ->
          k = 10
          fn a -> a + k end

        _ ->
          fn _ -> 0 end
      end

    IO.inspect({g.(1), Enum.map([1, 2], g)})
    h = if n > 1, do: &(&1 + 1), else: &(&1 * 2)
    IO.inspect(h.(4))
    IO.inspect(Enum.map([1, 2], if(n == 1, do: fn a -> a + 5 end, else: fn a -> a end)))

    n
    |> case do
      1 -> fn x -> x + 1 end
      _ -> fn x -> x end
    end
    |> then(& &1.(4))
    |> IO.inspect()

    IO.inspect(made(2).(3))
  end

  def made(n) do
    case n do
      1 -> fn a -> a end
      _ -> fn a -> a * n end
    end
  end

  def parted(n) do
    a = n; (a + 1) |> IO.inspect()
    b = n; -b |> IO.inspect(); IO.inspect(b)
    c = [n]; [1, 2] |> IO.inspect(); IO.inspect(c)
    d = n; [d]
    IO.inspect(if n > 1 do e = n; [e] else [] end)
    IO.inspect(if n > 1 do e = n; (e + 1) * 2 else 0 end)
    "abcde" |> String.upcase() |> IO.puts()
  end
end

WrittenAsElixir.main()
