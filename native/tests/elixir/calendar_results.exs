defmodule CalendarResults do
  def main() do
    IO.inspect(Date.from_iso8601("2026-01-05"))
    IO.inspect(Date.from_iso8601("2026-13-05"))
    IO.inspect(Date.from_iso8601("nope"))
    IO.inspect(Date.new(2026, 2, 30))
    IO.inspect(Date.new(2026, 2, 3))
    IO.inspect(Time.from_iso8601("10:00:00"))
    IO.inspect(Time.from_iso8601("25:00:00"))
    IO.inspect(Time.from_iso8601("x"))
    IO.inspect(Time.new(25, 0, 0))
    IO.inspect(Time.new(1, 0, 0, 5))
    IO.inspect(NaiveDateTime.from_iso8601("2026-01-05T10:00:00"))
    IO.inspect(NaiveDateTime.from_iso8601("2026-02-30T10:00:00"))
    IO.inspect(NaiveDateTime.from_iso8601("2026-02-03T25:00:00"))
    IO.inspect(NaiveDateTime.from_iso8601("x"))
    IO.inspect(NaiveDateTime.new(2026, 1, 5, 10, 0, 0))
    IO.inspect(NaiveDateTime.new(2026, 2, 30, 10, 0, 0))
    IO.inspect(NaiveDateTime.new(~D[2026-01-05], ~T[10:00:00]))
    IO.inspect(DateTime.from_iso8601("2026-01-05T13:04:05+02:00"))
    IO.inspect(DateTime.from_iso8601("2026-01-05T13:04:05"))
    IO.inspect(DateTime.from_iso8601("2026-02-30T13:04:05Z"))
    IO.inspect(DateTime.from_iso8601("x"))
    IO.inspect(DateTime.from_unix(1700000000))
    IO.inspect(DateTime.from_unix(999999999999999999))
    IO.inspect(DateTime.new(~D[2026-01-05], ~T[10:00:00]))
    IO.inspect(DateTime.from_naive(~N[2026-01-05 10:00:00], "Etc/UTC"))
    IO.inspect(Date.from_erl({2026, 2, 30}))
    IO.inspect(Time.from_erl({25, 0, 0}))
    IO.inspect(NaiveDateTime.from_erl({{2026, 2, 30}, {1, 0, 0}}))
    IO.inspect(Duration.from_iso8601("x"))
    IO.inspect(Version.parse("x"))
    case Date.from_iso8601("2026-02-30") do
      {:ok, date} -> IO.inspect(date)
      {:error, :invalid_format} -> IO.puts("not written as a date")
      {:error, reason} -> IO.puts("no such day: #{reason}")
    end
    {:ok, moment, offset} = DateTime.from_iso8601("2026-03-01T00:30:00-05:00")
    IO.inspect({moment, offset})
    with {:ok, date} <- Date.from_iso8601("2026-01-05"), {:ok, time} <- Time.from_iso8601("7 o'clock") do
      IO.inspect({date, time})
    else
      {:error, reason} -> IO.inspect(reason)
    end
    IO.inspect(Enum.map(["1.0.0", "one"], fn text -> Version.parse(text) == :error end))
    case Version.parse("2.1.0") do
      {:ok, version} -> IO.puts(version.major)
      :error -> IO.puts("no version")
    end
  end
end

CalendarResults.main()
