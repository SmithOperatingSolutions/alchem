# A map of values of several types, %{name: "", age: 5, on: true}, read
# with Map.get, Map.fetch!, a default or a pipe, and the other calls of Map
# such a map is taken by, each where what it gives is made something more:
# printed, divided, added to a float, compared with a value that may be
# nil, looked for in a list that holds nil, listed beside nil. The call is
# written anew for the compiler as the read of a field, and what is
# written around it stands around what it is written as.
defmodule Main do
  def age_get(l, m) do
    IO.puts(Map.get(m, :age))
    IO.inspect(Map.get(m, :age) / 2)
    IO.inspect(Map.get(m, :age) + 1.5)
    IO.inspect(Map.get(m, :age) * 2)
    IO.inspect(Map.get(m, :age) in [nil, 5])
    IO.inspect(Map.get(m, :age) not in [nil, 5])
    IO.inspect([nil, Map.get(m, :age)])
    IO.inspect(if(length(l) > 5, do: nil, else: Map.get(m, :age)))
    IO.inspect(Enum.member?([nil, 5], Map.get(m, :age)))
    IO.inspect(Map.get(m, :age) == List.first(l))
    IO.inspect(List.first(l) == Map.get(m, :age))
    IO.inspect(Map.get(m, :age) == 5.0)
    IO.inspect(Map.get(m, :age) > 5.5)
    IO.inspect(max(Map.get(m, :age), 5.5))
    IO.inspect(Integer.to_string(Map.get(m, :age)))
    IO.inspect({Map.get(m, :age), Map.get(m, :age)})
    IO.puts("age #{Map.get(m, :age)}")
    IO.inspect(abs(Map.get(m, :age)) |> to_string())
  end

  def age_fetch(l, m) do
    IO.puts(Map.fetch!(m, :age))
    IO.inspect(Map.fetch!(m, :age) / 2)
    IO.inspect(Map.fetch!(m, :age) + 1.5)
    IO.inspect(Map.fetch!(m, :age) * 2)
    IO.inspect(Map.fetch!(m, :age) in [nil, 5])
    IO.inspect(Map.fetch!(m, :age) not in [nil, 5])
    IO.inspect([nil, Map.fetch!(m, :age)])
    IO.inspect(if(length(l) > 5, do: nil, else: Map.fetch!(m, :age)))
    IO.inspect(Enum.member?([nil, 5], Map.fetch!(m, :age)))
    IO.inspect(Map.fetch!(m, :age) == List.first(l))
    IO.inspect(List.first(l) == Map.fetch!(m, :age))
    IO.inspect(Map.fetch!(m, :age) == 5.0)
    IO.inspect(Map.fetch!(m, :age) > 5.5)
    IO.inspect(max(Map.fetch!(m, :age), 5.5))
    IO.inspect(Integer.to_string(Map.fetch!(m, :age)))
    IO.inspect({Map.fetch!(m, :age), Map.fetch!(m, :age)})
    IO.puts("age #{Map.fetch!(m, :age)}")
    IO.inspect(abs(Map.fetch!(m, :age)) |> to_string())
  end

  def age_bare(l, m) do
    IO.puts(m |> Map.get(:age))
    IO.inspect([nil, m |> Map.get(:age)])
    IO.inspect(if(length(l) > 5, do: nil, else: m |> Map.get(:age)))
    IO.inspect(Enum.member?([nil, 5], m |> Map.get(:age)))
    IO.inspect(m |> Map.get(:age) == List.first(l))
    IO.inspect(List.first(l) == m |> Map.get(:age))
    IO.inspect(m |> Map.get(:age) == 5.0)
    IO.inspect(m |> Map.get(:age) > 5.5)
    IO.inspect(max(m |> Map.get(:age), 5.5))
    IO.inspect(Integer.to_string(m |> Map.get(:age)))
    IO.inspect({m |> Map.get(:age), m |> Map.get(:age)})
    IO.puts("age #{m |> Map.get(:age)}")
    IO.inspect(abs(m |> Map.get(:age)) |> to_string())
  end

  def age_piped(l, m) do
    IO.puts((m |> Map.get(:age)))
    IO.inspect((m |> Map.get(:age)) / 2)
    IO.inspect((m |> Map.get(:age)) + 1.5)
    IO.inspect((m |> Map.get(:age)) * 2)
    IO.inspect((m |> Map.get(:age)) in [nil, 5])
    IO.inspect((m |> Map.get(:age)) not in [nil, 5])
    IO.inspect([nil, (m |> Map.get(:age))])
    IO.inspect(if(length(l) > 5, do: nil, else: (m |> Map.get(:age))))
    IO.inspect(Enum.member?([nil, 5], (m |> Map.get(:age))))
    IO.inspect((m |> Map.get(:age)) == List.first(l))
    IO.inspect(List.first(l) == (m |> Map.get(:age)))
    IO.inspect((m |> Map.get(:age)) == 5.0)
    IO.inspect((m |> Map.get(:age)) > 5.5)
    IO.inspect(max((m |> Map.get(:age)), 5.5))
    IO.inspect(Integer.to_string((m |> Map.get(:age))))
    IO.inspect({(m |> Map.get(:age)), (m |> Map.get(:age))})
    IO.puts("age #{(m |> Map.get(:age))}")
    IO.inspect(abs((m |> Map.get(:age))) |> to_string())
  end

  def age_default(l, m) do
    IO.puts(Map.get(m, :age, 0))
    IO.inspect(Map.get(m, :age, 0) / 2)
    IO.inspect(Map.get(m, :age, 0) + 1.5)
    IO.inspect(Map.get(m, :age, 0) * 2)
    IO.inspect(Map.get(m, :age, 0) in [nil, 5])
    IO.inspect(Map.get(m, :age, 0) not in [nil, 5])
    IO.inspect([nil, Map.get(m, :age, 0)])
    IO.inspect(if(length(l) > 5, do: nil, else: Map.get(m, :age, 0)))
    IO.inspect(Enum.member?([nil, 5], Map.get(m, :age, 0)))
    IO.inspect(Map.get(m, :age, 0) == List.first(l))
    IO.inspect(List.first(l) == Map.get(m, :age, 0))
    IO.inspect(Map.get(m, :age, 0) == 5.0)
    IO.inspect(Map.get(m, :age, 0) > 5.5)
    IO.inspect(max(Map.get(m, :age, 0), 5.5))
    IO.inspect(Integer.to_string(Map.get(m, :age, 0)))
    IO.inspect({Map.get(m, :age, 0), Map.get(m, :age, 0)})
    IO.puts("age #{Map.get(m, :age, 0)}")
    IO.inspect(abs(Map.get(m, :age, 0)) |> to_string())
  end

  def name_get(_l, m) do
    IO.puts(Map.get(m, :name))
    IO.inspect(Map.get(m, :name) <> "!")
    IO.inspect(Map.get(m, :name) in [nil, ""])
    IO.inspect([nil, Map.get(m, :name)])
    IO.inspect(String.length(Map.get(m, :name)))
    IO.inspect(Enum.member?([nil, "Ada"], Map.get(m, :name)))
    IO.inspect(Map.get(m, :name) || "none")
  end

  def name_fetch(_l, m) do
    IO.puts(Map.fetch!(m, :name))
    IO.inspect(Map.fetch!(m, :name) <> "!")
    IO.inspect(Map.fetch!(m, :name) in [nil, ""])
    IO.inspect([nil, Map.fetch!(m, :name)])
    IO.inspect(String.length(Map.fetch!(m, :name)))
    IO.inspect(Enum.member?([nil, "Ada"], Map.fetch!(m, :name)))
    IO.inspect(Map.fetch!(m, :name) || "none")
  end

  def name_bare(_l, m) do
    IO.puts(m |> Map.get(:name))
    IO.inspect([nil, m |> Map.get(:name)])
    IO.inspect(String.length(m |> Map.get(:name)))
    IO.inspect(Enum.member?([nil, "Ada"], m |> Map.get(:name)))
    IO.inspect(m |> Map.get(:name) || "none")
  end

  def name_piped(_l, m) do
    IO.puts((m |> Map.get(:name)))
    IO.inspect((m |> Map.get(:name)) <> "!")
    IO.inspect((m |> Map.get(:name)) in [nil, ""])
    IO.inspect([nil, (m |> Map.get(:name))])
    IO.inspect(String.length((m |> Map.get(:name))))
    IO.inspect(Enum.member?([nil, "Ada"], (m |> Map.get(:name))))
    IO.inspect((m |> Map.get(:name)) || "none")
  end

  def name_default(_l, m) do
    IO.puts(Map.get(m, :name, ""))
    IO.inspect(Map.get(m, :name, "") <> "!")
    IO.inspect(Map.get(m, :name, "") in [nil, ""])
    IO.inspect([nil, Map.get(m, :name, "")])
    IO.inspect(String.length(Map.get(m, :name, "")))
    IO.inspect(Enum.member?([nil, "Ada"], Map.get(m, :name, "")))
    IO.inspect(Map.get(m, :name, "") || "none")
  end

  def on_get(_l, m) do
    IO.puts(Map.get(m, :on))
    IO.inspect(Map.get(m, :on) && 1)
    IO.inspect(Map.get(m, :on) == :error)
    IO.inspect(Map.get(m, :on) in [nil, false])
    IO.inspect([nil, Map.get(m, :on)])
    IO.inspect(not Map.get(m, :on))
    IO.inspect(if Map.get(m, :on), do: 1, else: 2)
  end

  def on_fetch(_l, m) do
    IO.puts(Map.fetch!(m, :on))
    IO.inspect(Map.fetch!(m, :on) && 1)
    IO.inspect(Map.fetch!(m, :on) == :error)
    IO.inspect(Map.fetch!(m, :on) in [nil, false])
    IO.inspect([nil, Map.fetch!(m, :on)])
    IO.inspect(not Map.fetch!(m, :on))
    IO.inspect(if Map.fetch!(m, :on), do: 1, else: 2)
  end

  def on_bare(_l, m) do
    IO.puts(m |> Map.get(:on))
    IO.inspect(m |> Map.get(:on) && 1)
    IO.inspect(m |> Map.get(:on) == :error)
    IO.inspect([nil, m |> Map.get(:on)])
    IO.inspect(if m |> Map.get(:on), do: 1, else: 2)
  end

  def on_piped(_l, m) do
    IO.puts((m |> Map.get(:on)))
    IO.inspect((m |> Map.get(:on)) && 1)
    IO.inspect((m |> Map.get(:on)) == :error)
    IO.inspect((m |> Map.get(:on)) in [nil, false])
    IO.inspect([nil, (m |> Map.get(:on))])
    IO.inspect(not (m |> Map.get(:on)))
    IO.inspect(if (m |> Map.get(:on)), do: 1, else: 2)
  end

  def on_default(_l, m) do
    IO.puts(Map.get(m, :on, false))
    IO.inspect(Map.get(m, :on, false) && 1)
    IO.inspect(Map.get(m, :on, false) == :error)
    IO.inspect(Map.get(m, :on, false) in [nil, false])
    IO.inspect([nil, Map.get(m, :on, false)])
    IO.inspect(not Map.get(m, :on, false))
    IO.inspect(if Map.get(m, :on, false), do: 1, else: 2)
  end

  def kind_get(_l, m) do
    IO.puts(Map.get(m, :kind))
    IO.inspect(Map.get(m, :kind) == :error)
    IO.inspect(Map.get(m, :kind) in [nil, :a])
    IO.inspect([nil, Map.get(m, :kind)])
    IO.inspect(Atom.to_string(Map.get(m, :kind)))
    IO.inspect(Map.get(m, :kind) == nil)
  end

  def kind_fetch(_l, m) do
    IO.puts(Map.fetch!(m, :kind))
    IO.inspect(Map.fetch!(m, :kind) == :error)
    IO.inspect(Map.fetch!(m, :kind) in [nil, :a])
    IO.inspect([nil, Map.fetch!(m, :kind)])
    IO.inspect(Atom.to_string(Map.fetch!(m, :kind)))
    IO.inspect(Map.fetch!(m, :kind) == nil)
  end

  def kind_bare(_l, m) do
    IO.puts(m |> Map.get(:kind))
    IO.inspect(m |> Map.get(:kind) == :error)
    IO.inspect([nil, m |> Map.get(:kind)])
    IO.inspect(Atom.to_string(m |> Map.get(:kind)))
    IO.inspect(m |> Map.get(:kind) == nil)
  end

  def kind_piped(_l, m) do
    IO.puts((m |> Map.get(:kind)))
    IO.inspect((m |> Map.get(:kind)) == :error)
    IO.inspect((m |> Map.get(:kind)) in [nil, :a])
    IO.inspect([nil, (m |> Map.get(:kind))])
    IO.inspect(Atom.to_string((m |> Map.get(:kind))))
    IO.inspect((m |> Map.get(:kind)) == nil)
  end

  def kind_default(_l, m) do
    IO.puts(Map.get(m, :kind, :none))
    IO.inspect(Map.get(m, :kind, :none) == :error)
    IO.inspect(Map.get(m, :kind, :none) in [nil, :a])
    IO.inspect([nil, Map.get(m, :kind, :none)])
    IO.inspect(Atom.to_string(Map.get(m, :kind, :none)))
    IO.inspect(Map.get(m, :kind, :none) == nil)
  end

  def rate_get(_l, m) do
    IO.puts(Map.get(m, :rate))
    IO.inspect(Map.get(m, :rate) / 2)
    IO.inspect(Map.get(m, :rate) + 1)
    IO.inspect(Map.get(m, :rate) in [nil, 1.5])
    IO.inspect(round(Map.get(m, :rate)))
    IO.inspect(Map.get(m, :rate) == 1)
    IO.inspect([nil, Map.get(m, :rate)])
  end

  def rate_fetch(_l, m) do
    IO.puts(Map.fetch!(m, :rate))
    IO.inspect(Map.fetch!(m, :rate) / 2)
    IO.inspect(Map.fetch!(m, :rate) + 1)
    IO.inspect(Map.fetch!(m, :rate) in [nil, 1.5])
    IO.inspect(round(Map.fetch!(m, :rate)))
    IO.inspect(Map.fetch!(m, :rate) == 1)
    IO.inspect([nil, Map.fetch!(m, :rate)])
  end

  def rate_bare(_l, m) do
    IO.puts(m |> Map.get(:rate))
    IO.inspect(round(m |> Map.get(:rate)))
    IO.inspect(m |> Map.get(:rate) == 1)
    IO.inspect([nil, m |> Map.get(:rate)])
  end

  def rate_piped(_l, m) do
    IO.puts((m |> Map.get(:rate)))
    IO.inspect((m |> Map.get(:rate)) / 2)
    IO.inspect((m |> Map.get(:rate)) + 1)
    IO.inspect((m |> Map.get(:rate)) in [nil, 1.5])
    IO.inspect(round((m |> Map.get(:rate))))
    IO.inspect((m |> Map.get(:rate)) == 1)
    IO.inspect([nil, (m |> Map.get(:rate))])
  end

  def rate_default(_l, m) do
    IO.puts(Map.get(m, :rate, 0.0))
    IO.inspect(Map.get(m, :rate, 0.0) / 2)
    IO.inspect(Map.get(m, :rate, 0.0) + 1)
    IO.inspect(Map.get(m, :rate, 0.0) in [nil, 1.5])
    IO.inspect(round(Map.get(m, :rate, 0.0)))
    IO.inspect(Map.get(m, :rate, 0.0) == 1)
    IO.inspect([nil, Map.get(m, :rate, 0.0)])
  end

  def other_size(l, m) do
    IO.puts(map_size(m))
    IO.inspect(map_size(m) / 2)
    IO.inspect(map_size(m) + 1.5)
    IO.inspect(map_size(m) in [nil, 5])
    IO.inspect([nil, map_size(m)])
    IO.inspect(map_size(m) == List.first(l))
    IO.puts("size #{map_size(m)}")
    IO.puts((map_size(m)))
    IO.inspect(Enum.member?([nil, 5], map_size(m)))
  end

  def other_has(_l, m) do
    IO.puts(Map.has_key?(m, :age))
    IO.inspect([nil, Map.has_key?(m, :age)])
    IO.inspect(Map.has_key?(m, :age) in [nil, true])
    IO.inspect(Map.has_key?(m, :age) && 1)
    IO.inspect(Map.has_key?(m, :age) == :error)
    IO.puts((Map.has_key?(m, :age)))
  end

  def other_hasnt(_l, m) do
    IO.puts(Map.has_key?(m, :other))
    IO.inspect([nil, Map.has_key?(m, :other)])
    IO.inspect(Map.has_key?(m, :other) || 1)
  end

  def other_keys(_l, m) do
    IO.inspect(Enum.sort(Map.keys(m)))
    IO.inspect([nil, Enum.sort(Map.keys(m))])
    IO.inspect(length(Map.keys(m)) / 2)
    IO.inspect(:age in Map.keys(m))
    IO.puts(hd(Enum.sort(Map.keys(m))))
    IO.inspect([nil, length(Map.keys(m))])
  end

  def other_fetched(_l, m) do
    IO.inspect(Map.fetch(m, :age))
    IO.inspect(Map.fetch(m, :age) == :error)
  end

  def other_put(_l, m) do
    IO.inspect(Map.put(m, :age, 6).age)
    IO.puts(Map.put(m, :age, 6).age)
    IO.inspect(Map.put(m, :age, 6).age / 2)
    IO.inspect([nil, Map.put(m, :age, 6).age])
    IO.inspect(map_size(Map.put(m, :age, 6)) / 2)
    IO.inspect(Map.put(m, :age, 6) == m)
    IO.inspect([nil, Map.put(m, :age, 6)] |> length())
  end

  def other_update(_l, m) do
    IO.inspect(Map.update(m, :age, 0, fn a -> a + 1 end).age)
    IO.puts(Map.update(m, :age, 0, fn a -> a + 1 end).age)
    IO.inspect(Map.update(m, :age, 0, fn a -> a + 1 end).age / 2)
    IO.inspect(Map.update(m, :age, 0, fn a -> a + 1 end) == m)
  end

  def other_updated(_l, m) do
    IO.inspect(Map.update!(m, :age, fn a -> a + 1 end).age)
    IO.puts(Map.update!(m, :age, fn a -> a + 1 end).age)
    IO.inspect(Map.update!(m, :age, fn a -> a + 1 end).age in [nil, 6])
  end

  def other_piped_size(_l, m) do
    IO.puts((m |> map_size()))
    IO.inspect((m |> map_size()) / 2)
    IO.inspect([nil, (m |> map_size())])
  end

  def other_piped_put(_l, m) do
    IO.puts((m |> Map.put(:age, 6)).age)
    IO.inspect((m |> Map.put(:age, 6)).age / 2)
    IO.inspect((m |> Map.put(:age, 6)) == m)
  end

  def main() do
    for {l, m} <- [{[5], %{name: "", age: 5, on: true, kind: :a, rate: 1.5}}, {[], %{name: "Ada", age: 7, on: false, kind: :b, rate: 2.0}}] do
      IO.puts("age_get")
      age_get(l, m)
      IO.puts("age_fetch")
      age_fetch(l, m)
      IO.puts("age_bare")
      age_bare(l, m)
      IO.puts("age_piped")
      age_piped(l, m)
      IO.puts("age_default")
      age_default(l, m)
      IO.puts("name_get")
      name_get(l, m)
      IO.puts("name_fetch")
      name_fetch(l, m)
      IO.puts("name_bare")
      name_bare(l, m)
      IO.puts("name_piped")
      name_piped(l, m)
      IO.puts("name_default")
      name_default(l, m)
      IO.puts("on_get")
      on_get(l, m)
      IO.puts("on_fetch")
      on_fetch(l, m)
      IO.puts("on_bare")
      on_bare(l, m)
      IO.puts("on_piped")
      on_piped(l, m)
      IO.puts("on_default")
      on_default(l, m)
      IO.puts("kind_get")
      kind_get(l, m)
      IO.puts("kind_fetch")
      kind_fetch(l, m)
      IO.puts("kind_bare")
      kind_bare(l, m)
      IO.puts("kind_piped")
      kind_piped(l, m)
      IO.puts("kind_default")
      kind_default(l, m)
      IO.puts("rate_get")
      rate_get(l, m)
      IO.puts("rate_fetch")
      rate_fetch(l, m)
      IO.puts("rate_bare")
      rate_bare(l, m)
      IO.puts("rate_piped")
      rate_piped(l, m)
      IO.puts("rate_default")
      rate_default(l, m)
      IO.puts("other_size")
      other_size(l, m)
      IO.puts("other_has")
      other_has(l, m)
      IO.puts("other_hasnt")
      other_hasnt(l, m)
      IO.puts("other_keys")
      other_keys(l, m)
      IO.puts("other_fetched")
      other_fetched(l, m)
      IO.puts("other_put")
      other_put(l, m)
      IO.puts("other_update")
      other_update(l, m)
      IO.puts("other_updated")
      other_updated(l, m)
      IO.puts("other_piped_size")
      other_piped_size(l, m)
      IO.puts("other_piped_put")
      other_piped_put(l, m)
    end
  end
end

Main.main()
