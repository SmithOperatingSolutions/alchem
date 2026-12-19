defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def raised() do
    show(fn -> inspect(File.read!("/nonexistent/zz")) end)
    show(fn -> inspect(File.ls!("/nonexistent/zz")) end)
    show(fn -> inspect(File.write!("/nonexistent/zz/a", "x")) end)
    show(fn -> inspect(File.rm!("/nonexistent/zz")) end)
    show(fn -> inspect(File.mkdir!("/nonexistent/zz/a")) end)
    show(fn -> inspect(File.rmdir!("/nonexistent/zz")) end)
    show(fn -> inspect(File.touch!("/nonexistent/zz/a")) end)
    show(fn -> inspect(File.cd!("/nonexistent/zz")) end)
    show(fn -> inspect(File.read_link!("/nonexistent/zz")) end)
    show(fn -> inspect(File.chmod!("/nonexistent/zz", 0o644)) end)
    show(fn -> inspect(File.stat!("/nonexistent/zz")) end)
    show(fn -> inspect(File.cp!("/nonexistent/zz", "/nonexistent/yy")) end)
    show(fn -> inspect(File.rename!("/nonexistent/zz", "/nonexistent/yy")) end)
    show(fn -> inspect(File.ln_s!("/nonexistent/a", "/nonexistent/zz/b")) end)
    show(fn -> inspect(File.stream!("/nonexistent/zz") |> Enum.to_list()) end)
    show(fn -> inspect(System.fetch_env!("ALCHEM_NO_SUCH_VARIABLE")) end)
    :ok
  end

  def named1() do
    try do
      IO.inspect(File.read!("/nonexistent/zz"))
    rescue
      e in File.Error -> IO.puts("File.Error: " <> Exception.message(e))
    end
  end

  def named2() do
    try do
      IO.inspect(File.ls!("/nonexistent/zz"))
    rescue
      e in File.Error -> IO.puts("File.Error: " <> Exception.message(e))
    end
  end

  def named3() do
    try do
      IO.inspect(File.cp!("/nonexistent/zz", "/nonexistent/yy"))
    rescue
      e in File.CopyError -> IO.puts("File.CopyError: " <> Exception.message(e))
    end
  end

  def named4() do
    try do
      IO.inspect(File.rename!("/nonexistent/zz", "/nonexistent/yy"))
    rescue
      e in File.RenameError -> IO.puts("File.RenameError: " <> Exception.message(e))
    end
  end

  def named5() do
    try do
      IO.inspect(File.ln_s!("/nonexistent/a", "/nonexistent/zz/b"))
    rescue
      e in File.LinkError -> IO.puts("File.LinkError: " <> Exception.message(e))
    end
  end

  def named6() do
    try do
      IO.inspect(System.fetch_env!("ALCHEM_NO_SUCH_VARIABLE"))
    rescue
      e in System.EnvError -> IO.puts("System.EnvError: " <> Exception.message(e))
    end
  end

  def named7() do
    try do
      IO.inspect(Version.parse!("x"))
    rescue
      e in Version.InvalidVersionError -> IO.puts("Version.InvalidVersionError: " <> Exception.message(e))
    end
  end

  def others() do
    try do
      IO.inspect(File.read!("/nonexistent/zz"))
    rescue
      e in ArgumentError -> IO.puts("an argument: " <> Exception.message(e))
      e in [File.CopyError, File.Error] -> IO.puts("one of two: " <> Exception.message(e))
    end
    try do
      IO.inspect(File.read!("/nonexistent/zz"))
    rescue
      File.Error -> IO.puts("unnamed")
    end
    try do
      IO.puts(File.read!("/nonexistent/zz"))
    rescue
      e -> IO.puts(inspect(e.__struct__))
    end
  end

  def main() do
    raised()
    named1()
    named2()
    named3()
    named4()
    named5()
    named6()
    named7()
    others()
  end
end

Main.main()
