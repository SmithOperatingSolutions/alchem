defmodule KeywordFunctions do
  # Functions of one expression, def name(...), do: value, whose head or
  # value goes on over several lines.
  def head(c, n) when c > 5 or
         c == 2, do: {"high", n}

  def head(c, n)
      when c < 0 or
             (c == 0 and
                n > 0),
      do: {"low", n}

  # a comment, do: nothing
  def head(
        c,
        n
      )
      when c == n,
      do: {"same", n}

  def head(_, n), do: {"other", n} # and one after, do: it

  def piped(l), do: l
    |> Enum.map(&(&1 + 1))
    |> Enum.sum()

  def called(a, b), do: max(a,
    b)

  def operated(a, b), do:
    a +
      b

  def listed(a, b), do: [a,
    b
  ]

  def closed(l),
    # what each becomes
    do:
      Enum.map(l, fn x ->
        x * 2
      end)

  def chosen(a, b),
    do: if(a > b,
      do: "more, do: it",
      else: "less"
    )

  def joined(a, b), do: a > 1
    and b > 1

  def text(a),
    do: """
    a: #{a}
    do: #{a + 1}
    """

  def keyed(a), do: %{
    do: a,
    end: a + 1
  }

  def bare, do: listed(1, 2)
    |> length()

  def bare_below,
    do: "below"

  defp hidden(a, b \\ 2), do: a * b; def after_it(a), do: hidden(a)

  def line(a, b) when a > 0,
    do:
      div(
        a,
        b
      )

  def main() do
    IO.inspect([head(9, 1), head(2, 1), head(-1, 1), head(0, 3), head(4, 4), head(3, 1)])
    IO.inspect({piped([1, 2]), called(1, 2), operated(1, 2), listed(1, 2), closed([1, 2])})
    IO.inspect({chosen(1, 2), chosen(2, 1), joined(2, 2), joined(2, 1), keyed(1)[:end]})
    IO.puts(text(1))
    IO.inspect({bare(), bare_below(), after_it(4), line(9, 2)})

    try do
      line(1, 0)
    rescue
      e -> IO.puts(Exception.message(e))
    end
  end
end

KeywordFunctions.main()
