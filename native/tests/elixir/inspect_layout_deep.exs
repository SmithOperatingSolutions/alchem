defmodule InspectLayoutDeep do
  # Where inspect breaks a value into lines: commas and brackets inside a
  # string or a regular expression are no place to, and a container with
  # nothing in it is a word.
  def main() do
    words = ["with, comma", "br[ack{et", "x: y", "a => b", "q\"uote", "end\\", ""]
    names = [{:"c,d", 1}, {:+, 22}, {:<>, 333}, {:"a b", 4444}, {:é, 55555}, {:x?, 666}, {:%{}, 7}]
    none = Enum.filter([1], fn x -> x > 3 end)
    set = MapSet.new(none)
    map = Map.new(Enum.map(none, fn x -> {x, x} end))
    empties = {[none, none, none], [map, map], {set, none}, [set, set], [{none, 1}]}
    regexes = {~r/a: b, [c]/, [~r/x, (y)/, ~r/\/, z/], %{"k, l" => ~r/[,]/}}
    nested = %{list: [names, names], at: {~D[2024-01-02], 1.5}, uri: URI.parse("http://host/a,b?c=[d]")}
    keyed = {[a: [b: [c: Enum.to_list(1..30)]]], [d: words]}

    for w <- [1, 7, 13, 20, 33, 50, 80, 200] do
      IO.puts("-- #{w}")
      IO.inspect(words, width: w)
      IO.inspect(names, width: w)
      IO.inspect(empties, width: w)
      IO.inspect(regexes, width: w)
      IO.inspect({nested, names}, width: w)
      IO.puts(inspect(keyed, pretty: true, width: w))
      IO.inspect(MapSet.new(1..9), width: w)
    end
  end
end

InspectLayoutDeep.main()
