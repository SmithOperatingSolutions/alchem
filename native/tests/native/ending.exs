# A program's end ends its process at once, whatever other thread still
# runs: a dirty call another process waits for, or a thread of the
# library's own (spec/alchem-native.md, "Dirty calls"). Run as
#   ending KIND WAY
# it starts a thread of KIND that goes on for a minute, says WAY and ends
# that way; tests/native/ending.ways has the status of each, which is
# Elixir's, and what runs it holds it to a few seconds.
defmodule Ending do
  use NIF, linux: "./dirty.so", macos: "./dirty.so", windows: "./dirty.dll"

  @dirty true
  @native "dirty_slow"
  @spec slow(integer, integer) :: integer
  def slow(_ms, _v), do: NIF.error(:nif_not_loaded)

  @native "dirty_lingers"
  @spec lingers(integer) :: integer
  def lingers(_ms), do: NIF.error(:nif_not_loaded)
end

defmodule Main do
  def started("dirty") do
    spawn(fn -> Ending.slow(60000, 1) end)
    Process.sleep(100)
    :ok
  end

  def started("library") do
    1 = Ending.lingers(60000)
    Process.sleep(20)
    :ok
  end

  def started(_), do: :ok

  # Each gives :ok where it goes on, which those that end the program
  # never do.
  def ends("raises") do
    raise "boom"
    :ok
  end

  def ends("throws") do
    throw(:ball)
    :ok
  end

  def ends("halts_0") do
    System.halt(0)
    :ok
  end

  def ends("halts_3") do
    System.halt(3)
    :ok
  end

  def ends("stops_2") do
    System.stop(2)
    :ok
  end

  def ends("exits") do
    exit(:gone)
    :ok
  end

  def ends("exits_normal") do
    exit(:normal)
    :ok
  end

  def ends("linked") do
    spawn_link(fn -> raise "down" end)
    Process.sleep(30000)
    :ok
  end

  def ends("killed") do
    Process.exit(self(), :kill)
    Process.sleep(30000)
    :ok
  end

  # Another process halts the program while the main one waits in a dirty
  # call of its own.
  def ends("halted_elsewhere") do
    spawn(fn ->
      Process.sleep(50)
      System.halt(4)
    end)

    Ending.slow(60000, 2)
    :ok
  end

  def ends(_), do: :ok

  def main do
    [kind, way] = System.argv()
    started(kind)
    IO.puts(way)
    ends(way)
  end
end
