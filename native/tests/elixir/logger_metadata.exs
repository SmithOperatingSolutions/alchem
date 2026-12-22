defmodule Main do
  # The metadata of a process is a map: a key given again takes its new
  # value.
  def main do
    IO.inspect(Logger.metadata())
    Logger.metadata(user: "ada")
    Logger.metadata(request: "r1")
    IO.inspect(Enum.sort(Logger.metadata()))
    Logger.metadata(user: "bob", zone: "z", area: "a")
    IO.inspect(Enum.sort(Logger.metadata()))
    IO.inspect(Logger.metadata()[:user])

    t =
      Task.async(fn ->
        Logger.metadata(user: "eve")
        Logger.metadata()[:user]
      end)

    IO.inspect(Task.await(t))
    IO.inspect(length(Logger.metadata()))
  end
end

Main.main()
