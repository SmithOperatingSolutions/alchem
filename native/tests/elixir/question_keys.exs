defmodule Pager do
  def page(items, page, size) do
    total = length(items)
    pages = div(total + size - 1, size)
    %{items: items |> Enum.drop((page - 1) * size) |> Enum.take(size), page: page, pages: pages, more?: page < pages}
  end
end

defmodule QuestionKeys do
  def main do
    p = Pager.page(Enum.to_list(1..10), 2, 3)
    IO.inspect(p.items)
    IO.inspect(p.pages)
    IO.inspect(p.more?)
    IO.inspect(Pager.page([], 1, 5).pages)
    k = %{done?: false}
    IO.inspect(k.done?)
    IO.inspect(Map.get(k, :done?))
    g = fn x -> x * 2 end
    IO.inspect(Enum.map([1, 2], g))
    add = fn x, acc -> x + acc end
    IO.inspect(Enum.reduce([1, 2, 3], 0, add))
    f = fn 0 -> :zero; n when n > 0 -> :pos; _ -> :neg end
    IO.inspect(Enum.map([0, 3, -1], f))
  end
end

QuestionKeys.main()
