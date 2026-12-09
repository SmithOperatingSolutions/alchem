defmodule NilArms do
  # A receive one of whose arms gives nil, after or before the arm that
  # gives a value, given back or bound to a name first.
  def wait_last do
    receive do
      {:val, v} -> v
      :stop -> nil
    end
  end

  def wait_first do
    receive do
      :halt -> nil
      {:num, v} -> v
    end
  end

  def wait_bound do
    r =
      receive do
        {:item, v} -> v
        :done -> nil
      end

    r
  end

  # One function given lists of integers, of nil and of strings.
  def tally(list), do: length(list)
  def show(x), do: inspect(x)

  # Lists of values that may be nil, of two types.
  def present(list), do: Enum.reject(list, &is_nil/1)
  def missing(list), do: Enum.count(list, fn x -> x == nil end)

  def main do
    send(self(), {:val, 3})
    send(self(), :stop)
    IO.inspect({wait_last(), wait_last()})
    send(self(), :halt)
    send(self(), {:num, 4})
    IO.inspect({wait_first(), wait_first()})
    send(self(), {:item, 5})
    send(self(), :done)
    IO.inspect({wait_bound(), wait_bound()})
    IO.inspect({tally([1, 2]), tally([nil]), tally(["a", "b", "c"])})
    IO.puts(Enum.join([show(1), show(nil), show(:ok), show("s")], " "))
    IO.inspect({present([1, nil, 2]), present(["a", nil])})
    IO.inspect({missing([1, nil]), missing(["a", nil, nil])})
    none = []
    _unused = :x
    IO.inspect(none)
  end
end

NilArms.main()
