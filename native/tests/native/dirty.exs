defmodule Dirty do
  use NIF, linux: "./dirty.so", macos: "./dirty.so", windows: "./dirty.dll"

  @native "dirty_note"
  @spec note() :: integer
  def note(), do: NIF.error(:nif_not_loaded)

  @native "dirty_thread"
  @dirty true
  @spec thread() :: NIF.u64()
  def thread(), do: NIF.error(:nif_not_loaded)

  @native "dirty_elsewhere"
  @dirty true
  @spec elsewhere() :: integer
  def elsewhere(), do: NIF.error(:nif_not_loaded)

  @dirty true
  @native "dirty_slow"
  @spec slow(integer, integer) :: integer
  def slow(_ms, _v), do: NIF.error(:nif_not_loaded)

  @native "dirty_slow"
  @spec held(integer, integer) :: integer
  def held(_ms, _v), do: NIF.error(:nif_not_loaded)

  @native "dirty_mixed"
  @dirty :cpu_bound
  @spec mixed(NIF.i32(), float, integer, NIF.f32(), NIF.u8(), float, NIF.i16(), float, integer, float, integer, float, float, float, float) :: float
  def mixed(_a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n, _o), do: NIF.error(:nif_not_loaded)

  @native "dirty_half32"
  @dirty true
  @spec half32(NIF.f32()) :: NIF.f32()
  def half32(_x), do: NIF.error(:nif_not_loaded)

  @native "dirty_minus_one"
  @dirty true
  @spec minus_one() :: NIF.i8()
  def minus_one(), do: NIF.error(:nif_not_loaded)

  @dirty true
  @spec dirty_big() :: NIF.u32()
  def dirty_big(), do: NIF.error(:nif_not_loaded)

  @native "dirty_even"
  @dirty true
  @spec even(integer) :: boolean
  def even(_x), do: NIF.error(:nif_not_loaded)

  @native "dirty_length"
  @dirty :io_bound
  @spec length_after(NIF.cstring(), integer) :: NIF.u64()
  def length_after(_s, _ms), do: NIF.error(:nif_not_loaded)

  @native "dirty_length"
  @spec length_now(NIF.cstring(), integer) :: NIF.u64()
  def length_now(_s, _ms), do: NIF.error(:nif_not_loaded)

  @native "dirty_fill"
  @dirty true
  @spec fill(NIF.buffer(), integer, NIF.cstring(), integer) :: integer
  def fill(_buffer, _size, _text, _ms), do: NIF.error(:nif_not_loaded)

  @native "dirty_word"
  @dirty true
  @spec word(integer) :: NIF.cstring()
  def word(_which), do: NIF.error(:nif_not_loaded)

  @native "dirty_struct_sum"
  @dirty true
  @spec struct_sum(binary, integer) :: integer
  def struct_sum(_s, _ms), do: NIF.error(:nif_not_loaded)

  @native "dirty_nothing"
  @dirty true
  @spec nothing(integer) :: :ok
  def nothing(_ms), do: NIF.error(:nif_not_loaded)

  @native "dirty_absent"
  @dirty true
  @spec absent() :: integer
  def absent(), do: NIF.error(:nif_not_loaded)
end

defmodule Main do
  def ticker(parent, n) do
    receive do
      :stop -> send(parent, {:ticks, n})
    after
      10 -> ticker(parent, n + 1)
    end
  end

  def main do
    Dirty.note()
    IO.inspect(Dirty.elsewhere())
    me = self()

    # A dirty call holds its own process only.
    t = spawn(fn -> ticker(me, 0) end)
    IO.inspect(Dirty.slow(300, 21))
    send(t, :stop)
    n = receive do
      {:ticks, n} -> n
    end
    IO.puts(if n >= 5, do: "another process ran while it slept", else: "held: #{n}")

    # One that is not dirty holds every process.
    t = spawn(fn -> ticker(me, 0) end)
    IO.inspect(Dirty.held(300, 2))
    send(t, :stop)
    n = receive do
      {:ticks, n} -> n
    end
    IO.puts(if n <= 1, do: "a call that is not dirty holds the others", else: "ran: #{n}")

    # Four at once, each on a thread of its own.
    start = System.monotonic_time(:millisecond)
    for i <- 1..4, do: spawn(fn -> send(me, {:done, i, Dirty.slow(400, i)}) end)
    results = for _ <- 1..4, do: (receive do {:done, i, v} -> {i, v} end)
    IO.inspect(Enum.sort(results))
    took = System.monotonic_time(:millisecond) - start
    IO.puts(if took < 1200, do: "four at once", else: "one after another: #{took}")

    # A string given stays the call's while other native calls are made.
    spawn(fn -> Process.sleep(50); send(me, {:now, Dirty.length_now("xy", 0)}) end)
    IO.inspect(Dirty.length_after("hello, world", 200))
    receive do
      {:now, k} -> IO.inspect(k)
    end

    b = NIF.buffer(8)
    IO.inspect(Dirty.fill(b, 8, "dirty buffer", 100))
    IO.inspect(NIF.read(b))
    IO.inspect(Dirty.struct_sum(<<1::little-32, 2::little-32, 3::little-32, -10::little-signed-32>>, 50))

    IO.inspect(Dirty.mixed(1, 2.5, 3, 4.5, 5, 6.5, -7, 8.5, 9, 10.5, 11, 12.5, 13.5, 14.5, 15.5))
    IO.inspect(Dirty.half32(3.0))
    IO.inspect(Dirty.minus_one())
    IO.inspect(Dirty.dirty_big())
    IO.inspect(Dirty.even(10))
    IO.inspect(Dirty.word(1))
    IO.inspect(Dirty.nothing(10))

    # One after another, the calls share the threads they run on.
    ids = for _ <- 1..20, do: Dirty.thread()
    n = length(Enum.uniq(ids))
    IO.puts(if n <= 4, do: "threads are reused", else: "a thread each: #{n}")

    # Thirty at once all give their answer.
    for i <- 1..30, do: spawn(fn -> send(me, {:many, Dirty.slow(50, i)}) end)
    IO.inspect(Enum.sum(for _ <- 1..30, do: (receive do {:many, v} -> v end)))

    try do
      Dirty.absent()
    rescue
      _ -> IO.puts("a function the library does not have fails before any thread is made")
    end
  end
end
