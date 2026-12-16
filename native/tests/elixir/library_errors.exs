defmodule Main do
  def main do
    try do
      IO.inspect(Date.new!(2025, 2, 29))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(Date.from_iso8601!("42"))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(Date.from_iso8601!("2026-02-30"))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(Date.day_of_week(~D[2026-01-01], :bad))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(DateTime.shift_zone!(~U[2026-01-05 13:04:05Z], "42"))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(Time.truncate(~T[09:00:00], :bad))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(String.normalize("a", :bad))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(Enum.reverse_slice([1], -1, 2))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(List.duplicate(1, -1))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(Float.round(2.5, 42))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(Float.floor(2.5, -7))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(Float.ceil(2.5, 16))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(List.first!(Enum.take([1], 0)))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(List.last!(Enum.take([1], 0)))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(String.duplicate("a", -1))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(binary_part("abc", -1, 1))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(binary_part("abc", 1, 3))
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(JSON.encode!(1, k: true))
    rescue
      e -> IO.puts(Exception.message(e))
    end
  end
end

Main.main()
