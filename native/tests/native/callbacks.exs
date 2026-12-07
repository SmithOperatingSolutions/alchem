defmodule Calls do
  use NIF, linux: "./callbacks.so", macos: "./callbacks.so", windows: "./callbacks.dll"

  @spec apply(NIF.pointer(), integer) :: integer
  def apply(_f, _x), do: NIF.error(:nif_not_loaded)
  @spec apply_each(NIF.pointer(), integer) :: integer
  def apply_each(_f, _n), do: NIF.error(:nif_not_loaded)
  @spec mixed(NIF.pointer()) :: float
  def mixed(_f), do: NIF.error(:nif_not_loaded)
  @spec name_length(NIF.pointer()) :: integer
  def name_length(_f), do: NIF.error(:nif_not_loaded)
  @spec count_true(NIF.pointer(), integer) :: integer
  def count_true(_f, _n), do: NIF.error(:nif_not_loaded)

  @spec measure(NIF.cstring()) :: integer
  def measure(text) do
    String.length(text)
  end

  @spec big?(float) :: boolean
  def big?(x) do
    x >= 2.0
  end

  @spec start(NIF.pointer(), integer) :: :ok
  def start(_f, _n), do: NIF.error(:nif_not_loaded)

  @spec square(integer) :: integer
  def square(x) do
    x * x
  end

  # A callback that calls C, which calls back another.
  @spec deeper(integer) :: integer
  def deeper(x) do
    if x <= 0, do: 0, else: apply(NIF.callback(&square/1), x) + 1000
  end

  @spec weigh(NIF.i32(), float, integer, NIF.f32()) :: float
  def weigh(a, b, c, d) do
    a * b + c * d
  end

  @spec told(integer) :: :ok
  def told(i) do
    record(i * 10)
  end
  @spec record(integer) :: :ok
  def record(_x), do: NIF.error(:nif_not_loaded)
  @spec recorded() :: integer
  def recorded(), do: NIF.error(:nif_not_loaded)
  @spec recorded_total() :: integer
  def recorded_total(), do: NIF.error(:nif_not_loaded)

  @spec refuse(integer) :: integer
  def refuse(x) do
    if x == 3, do: raise("three is refused"), else: x
  end
end

defmodule LibC do
  use NIF, linux: "libc.so.6", macos: "/usr/lib/libSystem.B.dylib", windows: "msvcrt.dll"

  @spec qsort(NIF.buffer(), NIF.u64(), NIF.u64(), NIF.pointer()) :: :ok
  def qsort(_base, _count, _size, _compare), do: NIF.error(:nif_not_loaded)

  @spec compare(NIF.pointer(), NIF.pointer()) :: NIF.i32()
  def compare(a, b) do
    <<x::little-signed-32>> = NIF.bytes(a, 4)
    <<y::little-signed-32>> = NIF.bytes(b, 4)
    cond do
      x < y -> -1
      x > y -> 1
      true -> 0
    end
  end
end

defmodule Main do
  def collect(wanted) do
    if Calls.recorded() >= wanted do
      Calls.recorded_total()
    else
      Process.sleep(5)
      collect(wanted)
    end
  end

  def main do
    IO.inspect(Calls.apply(NIF.callback(&Calls.square/1), 7))
    IO.inspect(Calls.apply_each(NIF.callback(&Calls.square/1), 10))
    IO.inspect(Calls.apply(NIF.callback(&Calls.deeper/1), 5))
    IO.inspect(Calls.mixed(NIF.callback(&Calls.weigh/4)))
    numbers = NIF.buffer_from(<<5::little-32, -2::little-32, 9::little-32, 0::little-32, 3::little-32>>)
    LibC.qsort(numbers, 5, 4, NIF.callback(&LibC.compare/2))
    <<a::little-signed-32, b::little-signed-32, c::little-signed-32, d::little-signed-32, f::little-signed-32>> = NIF.read(numbers)
    IO.inspect([a, b, c, d, f])
    IO.inspect(Calls.name_length(NIF.callback(&Calls.measure/1)))
    IO.inspect(Calls.count_true(NIF.callback(&Calls.big?/1), 10))
    IO.inspect(Calls.apply_each(NIF.callback(&Calls.refuse/1), 2))
    result =
      try do
        Integer.to_string(Calls.apply_each(NIF.callback(&Calls.refuse/1), 5))
      rescue
        e -> Exception.message(e)
      end
    IO.inspect(result)
    IO.inspect(Calls.apply(NIF.callback(&Calls.square/1), 3))
    Calls.start(NIF.callback(&Calls.told/1), 20)
    IO.inspect(collect(20))
  end
end
