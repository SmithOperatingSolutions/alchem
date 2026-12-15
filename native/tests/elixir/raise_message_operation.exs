defmodule RaiseMessageOperation do
  # raise Module, message where the message is an operation, "a" <> b: the
  # whole of it is the message, inside an if, a case arm or a function, with
  # brackets or without.
  def message(f) do
    try do
      f.()
      "none"
    rescue
      e in ArgumentError -> "ArgumentError: " <> Exception.message(e)
      e in RuntimeError -> "RuntimeError: " <> Exception.message(e)
    end
  end

  def checked(b) do
    if b == "x" do
      raise ArgumentError, "a" <> b
    end
    b
  end

  def main() do
    IO.puts(message(fn -> checked("x") end))
    IO.puts(message(fn -> checked("y") end))
    b = "x"
    IO.puts(message(fn -> raise ArgumentError, "a" <> b end))
    IO.puts(message(fn -> raise ArgumentError, b <> "a" <> b end))
    IO.puts(message(fn -> raise(ArgumentError, "c" <> b) end))
    IO.puts(message(fn -> raise RuntimeError, "r" <> b end))
    IO.puts(message(fn ->
      case b do
        "x" -> raise ArgumentError, "case " <> b
        _ -> "ok"
      end
    end))
  end
end

RaiseMessageOperation.main()
