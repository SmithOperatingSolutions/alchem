defmodule ListSharing do
  import ExUnit.Assertions

  def push(n, items) do
    [n | items]
  end

  def say(n) do
    case n do
      1 -> IO.puts("one")
      2 -> IO.puts("two")
      _ -> IO.puts("three")
    end
    n * 10
  end

  def keep(n) do
    n != 2
  end

  def worker() do
    receive do
      {reply, base, mark} ->
        send(reply, [mark | base])
    end
    0
  end

  def main() do
    base = [3, 2, 1]
    left = [10 | base]
    right = [20 | base]
    again = [30 | base]
    assert(base == [3, 2, 1])
    assert(left == [10, 3, 2, 1])
    assert(right == [20, 3, 2, 1])
    assert(again == [30, 3, 2, 1])
    deep = [12 | [11 | left]]
    fork = [99 | left]
    assert(deep == [12, 11, 10, 3, 2, 1])
    assert(fork == [99, 10, 3, 2, 1])
    assert(left == [10, 3, 2, 1])

    built = Enum.to_list(1..1000) |> Enum.reduce([], &push/2)
    assert(length(built) == 1000)
    assert(Enum.at(built, 0) == 1000)
    assert(Enum.at(built, 999) == 1)
    [head | tail] = built
    assert(head == 1000)
    regrown = [7 | tail]
    assert(Enum.at(regrown, 0) == 7)
    assert(Enum.at(built, 0) == 1000)
    assert(length(tail) == 999)

    front = Enum.take(built, 2)
    assert(front == [1000, 999])
    assert([5 | front] == [5, 1000, 999])
    assert(front == [1000, 999])
    rest = Enum.drop(built, 998)
    assert(rest == [2, 1])
    assert([4 | rest] == [4, 2, 1])
    assert(Enum.at(built, 997) == 3)

    assert([1, 2] ++ [3] == [1, 2, 3])
    assert(Enum.reverse([1, 2, 3]) == [3, 2, 1])
    assert(Enum.zip([1, 2, 3], ["a", "b"]) == [{1, "a"}, {2, "b"}])
    assert([[1, 2], [3]] == [[1, 2], [3]])
    assert([[1, 2], [3]] != [[1, 2], [4]])
    assert(Enum.map([1, 2, 3], &say/1) == [10, 20, 30])
    assert(Enum.filter([1, 2, 3], &keep/1) == [1, 3])
    empty = []
    assert([1 | empty] == [1])
    assert([2 | empty] == [2])

    me = self()
    first = spawn(fn -> worker() end)
    second = spawn(fn -> worker() end)
    shared = [0 | built]
    send(first, {me, shared, 111})
    send(second, {me, shared, 222})
    a = receive do
      list -> list
    end
    b = receive do
      list -> list
    end
    assert(hd(a) + hd(b) == 333)
    assert(Enum.at(a, 1) == 0 and Enum.at(b, 1) == 0)
    assert(length(a) == 1002 and length(b) == 1002)
    assert(hd(shared) == 0 and length(shared) == 1001)
    IO.puts("lists shared safely")
  end
end

ListSharing.main()
