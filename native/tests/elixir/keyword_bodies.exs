defmodule KeywordBodies do
  defstruct items: [], discount: 0

  # mix format puts a do: that does not fit its line on the next.
  def subtotal(%KeywordBodies{items: items}),
    do: Enum.reduce(items, 0, fn {_, price, count}, total -> total + price * count end)

  def total(%KeywordBodies{discount: discount} = cart),
    do: subtotal(cart) * (100 - discount) / 100

  def twice(n),
    do: n * 2

  def sign(n) when n < 0,
    do: :negative

  def sign(n)
      when n > 0,
      do: :positive

  def sign(_),
    do: :zero

  defp joined(
         first,
         second
       ),
       do: first <> "-" <> second

  # A value of several lines under its do:.
  def names(cart),
    do:
      cart.items
      |> Enum.map(fn {name, _, _} -> name end)
      |> Enum.sort()

  def described(cart),
    do:
      joined(
        Enum.join(names(cart), ","),
        Integer.to_string(subtotal(cart))
      )

  def last_one(list),
    do: List.last(list)

  # A default, whose head the compiler is given once more.
  def stepped(%KeywordBodies{discount: discount} = cart, step \\ 5),
    do: %{cart | discount: discount + step}

  def main do
    cart = %KeywordBodies{items: [{"pen", 3, 1}, {"book", 12, 2}], discount: 10}
    IO.inspect(subtotal(cart))
    IO.inspect(total(cart))
    IO.inspect(twice(21))
    IO.inspect({sign(-2), sign(5), sign(0)})
    IO.inspect(names(cart))
    IO.puts(described(cart))
    IO.inspect(last_one([1, 2, 3]))
    IO.inspect({stepped(cart).discount, stepped(cart, 1).discount})
  end
end

KeywordBodies.main()
