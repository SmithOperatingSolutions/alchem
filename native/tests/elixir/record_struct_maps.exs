defmodule Spot do
  defstruct x: 1, y: "a"
end

defmodule RecordStructMaps do
  # Map's functions of a record (a map written with atom keys whose values
  # are of several types) and of a struct that keep its keys: put, replace,
  # replace!, update, update! and put_new of a key it has, replace of one it
  # has not (the map as it is), replace! of one it has not (KeyError), and
  # map_size of a struct, which counts __struct__.
  def fields(r), do: "a=#{r.a} b=#{r.b}"

  def main() do
    r = %{a: 1, b: "s"}
    IO.puts(fields(Map.replace(r, :a, 3)))
    IO.puts(fields(Map.replace(r, :c, 3)))
    IO.puts(fields(Map.replace!(r, :b, "t")))
    IO.puts(fields(Map.update!(r, :a, fn v -> v + 1 end)))
    IO.puts(fields(Map.put_new(r, :a, 9)))
    IO.puts(fields(Map.put(r, :b, "u")))
    said = try do
      Map.replace!(r, :c, 3)
      "none"
    rescue
      e in KeyError -> hd(String.split(Exception.message(e), "\n"))
    end
    IO.puts(said)
    s = %Spot{}
    IO.inspect(Map.put(s, :x, 2))
    IO.inspect(Map.replace!(s, :y, "b"))
    IO.inspect(Map.replace(s, :y, "c"))
    IO.inspect(Map.update(s, :x, 0, fn v -> v + 1 end))
    IO.inspect(Map.update!(s, :x, fn v -> v * 10 end))
    IO.inspect(map_size(s))
    IO.inspect(map_size(r))
  end
end

RecordStructMaps.main()
