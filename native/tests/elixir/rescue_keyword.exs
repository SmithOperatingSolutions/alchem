defmodule Main do
  def main() do
    try do
      IO.inspect(Keyword.fetch!([a: 2], :b))
    rescue
      e in KeyError -> IO.inspect({e.key, e.term})
    end
  end
end

Main.main()
