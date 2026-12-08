defmodule DurationValues do
  def main() do
    IO.inspect(Duration.new!(hour: 1))
    IO.inspect(Duration.new!([]))
    IO.inspect(Duration.new!(microsecond: {5, 3}))
    IO.inspect(Duration.new!(microsecond: {0, 3}))
    IO.inspect(Duration.new!(microsecond: {0, 0}))
    IO.inspect(Duration.new!(second: 1, microsecond: {500000, 1}))
    IO.inspect(Duration.from_iso8601("PT1.5S"))
    IO.inspect(Duration.from_iso8601("PT1.500S"))
    IO.inspect(Duration.from_iso8601("PT1.123456S"))
    IO.inspect(Duration.from_iso8601("PT-1.5S"))
    IO.inspect(Duration.from_iso8601("P1Y2M3W4DT5H6M7S"))
    IO.inspect(Duration.from_iso8601("PT0.000001S"))
    a = Duration.new!(microsecond: {5, 3})
    b = Duration.new!(microsecond: {7, 6})
    IO.inspect(Duration.add(a, b))
    IO.inspect(Duration.subtract(a, b))
    IO.inspect(Duration.multiply(a, 3))
    IO.inspect(Duration.negate(a))
    IO.inspect(Duration.to_iso8601(Duration.new!(second: 1, microsecond: {500000, 1})))
    IO.inspect(Duration.to_iso8601(Duration.new!(second: 1, microsecond: {500000, 6})))
    IO.inspect(Duration.to_iso8601(Duration.new!(second: 1, microsecond: {5, 3})))
    IO.inspect(Duration.to_iso8601(Duration.new!(microsecond: {0, 3})))
    IO.inspect(Duration.to_iso8601(Duration.new!(second: -1, microsecond: {-500000, 2})))
    IO.inspect(Duration.to_iso8601(Duration.new!([])))
    IO.inspect(Duration.to_string(Duration.new!(second: 1, microsecond: {500000, 1})))
    IO.inspect(Duration.to_string(Duration.new!(second: 1, microsecond: {500000, 6})))
    IO.inspect(Duration.to_string(Duration.new!(microsecond: {0, 3})))
    IO.inspect(Duration.to_string(Duration.new!(hour: 2, microsecond: {120, 6})))
    IO.inspect(Time.shift(~T[10:00:00], microsecond: {500, 3}))
    IO.inspect(Time.shift(~T[10:00:00.000], Duration.new!(microsecond: {5, 6})))
    IO.inspect(Time.shift(~T[10:00:00], Duration.new!(microsecond: {5, 6})))
    IO.inspect(NaiveDateTime.shift(~N[2024-01-01 10:00:00], Duration.new!(second: 1, microsecond: {250000, 2})))
    IO.inspect(DateTime.shift(~U[2024-01-01 10:00:00Z], Duration.new!(microsecond: {250000, 2})))
    IO.inspect(Date.shift(~D[2024-01-31], month: 1))
    IO.inspect(Duration.new!(microsecond: {1, 6}).microsecond)
    IO.inspect(Time.diff(~T[10:00:01.5], ~T[10:00:00], :microsecond))
    try do Duration.new!(microsecond: 5) rescue e in ArgumentError -> IO.puts("ArgumentError " <> Exception.message(e)) end
    try do Duration.new!(microsecond: {5, 7}) rescue e -> IO.puts(Exception.message(e)) end
    IO.puts(JSON.encode!(Duration.new!(hour: 1, microsecond: {5, 3})))
    IO.inspect(Duration.from_iso8601!("PT0.5S"))
    IO.inspect(Duration.from_iso8601("P1.5D"))
    IO.inspect(Duration.from_iso8601("PT1.5M"))
    IO.inspect(Duration.from_iso8601("P"))
    IO.inspect(Duration.from_iso8601("PT"))
    IO.inspect(Duration.from_iso8601("-P1DT1.5S"))
    IO.inspect(Duration.from_iso8601("+P1D"))
    IO.inspect(Duration.from_iso8601("PT1.1234567S"))
    IO.inspect(Duration.from_iso8601("PT1,25S"))
    IO.inspect(Duration.from_iso8601("P1M1Y"))
    IO.inspect(Duration.from_iso8601("PT1.S"))
    IO.inspect(Duration.from_iso8601("PT1.5S2M"))
    try do Duration.from_iso8601!("x") rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    try do Duration.new!(fortnight: 1) rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    try do Date.shift(~D[2024-01-01], Duration.new!(hour: 1)) rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    try do Time.shift(~T[10:00:00], Duration.new!(day: 1)) rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    IO.inspect(Time.shift(~T[10:00:00], Duration.new!(microsecond: {0, 3})))
    IO.inspect(Time.shift(~T[10:00:00.123456], Duration.new!(microsecond: {5, 2})))
    IO.inspect(NaiveDateTime.shift(~N[2024-01-01 10:00:00.5], Duration.new!(hour: 1)))
    IO.inspect(Date.shift(~D[2024-01-01], Duration.new!(microsecond: {0, 3})))
    IO.inspect(Duration.to_string(Duration.new!(microsecond: {5, 0})))
    IO.inspect(Duration.to_iso8601(Duration.new!(microsecond: {5, 0})))
    IO.inspect(Duration.to_string(Duration.new!(year: 1, month: 2, week: 3, day: 4, hour: 5, minute: 6, second: 7, microsecond: {8, 6})))
    IO.inspect(Duration.new!(hour: 1, hour: 2))
    IO.inspect(Duration.to_iso8601(Duration.new!(second: 1, microsecond: {2200, 3})))
    IO.inspect(Duration.to_iso8601(Duration.new!(second: 1, microsecond: {-1200000, 4})))
    IO.inspect(Duration.add(Duration.new!(microsecond: {400, 3}), Duration.new!(microsecond: {600, 6})))
    IO.puts(JSON.encode!(%{"d" => Duration.new!([])}))
    IO.inspect(Time.shift(~T[10:00:00], hour: 1, minute: 5))
    IO.inspect(Date.shift(~D[2024-01-31], month: 1, day: 1))
    try do Date.shift(~D[2024-01-31], month: 1, microsecond: {0, 3}) rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    try do Date.shift(~D[2024-01-31], hour: 1) rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    try do Date.shift(~D[2024-01-31], fortnight: 1) rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    try do Time.shift(~T[10:00:00], year: 1) rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    try do Time.shift(~T[10:00:00], fortnight: 1) rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    try do NaiveDateTime.shift(~N[2024-01-01 10:00:00], fortnight: 1) rescue e in ArgumentError -> IO.puts(Exception.message(e)) end
    IO.inspect(NaiveDateTime.shift(~N[2024-01-01 10:00:00], day: 1, hour: 2))
    IO.inspect(NaiveDateTime.shift(~N[2024-01-01 10:00:00], second: 1, microsecond: {250000, 2}))
    IO.inspect(DateTime.shift(~U[2024-01-01 10:00:00Z], week: 1, minute: 30))
    IO.inspect(DateTime.shift(~U[2024-01-01 10:00:00Z], hour: 1, microsecond: {5, 6}))
  end
end

DurationValues.main()
