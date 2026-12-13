# A calendar value whose microseconds carry a precision above six is made,
# as Elixir makes it, and fails where it is written as text.
defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end

  def main() do
    n = NaiveDateTime.from_gregorian_seconds(-1, {10, 10})
    IO.inspect(n.microsecond)
    show(fn -> NaiveDateTime.to_string(n) end)
    show(fn -> NaiveDateTime.to_iso8601(NaiveDateTime.from_gregorian_seconds(1, {5, 7})) end)
    show(fn -> Time.to_string(Time.from_seconds_after_midnight(1, {5, 7})) end)
    show(fn -> DateTime.to_string(DateTime.from_gregorian_seconds(1, {5, 7})) end)
    show(fn -> NaiveDateTime.to_string(NaiveDateTime.from_gregorian_seconds(1, {5, 6})) end)
    show(fn -> Time.to_string(Time.from_seconds_after_midnight(1, {5, 3})) end)
  end
end

Main.main()
