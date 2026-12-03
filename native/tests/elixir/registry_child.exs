defmodule Main do
  def main() do
    children = [{Registry, keys: :unique, name: Sessions}]
    {:ok, sup} = Supervisor.start_link(children, strategy: :one_for_one)
    {:ok, _} = Registry.register(Sessions, "ada", "admin")
    IO.inspect(Enum.map(Registry.lookup(Sessions, "ada"), fn {_, role} -> role end))
    IO.inspect(Supervisor.count_children(sup)[:supervisors])
  end
end

Main.main()
