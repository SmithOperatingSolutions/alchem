defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def moved() do
    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 5_000_000, :day), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], -3_000_000_000, :day), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], -4_611_686_018_427_387_905, :day),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 3_000_000_000, :hour), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 4_611_686_018_427_387_905, :hour),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 3_000_000_000, :minute), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 4_611_686_018_427_387_905, :minute),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 1_000_000_000_000, :second),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], -4_611_686_018_427_387_905, :second),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        NaiveDateTime.add(~N[2024-01-01 00:00:00], -4_611_686_018_427_387_905, :millisecond),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        NaiveDateTime.add(~N[2024-01-01 00:00:00], -4_611_686_018_427_387_905, :microsecond),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 1_000_000_000_000), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 9_223_372_036_854_775_807), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 3_000_000_000, :day), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 4_611_686_018_427_387_905, :day),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 5_000_000, :hour), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 1_000_000_000_000, :hour), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 9_223_372_036_854_775_807, :hour),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 1_000_000_000_000, :minute), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 9_223_372_036_854_775_807, :minute),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 4_611_686_018_427_387_905, :second),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 4_611_686_018_427_387_905, :millisecond),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], -9_223_372_036_854_775_808, :millisecond),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], -9_223_372_036_854_775_808, :microsecond),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 4_611_686_018_427_387_905), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 5_000_000, :day), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 1_000_000_000_000, :day),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], -9_223_372_036_854_775_808, :day),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], -3_000_000_000, :hour),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], -4_611_686_018_427_387_905, :hour),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 3_000_000_000, :minute),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 4_611_686_018_427_387_905, :minute),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 1_000_000_000_000, :second),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 9_223_372_036_854_775_807, :second),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        NaiveDateTime.add(
          ~N[2024-02-29 23:59:59.999999],
          9_223_372_036_854_775_807,
          :millisecond
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.add(
          ~N[2024-02-29 23:59:59.999999],
          9_223_372_036_854_775_807,
          :microsecond
        ), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], -1_000_000_000_000), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 9_223_372_036_854_775_807),
        pretty: true
      )
    end)

    show(fn -> inspect(Time.add(~T[10:00:00], 5_000_000, :hour), pretty: true) end)

    show(fn ->
      inspect(Time.add(~T[10:00:00], 4_611_686_018_427_387_905, :hour), pretty: true)
    end)

    show(fn -> inspect(Time.add(~T[10:00:00], 5_000_000, :minute), pretty: true) end)

    show(fn -> inspect(Time.add(~T[10:00:00], 1_000_000_000_000, :minute), pretty: true) end)

    show(fn ->
      inspect(Time.add(~T[10:00:00], 9_223_372_036_854_775_807, :minute), pretty: true)
    end)

    show(fn -> inspect(Time.add(~T[10:00:00], 5_000_000, :second), pretty: true) end)

    show(fn -> inspect(Time.add(~T[10:00:00], -3_000_000_000, :second), pretty: true) end)

    show(fn ->
      inspect(Time.add(~T[10:00:00], -4_611_686_018_427_387_905, :second), pretty: true)
    end)

    show(fn -> inspect(Time.add(~T[10:00:00], -3_000_000_000, :millisecond), pretty: true) end)

    show(fn ->
      inspect(Time.add(~T[10:00:00], -4_611_686_018_427_387_905, :millisecond), pretty: true)
    end)

    show(fn ->
      inspect(Time.add(~T[10:00:00], -1_000_000_000_000, :microsecond), pretty: true)
    end)

    show(fn ->
      inspect(Time.add(~T[10:00:00], -9_223_372_036_854_775_808, :microsecond), pretty: true)
    end)

    show(fn ->
      inspect(Time.add(~T[10:00:00], -9_223_372_036_854_775_808, :nanosecond), pretty: true)
    end)

    show(fn -> inspect(Date.add(~D[2024-01-01], -3_000_000_000), pretty: true) end)

    show(fn -> inspect(Date.add(~D[2024-01-01], -1_000_000_000_000), pretty: true) end)

    show(fn -> inspect(Date.add(~D[2024-01-01], -4_611_686_018_427_387_905), pretty: true) end)

    show(fn ->
      inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], year: 1_000_000_000_000), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], year: -1_000_000_000_000), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], day: 4_611_686_018_427_387_905),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], day: -4_611_686_018_427_387_905),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Date.shift(~D[2024-01-31], day: -9_223_372_036_854_775_808), pretty: true)
    end)

    show(fn -> inspect(Time.shift(~T[10:00:00], hour: 5_000_000), pretty: true) end)

    show(fn ->
      inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], hour: 3_000_000_000), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], hour: -3_000_000_000), pretty: true)
    end)

    show(fn -> inspect(Time.shift(~T[10:00:00], hour: 1_000_000_000_000), pretty: true) end)

    show(fn ->
      inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], hour: 4_611_686_018_427_387_905),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], hour: -4_611_686_018_427_387_905),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Time.shift(~T[10:00:00], hour: 9_223_372_036_854_775_807), pretty: true)
    end)

    show(fn ->
      inspect(Time.shift(~T[10:00:00], hour: -9_223_372_036_854_775_808), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], minute: -3_000_000_000), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], minute: 1_000_000_000_000), pretty: true)
    end)

    show(fn -> inspect(Time.shift(~T[10:00:00], minute: -1_000_000_000_000), pretty: true) end)

    show(fn ->
      inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], minute: -4_611_686_018_427_387_905),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], minute: 9_223_372_036_854_775_807),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Time.shift(~T[10:00:00], minute: -9_223_372_036_854_775_808), pretty: true)
    end)

    show(fn -> inspect(Time.shift(~T[10:00:00], second: 1_000_000_000_000), pretty: true) end)

    show(fn ->
      inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], second: 4_611_686_018_427_387_905),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], second: -4_611_686_018_427_387_905),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Time.shift(~T[10:00:00], second: 9_223_372_036_854_775_807), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.shift(~N[2024-01-31 00:00:00], microsecond: {4_611_686_018_427_387_905, 6}),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        DateTime.shift(~U[2024-01-31 00:00:00Z], microsecond: {-4_611_686_018_427_387_905, 6}),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Time.shift(~T[10:00:00], microsecond: {9_223_372_036_854_775_807, 6}), pretty: true)
    end)

    :ok
  end

  def written_by_hand() do
    show(fn -> inspect(Date.day_of_week(%Date{year: 2024, month: 13, day: 1}), pretty: true) end)

    show(fn ->
      inspect(Date.days_in_month(%Date{year: 2024, month: 13, day: 1}), pretty: true)
    end)

    show(fn -> inspect(Date.day_of_year(%Date{year: 2024, month: 13, day: 1}), pretty: true) end)

    show(fn -> inspect(Date.day_of_era(%Date{year: 2024, month: 13, day: 1}), pretty: true) end)

    show(fn ->
      inspect(Date.beginning_of_week(%Date{year: 2024, month: 13, day: 1}), pretty: true)
    end)

    show(fn ->
      inspect(Date.diff(%Date{year: 2024, month: 13, day: 1}, ~D[2024-01-01]), pretty: true)
    end)

    show(fn ->
      inspect(Date.shift(%Date{year: 2024, month: 13, day: 1}, year: 0), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.new(%Date{year: 2024, month: 13, day: 1}, ~T[00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.new(%Date{year: 2024, month: 13, day: 1}, ~T[00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.new!(%Date{year: 2024, month: 13, day: 1}, ~T[00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 13, day: 1}, "%Y-%m-%d %a %j"),
        pretty: true
      )
    end)

    show(fn -> inspect(Date.days_in_month(%Date{year: 2024, month: 0, day: 1}), pretty: true) end)

    show(fn -> inspect(Date.day_of_year(%Date{year: 2024, month: 0, day: 1}), pretty: true) end)

    show(fn -> inspect(Date.day_of_era(%Date{year: 2024, month: 0, day: 1}), pretty: true) end)

    show(fn ->
      inspect(Date.beginning_of_week(%Date{year: 2024, month: 0, day: 1}), pretty: true)
    end)

    show(fn ->
      inspect(Date.diff(%Date{year: 2024, month: 0, day: 1}, ~D[2024-01-01]), pretty: true)
    end)

    show(fn ->
      inspect(Date.shift(%Date{year: 2024, month: 0, day: 1}, year: 0), pretty: true)
    end)

    show(fn ->
      inspect(Date.range(%Date{year: 2024, month: 0, day: 1}, ~D[2024-01-01]) |> Enum.count(),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.new!(%Date{year: 2024, month: 0, day: 1}, ~T[00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.new!(%Date{year: 2024, month: 0, day: 1}, ~T[00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 0, day: 1}, "%Y-%m-%d %a %j"),
        pretty: true
      )
    end)

    show(fn -> inspect(Date.day_of_year(%Date{year: 2024, month: 2, day: 30}), pretty: true) end)

    show(fn ->
      inspect(Date.to_gregorian_days(%Date{year: 2024, month: 2, day: 30}), pretty: true)
    end)

    show(fn -> inspect(Date.end_of_week(%Date{year: 2024, month: 2, day: 30}), pretty: true) end)

    show(fn ->
      inspect(Date.diff(~D[2024-01-01], %Date{year: 2024, month: 2, day: 30}), pretty: true)
    end)

    show(fn ->
      inspect(Date.shift(%Date{year: 2024, month: 2, day: 30}, month: 1), pretty: true)
    end)

    show(fn ->
      inspect(Date.range(%Date{year: 2024, month: 2, day: 30}, ~D[2024-01-01]) |> Enum.count(),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.new!(%Date{year: 2024, month: 2, day: 30}, ~T[00:00:00]),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.new!(%Date{year: 2024, month: 2, day: 30}, ~T[00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%Y-%m-%d %a %j"),
        pretty: true
      )
    end)

    show(fn -> inspect(Date.day_of_year(%Date{year: 2024, month: 1, day: 0}), pretty: true) end)

    show(fn -> inspect(Date.day_of_era(%Date{year: 2024, month: 1, day: 0}), pretty: true) end)

    show(fn ->
      inspect(Date.beginning_of_week(%Date{year: 2024, month: 1, day: 0}), pretty: true)
    end)

    show(fn -> inspect(Date.end_of_week(%Date{year: 2024, month: 1, day: 0}), pretty: true) end)

    show(fn ->
      inspect(Date.diff(~D[2024-01-01], %Date{year: 2024, month: 1, day: 0}), pretty: true)
    end)

    show(fn ->
      inspect(Date.shift(%Date{year: 2024, month: 1, day: 0}, year: 0), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.new(%Date{year: 2024, month: 1, day: 0}, ~T[00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.new(%Date{year: 2024, month: 1, day: 0}, ~T[00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.new(%Date{year: 2024, month: 1, day: 0}, ~T[00:00:00], "Etc/UTC"),
        pretty: true
      )
    end)

    show(fn -> inspect(Date.day_of_week(%Date{year: 2024, month: 1, day: 32}), pretty: true) end)

    show(fn ->
      inspect(Date.quarter_of_year(%Date{year: 2024, month: 1, day: 32}), pretty: true)
    end)

    show(fn -> inspect(Date.day_of_era(%Date{year: 2024, month: 1, day: 32}), pretty: true) end)

    show(fn ->
      inspect(Date.beginning_of_week(%Date{year: 2024, month: 1, day: 32}), pretty: true)
    end)

    show(fn ->
      inspect(Date.diff(%Date{year: 2024, month: 1, day: 32}, ~D[2024-01-01]), pretty: true)
    end)

    show(fn ->
      inspect(Date.shift(%Date{year: 2024, month: 1, day: 32}, month: 1), pretty: true)
    end)

    show(fn ->
      inspect(Date.range(%Date{year: 2024, month: 1, day: 32}, ~D[2024-01-01]) |> Enum.count(),
        pretty: true
      )
    end)

    show(fn ->
      inspect(NaiveDateTime.new!(%Date{year: 2024, month: 1, day: 32}, ~T[00:00:00]),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.new!(%Date{year: 2024, month: 1, day: 32}, ~T[00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 1, day: 32}, "%Y-%m-%d %a %j"),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Time.to_string(%Time{hour: 25, minute: 0, second: 0, microsecond: {0, 0}}),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Time.to_string(%Time{hour: 0, minute: 60, second: 0, microsecond: {0, 0}}),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Time.to_string(%Time{hour: 0, minute: 0, second: 61, microsecond: {0, 0}}),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Time.to_string(%Time{hour: 0, minute: 0, second: 0, microsecond: {1_000_000, 6}}),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Time.to_string(%Time{hour: -1, minute: 0, second: 0, microsecond: {0, 0}}),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        NaiveDateTime.to_gregorian_seconds(%NaiveDateTime{
          year: 2024,
          month: 13,
          day: 1,
          hour: 0,
          minute: 0,
          second: 0,
          microsecond: {0, 0}
        }), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.end_of_day(%NaiveDateTime{
          year: 2024,
          month: 13,
          day: 1,
          hour: 0,
          minute: 0,
          second: 0,
          microsecond: {0, 0}
        }), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.compare(
          %NaiveDateTime{
            year: 2024,
            month: 13,
            day: 1,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          ~N[2024-01-01 00:00:00]
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.add(
          %NaiveDateTime{
            year: 2024,
            month: 13,
            day: 1,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          1
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.shift(
          %NaiveDateTime{
            year: 2024,
            month: 13,
            day: 1,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          hour: 1
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 13,
            day: 1,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 13,
            day: 1,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.add(1), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 13,
            day: 1,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.diff(~U[2024-01-01 00:00:00Z]), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 13,
            day: 1,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.shift(day: 1), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.beginning_of_day(%NaiveDateTime{
          year: 2024,
          month: 2,
          day: 30,
          hour: 0,
          minute: 0,
          second: 0,
          microsecond: {0, 0}
        }), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.diff(
          %NaiveDateTime{
            year: 2024,
            month: 2,
            day: 30,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          ~N[2024-01-01 00:00:00]
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.compare(
          %NaiveDateTime{
            year: 2024,
            month: 2,
            day: 30,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          ~N[2024-01-01 00:00:00]
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.add(
          %NaiveDateTime{
            year: 2024,
            month: 2,
            day: 30,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          0
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.shift(
          %NaiveDateTime{
            year: 2024,
            month: 2,
            day: 30,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          month: 1
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 2,
            day: 30,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 2,
            day: 30,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.add(1), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 2,
            day: 30,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.diff(~U[2024-01-01 00:00:00Z]), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 2,
            day: 30,
            hour: 0,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.shift(day: 1), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.to_iso8601(%NaiveDateTime{
          year: 2024,
          month: 1,
          day: 1,
          hour: 25,
          minute: 0,
          second: 0,
          microsecond: {0, 0}
        }), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 1,
            day: 1,
            hour: 25,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.to_unix(), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 1,
            day: 1,
            hour: 25,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.to_string(), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 1,
            day: 1,
            hour: 25,
            minute: 0,
            second: 0,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.compare(~U[2024-01-01 00:00:00Z]), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.to_string(%NaiveDateTime{
          year: 2024,
          month: 1,
          day: 1,
          hour: 0,
          minute: 0,
          second: 60,
          microsecond: {0, 0}
        }), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 1,
            day: 1,
            hour: 0,
            minute: 0,
            second: 60,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.to_unix(), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 1,
            day: 1,
            hour: 0,
            minute: 0,
            second: 60,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.to_string(), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.from_naive!(
          %NaiveDateTime{
            year: 2024,
            month: 1,
            day: 1,
            hour: 0,
            minute: 0,
            second: 60,
            microsecond: {0, 0}
          },
          "Etc/UTC"
        )
        |> DateTime.compare(~U[2024-01-01 00:00:00Z]), pretty: true)
    end)

    :ok
  end

  def far_years() do
    show(fn -> inspect(Date.new!(10000, 1, 1), pretty: true) end)

    show(fn -> inspect(Date.end_of_month(Date.new!(10000, 1, 1)), pretty: true) end)

    show(fn -> inspect(Date.to_string(Date.new!(10000, 1, 1)), pretty: true) end)

    show(fn -> inspect(Date.beginning_of_week(Date.new!(10000, 1, 1)), pretty: true) end)

    show(fn -> inspect(Date.diff(Date.new!(10000, 1, 1), ~D[2024-01-01]), pretty: true) end)

    show(fn -> inspect(Date.add(Date.new!(10000, 1, 1), -1), pretty: true) end)

    show(fn ->
      inspect(
        NaiveDateTime.new!(Date.new!(10000, 1, 1), ~T[12:34:56.789]) |> NaiveDateTime.add(86400),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        NaiveDateTime.new!(Date.new!(10000, 1, 1), ~T[12:34:56.789])
        |> NaiveDateTime.compare(~N[2024-01-01 00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.new!(Date.new!(10000, 1, 1), ~T[12:34:56.789]) |> DateTime.add(-86400),
        pretty: true
      )
    end)

    show(fn ->
      inspect(DateTime.new!(Date.new!(10000, 1, 1), ~T[12:34:56.789]) |> DateTime.to_unix(),
        pretty: true
      )
    end)

    show(fn -> inspect(Date.day_of_week(Date.new!(-10000, 12, 31)), pretty: true) end)

    show(fn -> inspect(Date.quarter_of_year(Date.new!(-10000, 12, 31)), pretty: true) end)

    show(fn -> inspect(Date.to_erl(Date.new!(-10000, 12, 31)), pretty: true) end)

    show(fn -> inspect(Date.year_of_era(Date.new!(-10000, 12, 31)), pretty: true) end)

    show(fn -> inspect(Date.compare(Date.new!(-10000, 12, 31), ~D[2024-01-01]), pretty: true) end)

    show(fn -> inspect(Date.shift(Date.new!(-10000, 12, 31), year: -1), pretty: true) end)

    show(fn ->
      inspect(
        NaiveDateTime.new!(Date.new!(-10000, 12, 31), ~T[12:34:56.789])
        |> NaiveDateTime.diff(~N[2024-01-01 00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.new!(Date.new!(-10000, 12, 31), ~T[12:34:56.789])
        |> NaiveDateTime.to_gregorian_seconds(), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(-10000, 12, 31), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z], :hour), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(Date.new!(-10000, 12, 31), "%Y-%m-%d %a %j %y"), pretty: true)
    end)

    show(fn -> inspect(Date.end_of_month(Date.new!(2_000_000_000, 2, 29)), pretty: true) end)

    show(fn -> inspect(Date.to_string(Date.new!(2_000_000_000, 2, 29)), pretty: true) end)

    show(fn -> inspect(Date.beginning_of_week(Date.new!(2_000_000_000, 2, 29)), pretty: true) end)

    show(fn -> inspect(Date.day_of_era(Date.new!(2_000_000_000, 2, 29)), pretty: true) end)

    show(fn -> inspect(Date.add(Date.new!(2_000_000_000, 2, 29), 1), pretty: true) end)

    show(fn ->
      inspect(NaiveDateTime.new!(Date.new!(2_000_000_000, 2, 29), ~T[12:34:56.789]), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.new!(Date.new!(2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> NaiveDateTime.compare(~N[2024-01-01 00:00:00]), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z]), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> DateTime.shift(month: 1, hour: 30), pretty: true)
    end)

    show(fn -> inspect(Date.days_in_month(Date.new!(-2_000_000_000, 2, 29)), pretty: true) end)

    show(fn -> inspect(Date.leap_year?(Date.new!(-2_000_000_000, 2, 29)), pretty: true) end)

    show(fn -> inspect(Date.to_erl(Date.new!(-2_000_000_000, 2, 29)), pretty: true) end)

    show(fn -> inspect(Date.year_of_era(Date.new!(-2_000_000_000, 2, 29)), pretty: true) end)

    show(fn ->
      inspect(Date.compare(Date.new!(-2_000_000_000, 2, 29), ~D[2024-01-01]), pretty: true)
    end)

    show(fn -> inspect(Date.shift(Date.new!(-2_000_000_000, 2, 29), year: -1), pretty: true) end)

    show(fn ->
      inspect(
        NaiveDateTime.new!(Date.new!(-2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> NaiveDateTime.diff(~N[2024-01-01 00:00:00], :day), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(-2_000_000_000, 2, 29), ~T[12:34:56.789]) |> DateTime.add(-86400),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(-2_000_000_000, 2, 29), ~T[12:34:56.789]) |> DateTime.to_unix(),
        pretty: true
      )
    end)

    show(fn -> inspect(Date.new!(100_000_000_000_000, 6, 15), pretty: true) end)

    show(fn -> inspect(Date.day_of_year(Date.new!(100_000_000_000_000, 6, 15)), pretty: true) end)

    show(fn -> inspect(Date.to_iso8601(Date.new!(100_000_000_000_000, 6, 15)), pretty: true) end)

    show(fn -> inspect(Date.end_of_week(Date.new!(100_000_000_000_000, 6, 15)), pretty: true) end)

    show(fn ->
      inspect(Date.diff(~D[2024-01-01], Date.new!(100_000_000_000_000, 6, 15)), pretty: true)
    end)

    show(fn ->
      inspect(Date.shift(Date.new!(100_000_000_000_000, 6, 15), month: 1), pretty: true)
    end)

    show(fn ->
      inspect(
        NaiveDateTime.new!(Date.new!(100_000_000_000_000, 6, 15), ~T[12:34:56.789])
        |> NaiveDateTime.diff(~N[2024-01-01 00:00:00], :day), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(100_000_000_000_000, 6, 15), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z], :hour), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(Date.new!(100_000_000_000_000, 6, 15), "%Y-%m-%d %a %j %y"),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Date.end_of_month(Date.new!(-100_000_000_000_000, 6, 15)), pretty: true)
    end)

    show(fn -> inspect(Date.to_string(Date.new!(-100_000_000_000_000, 6, 15)), pretty: true) end)

    show(fn ->
      inspect(Date.beginning_of_week(Date.new!(-100_000_000_000_000, 6, 15)), pretty: true)
    end)

    show(fn ->
      inspect(Date.diff(Date.new!(-100_000_000_000_000, 6, 15), ~D[2024-01-01]), pretty: true)
    end)

    show(fn -> inspect(Date.add(Date.new!(-100_000_000_000_000, 6, 15), -1), pretty: true) end)

    show(fn ->
      inspect(
        NaiveDateTime.new!(Date.new!(-100_000_000_000_000, 6, 15), ~T[12:34:56.789])
        |> NaiveDateTime.add(86400), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.new!(Date.new!(-100_000_000_000_000, 6, 15), ~T[12:34:56.789]),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(-100_000_000_000_000, 6, 15), ~T[12:34:56.789])
        |> DateTime.shift(month: 1, hour: 30), pretty: true)
    end)

    show(fn ->
      inspect(Date.end_of_month(Date.new!(9_223_372_036_854_775_807, 12, 31)), pretty: true)
    end)

    show(fn ->
      inspect(Date.to_iso8601(Date.new!(9_223_372_036_854_775_807, 12, 31)), pretty: true)
    end)

    show(fn ->
      inspect(Date.shift(Date.new!(9_223_372_036_854_775_807, 12, 31), year: -1), pretty: true)
    end)

    show(fn ->
      inspect(Date.days_in_month(Date.new!(-9_223_372_036_854_775_808, 1, 1)), pretty: true)
    end)

    show(fn ->
      inspect(Date.to_erl(Date.new!(-9_223_372_036_854_775_808, 1, 1)), pretty: true)
    end)

    show(fn -> inspect(Date.new!(25_252_734_927_766_553, 1, 1), pretty: true) end)

    show(fn ->
      inspect(Date.quarter_of_year(Date.new!(25_252_734_927_766_553, 1, 1)), pretty: true)
    end)

    show(fn -> inspect(Date.to_erl(Date.new!(25_252_734_927_766_553, 1, 1)), pretty: true) end)

    show(fn ->
      inspect(Date.shift(Date.new!(25_252_734_927_766_553, 1, 1), year: -1), pretty: true)
    end)

    show(fn -> inspect(Date.diff(~D[2024-01-01], Date.new!(0, 1, 1)), pretty: true) end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(0, 1, 1), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z]), pretty: true)
    end)

    show(fn -> inspect(Date.diff(~D[2024-01-01], Date.new!(-1, 12, 31)), pretty: true) end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(-1, 12, 31), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z]), pretty: true)
    end)

    show(fn -> inspect(Date.diff(Date.new!(9999, 12, 31), ~D[2024-01-01]), pretty: true) end)

    show(fn ->
      inspect(
        NaiveDateTime.new!(Date.new!(9999, 12, 31), ~T[12:34:56.789])
        |> NaiveDateTime.diff(~N[2024-01-01 00:00:00], :microsecond), pretty: true)
    end)

    show(fn -> inspect(Date.diff(~D[2024-01-01], Date.new!(-9999, 1, 1)), pretty: true) end)

    show(fn ->
      inspect(
        DateTime.new!(Date.new!(-9999, 1, 1), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z]), pretty: true)
    end)

    show(fn -> inspect(Date.from_erl({3_652_425, 1, 1}), pretty: true) end)

    show(fn -> inspect(Date.from_erl({-3_652_425, 1, 1}), pretty: true) end)

    show(fn -> inspect(Date.from_erl({100_000_000, 1, 1}), pretty: true) end)

    show(fn -> inspect(Date.from_erl({-100_000_000, 1, 1}), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.new(1_000_000_000_000, 1, 1, 0, 0, 0), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.new(-1_000_000_000_000, 1, 1, 0, 0, 0), pretty: true) end)

    show(fn ->
      inspect(NaiveDateTime.new(9_223_372_036_854_775_807, 1, 1, 0, 0, 0), pretty: true)
    end)

    show(fn ->
      inspect(NaiveDateTime.new(-9_223_372_036_854_775_808, 1, 1, 0, 0, 0), pretty: true)
    end)

    show(fn -> inspect(Date.from_erl({9_223_372_036_854_000_000, 1, 1}), pretty: true) end)

    show(fn ->
      inspect(NaiveDateTime.diff(~N[2024-01-02 00:00:00], ~N[2024-01-01 00:00:00.000001], :day),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        NaiveDateTime.diff(~N[2024-01-02 00:00:00], ~N[2024-01-01 00:00:00.000001], :millisecond),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          :day
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          :minute
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          :millisecond
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        Date.diff(
          NaiveDateTime.to_date(~N[9999-12-31 23:59:59.999999]),
          NaiveDateTime.to_date(~N[-9999-01-01 00:00:00])
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          :hour
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          :second
        ), pretty: true)
    end)

    show(fn ->
      inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          :microsecond
        ), pretty: true)
    end)

    :ok
  end

  def formatted() do
    show(fn ->
      inspect(Calendar.strftime(Date.new!(-1, 12, 31), "%Y|%6Y|%_6Y|%-Y|%2Y|%y|%4y|%j|%u|%a|%q"),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Calendar.strftime(Date.new!(5, 2, 3), "%Y|%6Y|%_6Y|%-Y|%2Y|%y|%4y|%j|%u|%a|%q"),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        Calendar.strftime(Date.new!(-12345, 2, 3), "%Y|%6Y|%_6Y|%-Y|%2Y|%y|%4y|%j|%u|%a|%q|%x"),
        pretty: true
      )
    end)

    show(fn ->
      inspect(
        Calendar.strftime(Date.new!(12345, 2, 3), "%Y|%6Y|%_6Y|%-Y|%2Y|%y|%4y|%j|%u|%a|%q|%x|%c"),
        pretty: true
      )
    end)

    show(fn -> inspect(Calendar.strftime(~N[0099-02-03 04:05:06], "%Y|%c|%x"), pretty: true) end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 13, day: 1}, "%Y-%m-%d"), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 13, day: 1}, "%b"), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 13, day: 1}, "%q"), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%Y-%m-%d %b %q"),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%x"), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%j"), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%u"), pretty: true)
    end)

    show(fn ->
      inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%A"), pretty: true)
    end)

    show(fn ->
      inspect(
        Calendar.strftime(
          %Time{hour: 25, minute: 0, second: 0, microsecond: {0, 0}},
          "%H:%M:%S %I %p %X"
        ), pretty: true)
    end)

    show(fn ->
      inspect(Date.day_of_week(Date.new!(-100_000_000_000_000, 6, 15)), pretty: true)
    end)

    show(fn ->
      inspect(Date.day_of_week(Date.new!(-292_277_022_401, 6, 15), :sunday), pretty: true)
    end)

    show(fn -> inspect(NaiveDateTime.new(10000, 1, 1, 0, 0, 0), pretty: true) end)

    :ok
  end

  def read() do
    show(fn -> inspect(Time.from_iso8601("0:37:37"), pretty: true) end)

    show(fn -> inspect(Time.from_iso8601("4:22:23"), pretty: true) end)

    show(fn -> inspect(Time.from_iso8601("T04:22:23"), pretty: true) end)

    show(fn -> inspect(Time.from_iso8601("04:22:23,5"), pretty: true) end)

    show(fn -> inspect(Time.from_iso8601("04:22:23.5Z"), pretty: true) end)

    show(fn -> inspect(Time.from_iso8601("05:10:39 "), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8240-08-01T02:39:48.5+24:00"), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8850-02-08T03:29:13+24:60"), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8850-02-08T03:29:13+00:60"), pretty: true) end)

    show(fn ->
      inspect(DateTime.from_iso8601("8918-03-25T02:43:57.123456+0200"), pretty: true)
    end)

    show(fn ->
      inspect(DateTime.from_iso8601("8918-03-25T02:43:57.123456-0230"), pretty: true)
    end)

    show(fn -> inspect(DateTime.from_iso8601("8918-03-25T02:43:57+02"), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8918-03-25T02:43:57-02"), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8918-03-25T02:43:57+2"), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8918-03-25T02:43:57+020"), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8918-03-25T02:43:57+02000"), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8918-03-25T02:43:57z"), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8918-03-25T2:43:57Z"), pretty: true) end)

    show(fn -> inspect(DateTime.from_iso8601("8918-03-25T02:43:57-00:00"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601("1900-02-29T06:15:45 Z"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601("1900-02-28T06:15:45Z"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601("1900-02-28T06:15:45+02:00"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601("1900-02-28T06:15:45+0200"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601("1900-02-28T6:15:45"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601("1900-02-28 06:15:45,25"), pretty: true) end)

    show(fn -> inspect(NaiveDateTime.from_iso8601("1900-02-28  06:15:45"), pretty: true) end)

    show(fn -> inspect(Date.to_iso8601(%Date{year: 9121, month: -9, day: 18}), pretty: true) end)

    show(fn -> inspect(Date.to_string(%Date{year: 9121, month: 9, day: -8}), pretty: true) end)

    show(fn -> inspect(Date.add(%Date{year: -9518, month: 48, day: 32}, 2509), pretty: true) end)

    show(fn ->
      inspect(Date.add(%Date{year: -7407, month: -38, day: 31}, 9_970_834), pretty: true)
    end)

    show(fn ->
      inspect(Date.add(%Date{year: 283_781_940_640, month: 2_147_483_648, day: 28}, 10_000_001),
        pretty: true
      )
    end)

    show(fn ->
      inspect(Date.shift(%Date{year: 2024, month: -14, day: -40}, week: 1), pretty: true)
    end)

    :ok
  end

  def main() do
    moved()
    written_by_hand()
    far_years()
    formatted()
    read()
  end
end

Main.main()
