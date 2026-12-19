defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def bases() do
    show(fn -> inspect(Base.decode16!("zz"), pretty: true) end)

    show(fn -> inspect(Base.decode16!("a"), pretty: true) end)

    show(fn -> inspect(Base.decode16!("ab", case: :other), pretty: true) end)

    show(fn -> inspect(Base.decode16!("AB", case: :lower), pretty: true) end)

    show(fn -> inspect(Base.encode16("a", case: :other), pretty: true) end)

    show(fn -> inspect(Base.decode32!("zz"), pretty: true) end)

    show(fn -> inspect(Base.decode32!("mfrgg==="), pretty: true) end)

    show(fn -> inspect(Base.decode32!("MFRGG"), pretty: true) end)

    show(fn -> inspect(Base.encode32("a", case: :other), pretty: true) end)

    show(fn -> inspect(Base.hex_decode32!("zz"), pretty: true) end)

    show(fn -> inspect(Base.hex_decode32!("C5H66===", case: :other), pretty: true) end)

    show(fn -> inspect(Base.decode64!("@@@@"), pretty: true) end)

    show(fn -> inspect(Base.decode64!("YQ"), pretty: true) end)

    show(fn -> inspect(Base.decode64!("YQ==", ignore: :other), pretty: true) end)

    show(fn -> inspect(Base.decode64!("Y Q=="), pretty: true) end)

    show(fn -> inspect(Base.url_decode64!("@@@@"), pretty: true) end)

    show(fn -> inspect(Base.url_decode64!("+/=="), pretty: true) end)

    :ok
  end

  def uris() do
    show(fn -> inspect(URI.new!("http://[::1"), pretty: true) end)

    show(fn -> inspect(URI.new!("ht tp://x"), pretty: true) end)

    show(fn -> inspect(URI.new!("http://x y"), pretty: true) end)

    show(fn -> inspect(URI.new!("%zz"), pretty: true) end)

    show(fn -> inspect(URI.merge("a/b", "c"), pretty: true) end)

    show(fn -> inspect(URI.append_path(URI.parse("http://h"), "p"), pretty: true) end)

    show(fn -> inspect(URI.append_path(URI.parse("http://h"), "//p"), pretty: true) end)

    :ok
  end

  def versions() do
    show(fn -> inspect(Version.parse!("x"), pretty: true) end)

    show(fn -> inspect(Version.parse!("1.2"), pretty: true) end)

    show(fn -> inspect(Version.parse!("01.2.3"), pretty: true) end)

    show(fn -> inspect(Version.compare("x", "1.0.0"), pretty: true) end)

    show(fn -> inspect(Version.compare("1.0.0", "x"), pretty: true) end)

    show(fn -> inspect(Version.match?("1.0.0", "x"), pretty: true) end)

    show(fn -> inspect(Version.match?("x", "> 1.0.0"), pretty: true) end)

    show(fn -> inspect(Version.parse_requirement!("x"), pretty: true) end)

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

    show(fn -> inspect(Regex.compile!("a+", "i"), pretty: true) end)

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
