defmodule Main do
  def nil_as_text() do
    try do
      IO.inspect(to_string(nil))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(to_string(nil))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = nil
      IO.inspect(to_string(x))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = nil
      IO.inspect("#{x}")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = nil
      IO.inspect("a#{x}b")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      m = %{a: nil}
      IO.inspect(to_string(m.a))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      m = %{a: nil}
      IO.inspect("#{m.a}")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Kernel.to_string(nil))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(nil |> to_string())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(inspect(to_string(nil)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(IO.puts(nil))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(IO.puts(to_string(nil)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(IO.puts(nil))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(IO.iodata_to_binary([to_string(nil), "a"]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.join([nil, nil], "-"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.map([nil, :a, true], &to_string/1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.length(to_string(nil)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(to_string(nil) == "")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(to_string(nil) <> "x")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.pad_leading(to_string(nil), 3, "*"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      x = if 1 > 2, do: :a
      IO.inspect("[#{x}]")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      f = fn -> nil end
      IO.inspect(to_string(f.()))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      f = fn -> nil end
      IO.inspect("#{f.()}")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      {a, b} = {nil, 1}
      IO.inspect("#{a}#{b}")
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        case nil do
          x -> to_string(x)
        end
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(to_string(nil && 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Integer.to_string(5) <> to_string(nil))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def queries_and_patterns() do
    try do
      IO.inspect(URI.query_decoder("a=%zz") |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.query_decoder("a=%zz+b&c=%41%4") |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.query_decoder("a=1&&b=%2") |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.query_decoder("%zz=1&x=%") |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.decode_query("a=%zz+b&c=%41%4"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/a/, "bab", "\\g{9}"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/a/, "bab", "\\g{n}"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(a)/, "bab", "[\\g{1}]"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(a)/, "bab", "[\\g{1}\\g{0}\\1]"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(a)/, "bab", "[\\g{1"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(a)/, "bab", "[\\g{}]"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(?<n>a)/, "bab", "[\\g{n}]"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(a)/, "bab", "[\\\\g{1}]"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.replace("bab", ~r/(a)/, "[\\g{1}]"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.compile!("(?<1n>a)"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.compile!("(?<n>a)(?<n>b)"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.compile!("(?P<n>a)(?P<n>b)"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/a/, "bab", "x\\\\y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(a)/, "bab", "x\\\\1y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(a)/, "bab", "x\\\\\\1y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(a)/, "bab", "$1"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Regex.replace(~r/(a)/, "bab", "${1}"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.decode_query("a=1&&b=2"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.decode_query("&a=1&"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.query_decoder("&") |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.query_decoder("&a") |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def durations() do
    try do
      IO.inspect(Duration.from_iso8601("P-9223372036854775808Y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def main() do
    nil_as_text()
    queries_and_patterns()
    durations()
  end
end

Main.main()
