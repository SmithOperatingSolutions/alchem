defmodule Main do
  def enabled(default) do
    if default do
      true
    else
      Keyword.fetch!([], :ok)
    end
  end

  def main do
    try do
      found = enabled(false)
      IO.inspect(found)
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      IO.inspect(Enum.fetch!([Version.parse!("1.2.3")], 2))
    rescue
      e -> IO.puts(Exception.message(e))
    end
  end
end

Main.main()
