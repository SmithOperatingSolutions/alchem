defmodule MathTest do
  def main do
    IO.inspect({:math.pi(), :math.tau()})
    IO.inspect([:math.sqrt(2), :math.sqrt(16.0), :math.pow(2, 10), :math.pow(2.5, -1.5), :math.pow(-2, 3)])
    IO.inspect([:math.exp(1), :math.log(3.0), :math.log2(10)])
    IO.inspect([:math.log10(1000), :math.log10(2)])
    IO.inspect([:math.sin(1), :math.cos(0.5)])
    IO.inspect([:math.tan(1.0e10), :math.sin(1.0e22)])
    IO.inspect([:math.atan(3.141592653589793), :math.asin(0.3), :math.acos(-0.7), :math.atan2(-1, -1)])
    IO.inspect([:math.floor(-1.5), :math.ceil(1.2), :math.fmod(-5.5, 2)])
    IO.inspect([:math.sinh(0.0), :math.tanh(30), :math.erf(0.0)])
    try do
      IO.puts("sqrt: " <> Float.to_string(:math.sqrt(-1)))
    rescue
      e -> IO.puts("sqrt: " <> Exception.message(e))
    end
    try do
      IO.puts("log: " <> Float.to_string(:math.log(0)))
    rescue
      e -> IO.puts("log: " <> Exception.message(e))
    end
    try do
      IO.puts("exp: " <> Float.to_string(:math.exp(1000)))
    rescue
      e -> IO.puts("exp: " <> Exception.message(e))
    end
    try do
      IO.puts("acos: " <> Float.to_string(:math.acos(2)))
    rescue
      e -> IO.puts("acos: " <> Exception.message(e))
    end
  end
end
MathTest.main()
