# An exception raised with some of its fields given and elsewhere with
# none: each field holds what it was given, or its default.
defmodule Bad do
  defexception [:code, :where, message: "bad thing"]
end

defmodule Main do
  def bad(code) do
    if code > 0, do: raise(Bad, code: code)
    code
  end

  def placed(code, where) do
    if code > 0, do: raise(Bad, code: code, where: where)
    code
  end

  def plain(n) do
    if n > 0, do: raise(Bad)
    n
  end

  def worded(n) do
    if n > 0, do: raise(Bad, "worse")
    n
  end

  def code_of(f) do
    try do
      f.()
      "none"
    rescue
      e in Bad -> inspect(e.code) <> " " <> inspect(e.where) <> " " <> e.message
    end
  end

  def main() do
    IO.puts(code_of(fn -> bad(7) end))
    IO.puts(code_of(fn -> placed(8, "here") end))
    IO.puts(code_of(fn -> plain(1) end))
    IO.puts(code_of(fn -> worded(1) end))
    IO.puts(code_of(fn -> bad(0) end))
  end
end

Main.main()
