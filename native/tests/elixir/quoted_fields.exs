defmodule Point do
  defstruct x: 0, y: 0
end

defmodule QuotedFields do
  # A field read whose name is written in quotes, m."a b", is the value at
  # the atom :"a b", as m.c is the value at :c: of a map written with atom
  # keys, of a struct, and of a map of atoms, which raises KeyError where
  # the key is not there.
  def key_error(f) do
    try do
      f.()
      "found"
    rescue
      e in KeyError -> Exception.message(e)
    end
  end

  def main() do
    m = %{"a b": 1, c: "x", "d\"e": 2.5}
    IO.inspect(m."a b")
    IO.inspect(m."c")
    IO.inspect(m."d\"e")
    IO.inspect(m."a b" + 1)
    IO.inspect([m."a b", m.c])
    IO.inspect((m)."a b")
    IO.inspect(%{m | "a b": 7}."a b")
    nested = %{"x y": %{"z w": :deep}, plain: %{"q r": true}}
    IO.inspect(nested."x y"."z w")
    IO.inspect(nested.plain."q r")
    keywords = %{"else": 3, "when": 4, "a-b": 5}
    IO.inspect(keywords."else" + keywords."when" + keywords."a-b")
    p = %Point{x: 4}
    IO.inspect(p."x")
    f = fn r -> r."z w" end
    IO.inspect(f.(nested."x y"))
    atoms = Map.new([{:"a b", 10}, {:c, 20}])
    IO.inspect(atoms."a b")
    IO.inspect(atoms."c")
    IO.puts(key_error(fn -> atoms."a b" end))
    missing = Map.delete(atoms, :"a b")
    IO.puts(key_error(fn -> missing."a b" end))
    IO.puts(key_error(fn -> missing."zz top" end))
    IO.inspect(missing."c")
  end
end

QuotedFields.main()
