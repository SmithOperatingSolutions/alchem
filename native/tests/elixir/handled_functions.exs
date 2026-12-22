defmodule HandledFunctions do
  # rescue, catch, else and after of a function's own, and guards that each
  # fail for themselves.
  def main() do
    IO.inspect([halved(0), halved(2), halved(:none)])
    IO.inspect({read("12"), read("x")})
    IO.inspect([caught(1), caught(2)])
    IO.inspect(all_of_them(2))
    IO.inspect(summed([1, 2, 5], 0))
    IO.inspect(summed([1, 0, 5], 0))
    IO.inspect({one_line(1), one_line(0)})
    IO.inspect({big([]), big([5]), big([1]), big(:a), big(:b)})
    IO.inspect(Enum.map([-1, 0, 4, 20], fn n -> outside(n, 100) end))
    IO.inspect({even(4, 2), even(4, 0), even(5, 2)})
    IO.inspect(Enum.map([[], [2], [0]], fn list -> led(list) end))
    f = fn n when n > 5 when n < 0 -> :out
      _ -> :in end
    IO.inspect(Enum.map([1, 6, -1], f))
    cleaned(3)
  end

  def halved(n) when is_atom(n) do
    raise "no number"
  rescue
    e in RuntimeError -> e.message
  end

  def halved(n) do
    half = div(10, n)
    Integer.to_string(half)
  rescue
    ArithmeticError -> "none"
  after
    IO.puts("after #{n}")
  end

  defp read(text) do
    n = String.to_integer(text)
    n + 1
  rescue
    _ in [ArgumentError] -> 0
  end

  def caught(n) do
    if n == 1, do: throw(5), else: n
  catch
    x -> {:caught, x}
  else
    n -> {:given, n}
  end

  def all_of_them(n) do
    if n == 1, do: throw(5), else: div(n, n - 2)
  rescue
    _ in ArithmeticError -> 0
  catch
    x -> x
  else
    n -> n * 2
  after
    IO.puts("at last")
  end

  def summed([], acc) do
    acc
  rescue
    _ -> -1
  end

  def summed([h | t], acc) do
    summed(t, acc + div(10, h))
  rescue
    _ -> -2
  end

  def one_line(n) do div(1, n) rescue _ -> :no end

  def big(x) when hd(x) > 1 when is_atom(x), do: :yes
  def big(_), do: :no

  def outside(n, limit)
      when n > 10 and limit > 10
      when n < 0 or limit < 0
      when div(limit, n) == 25 do
    m = n
    {:outside, m}
  end

  def outside(n, _), do: {:within, n}

  def even(a, b) when rem(a, b) == 0, do: true
  def even(_, _), do: false

  def led(list) do
    case list do
      l when hd(l) > 1 when length(l) == 0 -> :taken
      _ -> :left
    end
  end

  def cleaned(n) do
    IO.puts("in")
    raise "failed at #{n}"
  after
    IO.puts("cleaned")
  end
end

HandledFunctions.main()
