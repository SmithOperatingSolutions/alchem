defmodule BooleanDefaults do
  # A map of booleans read with a default that is an atom gives the
  # boolean where the key is there and the default where it is not, an
  # atom either way, as Elixir's booleans are atoms; and so does a keyword
  # list of booleans, and flags[k] || :unset.
  def unset() do
    IO.puts("default evaluated")
    :unset
  end

  def key_error(f) do
    try do
      f.()
      "found"
    rescue
      e in KeyError -> Exception.message(e)
    end
  end

  def main() do
    flags = %{a: true, b: false}
    k = :c
    IO.inspect(Map.get(flags, k, :unset))
    IO.inspect(Map.get(flags, :a, :unset))
    IO.inspect(Map.get(flags, :b, :unset))
    IO.inspect(Map.get(flags, :c, :unset))
    for key <- [:a, :b, :c] do
      IO.inspect(Map.get(flags, key, :unset))
    end
    IO.inspect(Enum.map([:b, :c], &Map.get(flags, &1, :none)))
    IO.inspect(flags |> Map.get(k, :unset))
    IO.inspect(Map.get(flags, :b, unset()))
    IO.inspect(Map.get(flags, k, unset()))
    IO.inspect(Map.get(flags, k, :unset) == :unset)
    IO.inspect(if Map.get(flags, :b, :unset), do: "truthy", else: "falsy")
    IO.inspect(if Map.get(flags, k, :unset), do: "truthy", else: "falsy")
    IO.inspect(is_boolean(Map.get(flags, :a, :unset)))
    IO.inspect(flags[k] || :unset)
    IO.inspect(flags[:a] || :unset)
    IO.inspect(flags[:b] || :unset)
    IO.inspect(Map.get(flags, k))
    IO.inspect(Map.get(flags, :b))
    IO.inspect(Map.get(flags, k, false))
    names = %{"on" => true, "off" => false}
    IO.inspect(Map.get(names, "on", :unset))
    IO.inspect(Map.get(names, "gone", :unset))
    options = [verbose: true, quiet: false]
    IO.inspect(Keyword.get(options, :quiet, :unset))
    IO.inspect(Keyword.get(options, :color, :unset))
    IO.inspect(options[:color] || :auto)
    IO.puts(key_error(fn -> Map.fetch!(names, "gone") end))
    IO.puts(key_error(fn -> Map.fetch!(flags, :a) end))
  end
end

BooleanDefaults.main()
