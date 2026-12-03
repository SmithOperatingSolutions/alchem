defmodule ErlangCalls do
  def main() do
    :timer.sleep(5)
    IO.inspect(:rand.uniform(6) in 1..6)
    IO.inspect(:erlang.system_time(:second) > 0)
    IO.inspect(:os.system_time(:millisecond) > 0)
    IO.inspect(:lists.reverse([1, 2, 3]))
    IO.inspect(:lists.sum([1, 2, 3]))
    IO.inspect(:lists.max([4, 9, 2]))
    IO.inspect(:lists.sort([3, 1, 2]))
    IO.inspect(:erlang.integer_to_binary(42))
    IO.inspect(:erlang.binary_to_integer("17") + 1)
    IO.inspect(:erlang.atom_to_binary(:ok))
    IO.inspect(:math.sqrt(16))
  end
end

ErlangCalls.main()
