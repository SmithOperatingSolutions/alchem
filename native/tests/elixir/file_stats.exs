defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def made() do
    File.write!("stat.txt", "12345")
    File.mkdir!("stat_dir")
    show(fn -> inspect(File.stat!("stat.txt").size) end)
    show(fn -> inspect(File.stat!("stat.txt").type) end)
    show(fn -> inspect(File.stat!("stat_dir").type) end)
    show(fn -> inspect(File.lstat!("stat.txt").type) end)
    show(fn -> inspect(File.stat!("stat.txt").access) end)
    show(fn -> inspect(File.stat!("stat.txt").links) end)
    show(fn ->
      {:ok, s} = File.stat("stat.txt")
      inspect({s.size, s.type, s.minor_device})
    end)
    show(fn ->
      {:ok, s} = File.lstat("stat_dir")
      inspect(s.type)
    end)
    show(fn ->
      %File.Stat{type: t, size: n} = File.stat!("stat.txt")
      inspect({t, n})
    end)
  end

  def times() do
    show(fn ->
      {{y, _, _}, {h, _, _}} = File.stat!("stat.txt").mtime
      inspect({y > 2020, h < 24})
    end)
    show(fn -> inspect(tuple_size(File.stat!("stat.txt").atime)) end)
    show(fn -> inspect(File.stat!("stat.txt").ctime > {{2020, 1, 1}, {0, 0, 0}}) end)
    show(fn -> inspect(tuple_size(File.stat!("stat.txt", time: :universal).mtime)) end)
    show(fn -> inspect(tuple_size(File.stat!("stat.txt", time: :local).mtime)) end)
    show(fn -> inspect(tuple_size(File.lstat!("stat.txt", time: :local).mtime)) end)
    show(fn -> inspect(File.stat!("stat.txt").mtime == File.stat!("stat.txt", time: :universal).mtime) end)
    show(fn -> inspect(NaiveDateTime.from_erl!(File.stat!("stat.txt").mtime).year > 2020) end)
    show(fn ->
      s = File.stat!("stat.txt")
      File.write_stat!("stat.txt", %{s | mtime: {{2020, 1, 2}, {3, 4, 5}}})
      inspect(File.stat!("stat.txt").mtime)
    end)
  end

  def missing() do
    show(fn -> inspect(File.stat("stat_none")) end)
    show(fn -> inspect(File.lstat("stat_none")) end)
    show(fn -> inspect(File.stat("stat_none", time: :local)) end)
    show(fn -> inspect(File.stat!("stat_none")) end)
    show(fn -> inspect(File.lstat!("stat_none")) end)
    show(fn -> inspect(File.stat!("stat_none", time: :local)) end)
    show(fn -> inspect(File.stat("stat.txt/under")) end)
  end

  def main() do
    made()
    times()
    missing()
    File.rm!("stat.txt")
    File.rmdir!("stat_dir")
  end
end

Main.main()
