require Logger

defmodule LoggerLevels do
  def main do
    Logger.configure(level: :none)
    Logger.notice("not shown")
    Logger.critical("shown")
    Logger.alert(fn -> "alert" end)
    Logger.emergency("down", reason: "test")
    IO.inspect(Logger.compare_levels(:notice, :warning))
    IO.inspect(Logger.compare_levels(:emergency, :alert))
    IO.puts(Logger.level())
    Logger.configure(level: :notice)
    IO.puts(Logger.level())
  end
end

LoggerLevels.main()
