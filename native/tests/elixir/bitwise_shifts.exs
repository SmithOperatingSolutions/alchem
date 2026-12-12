defmodule BitwiseShifts do
  import Bitwise

  # Shifts whose result fits 64 bits, each with what it is: to the left as
  # far as the sign, by a negative count the other way, to the right by any
  # count. (One whose result does not fit fails with integer overflow, where
  # Elixir's integer grows: bitwise_module_test.alc.)
  def count(n), do: n

  def main do
    IO.inspect({"1 <<< 62", 1 <<< 62})
    IO.inspect({"-1 <<< 63", -1 <<< 63})
    IO.inspect({"-2 <<< 62", -2 <<< 62})
    IO.inspect({"3 <<< 61", 3 <<< 61})
    IO.inspect({"0 <<< 64", 0 <<< 64})
    IO.inspect({"0 <<< 1000", 0 <<< 1000})
    IO.inspect({"-4611686018427387904 <<< 1", -4611686018427387904 <<< 1})
    IO.inspect({"255 <<< 55", 255 <<< 55})
    IO.inspect({"16 <<< -2", 16 <<< -2})
    IO.inspect({"-16 <<< -2", -16 <<< -2})
    IO.inspect({"1 <<< -1", 1 <<< -1})
    IO.inspect({"-1 <<< -70", -1 <<< -70})
    IO.inspect({"5 <<< -64", 5 <<< -64})
    IO.inspect({"1 >>> -3", 1 >>> -3})
    IO.inspect({"-1 >>> -63", -1 >>> -63})
    IO.inspect({"0 >>> -64", 0 >>> -64})
    IO.inspect({"16 >>> 2", 16 >>> 2})
    IO.inspect({"-16 >>> 2", -16 >>> 2})
    IO.inspect({"16 >>> 63", 16 >>> 63})
    IO.inspect({"16 >>> 64", 16 >>> 64})
    IO.inspect({"-16 >>> 64", -16 >>> 64})
    IO.inspect({"-1 >>> 100", -1 >>> 100})
    IO.inspect({"9223372036854775807 >>> 62", 9223372036854775807 >>> 62})
    IO.inspect({"-9223372036854775807 >>> 63", -9223372036854775807 >>> 63})
    IO.inspect({"bsl(1, 62)", bsl(1, 62)})
    IO.inspect({"bsl(-1, 63)", bsl(-1, 63)})
    IO.inspect({"bsl(0, 99)", bsl(0, 99)})
    IO.inspect({"bsl(16, -2)", bsl(16, -2)})
    IO.inspect({"bsr(16, 2)", bsr(16, 2)})
    IO.inspect({"bsr(-16, 64)", bsr(-16, 64)})
    IO.inspect({"bsr(1, -3)", bsr(1, -3)})
    IO.inspect({"bsr(0, -64)", bsr(0, -64)})
    by = count(63)
    IO.inspect({-1 <<< by, 1 <<< by - 1, 1 >>> -(by - 1), Bitwise.bsl(-1, by), Enum.map([0, 1, 62], &Bitwise.bsl(1, &1))})
  end
end

BitwiseShifts.main()
