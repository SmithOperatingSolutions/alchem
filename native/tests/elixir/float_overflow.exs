# Float arithmetic whose result is too large for a float raises
# ArithmeticError, as Elixir's does: it never gives an infinity or NaN.
defmodule Main do
  def main() do
    big = hd([1.0e308, 2.0])
    tiny = hd([1.0e-10, 2.0])
    zero = hd([0.0, 1.0])
    ten = hd([10, 2])
    try do
      IO.puts("times: " <> inspect(big * 10.0))
    rescue
      e -> IO.puts("times: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("plus: " <> inspect(big + big))
    rescue
      e -> IO.puts("plus: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("minus: " <> inspect(-big - big))
    rescue
      e -> IO.puts("minus: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("times an integer: " <> inspect(big * ten))
    rescue
      e -> IO.puts("times an integer: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("an integer plus: " <> inspect(ten + big))
    rescue
      e -> IO.puts("an integer plus: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("divided by a small float: " <> inspect(big / tiny))
    rescue
      e -> IO.puts("divided by a small float: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("an integer divided by a small float: " <> inspect(ten / tiny))
    rescue
      e -> IO.puts("an integer divided by a small float: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("power: " <> inspect(big ** 2))
    rescue
      e -> IO.puts("power: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("Float.pow: " <> inspect(Float.pow(10.0, 400.0 + zero)))
    rescue
      e -> IO.puts("Float.pow: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("a reduce: " <> inspect(Enum.reduce([1.0e308, 10.0], 1.0, fn a, b -> a * b end)))
    rescue
      e -> IO.puts("a reduce: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("a sum: " <> inspect(Enum.sum([big, big])))
    rescue
      e -> IO.puts("a sum: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("a product: " <> inspect(Enum.product([big, 10.0])))
    rescue
      e -> IO.puts("a product: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("compared: " <> inspect(big * 10.0 > 1.0))
    rescue
      e -> IO.puts("compared: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("divided by zero: " <> inspect(1.0 / zero))
    rescue
      e -> IO.puts("divided by zero: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("zero by zero: " <> inspect(zero / zero))
    rescue
      e -> IO.puts("zero by zero: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("negated: " <> inspect(-big))
    rescue
      e -> IO.puts("negated: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("times one: " <> inspect(big * 1.0))
    rescue
      e -> IO.puts("times one: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("to nothing: " <> inspect(1.0e-320 / (1.0e10 + zero)))
    rescue
      e -> IO.puts("to nothing: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("largest: " <> inspect(big + 1.0))
    rescue
      e -> IO.puts("largest: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("near the largest: " <> inspect(1.7976931348623157e308 * 1.0))
    rescue
      e -> IO.puts("near the largest: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("halved: " <> inspect(big / 2.0))
    rescue
      e -> IO.puts("halved: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    try do
      IO.puts("a sum that fits: " <> inspect(Enum.sum([big, -big])))
    rescue
      e -> IO.puts("a sum that fits: " <> inspect(e.__struct__) <> " " <> Exception.message(e))
    end
    IO.inspect(1.0e308 * 10.0)
  end
end

Main.main()
