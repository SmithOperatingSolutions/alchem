defmodule Main do
  def maps() do
    try do
      IO.inspect(Map.fetch!(%{"a\"b" => 255}, ~s(a "b" #{-7})))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{"a" => 255}, ~s(a\)b)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{"a" => 255}, ~S(a "b")))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{"a" => 255}, ~s[a (b]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{"a" => 255}, "a \" (b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{?a => 255}, ?())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(elem({1, %{"a" => 255}}, 1), "b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(then(%{"a" => 255}, fn m -> m end), "b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(%{"a" => 255} |> Map.fetch!("b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(%{a: 1} |> Map.put(:c, 2) |> Map.delete(:c) |> Map.fetch!(:b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{{1, "a"} => 1}, {2, "b"}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{1.5 => 1}, 2.5))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{}, :a))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{a: [1, 2]}, :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.fetch!(%{a: %{b: 1}}, :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.update!(%{"a" => 255}, ~s(a "b"), fn v -> v end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.update!(%{a: 1}, :b, fn v -> v + 1 end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.replace!(%{"a" => 255}, ~s(a #{1}), 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.replace!(%{a: 1}, :b, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.pop!(%{"a" => 255}, ~s(a "b")))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.pop!(%{a: 1}, :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(%{a: 1} |> Map.pop!(:b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.pop!(elem({1, %{"a" => 255}}, 1), "b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Map.pop!(%{a: 1}, :a))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = %{a: 1}
      IO.inspect(x.b)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = %{a: %{c: 1}}
      IO.inspect(x.a.b)
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def keywords() do
    try do
      IO.inspect(Keyword.fetch!([a: 1], :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.fetch!(Keyword.update!([{:nfc, ["x\ty\n", "#{1 + 1}z"]}], :a, fn v -> v end), :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.fetch!([a: 1, a: 2], :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.fetch!([a: "x"], String.to_atom(~s(a "b"))))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect([a: 1] |> Keyword.fetch!(:b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.fetch!(elem({1, [a: 1]}, 1), :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.update!([a: 1], :b, fn v -> v end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.update!([nfc: ["x"]], :a, fn v -> v end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect([a: 1] |> Keyword.update!(:b, fn v -> v end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.replace!([a: 1], :b, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.replace!([a: 1, c: "x"] |> Keyword.delete(:c), :b, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.pop!([a: 1], :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect([a: 1] |> Keyword.pop!(:b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.pop!([a: 1, b: 2], :b))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.update!([a: 1], :a, fn v -> v + 1 end))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.replace!([a: 1], :a, 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def main() do
    maps()
    keywords()
  end
end

Main.main()
