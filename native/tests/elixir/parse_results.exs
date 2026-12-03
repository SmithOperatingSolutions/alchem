defmodule ParseResults do
  def describe(text) do
    case Integer.parse(text) do
      {n, ""} -> "whole #{n}"
      {n, rest} -> "#{n} then #{inspect(rest)}"
      :error -> "not a number"
    end
  end

  def main() do
    Enum.each(["42", "12abc", "-7", "+3x", "abc", "", "0x1F"], fn t -> IO.puts(describe(t)) end)
    {n, _} = Integer.parse("99 bottles")
    IO.inspect(n)
    case Integer.parse("ff", 16) do
      {v, _} -> IO.inspect(v)
      :error -> IO.puts("no")
    end
    for t <- ["1.5", "2", "3.25e2x", "-0.5", ".5", "1.", "7e"] do
      case Float.parse(t) do
        {f, rest} -> IO.inspect({f, rest})
        :error -> IO.puts("float error")
      end
    end
    total = with {a, ""} <- Integer.parse("20"), {b, ""} <- Integer.parse("22") do
      a + b
    else
      _ -> 0
    end
    IO.inspect(total)
  end
end

ParseResults.main()
