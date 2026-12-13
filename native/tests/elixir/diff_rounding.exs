# A difference of times that is not whole in its unit, rounded as Elixir
# rounds it: down for seconds and smaller units, then towards zero for
# minutes, hours and days.
defmodule Main do
  def main() do
    IO.inspect(Time.diff(~T[00:00:00.250], ~T[13:04:05]))
    IO.inspect(Time.diff(~T[13:04:05], ~T[00:00:00.250]))
    IO.inspect(Time.diff(~T[00:00:00.750], ~T[00:00:01]))
    for u <- [:second, :millisecond, :microsecond, :minute, :hour] do
      IO.inspect({u, Time.diff(~T[00:00:00.250], ~T[01:30:01], u), Time.diff(~T[01:30:01], ~T[00:00:00.250], u)})
    end
    IO.inspect(NaiveDateTime.diff(~N[2026-01-01 00:00:00.250], ~N[2026-01-01 00:00:01]))
    IO.inspect(NaiveDateTime.diff(~N[2026-01-01 00:00:00.250], ~N[2026-01-03 01:30:01], :day))
    IO.inspect(NaiveDateTime.diff(~N[2026-01-03 01:30:01], ~N[2026-01-01 00:00:00.250], :day))
    IO.inspect(DateTime.diff(~U[2026-01-01 00:00:00.250Z], ~U[2026-01-01 00:00:01Z]))
    IO.inspect(DateTime.diff(~U[2026-01-01 00:00:00.250Z], ~U[2026-01-03 01:30:01Z], :minute))
    IO.inspect(DateTime.diff(~U[2026-01-01 00:00:00.250Z], ~U[2026-01-03 01:30:01Z], :hour))
  end
end

Main.main()
