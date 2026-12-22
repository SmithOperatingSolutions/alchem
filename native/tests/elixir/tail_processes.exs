defmodule TailProcesses do
  # A function's call to itself behind a logical operator.
  def all?([]), do: true
  def all?([h | t]), do: h > 0 and all?(t)
  def any?(n), do: n == 0 or any?(n - 1)
  def both?(n), do: n >= 0 && (n == 0 || both?(n - 1))

  # Without parameters: a server that keeps nothing.
  def echo() do
    receive do
      {:add, from, n} ->
        send(from, {:sum, n + 1})
        echo()

      :stop ->
        :stopped
    end
  end

  # With what it keeps, and an end in IO.puts, whose value nothing reads.
  def counter(n) do
    receive do
      {:get, from} ->
        send(from, {:n, n})
        counter(n + 1)

      :halt ->
        IO.puts("counted to #{n}")
    end
  end

  def ask(_pid, 0, acc), do: acc

  def ask(pid, n, acc) do
    send(pid, {:add, self(), n})

    receive do
      {:sum, s} -> ask(pid, n - 1, acc + s)
    end
  end

  def count(_pid, 0), do: :ok

  def count(pid, n) do
    send(pid, {:get, self()})

    receive do
      {:n, _} -> count(pid, n - 1)
    end
  end

  # A process that is in one of three states, each a function.
  def idle(n, to) do
    receive do
      :go ->
        send(to, :gone)
        busy(n + 1, to)

      :stop ->
        send(to, {:n, n})
    end
  end

  def busy(n, to) do
    receive do
      :rest ->
        send(to, :rested)
        if rem(n, 3) == 0, do: resting(n, to), else: idle(n, to)
    end
  end

  def resting(n, to) do
    m = n + 1

    if m > 0 do
      idle(n, to)
    end
  end

  def drive(pid, n) do
    if n == 0 do
      send(pid, :stop)
    else
      send(pid, :go)
      receive do
        :gone -> :ok
      end
      send(pid, :rest)
      receive do
        :rested -> :ok
      end
      drive(pid, n - 1)
    end
  end

  # Functions that end in IO.puts, and one that may end in nothing, whose
  # values nothing reads.
  def said(n) do
    if n == 0 do IO.puts("said") else told(n - 1) end
  end

  def told(n) do
    case rem(n, 3) do
      0 -> if n == 0, do: IO.puts("told"), else: maybe(n - 1)
      1 -> said(n - 1)
      _ -> maybe(n - 1)
    end
  end

  def maybe(n) do
    if n > 0 do
      said(n - 1)
    end
  end

  # Values of different types that nothing reads.
  def mixed(n) do
    if n == 0 do {:x, 5} else blended(n - 1) end
  end

  def blended(n) do
    if n == 0 do "end" else mixed(n - 1) end
  end

  # A failure deep in a cycle is raised from where it stands.
  def falls(n) do
    if n == 0 do raise("fell") else fell(n - 1) end
  end

  def fell(n) do
    if n < 0 do 0 else falls(n) end
  end

  def caught(n) do
    try do
      falls(n)
    rescue
      e -> Exception.message(e)
    end
  end

  # Functions that end in calls of each other in turn give what any of them
  # gives: here a value or nil.
  def a(0), do: nil
  def a(n), do: b(n - 1)
  def b(0), do: 5
  def b(n), do: c(n - 1)

  def c(n) do
    if n > 0 do a(n - 1) end
  end

  def texts(n) do
    if n > 0 do others(n - 1) end
  end

  def others(n) do
    if n > 0 do texts(n - 1) else "x" end
  end

  # Or nil alone, or nil and another atom.
  def none(0), do: nil
  def none(n), do: neither(n - 1)
  def neither(0), do: nil
  def neither(n), do: none(n - 1)
  def one(0), do: nil
  def one(n), do: other(n - 1)
  def other(0), do: :x
  def other(n), do: one(n - 1)

  # What a client gives is what its receive gives, whose message is sent by
  # a process that is started with a function of no parameters.
  def client(0, _pid), do: :done

  def client(n, pid) do
    send(pid, {:ping, self()})
    got(n, pid)
  end

  def got(n, pid) do
    receive do
      :pong -> client(n - 1, pid)
    end
  end

  def serve() do
    receive do
      {:ping, from} ->
        send(from, :pong)
        serve()
    end
  end

  def asked(pid) do
    send(pid, {:sum, self(), 20})

    receive do
      {:total, n} -> n + 1
    end
  end

  def adds(k) do
    receive do
      {:sum, from, n} ->
        send(from, {:total, n + k})
        adds(k)
    end
  end

  def greeted(pid) do
    send(pid, {:ping, self()})

    receive do
      :pong -> :told
    end
  end

  def main() do
    IO.inspect({all?(Enum.to_list(1..120_000)), all?([1, 0]), any?(120_000), both?(120_000), both?(-1)})
    pid = spawn(fn -> echo() end)
    IO.inspect(ask(pid, 101_000, 0))
    send(pid, :stop)
    counting = spawn(fn -> counter(0) end)
    ref = Process.monitor(counting)
    count(counting, 101_000)
    send(counting, :halt)

    receive do
      {:DOWN, ^ref, :process, _, _} -> IO.puts("down")
    end
    me = self()
    pid = spawn(fn -> idle(0, me) end)
    drive(pid, 40_000)

    receive do
      {:n, n} -> IO.inspect(n)
    end

    said(120_000)
    said(120_001)
    told(120_001)
    maybe(120_001)
    mixed(120_000)
    IO.puts(caught(120_000))
    IO.inspect(Enum.map([120_000, 120_001, 120_002], fn n -> a(n) end))
    IO.inspect({texts(120_000), texts(120_001), others(3), others(4)})
    IO.inspect({none(120_000), neither(120_001), one(120_000), one(120_001), other(120_000)})
    pid = spawn(fn -> serve() end)
    IO.inspect(client(101_000, pid))
    IO.inspect(greeted(pid))
    adding = spawn(fn -> adds(21) end)
    IO.inspect(asked(adding))
  end
end

TailProcesses.main()
