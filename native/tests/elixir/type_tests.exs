defmodule Main do
  def describe(x) when is_integer(x) do
    "an integer"
  end

  def describe(_x) do
    "something else"
  end

  def main() do
    n = 5
    s = "text"
    a = :atom
    shape = :circle
    IO.inspect({is_integer(n), is_float(n), is_number(n), is_number(1.5), is_float(1.5)})
    IO.inspect({is_binary(s), is_bitstring(s), is_binary(n), is_atom(a), is_atom(true), is_boolean(true), is_boolean(a)})
    IO.inspect({is_list([1, 2]), is_list(s), is_map(%{"a" => 1}), is_map([1]), is_tuple({1, 2}), is_tuple([1])})
    IO.inspect({is_function(n), is_atom(shape), is_nil(a), is_nil(nil), is_nil(n)})
    IO.inspect(describe(3))
    IO.inspect(Enum.filter([1, 2, 3], fn x -> is_integer(x) and x > 1 end))
    result = case s do
      t when is_binary(t) -> "binary " <> t
      _ -> "other"
    end
    IO.inspect(result)
    {:ok, agent} = Agent.start_link(fn -> 0 end)
    IO.inspect(is_pid(agent))
  end
end

Main.main()
