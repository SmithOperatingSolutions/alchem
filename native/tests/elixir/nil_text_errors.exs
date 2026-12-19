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
      inspect(Kernel.to_string(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Kernel.inspect(Enum.at(l, 5)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(<<Enum.at(l, 5)>>)
    end)
    :ok
  end

  def int_text_idx() do
    show(fn ->
      m = %{"a" => 1}
      inspect("a#{m["b"]}b")
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect("a" <> to_string(m["b"]))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(String.slice("abc", m["b"], 1))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Kernel.inspect(m["b"]))
    end)
    :ok
  end

  def int_text_get() do
    show(fn ->
      m = %{"a" => 1}
      inspect("a#{Map.get(m, "b")}b")
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect("a" <> to_string(Map.get(m, "b")))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(String.slice("abc", Map.get(m, "b"), 1))
    end)
    show(fn ->
      m = %{"a" => 1}
      inspect(Kernel.inspect(Map.get(m, "b")))
    end)
    :ok
  end

  def int_text_kw() do
    show(fn ->
      kw = [a: 1]
      inspect("a#{kw[:b]}b")
    end)
    show(fn ->
      kw = [a: 1]
      inspect("a" <> to_string(kw[:b]))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(String.slice("abc", kw[:b], 1))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Kernel.inspect(kw[:b]))
    end)
    :ok
  end

  def int_text_kwget() do
    show(fn ->
      kw = [a: 1]
      inspect("a#{Keyword.get(kw, :b)}b")
    end)
    show(fn ->
      kw = [a: 1]
      inspect("a" <> to_string(Keyword.get(kw, :b)))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(String.slice("abc", Keyword.get(kw, :b), 1))
    end)
    show(fn ->
      kw = [a: 1]
      inspect(Kernel.inspect(Keyword.get(kw, :b)))
    end)
    :ok
  end

  def int_text_find() do
    show(fn ->
      l = [1, 2]
      inspect("a#{Enum.find(l, fn x -> x > 5 end)}b")
    end)
    show(fn ->
      l = [1, 2]
      inspect("a" <> to_string(Enum.find(l, fn x -> x > 5 end)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.slice("abc", Enum.find(l, fn x -> x > 5 end), 1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Kernel.inspect(Enum.find(l, fn x -> x > 5 end)))
    end)
    :ok
  end

  def int_text_first() do
    show(fn ->
      l = [1, 2]
      inspect("a#{List.first(Enum.drop(l, 5))}b")
    end)
    show(fn ->
      l = [1, 2]
      inspect("a" <> to_string(List.first(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.slice("abc", List.first(Enum.drop(l, 5)), 1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Kernel.inspect(List.first(Enum.drop(l, 5))))
    end)
    :ok
  end

  def int_text_var() do
    show(fn ->
      x = nil
      inspect("a#{x}b")
    end)
    show(fn ->
      x = nil
      inspect("a" <> to_string(x))
    end)
    show(fn ->
      x = nil
      inspect(Kernel.inspect(x))
    end)
    :ok
  end

  def int_text_lit() do
    show(fn ->
      inspect("a" <> to_string(nil))
    end)
    show(fn ->
      inspect(Kernel.inspect(nil))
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
      inspect(String.to_integer(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_float(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_atom(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_existing_atom(Enum.at(l, 3)))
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
      inspect(String.contains?("abc", Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.starts_with?(Enum.at(l, 3), "a"))
    end)
    :ok
  end

  def str_text_at_2() do
    show(fn ->
      l = ["a"]
      inspect(String.starts_with?("abc", Enum.at(l, 3)))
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
      inspect(String.replace("abc", Enum.at(l, 3), "b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.replace("abc", "a", Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.slice(Enum.at(l, 3), 0, 1))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.slice(Enum.at(l, 3), 0..1))
    end)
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
      inspect(String.pad_leading("a", 3, Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.duplicate(Enum.at(l, 3), 2))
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
    :ok
  end

  def str_text_at_3() do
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
    show(fn ->
      l = ["a"]
      inspect(String.length(Enum.at(l, 3)) + 1)
    end)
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
      inspect(to_string(Enum.at(l, 3)))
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
    :ok
  end

  def str_text_at_4() do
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
      inspect(Path.join("a", Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.basename(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.dirname(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.extname(Enum.at(l, 3)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_integer(Enum.at(l, 3), 16))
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
      inspect(Enum.map_join(["a", "b"], Enum.at(l, 3), fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(<<Enum.at(l, 3)::binary, "b">>)
    end)
    show(fn ->
      l = ["a"]
      inspect(binary_part(Enum.at(l, 3), 0, 1))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_charlist(Enum.at(l, 3)) ++ [1])
    end)
    show(fn ->
      l = ["a"]
      inspect(Atom.to_string(String.to_atom(Enum.at(l, 3))))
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
    show(fn ->
      l = ["a"]
      inspect(String.to_integer(Enum.at(l, 3) <> "1"))
    end)
    :ok
  end

  def str_text_idx() do
    show(fn ->
      m = %{"a" => "x"}
      inspect(m["b"] <> "b")
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(String.starts_with?(m["b"], "a"))
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(String.valid?(m["b"]))
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(Path.dirname(m["b"]))
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(String.to_charlist(m["b"]) ++ [1])
    end)
    show(fn ->
      m = %{"a" => "x"}
      inspect(String.to_integer(m["b"] <> "1"))
    end)
    :ok
  end

  def str_text_find() do
    show(fn ->
      l = ["a"]
      inspect(Enum.find(l, fn x -> x == "z" end) <> "b")
    end)
    show(fn ->
      l = ["a"]
      inspect(String.starts_with?(Enum.find(l, fn x -> x == "z" end), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.valid?(Enum.find(l, fn x -> x == "z" end)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.dirname(Enum.find(l, fn x -> x == "z" end)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_charlist(Enum.find(l, fn x -> x == "z" end)) ++ [1])
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_integer(Enum.find(l, fn x -> x == "z" end) <> "1"))
    end)
    :ok
  end

  def str_text_last() do
    show(fn ->
      l = ["a"]
      inspect(List.last(Enum.drop(l, 5)) <> "b")
    end)
    show(fn ->
      l = ["a"]
      inspect(String.starts_with?(List.last(Enum.drop(l, 5)), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.valid?(List.last(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.dirname(List.last(Enum.drop(l, 5))))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_charlist(List.last(Enum.drop(l, 5))) ++ [1])
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_integer(List.last(Enum.drop(l, 5)) <> "1"))
    end)
    :ok
  end

  def int_text_present() do
    show(fn ->
      l = [1, 2]
      inspect("a#{Enum.at(l, 0)}b")
    end)
    show(fn ->
      l = [1, 2]
      inspect(to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(inspect(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect("a" <> to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.duplicate("a", Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.pad_leading("a", Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.slice("abc", Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = [1, 2]
      inspect(String.at("abc", Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Kernel.to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(Kernel.inspect(Enum.at(l, 0)))
    end)
    show(fn ->
      l = [1, 2]
      inspect(<<Enum.at(l, 0)>>)
    end)
    :ok
  end

  def str_text_present_1() do
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) <> "b")
    end)
    show(fn ->
      l = ["a"]
      inspect("b" <> Enum.at(l, 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.upcase(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.downcase(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.capitalize(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.length(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(byte_size(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.split(Enum.at(l, 0), ","))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.split(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.split("a,b", Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_integer(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_float(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_atom(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_existing_atom(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.trim(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.trim_leading(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.trim(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.contains?(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.contains?("abc", Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.starts_with?(Enum.at(l, 0), "a"))
    end)
    :ok
  end

  def str_text_present_2() do
    show(fn ->
      l = ["a"]
      inspect(String.starts_with?("abc", Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.ends_with?(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.replace(Enum.at(l, 0), "a", "b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.replace("abc", Enum.at(l, 0), "b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.replace("abc", "a", Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.slice(Enum.at(l, 0), 0, 1))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.slice(Enum.at(l, 0), 0..1))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.at(Enum.at(l, 0), 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.reverse(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.pad_leading(Enum.at(l, 0), 3))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.pad_trailing(Enum.at(l, 0), 3))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.pad_leading("a", 3, Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.duplicate(Enum.at(l, 0), 2))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.first(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.last(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.graphemes(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.codepoints(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_charlist(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.valid?(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.equivalent?(Enum.at(l, 0), "a"))
    end)
    :ok
  end

  def str_text_present_3() do
    show(fn ->
      l = ["a"]
      inspect(String.jaro_distance(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.split_at(Enum.at(l, 0), 1))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.next_grapheme(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.printable?(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.myers_difference(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.bag_distance(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.normalize(Enum.at(l, 0), :nfc))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.splitter(Enum.at(l, 0), ",") |> Enum.to_list())
    end)
    show(fn ->
      l = ["a"]
      inspect(String.trim_trailing(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.length(Enum.at(l, 0)) + 1)
    end)
    show(fn ->
      l = ["a"]
      inspect("#{Enum.at(l, 0)}")
    end)
    show(fn ->
      l = ["a"]
      inspect("a#{Enum.at(l, 0)}b")
    end)
    show(fn ->
      l = ["a"]
      inspect(to_string(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(inspect(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.at(l, 0) =~ "a")
    end)
    show(fn ->
      l = ["a"]
      inspect("abc" =~ Enum.at(l, 0))
    end)
    show(fn ->
      l = ["a"]
      inspect(Integer.parse(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Float.parse(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Base.encode16(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Base.encode64(Enum.at(l, 0)))
    end)
    :ok
  end

  def str_text_present_4() do
    show(fn ->
      l = ["a"]
      inspect(Base.decode64(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.join(Enum.at(l, 0), "a"))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.join("a", Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.basename(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.dirname(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Path.extname(Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_integer(Enum.at(l, 0), 16))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.join([Enum.at(l, 0), "a"], "-"))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.join(["a", "b"], Enum.at(l, 0)))
    end)
    show(fn ->
      l = ["a"]
      inspect(Enum.map_join(["a", "b"], Enum.at(l, 0), fn x -> x end))
    end)
    show(fn ->
      l = ["a"]
      inspect(<<Enum.at(l, 0)::binary, "b">>)
    end)
    show(fn ->
      l = ["a"]
      inspect(binary_part(Enum.at(l, 0), 0, 1))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_charlist(Enum.at(l, 0)) ++ [1])
    end)
    show(fn ->
      l = ["a"]
      inspect(Atom.to_string(String.to_atom(Enum.at(l, 0))))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.replace_prefix(Enum.at(l, 0), "a", "b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.replace_suffix(Enum.at(l, 0), "a", "b"))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.chunk(Enum.at(l, 0), :valid))
    end)
    show(fn ->
      l = ["a"]
      inspect(String.to_integer(Enum.at(l, 0) <> "1"))
    end)
    :ok
  end

  def main() do
    int_text_at()
    int_text_idx()
    int_text_get()
    int_text_kw()
    int_text_kwget()
    int_text_find()
    int_text_first()
    int_text_var()
    int_text_lit()
    str_text_at_1()
    str_text_at_2()
    str_text_at_3()
    str_text_at_4()
    str_text_idx()
    str_text_find()
    str_text_last()
    int_text_present()
    str_text_present_1()
    str_text_present_2()
    str_text_present_3()
    str_text_present_4()
  end
end

Main.main()
