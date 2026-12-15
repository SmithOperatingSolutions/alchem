defmodule RecordDefaults do
  def main() do
    m = %{a: true, b: 1, s: "x"}
    IO.inspect(Map.get(m, :a, :default))
    IO.inspect(Map.get(m, :b, "none"))
    IO.inspect(Map.get(m, :s, 0))
    IO.inspect(Map.get(m, :a, nil))
    IO.inspect(Map.get(m, :b, [1, 2]))
    IO.inspect(Map.get(m, :s, "same type"))
    flags = %{on: false, name: "f"}
    IO.inspect(Map.get(flags, :on, :unset))
    IO.inspect(m |> Map.get(:a, :default))
  end
end

RecordDefaults.main()
