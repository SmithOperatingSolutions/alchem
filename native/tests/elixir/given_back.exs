defmodule GivenBack do
  import ExUnit.Assertions

  @type request :: :read | {:add, integer}

  def adder(offset) do
    fn value -> offset + value end
  end

  def joiner(sep) do
    fn a, b -> a <> sep <> b end
  end

  def main do
    # assert_receive gives the message it took, refute_receive false.
    send(self(), {:hi, 1})
    IO.inspect(assert_receive({:hi, _}, 100))
    IO.inspect(refute_receive({:nope, _}, 10))
    send(self(), 7)
    taken = assert_received(7)
    IO.inspect(taken)
    send(self(), {:n, 5})
    m = assert_receive({:n, x} when x > 2, 100)
    IO.inspect(m)
    send(self(), :plain)
    assert_receive(:plain, 100)
    refute_received(:zz)
    IO.inspect(refute_received(:zz))
    # Map.get_and_update with a function that gives :pop.
    map = %{"a" => 1, "b" => 2}
    IO.inspect(Map.get_and_update(map, "a", fn _ -> :pop end))
    IO.inspect(Map.get_and_update(map, "z", fn _current -> :pop end))
    IO.inspect(Map.get_and_update!(map, "b", fn _ -> :pop end))
    # An empty map typed by a read that gives its key and a value.
    empty = %{}
    IO.inspect(Map.pop_lazy(empty, "x", fn -> 7 end))
    other = %{}
    IO.inspect(Map.get(other, "k", 0))
    # A map bound to a name whose values are shapes of a declared union.
    by_name = %{"a" => :read, "b" => {:add, 4}}
    IO.inspect(by_name)
    # A function given back by a function, its types from its body.
    IO.inspect(adder(2).(3))
    IO.inspect(joiner("-").("a", "b"))
  end
end

GivenBack.main()
