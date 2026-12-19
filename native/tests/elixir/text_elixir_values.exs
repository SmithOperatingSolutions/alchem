defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def nil_as_text() do
    show(fn -> inspect(to_string(nil), pretty: true) end)

    show(fn -> inspect(to_string(nil), pretty: true) end)

    show(fn ->
      x = nil
      inspect(to_string(x), pretty: true)
    end)

    show(fn ->
      x = nil
      inspect("#{x}", pretty: true)
    end)

    show(fn ->
      x = nil
      inspect("a#{x}b", pretty: true)
    end)

    show(fn ->
      m = %{a: nil}
      inspect(to_string(m.a), pretty: true)
    end)

    show(fn ->
      m = %{a: nil}
      inspect("#{m.a}", pretty: true)
    end)

    show(fn -> inspect(Kernel.to_string(nil), pretty: true) end)

    show(fn -> inspect(nil |> to_string(), pretty: true) end)

    show(fn -> inspect(inspect(to_string(nil)), pretty: true) end)

    show(fn -> inspect(IO.puts(nil), pretty: true) end)

    show(fn -> inspect(IO.puts(to_string(nil)), pretty: true) end)

    show(fn -> inspect(IO.puts(nil), pretty: true) end)

    show(fn -> inspect(IO.iodata_to_binary([to_string(nil), "a"]), pretty: true) end)

    show(fn -> inspect(Enum.join([nil, nil], "-"), pretty: true) end)

    show(fn -> inspect(Enum.map([nil, :a, true], &to_string/1), pretty: true) end)

    show(fn -> inspect(String.length(to_string(nil)), pretty: true) end)

    show(fn -> inspect(to_string(nil) == "", pretty: true) end)

    show(fn -> inspect(to_string(nil) <> "x", pretty: true) end)

    show(fn -> inspect(String.pad_leading(to_string(nil), 3, "*"), pretty: true) end)

    show(fn ->
      x = if 1 > 2, do: :a
      inspect("[#{x}]", pretty: true)
    end)

    show(fn ->
      f = fn -> nil end
      inspect(to_string(f.()), pretty: true)
    end)

    show(fn ->
      f = fn -> nil end
      inspect("#{f.()}", pretty: true)
    end)

    show(fn ->
      {a, b} = {nil, 1}
      inspect("#{a}#{b}", pretty: true)
    end)

    show(fn ->
      inspect(
        case nil do
          x -> to_string(x)
        end,
        pretty: true
      )
    end)

    show(fn -> inspect(to_string(nil && 1), pretty: true) end)

    show(fn -> inspect(Integer.to_string(5) <> to_string(nil), pretty: true) end)

    :ok
  end

  def queries_and_patterns() do
    show(fn -> inspect(URI.query_decoder("a=%zz") |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(URI.query_decoder("a=%zz+b&c=%41%4") |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(URI.query_decoder("a=1&&b=%2") |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(URI.query_decoder("%zz=1&x=%") |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(URI.decode_query("a=%zz+b&c=%41%4"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/a/, "bab", "\\g{9}"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/a/, "bab", "\\g{n}"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(a)/, "bab", "[\\g{1}]"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(a)/, "bab", "[\\g{1}\\g{0}\\1]"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(a)/, "bab", "[\\g{1"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(a)/, "bab", "[\\g{}]"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(?<n>a)/, "bab", "[\\g{n}]"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(a)/, "bab", "[\\\\g{1}]"), pretty: true) end)

    show(fn -> inspect(String.replace("bab", ~r/(a)/, "[\\g{1}]"), pretty: true) end)

    show(fn -> inspect(Regex.compile!("(?<1n>a)"), pretty: true) end)

    show(fn -> inspect(Regex.compile!("(?<n>a)(?<n>b)"), pretty: true) end)

    show(fn -> inspect(Regex.compile!("(?P<n>a)(?P<n>b)"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/a/, "bab", "x\\\\y"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(a)/, "bab", "x\\\\1y"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(a)/, "bab", "x\\\\\\1y"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(a)/, "bab", "$1"), pretty: true) end)

    show(fn -> inspect(Regex.replace(~r/(a)/, "bab", "${1}"), pretty: true) end)

    show(fn -> inspect(URI.decode_query("a=1&&b=2"), pretty: true) end)

    show(fn -> inspect(URI.decode_query("&a=1&"), pretty: true) end)

    show(fn -> inspect(URI.query_decoder("&") |> Enum.to_list(), pretty: true) end)

    show(fn -> inspect(URI.query_decoder("&a") |> Enum.to_list(), pretty: true) end)

    :ok
  end

  def durations() do
    show(fn -> inspect(Duration.from_iso8601("P-9223372036854775808Y"), pretty: true) end)

    :ok
  end

  def main() do
    nil_as_text()
    queries_and_patterns()
    durations()
  end
end

Main.main()
