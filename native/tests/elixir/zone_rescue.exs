defmodule Main do
  def main() do
    try do
      IO.inspect(DateTime.new!(~D[2026-01-05], ~T[00:00:00.250], "Not/AZone"))
    rescue
      e in ArgumentError -> IO.puts(Exception.message(e))
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_naive!(~N[2026-01-05 00:00:00.250], "Not/AZone"))
    rescue
      e in ArgumentError -> IO.puts(Exception.message(e))
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.now!("Not/AZone"))
    rescue
      e in ArgumentError -> IO.puts(Exception.message(e))
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.shift_zone!(~U[2026-01-05 00:00:00Z], "Not/AZone"))
    rescue
      e in ArgumentError -> IO.puts(Exception.message(e))
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end
end

Main.main()
