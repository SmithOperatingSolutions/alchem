defmodule Conform do
  @on_load :load

  def load do
    :erlang.load_nif(~c"./conform", 0)
  end

  @spec add(integer, integer) :: integer
  def add(_a, _b), do: :erlang.nif_error(:nif_not_loaded)
  @spec five(integer, integer, integer, integer, integer) :: integer
  def five(_a, _b, _c, _d, _e), do: :erlang.nif_error(:nif_not_loaded)
  @spec answer() :: integer
  def answer(), do: :erlang.nif_error(:nif_not_loaded)
  @spec half(float) :: float
  def half(_x), do: :erlang.nif_error(:nif_not_loaded)
  @spec mix(integer, float, integer, float) :: float
  def mix(_a, _x, _b, _y), do: :erlang.nif_error(:nif_not_loaded)
  @spec eight(float, float, float, float, float, float, float, float) :: float
  def eight(_a, _b, _c, _d, _e, _f, _g, _h), do: :erlang.nif_error(:nif_not_loaded)
  @spec root(float) :: float
  def root(_x), do: :erlang.nif_error(:nif_not_loaded)
  @spec rounded(float) :: integer
  def rounded(_x), do: :erlang.nif_error(:nif_not_loaded)
  @spec negate(boolean) :: boolean
  def negate(_x), do: :erlang.nif_error(:nif_not_loaded)
  @spec positive?(integer) :: boolean
  def positive?(_x), do: :erlang.nif_error(:nif_not_loaded)
  @spec size(binary) :: non_neg_integer
  def size(_text), do: :erlang.nif_error(:nif_not_loaded)
  @spec reversed(String.t()) :: String.t()
  def reversed(_text), do: :erlang.nif_error(:nif_not_loaded)
  @spec joined(String.t(), String.t(), pos_integer) :: String.t()
  def joined(_a, _b, _times), do: :erlang.nif_error(:nif_not_loaded)
  @spec filled(non_neg_integer) :: binary
  def filled(_count), do: :erlang.nif_error(:nif_not_loaded)
  @spec shown(float) :: String.t()
  def shown(_x), do: :erlang.nif_error(:nif_not_loaded)
  @spec quiet(integer) :: :ok
  def quiet(_x), do: :erlang.nif_error(:nif_not_loaded)
  @spec checked(integer) :: integer
  def checked(_x), do: :erlang.nif_error(:nif_not_loaded)
end

IO.inspect(Conform.add(40, 2))
IO.inspect(Conform.add(9_223_372_036_854_775_807, 0))
IO.inspect(Conform.add(-9_223_372_036_854_775_807, -1))
IO.inspect(Conform.five(1, 2, 3, 4, 5))
IO.inspect(Conform.answer())
IO.inspect(Conform.half(5.0))
IO.inspect(Conform.mix(2, 1.5, 3, 0.25))
IO.inspect(Conform.eight(1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0))
IO.inspect(Conform.root(2.0))
IO.inspect(Conform.rounded(-2.5))
IO.inspect(Conform.negate(true))
IO.inspect(Conform.negate(false))
IO.inspect(Conform.positive?(3))
IO.inspect(Conform.positive?(-3))
IO.inspect(Conform.size(""))
IO.inspect(Conform.size("héllo"))
IO.inspect(Conform.reversed("abc"))
IO.inspect(Conform.reversed(""))
IO.inspect(Conform.joined("ab", "-", 3))
IO.inspect(byte_size(Conform.filled(3_000_000)))
IO.inspect(String.slice(Conform.filled(3_000_000), 0, 5))
IO.inspect(byte_size(Conform.filled(10)))
IO.inspect(Conform.shown(3.14159))
IO.inspect(Conform.quiet(1))
IO.inspect(Conform.checked(21))
result =
  try do
    Integer.to_string(Conform.checked(-1))
  rescue
    e -> Exception.message(e)
  end
IO.inspect(result)
IO.inspect(Conform.checked(4))
parent = self()
spawn(fn -> send(parent, {:got, Conform.reversed("process")}) end)
receive do
  {:got, text} -> IO.inspect(text)
end
IO.inspect(Enum.map(["a", "bb", "ccc"], fn s -> Conform.size(s) end))
IO.inspect(Enum.reduce(1..100_000, 0, fn n, acc -> Conform.add(acc, n) end))
