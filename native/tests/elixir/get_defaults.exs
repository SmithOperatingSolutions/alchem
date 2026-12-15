defmodule GetDefaults do
  # Map.get and Keyword.get with a default that is not of the values' type:
  # nil, which gives the value or nil, and a value of another plain type,
  # which gives the value or the default.
  def main() do
    m = %{a: 1}
    s = %{"k" => 1}
    IO.inspect(Map.get(m, :b, nil))
    IO.inspect(Map.get(m, :a, nil))
    IO.inspect(Map.get(s, "z", nil))
    IO.inspect(Map.get(m, :a, "d"))
    IO.inspect(Map.get(m, :b, "d"))
    IO.inspect(Map.get(s, "z", :no))
    IO.inspect(Map.get(s, "k", 2.5))
    IO.inspect(Map.get(s, "z", 2.5))
    IO.inspect(Map.get(%{a: true}, :b, 3))
    IO.inspect(Map.get(%{a: 1.5}, :a, true))
    IO.inspect(Keyword.get([a: 1], :b, nil))
    IO.inspect(Keyword.get([a: 1], :a, nil))
    IO.inspect(Keyword.get([a: 1], :b, "x"))
    IO.inspect(Keyword.get([a: "y"], :a, 0))
    maybe = Map.get(m, :c, nil)
    IO.inspect(maybe == nil)
    got = Map.get(m, :b, "d")
    IO.inspect(got == "d")
    IO.puts("#{Map.get(m, :a, "d")}")
  end
end

GetDefaults.main()
