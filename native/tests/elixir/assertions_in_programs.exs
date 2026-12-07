defmodule AssertionsInPrograms do
  # Assertions are ordinary functions that a program, not only a test file,
  # may call.
  import ExUnit.Assertions
  import ExUnit.CaptureIO

  def main() do
    refute(1 > 2)
    assert_in_delta(1.0, 1.05, 0.1)
    assert_raise(RuntimeError, "boom", fn -> raise("boom") end)
    assert_raise(ArithmeticError, fn -> Integer.pow(2, -1) end)
    text = capture_io(fn -> IO.puts("captured") end)
    assert(text == "captured\n")
    if 1 > 2 do
      flunk("unreachable")
    end
    send(self(), "arrived")
    assert_receive("arrived", 100)
    refute_receive("arrived", 10)
    IO.puts("assertions work in programs")
  end
end

AssertionsInPrograms.main()
