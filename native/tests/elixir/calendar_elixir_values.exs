defmodule Main do
  def moved() do
    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 5_000_000, :day))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], -3_000_000_000, :day))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], -4_611_686_018_427_387_905, :day))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 3_000_000_000, :hour))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 4_611_686_018_427_387_905, :hour))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 3_000_000_000, :minute))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 4_611_686_018_427_387_905, :minute))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 1_000_000_000_000, :second))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], -4_611_686_018_427_387_905, :second))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.add(~N[2024-01-01 00:00:00], -4_611_686_018_427_387_905, :millisecond)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.add(~N[2024-01-01 00:00:00], -4_611_686_018_427_387_905, :microsecond)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 1_000_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-01-01 00:00:00], 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 3_000_000_000, :day))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 4_611_686_018_427_387_905, :day))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 5_000_000, :hour))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 1_000_000_000_000, :hour))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 9_223_372_036_854_775_807, :hour))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 1_000_000_000_000, :minute))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 9_223_372_036_854_775_807, :minute))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 4_611_686_018_427_387_905, :second))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 4_611_686_018_427_387_905, :millisecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], -9_223_372_036_854_775_808, :millisecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], -9_223_372_036_854_775_808, :microsecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.add(~U[2024-01-01 00:00:00Z], 4_611_686_018_427_387_905))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 5_000_000, :day))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 1_000_000_000_000, :day))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], -9_223_372_036_854_775_808, :day)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], -3_000_000_000, :hour))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], -4_611_686_018_427_387_905, :hour)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 3_000_000_000, :minute))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 4_611_686_018_427_387_905, :minute)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 1_000_000_000_000, :second))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 9_223_372_036_854_775_807, :second)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 9_223_372_036_854_775_807, :millisecond)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 9_223_372_036_854_775_807, :microsecond)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], -1_000_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.add(~N[2024-02-29 23:59:59.999999], 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 5_000_000, :hour))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 4_611_686_018_427_387_905, :hour))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 5_000_000, :minute))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 1_000_000_000_000, :minute))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 9_223_372_036_854_775_807, :minute))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], 5_000_000, :second))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], -3_000_000_000, :second))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], -4_611_686_018_427_387_905, :second))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], -3_000_000_000, :millisecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], -4_611_686_018_427_387_905, :millisecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], -1_000_000_000_000, :microsecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], -9_223_372_036_854_775_808, :microsecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.add(~T[10:00:00], -9_223_372_036_854_775_808, :nanosecond))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.add(~D[2024-01-01], -3_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.add(~D[2024-01-01], -1_000_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.add(~D[2024-01-01], -4_611_686_018_427_387_905))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], year: 1_000_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], year: -1_000_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], day: 4_611_686_018_427_387_905))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], day: -4_611_686_018_427_387_905))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(~D[2024-01-31], day: -9_223_372_036_854_775_808))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], hour: 5_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], hour: 3_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], hour: -3_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], hour: 1_000_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], hour: 4_611_686_018_427_387_905))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], hour: -4_611_686_018_427_387_905))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], hour: 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], hour: -9_223_372_036_854_775_808))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], minute: -3_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], minute: 1_000_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], minute: -1_000_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], minute: -4_611_686_018_427_387_905))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], minute: 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], minute: -9_223_372_036_854_775_808))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], second: 1_000_000_000_000))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.shift(~N[2024-01-31 00:00:00], second: 4_611_686_018_427_387_905))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.shift(~U[2024-01-31 00:00:00Z], second: -4_611_686_018_427_387_905))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], second: 9_223_372_036_854_775_807))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.shift(~N[2024-01-31 00:00:00], microsecond: {4_611_686_018_427_387_905, 6})
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.shift(~U[2024-01-31 00:00:00Z], microsecond: {-4_611_686_018_427_387_905, 6})
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.shift(~T[10:00:00], microsecond: {9_223_372_036_854_775_807, 6}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def written_by_hand() do
    try do
      IO.inspect(Date.day_of_week(%Date{year: 2024, month: 13, day: 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.days_in_month(%Date{year: 2024, month: 13, day: 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_year(%Date{year: 2024, month: 13, day: 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_era(%Date{year: 2024, month: 13, day: 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.beginning_of_week(%Date{year: 2024, month: 13, day: 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(%Date{year: 2024, month: 13, day: 1}, ~D[2024-01-01]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(%Date{year: 2024, month: 13, day: 1}, year: 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new(%Date{year: 2024, month: 13, day: 1}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new(%Date{year: 2024, month: 13, day: 1}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new!(%Date{year: 2024, month: 13, day: 1}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 13, day: 1}, "%Y-%m-%d %a %j"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.days_in_month(%Date{year: 2024, month: 0, day: 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_year(%Date{year: 2024, month: 0, day: 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_era(%Date{year: 2024, month: 0, day: 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.beginning_of_week(%Date{year: 2024, month: 0, day: 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(%Date{year: 2024, month: 0, day: 1}, ~D[2024-01-01]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(%Date{year: 2024, month: 0, day: 1}, year: 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.range(%Date{year: 2024, month: 0, day: 1}, ~D[2024-01-01]) |> Enum.count())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new!(%Date{year: 2024, month: 0, day: 1}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new!(%Date{year: 2024, month: 0, day: 1}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 0, day: 1}, "%Y-%m-%d %a %j"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_year(%Date{year: 2024, month: 2, day: 30}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_gregorian_days(%Date{year: 2024, month: 2, day: 30}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.end_of_week(%Date{year: 2024, month: 2, day: 30}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(~D[2024-01-01], %Date{year: 2024, month: 2, day: 30}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(%Date{year: 2024, month: 2, day: 30}, month: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.range(%Date{year: 2024, month: 2, day: 30}, ~D[2024-01-01]) |> Enum.count())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new!(%Date{year: 2024, month: 2, day: 30}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new!(%Date{year: 2024, month: 2, day: 30}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%Y-%m-%d %a %j"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_year(%Date{year: 2024, month: 1, day: 0}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_era(%Date{year: 2024, month: 1, day: 0}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.beginning_of_week(%Date{year: 2024, month: 1, day: 0}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.end_of_week(%Date{year: 2024, month: 1, day: 0}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(~D[2024-01-01], %Date{year: 2024, month: 1, day: 0}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(%Date{year: 2024, month: 1, day: 0}, year: 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new(%Date{year: 2024, month: 1, day: 0}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new(%Date{year: 2024, month: 1, day: 0}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new(%Date{year: 2024, month: 1, day: 0}, ~T[00:00:00], "Etc/UTC"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_week(%Date{year: 2024, month: 1, day: 32}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.quarter_of_year(%Date{year: 2024, month: 1, day: 32}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_era(%Date{year: 2024, month: 1, day: 32}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.beginning_of_week(%Date{year: 2024, month: 1, day: 32}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(%Date{year: 2024, month: 1, day: 32}, ~D[2024-01-01]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(%Date{year: 2024, month: 1, day: 32}, month: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.range(%Date{year: 2024, month: 1, day: 32}, ~D[2024-01-01]) |> Enum.count())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new!(%Date{year: 2024, month: 1, day: 32}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new!(%Date{year: 2024, month: 1, day: 32}, ~T[00:00:00]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 1, day: 32}, "%Y-%m-%d %a %j"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.to_string(%Time{hour: 25, minute: 0, second: 0, microsecond: {0, 0}}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.to_string(%Time{hour: 0, minute: 60, second: 0, microsecond: {0, 0}}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.to_string(%Time{hour: 0, minute: 0, second: 61, microsecond: {0, 0}}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Time.to_string(%Time{hour: 0, minute: 0, second: 0, microsecond: {1_000_000, 6}})
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.to_string(%Time{hour: -1, minute: 0, second: 0, microsecond: {0, 0}}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.to_gregorian_seconds(%NaiveDateTime{
          year: 2024,
          month: 13,
          day: 1,
          hour: 0,
          minute: 0,
          second: 0,
          microsecond: {0, 0}
        })
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.end_of_day(%NaiveDateTime{
          year: 2024,
          month: 13,
          day: 1,
          hour: 0,
          minute: 0,
          second: 0,
          microsecond: {0, 0}
        })
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.add(1)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.diff(~U[2024-01-01 00:00:00Z])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.shift(day: 1)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.beginning_of_day(%NaiveDateTime{
          year: 2024,
          month: 2,
          day: 30,
          hour: 0,
          minute: 0,
          second: 0,
          microsecond: {0, 0}
        })
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.add(1)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.diff(~U[2024-01-01 00:00:00Z])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.shift(day: 1)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.to_iso8601(%NaiveDateTime{
          year: 2024,
          month: 1,
          day: 1,
          hour: 25,
          minute: 0,
          second: 0,
          microsecond: {0, 0}
        })
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.to_unix()
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.to_string()
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.compare(~U[2024-01-01 00:00:00Z])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.to_string(%NaiveDateTime{
          year: 2024,
          month: 1,
          day: 1,
          hour: 0,
          minute: 0,
          second: 60,
          microsecond: {0, 0}
        })
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.to_unix()
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.to_string()
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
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
        |> DateTime.compare(~U[2024-01-01 00:00:00Z])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def far_years() do
    try do
      IO.inspect(Date.new!(10000, 1, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.end_of_month(Date.new!(10000, 1, 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_string(Date.new!(10000, 1, 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.beginning_of_week(Date.new!(10000, 1, 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(Date.new!(10000, 1, 1), ~D[2024-01-01]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.add(Date.new!(10000, 1, 1), -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.new!(Date.new!(10000, 1, 1), ~T[12:34:56.789])
        |> NaiveDateTime.add(86400)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.new!(Date.new!(10000, 1, 1), ~T[12:34:56.789])
        |> NaiveDateTime.compare(~N[2024-01-01 00:00:00])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new!(Date.new!(10000, 1, 1), ~T[12:34:56.789]) |> DateTime.add(-86400))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new!(Date.new!(10000, 1, 1), ~T[12:34:56.789]) |> DateTime.to_unix())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_week(Date.new!(-10000, 12, 31)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.quarter_of_year(Date.new!(-10000, 12, 31)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_erl(Date.new!(-10000, 12, 31)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.year_of_era(Date.new!(-10000, 12, 31)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.compare(Date.new!(-10000, 12, 31), ~D[2024-01-01]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(Date.new!(-10000, 12, 31), year: -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.new!(Date.new!(-10000, 12, 31), ~T[12:34:56.789])
        |> NaiveDateTime.diff(~N[2024-01-01 00:00:00])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.new!(Date.new!(-10000, 12, 31), ~T[12:34:56.789])
        |> NaiveDateTime.to_gregorian_seconds()
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(-10000, 12, 31), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z], :hour)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(Date.new!(-10000, 12, 31), "%Y-%m-%d %a %j %y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.end_of_month(Date.new!(2_000_000_000, 2, 29)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_string(Date.new!(2_000_000_000, 2, 29)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.beginning_of_week(Date.new!(2_000_000_000, 2, 29)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_era(Date.new!(2_000_000_000, 2, 29)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.add(Date.new!(2_000_000_000, 2, 29), 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new!(Date.new!(2_000_000_000, 2, 29), ~T[12:34:56.789]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.new!(Date.new!(2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> NaiveDateTime.compare(~N[2024-01-01 00:00:00])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> DateTime.shift(month: 1, hour: 30)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.days_in_month(Date.new!(-2_000_000_000, 2, 29)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.leap_year?(Date.new!(-2_000_000_000, 2, 29)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_erl(Date.new!(-2_000_000_000, 2, 29)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.year_of_era(Date.new!(-2_000_000_000, 2, 29)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.compare(Date.new!(-2_000_000_000, 2, 29), ~D[2024-01-01]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(Date.new!(-2_000_000_000, 2, 29), year: -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.new!(Date.new!(-2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> NaiveDateTime.diff(~N[2024-01-01 00:00:00], :day)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(-2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> DateTime.add(-86400)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(-2_000_000_000, 2, 29), ~T[12:34:56.789])
        |> DateTime.to_unix()
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.new!(100_000_000_000_000, 6, 15))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_year(Date.new!(100_000_000_000_000, 6, 15)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_iso8601(Date.new!(100_000_000_000_000, 6, 15)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.end_of_week(Date.new!(100_000_000_000_000, 6, 15)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(~D[2024-01-01], Date.new!(100_000_000_000_000, 6, 15)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(Date.new!(100_000_000_000_000, 6, 15), month: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.new!(Date.new!(100_000_000_000_000, 6, 15), ~T[12:34:56.789])
        |> NaiveDateTime.diff(~N[2024-01-01 00:00:00], :day)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(100_000_000_000_000, 6, 15), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z], :hour)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(Date.new!(100_000_000_000_000, 6, 15), "%Y-%m-%d %a %j %y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.end_of_month(Date.new!(-100_000_000_000_000, 6, 15)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_string(Date.new!(-100_000_000_000_000, 6, 15)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.beginning_of_week(Date.new!(-100_000_000_000_000, 6, 15)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(Date.new!(-100_000_000_000_000, 6, 15), ~D[2024-01-01]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.add(Date.new!(-100_000_000_000_000, 6, 15), -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.new!(Date.new!(-100_000_000_000_000, 6, 15), ~T[12:34:56.789])
        |> NaiveDateTime.add(86400)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.new!(Date.new!(-100_000_000_000_000, 6, 15), ~T[12:34:56.789]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(-100_000_000_000_000, 6, 15), ~T[12:34:56.789])
        |> DateTime.shift(month: 1, hour: 30)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.end_of_month(Date.new!(9_223_372_036_854_775_807, 12, 31)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_iso8601(Date.new!(9_223_372_036_854_775_807, 12, 31)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(Date.new!(9_223_372_036_854_775_807, 12, 31), year: -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.days_in_month(Date.new!(-9_223_372_036_854_775_808, 1, 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_erl(Date.new!(-9_223_372_036_854_775_808, 1, 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.new!(25_252_734_927_766_553, 1, 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.quarter_of_year(Date.new!(25_252_734_927_766_553, 1, 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_erl(Date.new!(25_252_734_927_766_553, 1, 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(Date.new!(25_252_734_927_766_553, 1, 1), year: -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(~D[2024-01-01], Date.new!(0, 1, 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(0, 1, 1), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(~D[2024-01-01], Date.new!(-1, 12, 31)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(-1, 12, 31), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(Date.new!(9999, 12, 31), ~D[2024-01-01]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.new!(Date.new!(9999, 12, 31), ~T[12:34:56.789])
        |> NaiveDateTime.diff(~N[2024-01-01 00:00:00], :microsecond)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.diff(~D[2024-01-01], Date.new!(-9999, 1, 1)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.new!(Date.new!(-9999, 1, 1), ~T[12:34:56.789])
        |> DateTime.diff(~U[2024-01-01 00:00:00Z])
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.from_erl({3_652_425, 1, 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.from_erl({-3_652_425, 1, 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.from_erl({100_000_000, 1, 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.from_erl({-100_000_000, 1, 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new(1_000_000_000_000, 1, 1, 0, 0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new(-1_000_000_000_000, 1, 1, 0, 0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new(9_223_372_036_854_775_807, 1, 1, 0, 0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new(-9_223_372_036_854_775_808, 1, 1, 0, 0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.from_erl({9_223_372_036_854_000_000, 1, 1}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.diff(~N[2024-01-02 00:00:00], ~N[2024-01-01 00:00:00.000001], :day)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        NaiveDateTime.diff(~N[2024-01-02 00:00:00], ~N[2024-01-01 00:00:00.000001], :millisecond)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          :day
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          :minute
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          :millisecond
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Date.diff(
          NaiveDateTime.to_date(~N[9999-12-31 23:59:59.999999]),
          NaiveDateTime.to_date(~N[-9999-01-01 00:00:00])
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          :hour
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          :second
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        DateTime.diff(
          DateTime.from_naive!(~N[-9999-01-01 00:00:00], "Etc/UTC"),
          DateTime.from_naive!(~N[9999-12-31 23:59:59.999999], "Etc/UTC"),
          :microsecond
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def formatted() do
    try do
      IO.inspect(
        Calendar.strftime(Date.new!(-1, 12, 31), "%Y|%6Y|%_6Y|%-Y|%2Y|%y|%4y|%j|%u|%a|%q")
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(Date.new!(5, 2, 3), "%Y|%6Y|%_6Y|%-Y|%2Y|%y|%4y|%j|%u|%a|%q"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Calendar.strftime(Date.new!(-12345, 2, 3), "%Y|%6Y|%_6Y|%-Y|%2Y|%y|%4y|%j|%u|%a|%q|%x")
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Calendar.strftime(Date.new!(12345, 2, 3), "%Y|%6Y|%_6Y|%-Y|%2Y|%y|%4y|%j|%u|%a|%q|%x|%c")
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(~N[0099-02-03 04:05:06], "%Y|%c|%x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 13, day: 1}, "%Y-%m-%d"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 13, day: 1}, "%b"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 13, day: 1}, "%q"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%Y-%m-%d %b %q"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%j"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%u"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Calendar.strftime(%Date{year: 2024, month: 2, day: 30}, "%A"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Calendar.strftime(
          %Time{hour: 25, minute: 0, second: 0, microsecond: {0, 0}},
          "%H:%M:%S %I %p %X"
        )
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_week(Date.new!(-100_000_000_000_000, 6, 15)))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.day_of_week(Date.new!(-292_277_022_401, 6, 15), :sunday))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.new(10000, 1, 1, 0, 0, 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def read() do
    try do
      IO.inspect(Time.from_iso8601("0:37:37"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_iso8601("4:22:23"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_iso8601("T04:22:23"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_iso8601("04:22:23,5"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_iso8601("04:22:23.5Z"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Time.from_iso8601("05:10:39 "))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8240-08-01T02:39:48.5+24:00"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8850-02-08T03:29:13+24:60"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8850-02-08T03:29:13+00:60"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T02:43:57.123456+0200"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T02:43:57.123456-0230"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T02:43:57+02"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T02:43:57-02"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T02:43:57+2"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T02:43:57+020"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T02:43:57+02000"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T02:43:57z"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T2:43:57Z"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(DateTime.from_iso8601("8918-03-25T02:43:57-00:00"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601("1900-02-29T06:15:45 Z"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601("1900-02-28T06:15:45Z"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601("1900-02-28T06:15:45+02:00"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601("1900-02-28T06:15:45+0200"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601("1900-02-28T6:15:45"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601("1900-02-28 06:15:45,25"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(NaiveDateTime.from_iso8601("1900-02-28  06:15:45"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_iso8601(%Date{year: 9121, month: -9, day: 18}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.to_string(%Date{year: 9121, month: 9, day: -8}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.add(%Date{year: -9518, month: 48, day: 32}, 2509))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.add(%Date{year: -7407, month: -38, day: 31}, 9_970_834))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(
        Date.add(%Date{year: 283_781_940_640, month: 2_147_483_648, day: 28}, 10_000_001)
      )
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Date.shift(%Date{year: 2024, month: -14, day: -40}, week: 1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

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
