defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def slices() do
    show(fn -> inspect(String.slice("AbC,d", -7, -7), pretty: true) end)

    show(fn -> inspect(String.slice("héllo", 1, -1), pretty: true) end)

    show(fn -> inspect(String.slice("", 0, -1), pretty: true) end)

    show(fn -> inspect(String.slice(<<255, 254>>, -1, -1), pretty: true) end)

    show(fn -> inspect(String.slice("abc", 2..0//-2), pretty: true) end)

    show(fn -> inspect(String.slice("abc", 2..0//-1), pretty: true) end)

    show(fn -> inspect(String.slice("abc", 1, 1), pretty: true) end)

    show(fn -> inspect(String.byte_slice("abc", 0, -1), pretty: true) end)

    show(fn -> inspect(String.at("abc", -10), pretty: true) end)

    show(fn -> inspect(String.split_at("abc", -10), pretty: true) end)

    :ok
  end

  def splits() do
    show(fn -> inspect(String.split("a,b", [",", ""]), pretty: true) end)

    show(fn -> inspect(String.split("a,b", ["", ","]), pretty: true) end)

    show(fn -> inspect(String.split("a,b", [""]), pretty: true) end)

    show(fn -> inspect(String.split("a,b", []), pretty: true) end)

    show(fn -> inspect(String.split("abc", "", parts: 0), pretty: true) end)

    show(fn -> inspect(String.split("a b", " ", parts: -1), pretty: true) end)

    show(fn -> inspect(String.splitter("a,b", [""]) |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(String.splitter("a,b", [",", ""]) |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(String.splitter("a,b", "") |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(String.splitter("a,b", "") |> Enum.take(2), pretty: true) end)

    show(fn -> inspect(String.splitter("a,b", ",") |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(String.splitter("a,b;c", [",", ";"]) |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(String.split("", [""]), pretty: true) end)

    show(fn -> inspect(String.splitter("", [""]) |> Enum.to_list(), pretty: true) end)

    :ok
  end

  def padding() do
    show(fn -> inspect(String.pad_leading("a", -1), pretty: true) end)

    show(fn -> inspect(String.pad_trailing("a", -1), pretty: true) end)

    show(fn -> inspect(String.pad_leading("a", 3, ""), pretty: true) end)

    show(fn -> inspect(String.pad_trailing("a", 3, ""), pretty: true) end)

    show(fn -> inspect(String.duplicate("a", -1), pretty: true) end)

    show(fn -> inspect(String.pad_leading("", -1), pretty: true) end)

    show(fn -> inspect(String.duplicate("", -1), pretty: true) end)

    :ok
  end

  def modes() do
    show(fn -> inspect(String.chunk("abc", :other), pretty: true) end)

    show(fn -> inspect(String.normalize("abc", :other), pretty: true) end)

    show(fn -> inspect(String.upcase("abc", :other), pretty: true) end)

    show(fn -> inspect(String.downcase("abc", :other), pretty: true) end)

    show(fn -> inspect(String.capitalize("abc", :other), pretty: true) end)

    show(fn -> inspect(String.chunk("", :other), pretty: true) end)

    show(fn -> inspect(String.chunk("abc", :valid), pretty: true) end)

    show(fn -> inspect(String.normalize("", :other), pretty: true) end)

    show(fn -> inspect(String.upcase("", :other), pretty: true) end)

    :ok
  end

  def replacing() do
    show(fn -> inspect(String.trim_leading("abc", ""), pretty: true) end)

    show(fn -> inspect(String.trim_trailing("abc", ""), pretty: true) end)

    show(fn -> inspect(String.trim("abc", ""), pretty: true) end)

    show(fn -> inspect(String.replace_leading("abc", "", "x"), pretty: true) end)

    show(fn -> inspect(String.replace_trailing("abc", "", "x"), pretty: true) end)

    :ok
  end

  def numbers() do
    show(fn -> inspect(String.to_integer("x"), pretty: true) end)

    show(fn -> inspect(String.to_integer(""), pretty: true) end)

    show(fn -> inspect(String.to_integer("1.5"), pretty: true) end)

    show(fn -> inspect(String.to_integer("10", 99), pretty: true) end)

    show(fn -> inspect(String.to_integer("zz", 10), pretty: true) end)

    show(fn -> inspect(String.to_float("x"), pretty: true) end)

    show(fn -> inspect(String.to_float("1"), pretty: true) end)

    :ok
  end

  def main() do
    slices()
    splits()
    padding()
    modes()
    replacing()
    numbers()
  end
end

Main.main()
