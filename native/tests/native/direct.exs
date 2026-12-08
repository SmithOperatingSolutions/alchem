defmodule Words do
  def ints(<<v::little-signed-64, rest::binary>>), do: [v | ints(rest)]
  def ints(<<>>), do: []
  def floats(<<v::little-float-64, rest::binary>>), do: [v | floats(rest)]
  def floats(<<>>), do: []
end

defmodule Direct do
  use NIF, linux: "./direct.so", macos: "./direct.so", windows: "./direct.dll"

  @spec sum12(integer, integer, integer, integer, integer, integer, integer, integer, integer, integer, integer, integer) :: integer
  def sum12(_a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l), do: NIF.error(:nif_not_loaded)

  @spec mixed(NIF.i32(), float, integer, NIF.f32(), NIF.u8(), float, NIF.i16(), float, integer, float, integer, float, float, float, float) :: float
  def mixed(_a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n, _o), do: NIF.error(:nif_not_loaded)

  @spec packed(integer, integer, integer, integer, integer, integer, integer, integer, boolean, NIF.i8(), NIF.i16(), NIF.i32(), NIF.u8(), integer, NIF.u16(), NIF.i32(), NIF.buffer()) :: :ok
  def packed(_a1, _a2, _a3, _a4, _a5, _a6, _a7, _a8, _b, _c, _d, _e, _f, _g, _h, _i, _out), do: NIF.error(:nif_not_loaded)
  @spec packedf(float, float, float, float, float, float, float, float, NIF.f32(), NIF.f32(), float, NIF.i8(), NIF.buffer()) :: :ok
  def packedf(_x1, _x2, _x3, _x4, _x5, _x6, _x7, _x8, _y, _w, _z, _k, _out), do: NIF.error(:nif_not_loaded)
  @spec minus_one() :: NIF.i8()
  def minus_one(), do: NIF.error(:nif_not_loaded)
  @spec two_hundred() :: NIF.u8()
  def two_hundred(), do: NIF.error(:nif_not_loaded)
  @spec small_negative(NIF.i16()) :: NIF.i16()
  def small_negative(_x), do: NIF.error(:nif_not_loaded)
  @spec big_unsigned() :: NIF.u32()
  def big_unsigned(), do: NIF.error(:nif_not_loaded)
  @spec negate32(NIF.i32()) :: NIF.i32()
  def negate32(_x), do: NIF.error(:nif_not_loaded)
  @spec half32(NIF.f32()) :: NIF.f32()
  def half32(_x), do: NIF.error(:nif_not_loaded)
  @spec half64(float) :: float
  def half64(_x), do: NIF.error(:nif_not_loaded)
  @spec is_even(integer) :: boolean
  def is_even(_x), do: NIF.error(:nif_not_loaded)
  @spec c_length(NIF.cstring()) :: NIF.u64()
  def c_length(_s), do: NIF.error(:nif_not_loaded)
  @spec greeting() :: NIF.cstring()
  def greeting(), do: NIF.error(:nif_not_loaded)
  @spec nothing() :: NIF.cstring()
  def nothing(), do: NIF.error(:nif_not_loaded)
  @spec units(NIF.wide()) :: integer
  def units(_s), do: NIF.error(:nif_not_loaded)
  @spec wide_word() :: NIF.wide()
  def wide_word(), do: NIF.error(:nif_not_loaded)
  @native "echo"
  @spec address_of(binary) :: NIF.pointer()
  def address_of(_bytes), do: NIF.error(:nif_not_loaded)
  @spec first_word(binary) :: integer
  def first_word(_bytes), do: NIF.error(:nif_not_loaded)
  @spec fill_point(NIF.buffer(), NIF.i32(), NIF.i32()) :: :ok
  def fill_point(_point, _x, _y), do: NIF.error(:nif_not_loaded)
  @spec point_sum(binary) :: NIF.i32()
  def point_sum(_point), do: NIF.error(:nif_not_loaded)
  @spec count_up(integer) :: :ok
  def count_up(_by), do: NIF.error(:nif_not_loaded)
  @spec count() :: integer
  def count(), do: NIF.error(:nif_not_loaded)
end

IO.inspect(Direct.sum12(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12))
IO.inspect(Direct.mixed(1, 2.0, 3, 4.5, 5, 6.0, -7, 8.0, 9, 10.0, 11, 12.0, 13.0, 14.0, 15.0))
IO.inspect(Direct.minus_one())
IO.inspect(Direct.two_hundred())
IO.inspect(Direct.small_negative(10))
IO.inspect(Direct.big_unsigned())
IO.inspect(Direct.negate32(2_147_483_647))
IO.inspect(Direct.half32(3.0))
IO.inspect(Direct.half64(3.0))
IO.inspect(Direct.is_even(10))
IO.inspect(Direct.is_even(7))
IO.inspect(Direct.c_length("héllo"))
IO.inspect(Direct.greeting())
IO.inspect(Direct.nothing())
IO.inspect(Direct.units("héllo😀"))
IO.inspect(Direct.wide_word())
IO.inspect(Direct.address_of("abc") != 0)
IO.inspect(Direct.first_word(<<7::little-64, 0::64>>))
point = NIF.buffer(16)
Direct.fill_point(point, 3, 4)
<<x::little-signed-32, y::little-signed-32, weight::little-float-64>> = NIF.read(point)
IO.inspect({x, y, weight})
IO.inspect(Direct.point_sum(NIF.read(point)))
IO.inspect(NIF.string(Direct.address_of("from bytes\x00")))
IO.inspect(NIF.bytes(Direct.address_of("abcdef"), 3))
Direct.count_up(5)
Direct.count_up(37)
IO.inspect(Direct.count())
out = NIF.buffer(72)
Direct.packed(1, 2, 3, 4, 5, 6, 7, 8, true, -5, -300, -70000, 200, 123456789, 60000, -2, out)
IO.inspect(Words.ints(NIF.read(out)))
outf = NIF.buffer(40)
Direct.packedf(1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 1.5, -2.25, 3.125, -7, outf)
IO.inspect(Words.floats(NIF.read(outf)))
