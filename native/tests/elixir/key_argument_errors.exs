defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def maps() do
    show(fn -> inspect(Map.fetch!(%{"a\"b" => 255}, ~s(a "b" #{-7})), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{"a" => 255}, ~s(a\)b)), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{"a" => 255}, ~S(a "b")), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{"a" => 255}, ~s[a (b]), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{"a" => 255}, "a \" (b"), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{?a => 255}, ?(), pretty: true) end)

    show(fn -> inspect(Map.fetch!(elem({1, %{"a" => 255}}, 1), "b"), pretty: true) end)

    show(fn -> inspect(Map.fetch!(then(%{"a" => 255}, fn m -> m end), "b"), pretty: true) end)

    show(fn -> inspect(%{"a" => 255} |> Map.fetch!("b"), pretty: true) end)

    show(fn ->
      inspect(%{a: 1} |> Map.put(:c, 2) |> Map.delete(:c) |> Map.fetch!(:b), pretty: true)
    end)

    show(fn -> inspect(Map.fetch!(%{{1, "a"} => 1}, {2, "b"}), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{1.5 => 1}, 2.5), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{}, :a), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{a: [1, 2]}, :b), pretty: true) end)

    show(fn -> inspect(Map.fetch!(%{a: %{b: 1}}, :b), pretty: true) end)

    show(fn -> inspect(Map.update!(%{"a" => 255}, ~s(a "b"), fn v -> v end), pretty: true) end)

    show(fn -> inspect(Map.update!(%{a: 1}, :b, fn v -> v + 1 end), pretty: true) end)

    show(fn -> inspect(Map.replace!(%{"a" => 255}, ~s(a #{1}), 1), pretty: true) end)

    show(fn -> inspect(Map.replace!(%{a: 1}, :b, 2), pretty: true) end)

    show(fn -> inspect(Map.pop!(%{"a" => 255}, ~s(a "b")), pretty: true) end)

    show(fn -> inspect(Map.pop!(%{a: 1}, :b), pretty: true) end)

    show(fn -> inspect(%{a: 1} |> Map.pop!(:b), pretty: true) end)

    show(fn -> inspect(Map.pop!(elem({1, %{"a" => 255}}, 1), "b"), pretty: true) end)

    show(fn -> inspect(Map.pop!(%{a: 1}, :a), pretty: true) end)

    show(fn ->
      x = %{a: 1}
      inspect(x.b, pretty: true)
    end)

    show(fn ->
      x = %{a: %{c: 1}}
      inspect(x.a.b, pretty: true)
    end)

    :ok
  end

  def keywords() do
    show(fn -> inspect(Keyword.fetch!([a: 1], :b), pretty: true) end)

    show(fn ->
      inspect(
        Keyword.fetch!(Keyword.update!([{:nfc, ["x\ty\n", "#{1 + 1}z"]}], :a, fn v -> v end), :b),
        pretty: true
      )
    end)

    show(fn -> inspect(Keyword.fetch!([a: 1, a: 2], :b), pretty: true) end)

    show(fn -> inspect(Keyword.fetch!([a: "x"], String.to_atom(~s(a "b"))), pretty: true) end)

    show(fn -> inspect([a: 1] |> Keyword.fetch!(:b), pretty: true) end)

    show(fn -> inspect(Keyword.fetch!(elem({1, [a: 1]}, 1), :b), pretty: true) end)

    show(fn -> inspect(Keyword.update!([a: 1], :b, fn v -> v end), pretty: true) end)

    show(fn -> inspect(Keyword.update!([nfc: ["x"]], :a, fn v -> v end), pretty: true) end)

    show(fn -> inspect([a: 1] |> Keyword.update!(:b, fn v -> v end), pretty: true) end)

    show(fn -> inspect(Keyword.replace!([a: 1], :b, 2), pretty: true) end)

    show(fn ->
      inspect(Keyword.replace!([a: 1, c: "x"] |> Keyword.delete(:c), :b, 2), pretty: true)
    end)

    show(fn -> inspect(Keyword.pop!([a: 1], :b), pretty: true) end)

    show(fn -> inspect([a: 1] |> Keyword.pop!(:b), pretty: true) end)

    show(fn -> inspect(Keyword.pop!([a: 1, b: 2], :b), pretty: true) end)

    show(fn -> inspect(Keyword.update!([a: 1], :a, fn v -> v + 1 end), pretty: true) end)

    show(fn -> inspect(Keyword.replace!([a: 1], :a, 2), pretty: true) end)

    :ok
  end

  def main() do
    maps()
    keywords()
  end
end

Main.main()
