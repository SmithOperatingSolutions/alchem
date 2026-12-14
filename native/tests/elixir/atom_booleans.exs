# nil, true and false are atoms: a list of atoms holds them, a map's atom
# values and a function that takes atoms take them, and each is what it is
# where a boolean is asked for, false and nil falsy.
defmodule Main do
  def name(a) when is_atom(a), do: Atom.to_string(a)

  def kind(:ok), do: "ok"
  def kind(true), do: "yes"
  def kind(false), do: "no"
  def kind(nil), do: "none"
  def kind(_), do: "other"

  def main() do
    l = [:a, nil, true]
    IO.inspect(l)
    IO.inspect([nil, :a, false])
    IO.inspect([:ok, true, false, nil, :error])
    IO.inspect(length(l))
    IO.inspect(Enum.map(l, &is_atom/1))
    IO.inspect(Enum.map(l, &is_boolean/1))
    IO.inspect(Enum.map(l, &is_nil/1))
    IO.inspect(Enum.map(l, &name/1))
    IO.inspect(Enum.map([:ok, true, false, nil, :x], &kind/1))
    IO.inspect(Enum.filter([:a, false, nil, true], fn x -> if x, do: true, else: false end))
    IO.inspect(Enum.reject([:a, false, nil, true], fn x -> !x end))
    IO.inspect(Enum.member?(l, true))
    IO.inspect(Enum.member?([:a, :b], true))
    IO.inspect(Enum.count([:a, true, false, true], fn x -> x == true end))
    IO.inspect(Enum.find_index(l, &(&1 == true)))
    IO.inspect(Enum.uniq([true, :a, true, nil, :a]))
    IO.inspect(Enum.sort([:b, true, :a, false, nil]))
    IO.inspect(Enum.at(l, 2) == true)
    IO.inspect(Enum.at(l, 2) == :true)
    IO.inspect(Atom.to_string(true))
    IO.inspect(Atom.to_string(false))
    for x <- [:a, false, nil, true] do
      IO.puts(if x, do: "#{inspect(x)} truthy", else: "#{inspect(x)} falsy")
    end
    for x <- [:a, false, nil, true] do
      IO.inspect({x, !x, x && :y, x || :z})
    end
    for x <- [:a, false, nil, true] do
      r = case x do
        true -> "is true"
        false -> "is false"
        nil -> "is nil"
        other -> "atom " <> Atom.to_string(other)
      end
      IO.puts(r)
    end
    m = %{a: :x, b: true, c: nil, d: false}
    IO.inspect({m[:b], m.b == true, Map.get(m, :d), m.a})
    ms = %{"a" => :x, "b" => true, "c" => nil, "d" => false}
    IO.inspect(Enum.sort(Map.to_list(ms)))
    IO.inspect(Enum.sort(Map.values(ms)))
    IO.inspect(Enum.filter(Map.keys(ms), fn k -> Map.get(ms, k) == true end))
    m2 = %{"on" => true, "mode" => :fast}
    IO.inspect(m2)
    IO.inspect(Map.fetch!(m2, "on") == true)
    t = {:ok, true}
    IO.inspect(t)
    IO.inspect(:true == true and :false == false and :nil == nil)
    y = Enum.at(l, 2)
    IO.inspect({is_boolean(y), is_atom(y), is_boolean(Enum.at(l, 0))})
    IO.inspect(String.to_atom("true") == true)
    b = Enum.at(l, 0) == :a
    IO.inspect({b == :true, true == String.to_atom("true"), false != String.to_atom("false"), b === :true})
    f = String.to_atom("false")
    IO.inspect({if(f, do: 1, else: 2), !f, f || :z, f && :y, is_boolean(f)})
    IO.inspect(Keyword.get([mode: :fast, verbose: true], :verbose))
    IO.inspect(List.delete([:a, true, :b], true))
    IO.inspect([:a | [true, false]])
    IO.inspect([true | [:a]])
  end
end
Main.main()
