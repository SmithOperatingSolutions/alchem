defmodule Main do
  # What each file function gives where it cannot do its work, and what the
  # functions that raise say.
  def part_1 do
    File.mkdir_p!("full/sub")
    File.mkdir!("dir")
    File.write!("file", "abc")
    File.write!("full/a", "x")
    File.mkdir!("one")
    File.write!("one/a", "x")
    File.ln_s!("file", "link")
    File.ln_s!("nowhere", "broken")
    File.ln_s!("loop", "loop")
    IO.inspect(:made)
    IO.inspect(File.read("no"))
    IO.inspect(File.read("no/x"))
    IO.inspect(File.read("file/x"))
    IO.inspect(File.read("file/"))
    IO.inspect(File.read("dir"))
    IO.inspect(File.read("full"))
    IO.inspect(File.read(""))
    IO.inspect(File.read("broken"))
    IO.inspect(File.read("loop/x"))
    IO.inspect(File.read("dir/"))
    IO.inspect(File.write("no/x", "z"))
    IO.inspect(File.write("file/x", "z"))
    IO.inspect(File.write("file/", "z"))
    IO.inspect(File.write("dir", "z"))
    IO.inspect(File.write("full", "z"))
    IO.inspect(File.write("", "z"))
    IO.inspect(File.write("loop/x", "z"))
    IO.inspect(File.write("dir/", "z"))
    IO.inspect(File.rm("no"))
    IO.inspect(File.rm("no/x"))
    IO.inspect(File.rm("file/x"))
    IO.inspect(File.rm("file/"))
    IO.inspect(File.rm("dir"))
    IO.inspect(File.rm("full"))
  end

  def part_2 do
    IO.inspect(File.rm(""))
    IO.inspect(File.rm("loop/x"))
    IO.inspect(File.rm("dir/"))
    IO.inspect(File.rmdir("no"))
    IO.inspect(File.rmdir("no/x"))
    IO.inspect(File.rmdir("file"))
    IO.inspect(File.rmdir("file/x"))
    IO.inspect(File.rmdir("file/"))
    IO.inspect(File.rmdir("full"))
    IO.inspect(File.rmdir("full/a"))
    IO.inspect(File.rmdir(""))
    IO.inspect(File.rmdir("link"))
    IO.inspect(File.rmdir("broken"))
    IO.inspect(File.rmdir("loop/x"))
    IO.inspect(File.rm_rf("no"))
    IO.inspect(File.rm_rf("no/x"))
    IO.inspect(File.rm_rf("file/x"))
    IO.inspect(File.rm_rf("file/"))
    IO.inspect(File.rm_rf(""))
    IO.inspect(File.rm_rf("loop/x"))
    IO.inspect(File.mkdir("no/x"))
    IO.inspect(File.mkdir("file"))
    IO.inspect(File.mkdir("file/x"))
    IO.inspect(File.mkdir("file/"))
    IO.inspect(File.mkdir("dir"))
  end

  def part_3 do
    IO.inspect(File.mkdir("full"))
    IO.inspect(File.mkdir("full/a"))
    IO.inspect(File.mkdir(""))
    IO.inspect(File.mkdir("link"))
    IO.inspect(File.mkdir("broken"))
    IO.inspect(File.mkdir("loop/x"))
    IO.inspect(File.mkdir("dir/"))
    IO.inspect(File.mkdir_p("file"))
    IO.inspect(File.mkdir_p("file/x"))
    IO.inspect(File.mkdir_p("file/"))
    IO.inspect(File.mkdir_p("full/a"))
    IO.inspect(File.mkdir_p(""))
    IO.inspect(File.mkdir_p("link"))
    IO.inspect(File.mkdir_p("broken"))
    IO.inspect(File.mkdir_p("loop/x"))
    IO.inspect(File.touch("no/x"))
    IO.inspect(File.touch("file/x"))
    IO.inspect(File.touch("file/"))
    IO.inspect(File.touch(""))
    IO.inspect(File.touch("loop/x"))

    IO.inspect(
      case File.ls("no") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.ls("no/x") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.ls("file") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.ls("file/x") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.ls("file/") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )
  end

  def part_4 do
    IO.inspect(
      case File.ls("full/a") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.ls("") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.ls("link") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.ls("broken") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.ls("loop/x") do
        {:ok, l} -> inspect(Enum.sort(l))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.stat("no") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.stat("no/x") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.stat("file/x") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.stat("file/") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.stat("") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.stat("broken") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.stat("loop/x") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.lstat("no") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.lstat("no/x") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.lstat("file/x") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.lstat("file/") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.lstat("") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(
      case File.lstat("loop/x") do
        {:ok, s} -> inspect({s.type, if(s.type == :directory, do: 0, else: s.size)})
        other -> inspect(other)
      end
    )

    IO.inspect(File.read_link("no"))
    IO.inspect(File.read_link("no/x"))
    IO.inspect(File.read_link("file"))
    IO.inspect(File.read_link("file/x"))
    IO.inspect(File.read_link("file/"))
    IO.inspect(File.read_link("dir"))
    IO.inspect(File.read_link("full"))
  end

  def part_5 do
    IO.inspect(File.read_link("full/a"))
    IO.inspect(File.read_link(""))
    IO.inspect(File.read_link("loop/x"))
    IO.inspect(File.read_link("dir/"))
    IO.inspect(File.chmod("no", 0o644))
    IO.inspect(File.chmod("no/x", 0o644))
    IO.inspect(File.chmod("file/x", 0o644))
    IO.inspect(File.chmod("file/", 0o644))
    IO.inspect(File.chmod("", 0o644))
    IO.inspect(File.chmod("broken", 0o644))
    IO.inspect(File.chmod("loop/x", 0o644))

    IO.inspect(
      case File.open("no", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.open("no/x", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.open("file/x", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.open("file/", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.open("dir", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.open("full", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.open("", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.open("broken", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.open("loop/x", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(
      case File.open("dir/", [:read]) do
        {:ok, d} -> inspect(File.close(d))
        {:error, r} -> inspect(r)
      end
    )

    IO.inspect(File.cp("no", "new"))
    IO.inspect(File.cp("no/x", "new"))
    IO.inspect(File.cp("file/x", "new"))
    IO.inspect(File.cp("file/", "new"))
  end

  def part_6 do
    IO.inspect(File.cp("dir", "new"))
    IO.inspect(File.cp("full", "new"))
    IO.inspect(File.cp("", "new"))
    IO.inspect(File.cp("broken", "new"))
    IO.inspect(File.cp("loop/x", "new"))
    IO.inspect(File.cp("dir/", "new"))
    IO.inspect(File.cp_r("no", "new"))
    IO.inspect(File.cp_r("no/x", "new"))
    IO.inspect(File.cp_r("file/x", "new"))
    IO.inspect(File.cp_r("file/", "new"))
    IO.inspect(File.cp_r("", "new"))
    IO.inspect(File.cp_r("loop/x", "new"))
    IO.inspect(File.rename("no", "new"))
    IO.inspect(File.rename("no/x", "new"))
    IO.inspect(File.rename("file/x", "new"))
    IO.inspect(File.rename("file/", "new"))
    IO.inspect(File.rename("", "new"))
    IO.inspect(File.rename("loop/x", "new"))
    IO.inspect(File.ln("no", "new"))
    IO.inspect(File.ln("no/x", "new"))
    IO.inspect(File.ln("file/x", "new"))
    IO.inspect(File.ln("file/", "new"))
    IO.inspect(File.ln("dir", "new"))
    IO.inspect(File.ln("full", "new"))
    IO.inspect(File.ln("", "new"))
  end

  def part_7 do
    IO.inspect(File.ln("loop/x", "new"))
    IO.inspect(File.ln("dir/", "new"))
    IO.inspect(File.ln_s("", "new"))
    IO.inspect(File.write("no/x", "z", [:append]))
    IO.inspect(File.write("file/x", "z", [:append]))
    IO.inspect(File.write("file/", "z", [:append]))
    IO.inspect(File.write("dir", "z", [:append]))
    IO.inspect(File.write("full", "z", [:append]))
    IO.inspect(File.write("", "z", [:append]))
    IO.inspect(File.write("loop/x", "z", [:append]))
    IO.inspect(File.write("dir/", "z", [:append]))
    IO.inspect(File.cp("file", "full"))
    IO.inspect(File.cp("full", "new"))
    IO.inspect(File.cp("file", "no/x"))
    IO.inspect(File.cp("file", "file/x"))
    IO.inspect(File.cp_r("file", "no/x"))
    IO.inspect(File.cp_r("one", "file"))
    IO.inspect(File.rename("file", "full"))
    IO.inspect(File.rename("dir", "full"))
    IO.inspect(File.rename("dir", "file"))
    IO.inspect(File.rename("file", "no/x"))
    IO.inspect(File.rename("file", "file/x"))
    IO.inspect(File.ln("file", "link"))
    IO.inspect(File.ln("file", "dir"))
    IO.inspect(File.ln_s("file", "dir"))
  end

  def part_8 do
    IO.inspect(File.ln_s("x", "file"))
    IO.inspect(File.ln_s("x", "no/y"))
    IO.inspect(File.ln("file", "no/x"))
    IO.inspect(File.cp("no", "no2"))

    try do
      IO.inspect(File.read!("no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.read!("file/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.read!("full"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.read!(""))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rm!("no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rm!("file/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rm!("full"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rm!(""))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rmdir!("no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rmdir!("file/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rmdir!("file"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rmdir!("full"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rmdir!(""))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.mkdir!("no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.mkdir!("file/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.mkdir!("file"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.mkdir!("full"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.mkdir!(""))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.mkdir_p!("file/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.mkdir_p!("file"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.mkdir_p!(""))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end

  def part_9 do
    try do
      IO.inspect(File.touch!("no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.touch!("file/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.touch!(""))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(Enum.sort(File.ls!("no/x")))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(Enum.sort(File.ls!("file/x")))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(Enum.sort(File.ls!("file")))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(Enum.sort(File.ls!("")))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.stat!("no/x").type)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.stat!("file/x").type)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.stat!("").type)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.lstat!("no/x").type)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.lstat!("file/x").type)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.lstat!("").type)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.read_link!("no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.read_link!("file/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.read_link!("file"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.read_link!("full"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.read_link!(""))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cp!("file", "full"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cp!("full", "new"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cp!("file", "no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cp!("file", "file/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cp_r!("file", "no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cp_r!("one", "file"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rename!("file", "full"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end

  def part_10 do
    try do
      IO.inspect(File.rename!("dir", "full"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rename!("dir", "file"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rename!("file", "no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.rename!("file", "file/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.ln!("file", "link"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.ln!("file", "dir"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.ln_s!("file", "dir"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.ln_s!("x", "file"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.ln_s!("x", "no/y"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.ln!("file", "no/x"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cp!("no", "no2"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.write!("no/x", "z"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.write!("full", "z"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.write!("", "z"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.write!("file/x", "z"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.chmod!("no", 0o644))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.stream!("no") |> Enum.to_list())
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.stream!("full") |> Enum.to_list())
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.open!("no", [:read]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cd!("no"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cd("no"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cd("file"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(File.read("a\0b"))

    try do
      IO.inspect(File.read!("a\0b"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(File.mkdir("a\0b"))
  end

  def part_11 do
    IO.inspect(File.rename("a\0b", "x"))

    try do
      IO.inspect(File.rm_rf("a\0b"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(File.cp_r("x", "a\0b"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    File.write!("times", "abc")

    File.write_stat!("times", %{
      File.stat!("times")
      | atime: {{2001, 1, 1}, {0, 0, 0}},
        mtime: {{2002, 1, 1}, {0, 0, 0}}
    })

    IO.inspect({File.stat!("times").atime, File.stat!("times").mtime})
    File.cp_r!("one", "copied")
    IO.inspect(Enum.sort(File.ls!("copied")))
    IO.inspect(File.cp_r("one", "one/inner"))
    IO.inspect(File.cp_r("one", "none/deep"))
    IO.inspect(File.exists?("none"))
  end

  # (In a directory of its own, made anew.)
  def main do
    File.rm_rf!("file_failures_work")
    File.mkdir!("file_failures_work")
    File.cd!("file_failures_work")
    part_1()
    part_2()
    part_3()
    part_4()
    part_5()
    part_6()
    part_7()
    part_8()
    part_9()
    part_10()
    part_11()
    File.cd!("..")
    File.rm_rf!("file_failures_work")
  end
end

Main.main()
