defmodule Main do
  # Elixir's type tests of a value of each type, alone and in a guard.
  def part_1 do
    v = 1
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = 340_282_366_920_938_463_463_374_607_431_768_211_456
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = 1.5
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = "a"
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = true
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = nil
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})
  end

  def part_2 do
    v = :a
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = [1]
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = [a: 1]
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = {1, 2}
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = %{a: 1}
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = %{1 => 2}
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})
  end

  def part_3 do
    v = MapSet.new([1])
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = 1..5//2
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = ~D[2024-01-01]
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = ~T[01:00:00]
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = ~U[2024-01-01 01:00:00Z]
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = fn -> 1 end
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})
  end

  def part_4 do
    v = &String.length/1
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = self()
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = ~r/a/
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = Version.parse!("1.0.0")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = URI.parse("http://a.b")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = Duration.new!(day: 1)
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})
  end

  def part_5 do
    v = Date.range(~D[2024-01-01], ~D[2024-01-02])
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = %ArgumentError{message: "x"}
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = Task.completed(1)
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v =
      340_282_366_920_938_463_463_374_607_431_768_211_456..340_282_366_920_938_463_463_374_607_431_768_211_456

    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = JSON.decode!("{}")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = JSON.decode!("1")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})
  end

  def part_6 do
    v = JSON.decode!("18446744073709551616")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = JSON.decode!("1.5")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = JSON.decode!("null")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = JSON.decode!("true")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = JSON.decode!("[1]")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = JSON.decode!("\"a\"")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})
  end

  def part_7 do
    v = JSON.decode("[1]")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = Date.from_iso8601("x")
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = Enum.at([1], 0)
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = Enum.at([1], 5)
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = Map.get(%{a: MapSet.new([1])}, :a)
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = Enum.at([340_282_366_920_938_463_463_374_607_431_768_211_456], 0)
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})
  end

  def part_8 do
    v = Enum.at([~r/a/], 0)
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})

    v = List.last([1.5, 1])
    IO.inspect({is_atom(v), is_binary(v), is_boolean(v), is_float(v), is_function(v)})
    IO.inspect({is_bitstring(v), is_exception(v), is_integer(v), is_list(v), is_map(v)})
    IO.inspect({is_nil(v), is_number(v), is_pid(v), is_struct(v), is_tuple(v)})
  end

  def part_9 do
    v = 340_282_366_920_938_463_463_374_607_431_768_211_456

    case v do
      x when is_integer(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end

    v = MapSet.new([1])

    case v do
      x when is_map(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end

    v = ~r/a/

    case v do
      x when is_struct(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end

    v = Task.completed(1)

    case v do
      x when is_pid(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end

    v = JSON.decode!("{}")

    case v do
      x when is_map(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end
  end

  def part_10 do
    v = JSON.decode!("7")

    case v do
      x when is_integer(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end

    v = {:ok, 1}

    case v do
      x when is_tuple(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end

    v = Date.from_iso8601("x")

    case v do
      x when is_tuple(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end

    v = 1..2

    case v do
      x when is_map(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end

    v = Enum.at([1], 5)

    case v do
      x when is_atom(x) -> IO.puts("yes")
      _ -> IO.puts("no")
    end
  end

  def part_11 do
    v = List.last([:a, {:b, 1}])
    IO.inspect({is_tuple(v), is_atom(v), is_nil(v), is_list(v)})
    v = List.first([:a, {:b, 1}])
    IO.inspect({is_tuple(v), is_atom(v), is_nil(v), is_list(v)})
    v = List.last([1, "a"])
    IO.inspect({is_binary(v), is_integer(v), is_number(v)})
    v = List.last([:a, "a"])
    IO.inspect(if is_binary(v), do: "text", else: "other")
    v = List.last([1, "a"])

    IO.inspect(
      case v do
        x when is_integer(x) -> :i
        x when is_binary(x) -> :s
        _ -> :o
      end
    )

  end

  def main do
    part_1()
    part_2()
    part_3()
    part_4()
    part_5()
    part_6()
    part_7()
    part_8()
    part_9()
    part_10()
    part_11()
  end
end

Main.main()
