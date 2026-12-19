defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def int_text_at() do
    show(fn ->
      l = [1, 2]
      inspect("a#{Enum.at(l, 5)}b")
    end)
    show(fn ->
      l = [1, 2]
      inspect(to_string(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(inspect(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect("a" <> to_string(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.duplicate("a", Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.pad_leading("a", Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.slice("abc", Enum.at(l, 5), 1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.at("abc", Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(<<Enum.at(l, 5)>>)
    end)
    :ok
  end

  def str_text_at_1() do
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) <> "b")
    end)
    show(fn ->
      l = ["a"]
      inspect("b" <> Enum.at(l, 3))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.upcase(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.downcase(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.capitalize(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.length(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(byte_size(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.split(Enum.at(l, 3), ","))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.split(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.split("a,b", Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_float(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.trim(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.trim_leading(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.trim(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.contains?(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.starts_with?(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.ends_with?(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.replace(Enum.at(l, 3), "a", "b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.slice(Enum.at(l, 3), 0, 1))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.slice(Enum.at(l, 3), 0..1))
    end)
    :ok
  end

  def str_text_at_2() do
    show(fn ->
      l = ["a"]
      inspect(String.at(Enum.at(l, 3), 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.reverse(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.pad_leading(Enum.at(l, 3), 3))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.pad_trailing(Enum.at(l, 3), 3))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.first(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.last(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.graphemes(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.codepoints(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_charlist(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.valid?(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.equivalent?(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.jaro_distance(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.split_at(Enum.at(l, 3), 1))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.next_grapheme(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.printable?(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.myers_difference(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.bag_distance(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.normalize(Enum.at(l, 3), :nfc))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.splitter(Enum.at(l, 3), ",") |> Enum.to_list())
    end)
    show(fn ->
      l = ["a"]
      inspect(String.trim_trailing(Enum.at(l, 3)))
    end)
    :ok
  end

  def str_text_at_3() do
    show(fn ->
      l = ["a"]
      inspect("#{Enum.at(l, 3)}")
    end)
    show(fn ->
      l = ["a"]
      inspect("a#{Enum.at(l, 3)}b")
    end)
    show(fn ->
      l = ["a"]
      inspect(inspect(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 3) =~ "a")
    end)
    show(fn ->
      l = ["a"]
      inspect("abc" =~ Enum.at(l, 3))
    end)
    show(fn ->
      l = ["a"]
      inspect(Integer.parse(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Float.parse(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Base.encode16(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Base.encode64(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Base.decode64(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.join(Enum.at(l, 3), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.join([Enum.at(l, 3), "a"], "-"))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.join(["a", "b"], Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map_join([Enum.at(l, 3), "a"], ",", fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map_join(["a", "b"], Enum.at(l, 3), fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.replace_prefix(Enum.at(l, 3), "a", "b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.replace_suffix(Enum.at(l, 3), "a", "b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.chunk(Enum.at(l, 3), :valid))
    end)
    :ok
  end

  def str_text_present() do
    show(fn ->
      l = ["a"]
      inspect(byte_size(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.normalize(Enum.at(l, 0), :nfc))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map_join([Enum.at(l, 0), "a"], ",", fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map_join(["a", "b"], Enum.at(l, 0), fn x -> x end))
    end)
    :ok
  end

  def main() do
    int_text_at()
    str_text_at_1()
    str_text_at_2()
    str_text_at_3()
    str_text_present()
  end
end

Main.main()
