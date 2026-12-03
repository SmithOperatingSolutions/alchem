defmodule Denied do
  defexception message: "denied", user: ""
end

defmodule ExceptionMessages do
  def check(user) do
    if user == "root", do: "ok", else: raise(Denied, "no entry for #{user}")
  end

  def main do
    IO.puts check("root")
    try do
      check("ann")
    rescue
      e in Denied -> IO.puts(Exception.message(e))
    end
    try do
      raise Denied
    rescue
      e in Denied -> IO.puts(Exception.message(e))
    end
    try do
      raise "plain"
    rescue
      e -> IO.puts(Exception.message(e))
    end
    IO.puts Exception.message(%Denied{message: "built"})
  end
end
ExceptionMessages.main()
