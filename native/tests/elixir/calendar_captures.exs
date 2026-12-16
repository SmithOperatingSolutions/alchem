defmodule Main do
  def main() do
    parse = &Date.from_iso8601!/1
    shift = &DateTime.shift_zone!/2
    IO.inspect(parse.("2024-02-29"))
    IO.inspect(shift.(~U[2026-01-05 12:00:00Z], "Etc/UTC"))
  end
end

Main.main()
