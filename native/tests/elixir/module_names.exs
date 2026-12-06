defmodule Shop do
  defmodule Item do
    defstruct name: "", price: 0
    def label(%Item{name: n, price: p}), do: "#{n} $#{p}"
  end
  defmodule Cart do
    def total(items), do: items |> Enum.map(& &1.price) |> Enum.sum()
    def labels(items), do: Enum.map(items, &Item.label/1)
  end
  def demo do
    items = [%Item{name: "pen", price: 3}, %Item{name: "ink", price: 5}]
    IO.inspect(Cart.labels(items))
    IO.inspect(Cart.total(items))
    IO.inspect(hd(items))
    IO.inspect(Item)
    IO.inspect(__MODULE__)
  end
end
defmodule MyApp.Store do
  use GenServer
  def start_link(_), do: GenServer.start_link(__MODULE__, 0, name: __MODULE__)
  def init(n), do: {:ok, n}
  def handle_call(:get, _from, n), do: {:reply, n, n}
  def handle_cast(:inc, n), do: {:noreply, n + 1}
end
defmodule A.B.C do
  def f(x) when x > 0, do: :pos
end
defmodule ModuleNames do
  alias MyApp.Store
  alias A.B.C, as: Deep
  def main do
    Shop.demo()
    {:ok, _} = Store.start_link([])
    GenServer.cast(Store, :inc)
    IO.inspect(GenServer.call(Store, :get))
    IO.inspect(Store)
    IO.inspect(Deep.f(1))
    try do
      Deep.f(-1)
    rescue
      e in FunctionClauseError -> IO.puts(Exception.message(e))
    end
  end
end

ModuleNames.main()
