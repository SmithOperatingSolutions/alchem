defmodule Main do
  def dates() do
    try do
      IO.inspect(Date.new!(2024, 13, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.new!(2024, 2, 30))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.from_iso8601!("2024-13-01"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.from_iso8601!("x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.from_erl!({2024, 13, 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_week(~D[2024-01-01], :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.beginning_of_week(~D[2024-01-01], :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.end_of_week(~D[2024-01-01], :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.range(~D[2024-01-01], ~D[2024-01-05], 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.range(~D[2024-01-01], ~D[2024-01-05], 2) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(~D[2024-01-01], hour: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(~D[2024-01-01], other: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(~D[2024-01-01], Duration.new!(hour: 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def times() do
    try do
      IO.inspect(Time.new!(25, 0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.new!(0, 60, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_iso8601!("25:00:00"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_iso8601!("T25:00:00"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_iso8601!("x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_iso8601!("10:00"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_erl!({25, 0, 0}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.diff(~T[10:00:00], ~T[09:00:00], :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.diff(~T[10:00:00], ~T[09:00:00], :day))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.diff(~T[10:00:00], ~T[09:00:00], :nanosecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.diff(~T[10:00:00], ~T[09:00:00], :hour))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 1, :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 1, :day))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 1500, :nanosecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], -1500, :nanosecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 1, :minute))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.truncate(~T[10:00:00.123], :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], day: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], other: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], Duration.new!(day: 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def naives() do
    try do
      IO.inspect(NaiveDateTime.new!(2024, 13, 1, 0, 0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new!(2024, 1, 1, 25, 0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new!(2024, 13, 1, 25, 0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601!("x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601!("2024-13-01T00:00:00"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601!("2024-01-01T25:00:00"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601!("2024-13-01 25:00:00"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_erl!({{2024, 13, 1}, {0, 0, 0}}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_erl!({{2024, 1, 1}, {25, 0, 0}}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 1, :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 1500, :nanosecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.diff(~N[2024-01-01 00:00:01], ~N[2024-01-01 00:00:00], :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.diff(~N[2024-01-01 00:00:01], ~N[2024-01-01 00:00:00], :nanosecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.truncate(~N[2024-01-01 00:00:00.123], :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.shift(~N[2024-01-01 00:00:00], other: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def datetimes() do
    try do
      IO.inspect(DateTime.from_unix!(1000000000000000000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_unix!(253402300800))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_unix!(-377705116801))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_unix!(253402300799))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 1, :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 1500, :nanosecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.diff(~U[2024-01-01 00:00:01Z], ~U[2024-01-01 00:00:00Z], :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.diff(~U[2024-01-01 00:00:01Z], ~U[2024-01-01 00:00:00Z], :nanosecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.truncate(~U[2024-01-01 00:00:00.123Z], :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.shift(~U[2024-01-01 00:00:00Z], other: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def formats() do
    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%Q"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "ab%Qcd %Y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%-"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%10"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%_Qx"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%Y %"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%%%"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%é"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%Y%Q%H"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%H%Q"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%H"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%I"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%M"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%S"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%p"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%P"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%f"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%X"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%c"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%z|%Z"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~D[2024-01-01], "%Y-%m-%d %a %A %b %B %j %q %u %x %y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%Y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%m"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%d"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%B"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%c"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%a"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%A"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%u"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%j"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%q"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00.123], "%Y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00], "%z|%Z"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~T[10:00:00.5], "%H:%M:%S %I %p %P %f %X"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~N[2024-01-01 10:00:00], "%Z|%z|%5Z|%c"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~U[2024-01-01 00:00:00Z], "%f %z %Z %q"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def durations() do
    try do
      IO.inspect(Duration.new!(other: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Duration.new!(microsecond: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Duration.new!(microsecond: {1, 7}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Duration.new!(year: 1, other: 2))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Duration.from_iso8601!("x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Duration.from_iso8601!("P1Q"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Duration.from_iso8601!("P1Y1Y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Duration.from_iso8601!("PT1.1234567S"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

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
