defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def part1() do
    show(fn ->
      a = %{~U[2024-01-01 00:00:00Z] | hour: 25}
      b = ~U[2024-01-02 00:30:00Z]
      inspect(DateTime.compare(a, b))
    end)
    show(fn ->
      a = %{~U[2024-01-01 00:00:00Z] | hour: 25}
      b = ~U[2024-01-02 00:30:00Z]
      inspect(DateTime.compare(b, a))
    end)
    show(fn ->
      a = %{~U[2024-01-01 00:00:00Z] | hour: 25}
      b = ~U[2024-01-02 01:00:00Z]
      inspect(DateTime.compare(a, b))
    end)
    show(fn ->
      a = %{~U[2024-01-01 00:00:00Z] | hour: 25}
      b = ~U[2024-01-02 00:30:00Z]
      inspect(DateTime.before?(a, b))
    end)
    show(fn ->
      a = %{~U[2024-01-01 00:00:00Z] | hour: 25}
      b = ~U[2024-01-02 00:30:00Z]
      inspect(DateTime.after?(a, b))
    end)
    show(fn ->
      a = %{~U[2024-01-01 00:00:00Z] | hour: 25}
      b = ~U[2024-01-02 00:30:00Z]
      inspect(DateTime.after?(b, a))
    end)
    show(fn ->
      a = %{~U[2024-01-01 00:00:00Z] | hour: -1}
      b = ~U[2023-12-31 23:30:00Z]
      inspect(DateTime.compare(a, b))
    end)
    show(fn ->
      a = %{~N[2024-01-01 00:00:00] | hour: 25}
      b = ~N[2024-01-02 00:30:00]
      inspect(NaiveDateTime.compare(a, b))
    end)
    show(fn ->
      a = %{~N[2024-01-01 00:00:00] | hour: 25}
      b = ~N[2024-01-02 00:30:00]
      inspect(NaiveDateTime.diff(a, b, :day))
    end)
    show(fn ->
      a = %{~N[2024-01-01 00:00:00] | hour: 25}
      b = ~N[2024-01-02 00:30:00]
      inspect({NaiveDateTime.diff(a, b, :hour), NaiveDateTime.diff(b, a, :minute), NaiveDateTime.diff(a, b, :millisecond)})
    end)
    :ok
  end

  def part2() do
    show(fn ->
      a = %{~U[2024-01-01 00:00:00Z] | hour: 25}
      b = ~U[2024-01-02 00:30:00Z]
      inspect({DateTime.diff(a, b, :hour), DateTime.diff(b, a, :minute), DateTime.diff(a, b, :day)})
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.fetch!(r, 5))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-03])
      inspect(Enum.fetch!(r, -4))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-01], ~D[2024-01-09], 2)
      inspect(Enum.fetch!(r, 9))
    end)
    show(fn ->
      r = Date.range(~D[2024-01-03], ~D[2024-01-01], -1)
      inspect(Enum.fetch!(r, 3))
    end)
    show(fn ->
      a = %NaiveDateTime{year: 2024, month: 1, day: 1, hour: 25, minute: 0, second: 0, microsecond: {0, 0}}
      b = ~N[2024-01-02 00:30:00]
      inspect(NaiveDateTime.compare(a, b))
    end)
    show(fn ->
      a = %NaiveDateTime{year: 2024, month: 1, day: 1, hour: 25, minute: 0, second: 0, microsecond: {0, 0}}
      b = ~N[2024-01-02 00:30:00]
      inspect(NaiveDateTime.compare(b, a))
    end)
    show(fn ->
      a = %NaiveDateTime{year: 2024, month: 1, day: 1, hour: 25, minute: 0, second: 0, microsecond: {0, 0}}
      b = ~N[2024-01-02 01:00:00]
      inspect(NaiveDateTime.compare(a, b))
    end)
    show(fn ->
      a = %NaiveDateTime{year: 2024, month: 1, day: 1, hour: 25, minute: 0, second: 0, microsecond: {0, 0}}
      b = ~N[2024-01-02 00:30:00]
      inspect(NaiveDateTime.diff(a, b))
    end)
    show(fn ->
      a = %NaiveDateTime{year: 2024, month: 1, day: 1, hour: 25, minute: 0, second: 0, microsecond: {0, 0}}
      b = ~N[2024-01-02 00:30:00]
      inspect(NaiveDateTime.diff(b, a))
    end)
    :ok
  end

  def part3() do
    show(fn ->
      a = %NaiveDateTime{year: 2024, month: 1, day: 1, hour: 25, minute: 0, second: 0, microsecond: {0, 0}}
      b = ~N[2024-01-02 00:30:00]
      inspect(NaiveDateTime.before?(a, b))
    end)
    show(fn ->
      a = %NaiveDateTime{year: 2024, month: 1, day: 1, hour: 25, minute: 0, second: 0, microsecond: {0, 0}}
      b = ~N[2024-01-02 00:30:00]
      inspect(NaiveDateTime.after?(a, b))
    end)
    show(fn ->
      a = %NaiveDateTime{year: 2024, month: 1, day: 1, hour: 25, minute: 0, second: 0, microsecond: {0, 0}}
      b = ~N[2024-01-02 00:30:00]
      inspect(NaiveDateTime.after?(b, a))
    end)
    show(fn ->
      a = %NaiveDateTime{year: 2024, month: 1, day: 1, hour: -1, minute: 0, second: 0, microsecond: {0, 0}}
      b = ~N[2023-12-31 23:30:00]
      inspect(NaiveDateTime.compare(a, b))
    end)
    :ok
  end

  def main() do
    part1()
    part2()
    part3()
  end
end

Main.main()
