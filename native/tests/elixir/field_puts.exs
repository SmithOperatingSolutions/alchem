defmodule FieldPuts do
  # A field read of a map of atoms written where a value is made text, by
  # IO.puts, an interpolation or a comparison: the value at the key, or
  # KeyError where it is not there.
  def atoms(), do: %{x: :y}

  def main() do
    k = %{x: :y}
    IO.puts(k.x)
    IO.puts("#{k.x}")
    IO.puts(k.x == :y)
    IO.puts(atoms().x)
    n = %{x: 1, z: 2}
    IO.puts(n.x)
    IO.puts(n.x + n.z)
    IO.puts(Atom.to_string(k.x))
    said = try do
      IO.puts(n.w)
      "none"
    rescue
      e in KeyError -> Exception.message(e)
    end
    IO.puts(said)
  end
end

FieldPuts.main()
