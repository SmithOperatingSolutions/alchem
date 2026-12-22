defmodule Main do
  # Which part a date or a time that is none is wrong in.
  def part_1 do
    IO.inspect(NaiveDateTime.from_erl({{2024, 2, 29}, {25, 4, 5}}))
    IO.inspect(NaiveDateTime.from_erl({{2024, 2, 30}, {25, 4, 5}}))
    IO.inspect(NaiveDateTime.from_erl({{2024, 2, 30}, {1, 4, 5}}))
    IO.inspect(NaiveDateTime.from_erl({{2024, 2, 29}, {1, 60, 5}}))
    IO.inspect(NaiveDateTime.from_erl({{2024, 2, 29}, {23, 59, 60}}))

    try do
      IO.inspect(NaiveDateTime.from_erl!({{2024, 2, 29}, {25, 4, 5}}))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(NaiveDateTime.from_erl!({{2024, 2, 30}, {1, 4, 5}}))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(NaiveDateTime.new(2024, 2, 29, 25, 0, 0))
    IO.inspect(NaiveDateTime.new(2024, 2, 30, 25, 0, 0))
    IO.inspect(NaiveDateTime.new(2024, 2, 30, 1, 0, 0))
    IO.inspect(NaiveDateTime.new(~D[2024-02-29], ~T[01:00:00]))

    try do
      IO.inspect(NaiveDateTime.new!(2024, 2, 29, 25, 0, 0))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(Date.from_erl({2024, 2, 30}))

    try do
      IO.inspect(Date.from_erl!({2024, 2, 30}))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(Time.from_erl({25, 0, 0}))

    try do
      IO.inspect(Time.from_erl!({25, 0, 0}))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(Time.new(25, 0, 0))
    IO.inspect(Time.new(1, 0, 60))
    IO.inspect(Time.new(1, 0, 0, 1_000_000))

    try do
      IO.inspect(Time.new!(25, 0, 0))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(Date.new(2024, 13, 1))

    try do
      IO.inspect(Date.new!(2024, 13, 1))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(Date.from_iso8601("2024-02-30"))
    IO.inspect(Date.from_iso8601("2024-2-3"))
    IO.inspect(Date.from_iso8601("x"))
  end

  def part_2 do
    try do
      IO.inspect(Date.from_iso8601!("2024-02-30"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(Time.from_iso8601("25:00:00"))
    IO.inspect(Time.from_iso8601("1:00:00"))

    try do
      IO.inspect(Time.from_iso8601!("25:00:00"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(NaiveDateTime.from_iso8601("2024-02-30T01:00:00"))
    IO.inspect(NaiveDateTime.from_iso8601("2024-02-29T25:00:00"))
    IO.inspect(NaiveDateTime.from_iso8601("2024-02-30T25:00:00"))
    IO.inspect(NaiveDateTime.from_iso8601("x"))

    try do
      IO.inspect(NaiveDateTime.from_iso8601!("2024-02-29T25:00:00"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(DateTime.from_iso8601("2024-02-29T25:00:00Z"))
    IO.inspect(DateTime.from_iso8601("2024-02-30T01:00:00Z"))
    IO.inspect(DateTime.from_iso8601("2024-02-29T01:00:00"))
    IO.inspect(DateTime.from_iso8601("2024-02-29T01:00:00+25:00"))
    IO.inspect(DateTime.from_iso8601("x"))
    IO.inspect(DateTime.from_unix(999_999_999_999_999))
    IO.inspect(DateTime.new(~D[2024-02-29], ~T[01:00:00]))
    IO.inspect(DateTime.from_naive(~N[2024-02-29 01:00:00], "Etc/UTC"))
    IO.inspect(NaiveDateTime.to_erl(~N[2024-02-29 01:00:00.5]))
    IO.inspect(Time.to_erl(~T[01:00:00.5]))
    IO.inspect(Duration.from_iso8601("P1"))
    IO.inspect(Duration.from_iso8601("x"))
  end

  def main do
    part_1()
    part_2()
  end
end

Main.main()
