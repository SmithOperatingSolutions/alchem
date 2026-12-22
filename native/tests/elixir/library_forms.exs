# Forms of the library's functions Elixir has: get_and_update with :pop,
# String.replace of lists and functions, options of System.cmd, metadata
# taken away, IO.ANSI.format's lists, structs that leave fields out, and the
# type tests of two arguments.
defmodule LibraryForms do
  defstruct size: 1

  def bump(v), do: {v, v + 1}
  def sized(m) when is_map_key(m, "size"), do: m["size"]
  def sized(_), do: 0
  def whole(s) when is_struct(s, __MODULE__), do: s.size

  def updates() do
    m = %{"a" => 1, "b" => 2}
    IO.inspect(Map.get_and_update!(m, "a", &bump/1))
    IO.inspect(Map.get_and_update!(m, "a", fn _ -> :pop end))
    for k <- ["a", "b", "c"] do
      IO.inspect(Map.get_and_update(m, k, fn v -> if v == 2, do: :pop, else: {v, 5} end))
    end
    for k <- ["a", "b"] do
      IO.inspect(Map.get_and_update!(m, k, fn v -> if v == 2, do: :pop, else: {v, 5} end))
    end
    for f <- [:a, :b] do
      IO.inspect(Keyword.get_and_update([a: 1, b: 2], f, fn v -> if v == 2, do: :pop, else: {v, 5} end))
      IO.inspect(Keyword.get_and_update!([a: 1, b: 2], f, fn v -> if v == 2, do: :pop, else: {v, 5} end))
    end
    k = [a: 1, b: 2, a: 3]
    IO.inspect({Keyword.get_and_update(k, :a, fn _ -> :pop end), Keyword.get_and_update(k, :a, fn v -> {v, 9} end)})
    IO.inspect({Keyword.get_and_update!(k, :b, fn v -> {v, v * 10} end), Keyword.get_and_update!(k, :b, fn _ -> :pop end)})
    IO.inspect(Keyword.get_and_update(k, :z, fn v -> {v, 0} end))
  end

  def replaces() do
    IO.inspect({String.replace("a.b.c", ".", "-", global: false), String.replace("a.b.c", ".", "-", global: true)})
    IO.inspect({String.replace("abcab", ["a", "ab"], "x"), String.replace("abcab", ["b", "c"], &String.upcase/1, global: false)})
    IO.inspect({String.replace("a.b", ".", fn d -> d <> d end), String.replace("abc", "", "-", global: false), String.replace("aaa", "aa", "b", [])})
    IO.inspect({String.replace("abcab", ["a", "c"], "-", global: false), String.replace("abcab", ["a", "c"], "-", global: true)})
    IO.inspect({String.replace("abab", "b", &String.upcase/1, global: false), String.replace("abcab", ["b", "c"], fn d -> d <> d end)})
    IO.inspect({String.replace("a1b2", ~r/\d/, fn d -> "<" <> d <> ">" end, global: false), Regex.replace(~r/\d/, "a1b2", fn d -> d <> d end, global: false)})
    IO.inspect({String.replace("a1b2", ~r/\d/, "#", global: false), Regex.replace(~r/(\d)/, "a1b2", "<\\1>", global: false)})
  end

  def commands() do
    IO.inspect(System.cmd("sh", ["-c", "echo out; echo err >&2"], stderr_to_stdout: true))
    IO.inspect(System.cmd("sh", ["-c", "pwd; echo $A$B"], cd: "/", env: [{"A", "1"}, {"B", "2"}]))
    System.put_env("LIBRARY_FORMS", "here")
    IO.inspect(System.cmd("sh", ["-c", "echo [$LIBRARY_FORMS]"], env: [{"LIBRARY_FORMS", nil}]))
    IO.inspect({System.get_env("LIBRARY_FORMS"), System.shell("echo $A", env: %{"A" => "x"})})
    Logger.metadata(user: "ada")
    Logger.metadata(user: nil, request: "r1")
    IO.inspect(Logger.metadata())
    Logger.reset_metadata()
    IO.inspect(Logger.metadata())
    Logger.reset_metadata(user: "bo")
    IO.inspect(Logger.metadata())
    Logger.reset_metadata(user: nil, request: "r2")
    IO.inspect(Logger.metadata())
    path = Path.join(System.tmp_dir!(), "library_forms_#{System.pid()}")
    File.write!(path, "one\ntwo\n")
    {:ok, file} = File.open(path)
    IO.inspect(IO.read(file, :line))
    File.close(file)
    again = File.open!(path)
    IO.inspect({IO.read(again, :line), IO.read(again, :line)})
    File.close(again)
    File.rm!(path)
    IO.inspect(File.open(path))
  end

  def shown(data), do: IO.puts(inspect(IO.chardata_to_string(data)))

  def formats() do
    shown(IO.ANSI.format([:red, "x"], true))
    shown(IO.ANSI.format(["a", :bright, "b", :reset, ?c], true))
    shown(IO.ANSI.format([[:red, "a"], [:blue, "b"]], true))
    shown(IO.ANSI.format(["plain"], true))
    shown(IO.ANSI.format([:red, "x"], false))
    shown(IO.ANSI.format_fragment([:red, "x"], true))
    shown(IO.ANSI.format("text", true))
    shown(IO.ANSI.format_fragment("text", true))
    shown(IO.ANSI.format_fragment([[:red, "a"], [:blue, "b"]], true))
    # (Asked of the output, which is no terminal here.)
    shown(IO.ANSI.format([:red, "x"]))
    shown(IO.ANSI.format([:red, "x", ?z]))
    shown(IO.ANSI.format("y"))
    shown(IO.ANSI.format([[:red, "a"], [:blue, "b"]]))
    shown(IO.ANSI.format_fragment([:red, "x"]))
    shown(IO.ANSI.format_fragment("y"))
    shown(IO.ANSI.format_fragment([[:red, "a"], [:blue, "b"]]))
    IO.inspect(%URI{scheme: "http", host: "a.com"} |> URI.to_string())
    IO.inspect({%Time{hour: 1, minute: 2, second: 3}, %Duration{hour: 1} == Duration.new!(hour: 1)})
    IO.inspect(%NaiveDateTime{year: 2024, month: 1, day: 2, hour: 3, minute: 4, second: 5})
  end

  def tests() do
    f = fn a, b -> a + b end
    IO.inspect({f.(1, 2), is_function(f, 2), is_function(f, 1), is_function(&String.upcase/1, 1), is_function(5, 1)})
    IO.inspect({is_struct(%LibraryForms{}, LibraryForms), is_struct(~D[2024-01-01], Date), is_struct(~D[2024-01-01], Time), is_struct(MapSet.new([1]), MapSet)})
    IO.inspect({is_map_key(%{a: 1}, :a), is_map_key(%LibraryForms{}, :size), is_map_key(%LibraryForms{}, :none)})
    IO.inspect({sized(%{"size" => 3}), sized(%{"b" => 1}), whole(%LibraryForms{size: 4})})
    try do
      raise ArgumentError, "no"
    rescue
      e -> IO.inspect({is_exception(e, ArgumentError), is_exception(e, KeyError), is_struct(e, ArgumentError)})
    end
  end

  def main() do
    updates()
    replaces()
    commands()
    formats()
    tests()
  end
end

LibraryForms.main()
