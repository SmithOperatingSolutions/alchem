defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def dates() do
    show(fn -> inspect(Date.new!(2024, 13, 1), pretty: true) end)

    show(fn -> inspect(Date.new!(2024, 2, 30), pretty: true) end)

    show(fn -> inspect(Date.from_iso8601!("2024-13-01"), pretty: true) end)

    show(fn -> inspect(Date.from_iso8601!("x"), pretty: true) end)

    show(fn -> inspect(Date.from_erl!({2024, 13, 1}), pretty: true) end)

    show(fn -> inspect(Date.day_of_week(~D[2024-01-01], :other), pretty: true) end)

    show(fn -> inspect(Date.beginning_of_week(~D[2024-01-01], :other), pretty: true) end)

    show(fn -> inspect(Date.end_of_week(~D[2024-01-01], :other), pretty: true) end)

    show(fn -> inspect(Date.range(~D[2024-01-01], ~D[2024-01-05], 0), pretty: true) end)

    show(fn ->
      inspect(Date.range(~D[2024-01-01], ~D[2024-01-05], 2) |> Enum.to_list(), pretty: true)
    end)

    show(fn -> inspect(Date.shift(~D[2024-01-01], hour: 1), pretty: true) end)

    show(fn -> inspect(Date.shift(~D[2024-01-01], other: 1), pretty: true) end)

    show(fn -> inspect(Date.shift(~D[2024-01-01], Duration.new!(hour: 1)), pretty: true) end)

    :ok
  end

  def times() do
    show(fn -> inspect(Time.new!(25, 0, 0), pretty: true) end)

    show(fn -> inspect(Time.new!(0, 60, 0), pretty: true) end)

    show(fn -> inspect(Time.from_iso8601!("25:00:00"), pretty: true) end)

    show(fn -> inspect(Time.from_iso8601!("T25:00:00"), pretty: true) end)

    show(fn -> inspect(Time.from_iso8601!("x"), pretty: true) end)

    show(fn -> inspect(Time.from_iso8601!("10:00"), pretty: true) end)

    show(fn -> inspect(Time.from_erl!({25, 0, 0}), pretty: true) end)

    show(fn -> inspect(Time.diff(~T[10:00:00], ~T[09:00:00], :other), pretty: true) end)

    show(fn -> inspect(Time.diff(~T[10:00:00], ~T[09:00:00], :day), pretty: true) end)

    show(fn -> inspect(Time.diff(~T[10:00:00], ~T[09:00:00], :nanosecond), pretty: true) end)

    show(fn -> inspect(Time.diff(~T[10:00:00], ~T[09:00:00], :hour), pretty: true) end)

    show(fn -> inspect(Time.add(~T[10:00:00], 1, :other), pretty: true) end)

    show(fn -> inspect(Time.add(~T[10:00:00], 1, :day), pretty: true) end)

    show(fn -> inspect(Time.add(~T[10:00:00], 1500, :nanosecond), pretty: true) end)

    show(fn -> inspect(Time.add(~T[10:00:00], -1500, :nanosecond), pretty: true) end)

    show(fn -> inspect(Time.add(~T[10:00:00], 1, :minute), pretty: true) end)

    show(fn -> inspect(Time.truncate(~T[10:00:00.123], :other), pretty: true) end)

    show(fn -> inspect(Time.shift(~T[10:00:00], day: 1), pretty: true) end)

    show(fn -> inspect(Time.shift(~T[10:00:00], other: 1), pretty: true) end)

    show(fn -> inspect(Time.shift(~T[10:00:00], Duration.new!(day: 1)), pretty: true) end)

    :ok
  end

  def naives() do
    show(fn -> inspect(NaiveDateTime.new!(2024, 13, 1, 0, 0, 0), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.new!(2024, 1, 1, 25, 0, 0), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.new!(2024, 13, 1, 25, 0, 0), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601!("x"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601!("2024-13-01T00:00:00"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601!("2024-01-01T25:00:00"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601!("2024-13-01 25:00:00"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_erl!({{2024, 13, 1}, {0, 0, 0}}), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_erl!({{2024, 1, 1}, {25, 0, 0}}), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 1, :other), pretty: true) end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 1500, :nanosecond), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.diff(~N[2024-01-01 00:00:01], ~N[2024-01-01 00:00:00], :other),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.diff(~N[2024-01-01 00:00:01], ~N[2024-01-01 00:00:00], :nanosecond),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.truncate(~N[2024-01-01 00:00:00.123], :other), pretty: true)
    end)

    show(fn -> inspect(NaiveDateTime.shift(~N[2024-01-01 00:00:00], other: 1), pretty: true) end)

    :ok
  end

  def datetimes() do
    show(fn -> inspect(DateTime.from_unix!(1_000_000_000_000_000_000), pretty: true) end)

    show(fn -> inspect(DateTime.from_unix!(253_402_300_800), pretty: true) end)

    show(fn -> inspect(DateTime.from_unix!(-377_705_116_801), pretty: true) end)

    show(fn -> inspect(DateTime.from_unix!(253_402_300_799), pretty: true) end)

    show(fn -> inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 1, :other), pretty: true) end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 1500, :nanosecond), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.diff(~U[2024-01-01 00:00:01Z], ~U[2024-01-01 00:00:00Z], :other),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.diff(~U[2024-01-01 00:00:01Z], ~U[2024-01-01 00:00:00Z], :nanosecond),
        pretty: true
      )
    end)

    show(fn -> inspect(DateTime.truncate(~U[2024-01-01 00:00:00.123Z], :other), pretty: true) end)

    show(fn -> inspect(DateTime.shift(~U[2024-01-01 00:00:00Z], other: 1), pretty: true) end)

    :ok
  end

  def formats() do
    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%Q"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "ab%Qcd %Y"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%-"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%10"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%_Qx"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%Y %"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%%%"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%é"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%Y%Q%H"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%H%Q"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%H"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%I"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%M"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%S"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%p"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%P"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%f"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%X"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%c"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~D[2024-01-01], "%z|%Z"), pretty: true) end)

    show(fn ->
      inspect(Calendar.strftime(~D[2024-01-01], "%Y-%m-%d %a %A %b %B %j %q %u %x %y"),
        pretty: true
      )
    end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%Y"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%y"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%m"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%d"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%b"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%B"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%x"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%c"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%a"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%A"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%u"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%j"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%q"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00.123], "%Y"), pretty: true) end)

    show(fn -> inspect(Calendar.strftime(~T[10:00:00], "%z|%Z"), pretty: true) end)

    show(fn ->
      inspect(Calendar.strftime(~T[10:00:00.5], "%H:%M:%S %I %p %P %f %X"), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(~N[2024-01-01 10:00:00], "%Z|%z|%5Z|%c"), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(~U[2024-01-01 00:00:00Z], "%f %z %Z %q"), pretty: true)
    end)

    :ok
  end

  def durations() do
    show(fn -> inspect(Duration.new!(other: 1), pretty: true) end)

    show(fn -> inspect(Duration.new!(microsecond: 1), pretty: true) end)

    show(fn -> inspect(Duration.new!(microsecond: {1, 7}), pretty: true) end)

    show(fn -> inspect(Duration.new!(year: 1, other: 2), pretty: true) end)

    show(fn -> inspect(Duration.from_iso8601!("x"), pretty: true) end)

    show(fn -> inspect(Duration.from_iso8601!("P1Q"), pretty: true) end)

    show(fn -> inspect(Duration.from_iso8601!("P1Y1Y"), pretty: true) end)

    show(fn -> inspect(Duration.from_iso8601!("PT1.1234567S"), pretty: true) end)

    :ok
  end

  def main() do
    dates()
    times()
    naives()
    datetimes()
    formats()
    durations()
  end
end

Main.main()
