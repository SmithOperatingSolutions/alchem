defmodule Item do
  defstruct name: "", count: 0
end

defmodule Shelf do
  def stocked(name), do: %Item{name: name, count: 1}
end

defmodule StructReach do
  def more(item), do: %Item{item | count: item.count + 1}

  def main do
    item = more(Shelf.stocked("pen"))
    IO.inspect(item)
    %Item{count: count} = item
    IO.puts count
  end
end

StructReach.main()
