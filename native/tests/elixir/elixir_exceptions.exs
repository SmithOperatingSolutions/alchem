defmodule Denied do
  defexception message: "denied"
end

defmodule ElixirExceptions do
  def checked(n) do
    if n < 0, do: raise(ArgumentError, "negative: #{n}"), else: n
  end

  def guarded(n) do
    try do
      cond do
        n == 0 -> raise "zero"
        n == 1 -> raise Denied
        true -> Integer.to_string(checked(n))
      end
    rescue
      e in RuntimeError -> "runtime: " <> e.message
      e in Denied -> "denied: " <> e.message
      ArgumentError -> "argument"
    end
  end

  def main do
    Enum.each([0, 1, -1, 5], fn n -> IO.puts(guarded(n)) end)
    try do
      raise KeyError
    rescue
      e in KeyError -> IO.puts(Exception.message(e))
    end
    try do
      raise ArithmeticError
    rescue
      e -> IO.puts(Exception.message(e))
    end
    try do
      raise RuntimeError, message: "given"
    rescue
      e in RuntimeError -> IO.puts(Exception.message(e))
    end
  end
end

ElixirExceptions.main()
