defmodule Main do
  def bases() do
    try do
      IO.inspect(Base.decode16!("zz"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode16!("a"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode16!("ab", case: :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode16!("AB", case: :lower))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.encode16("a", case: :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode32!("zz"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode32!("mfrgg==="))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode32!("MFRGG"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.encode32("a", case: :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.hex_decode32!("zz"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.hex_decode32!("C5H66===", case: :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode64!("@@@@"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode64!("YQ"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode64!("YQ==", ignore: :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.decode64!("Y Q=="))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.url_decode64!("@@@@"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Base.url_decode64!("+/=="))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def uris() do
    try do
      IO.inspect(URI.new!("http://[::1"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.new!("ht tp://x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.new!("http://x y"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.new!("%zz"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.merge("a/b", "c"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.append_path(URI.parse("http://h"), "p"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(URI.append_path(URI.parse("http://h"), "//p"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def versions() do
    try do
      IO.inspect(Version.parse!("x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse!("1.2"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse!("01.2.3"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.compare("x", "1.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.compare("1.0.0", "x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.match?("1.0.0", "x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.match?("x", "> 1.0.0"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Version.parse_requirement!("x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def patterns() do
    try do
      IO.inspect(Regex.compile!("("))
    rescue
      e -> IO.inspect(e.__struct__)
    end

    try do
      IO.inspect(Regex.compile!("["))
    rescue
      e -> IO.inspect(e.__struct__)
    end

    try do
      IO.inspect(Regex.compile!("a{2,1}"))
    rescue
      e -> IO.inspect(e.__struct__)
    end

    try do
      IO.inspect(Regex.compile!("*"))
    rescue
      e -> IO.inspect(e.__struct__)
    end

    try do
      IO.inspect(Regex.compile!("a", "q"))
    rescue
      e -> IO.inspect(e.__struct__)
    end

    try do
      IO.inspect(Regex.compile!("a)"))
    rescue
      e -> IO.inspect(e.__struct__)
    end

    try do
      IO.inspect(Regex.compile!("a+", "i"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def main() do
    bases()
    uris()
    versions()
    patterns()
  end
end

Main.main()
