# Kernel's and the registries' functions no other program of
# tests/elixir called, held to what Elixir prints.
defmodule Main do
  def main() do
    IO.inspect([is_bitstring("abc"), is_bitstring(<<1, 2>>), is_bitstring(1)])
    IO.inspect(Registry.child_spec(keys: :unique, name: Reg).id)
    IO.inspect(Task.Supervisor.child_spec(name: Tasks).id)
    {:ok, _} = Registry.start_link(keys: :unique, name: Reg)
    {:ok, _} = Registry.register(Reg, "a", 1)
    Registry.put_meta(Reg, :size, 3)
    IO.inspect(Registry.meta(Reg, :size))
    Registry.delete_meta(Reg, :size)
    IO.inspect(Registry.meta(Reg, :size))
  end
end

Main.main()
