defmodule LibraryGaps do
  def main do
    IO.inspect(Enum.zip([]))
    IO.inspect(Enum.zip([[1, 2], [3, 4], [5, 6]]))
    try do
      JSON.encode!(%{{1, 2} => true})
    rescue
      e in Protocol.UndefinedError -> IO.puts(Exception.message(e))
    end
    File.rm_rf("gaps")
    File.mkdir_p!("gaps/src/inner")
    File.write!("gaps/src/inner/leaf.txt", "1")
    IO.inspect(File.cp_r("gaps/src", "gaps/copy"))
    File.write!("gaps/blocker", "file")
    IO.inspect(File.cp_r("gaps/src", "gaps/blocker"))
    IO.inspect(File.rm_rf("gaps/copy"))
    IO.inspect(File.rm_rf("gaps/src/."))
    IO.inspect(File.rm_rf("gaps/nothing"))
    File.rm_rf("gaps")
  end
end

LibraryGaps.main()
