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
  @spec spread(integer, integer, integer, integer, integer, integer, integer, integer, integer, integer, integer, integer) :: integer
  def spread(_a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l), do: :erlang.nif_error(:nif_not_loaded)
  @spec many(integer, float, String.t(), integer, boolean, float, integer, integer, integer, integer, String.t(), integer) :: float
  def many(_a, _x, _s, _b, _f, _y, _c, _d, _e, _g, _t, _h), do: :erlang.nif_error(:nif_not_loaded)
  @spec packed(integer, integer, integer, integer, integer, integer, integer, boolean, integer, boolean, boolean) :: integer
  def packed(_a, _b, _c, _d, _e, _f, _g, _p, _h, _q, _r), do: :erlang.nif_error(:nif_not_loaded)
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
  @spec total([integer]) :: integer
  def total(_items), do: :erlang.nif_error(:nif_not_loaded)
  @spec scaled(list(float), float) :: list(float)
  def scaled(_items, _by), do: :erlang.nif_error(:nif_not_loaded)
  @spec words(String.t()) :: [String.t()]
  def words(_text), do: :erlang.nif_error(:nif_not_loaded)
  @spec swapped({integer, String.t()}) :: {String.t(), integer}
  def swapped(_pair), do: :erlang.nif_error(:nif_not_loaded)
  @spec weight(%{String.t() => integer}) :: integer
  def weight(_counts), do: :erlang.nif_error(:nif_not_loaded)
  @spec inverted(%{optional(integer) => integer}) :: %{integer => integer}
  def inverted(_map), do: :erlang.nif_error(:nif_not_loaded)
  @spec named(atom) :: String.t()
  def named(_atom), do: :erlang.nif_error(:nif_not_loaded)
  @spec sized(integer) :: atom
  def sized(_n), do: :erlang.nif_error(:nif_not_loaded)
  @spec deep([{atom, [integer]}]) :: integer
  def deep(_entries), do: :erlang.nif_error(:nif_not_loaded)
  @spec trues([boolean]) :: non_neg_integer
  def trues(_flags), do: :erlang.nif_error(:nif_not_loaded)
  @spec bits(integer) :: [boolean]
  def bits(_n), do: :erlang.nif_error(:nif_not_loaded)
  @spec counted(non_neg_integer) :: [integer]
  def counted(_n), do: :erlang.nif_error(:nif_not_loaded)
  @spec grouped([integer]) :: {[integer], [integer]}
  def grouped(_numbers), do: :erlang.nif_error(:nif_not_loaded)
  @spec counter(integer) :: reference()
  def counter(_start), do: :erlang.nif_error(:nif_not_loaded)
  @spec bump(reference(), integer) :: integer
  def bump(_counter, _by), do: :erlang.nif_error(:nif_not_loaded)
  @spec counters(non_neg_integer) :: [reference()]
  def counters(_n), do: :erlang.nif_error(:nif_not_loaded)
  @spec same(reference()) :: reference()
  def same(_counter), do: :erlang.nif_error(:nif_not_loaded)
  @spec destroyed() :: integer
  def destroyed(), do: :erlang.nif_error(:nif_not_loaded)
end

IO.inspect(Conform.add(40, 2))
IO.inspect(Conform.add(9_223_372_036_854_775_807, 0))
IO.inspect(Conform.add(-9_223_372_036_854_775_807, -1))
IO.inspect(Conform.five(1, 2, 3, 4, 5))
IO.inspect(Conform.answer())
IO.inspect(Conform.half(5.0))
IO.inspect(Conform.mix(2, 1.5, 3, 0.25))
IO.inspect(Conform.eight(1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0))
IO.inspect(Conform.spread(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12))
IO.inspect(Conform.many(1, 1.5, "abc", 2, true, 2.0, 3, 4, 5, 6, "hello", 7))
IO.inspect(Conform.packed(1, 2, 3, 4, 5, 6, 7, true, 9, false, true))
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
IO.inspect(Conform.total([1, 2, 3, 4]))
IO.inspect(Conform.total([]))
IO.inspect(Conform.scaled([1.0, 2.5, -4.0], 2.0))
IO.inspect(Conform.words("  the quick  brown fox "))
IO.inspect(Conform.words(""))
IO.inspect(Conform.swapped({7, "seven"}))
IO.inspect(Conform.weight(%{"ab" => 3, "abcd" => 1, "" => 9}))
IO.inspect(Conform.inverted(%{1 => 10, 2 => 20, 3 => 30}))
IO.inspect(Conform.inverted(%{}))
IO.inspect(Conform.named(:hello))
IO.inspect(Conform.sized(5))
IO.inspect(Conform.sized(500))
IO.inspect(Conform.deep([{:ab, [1, 2]}, {:abc, [10]}, {:x, []}]))
IO.inspect(Conform.trues([true, false, true, true]))
IO.inspect(Conform.bits(5))
IO.inspect(length(Conform.counted(100_000)))
IO.inspect(Enum.sum(Conform.counted(1000)))
IO.inspect(Conform.grouped([1, 2, 3, 4, 5, 6, 7]))
IO.inspect(Conform.total(Enum.to_list(1..200_000)))
c = Conform.counter(10)
IO.inspect(Conform.bump(c, 5))
IO.inspect(Conform.bump(c, 5))
d = Conform.same(c)
IO.inspect(Conform.bump(d, 1))
IO.inspect(Conform.bump(c, 0))
IO.inspect(Enum.map(Conform.counters(3), fn k -> Conform.bump(k, 1000) end))
Enum.each(1..2000, fn i -> Conform.bump(Conform.counter(i), 1) end)
:erlang.garbage_collect()
# (The BEAM may run a destructor a moment after its collection.)
Process.sleep(200)
IO.inspect(Conform.destroyed() >= 1900)
IO.inspect(Conform.bump(c, 0))
