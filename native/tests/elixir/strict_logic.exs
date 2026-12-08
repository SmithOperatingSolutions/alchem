defmodule StrictLogic do
  def label(flag), do: flag && "on"
  def name_or(flag), do: flag || "none"
  def count(flag), do: flag and 5
  def tag(flag), do: flag or :other
  def amount(flag), do: flag && 2.5
  def picked(a), do: a && 5

  def main do
    IO.inspect(label(true))
    IO.inspect(label(false))
    IO.inspect(name_or(true))
    IO.inspect(name_or(false))
    IO.inspect(count(true))
    IO.inspect(count(false))
    IO.inspect(tag(true))
    IO.inspect(tag(false))
    IO.inspect(amount(true))
    IO.inspect(picked(:x))
    IO.inspect(picked(nil))
    seen = %{a: true, b: false}
    IO.inspect(Map.get(seen, :a) or false)
    IO.inspect(Map.get(seen, :b) and true)

    try do
      IO.inspect(Map.get(seen, :c) or true)
    rescue
      e in BadBooleanError -> IO.inspect(Exception.message(e))
    end

    try do
      IO.inspect(Map.get(seen, :c) and true)
    rescue
      e in BadBooleanError -> IO.inspect(Exception.message(e))
    end

    IO.inspect(not true)
    IO.inspect(!nil)
    IO.inspect(!5)
  end
end

StrictLogic.main()
