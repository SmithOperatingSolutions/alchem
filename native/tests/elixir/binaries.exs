defmodule Binaries do
  @type packet :: {:data, String.t(), String.t()} | {:code, integer} | :unknown
  @type route :: {:get, String.t()} | {:post, String.t()} | :other

  def parse(<<1, len::16, payload::binary-size(len), rest::binary>>) do
    {:data, payload, rest}
  end

  def parse(<<2, code::8-signed>>) do
    {:code, code}
  end

  def parse(_) do
    :unknown
  end

  def route("GET " <> path) do
    {:get, path}
  end

  def route("POST " <> path) do
    {:post, path}
  end

  def route(_) do
    :other
  end

  def main do
    IO.inspect(parse(<<1, 0, 3, "abcdef">>))
    IO.inspect(parse(<<2, 255>>))
    IO.inspect(parse("zzz"))
    IO.inspect(route("GET /index"))
    IO.inspect(route("POST /form"))
    IO.inspect(route("PUT /x"))
    <<a::4, b::4, c>> = <<0x12, 0x34>>
    IO.inspect({a, b, c})
    case "héllo" do
      <<ch::utf8, _rest::binary>> when ch > 255 -> IO.puts("wide")
      <<ch::utf8, rest::binary>> -> IO.inspect({ch, rest})
      _ -> IO.puts("other")
    end
    IO.inspect(<<258::16-little, 1.5::float-32, "x", 233::utf8>>)
    n = 2
    <<head::binary-size(^n), tail::binary>> = "abcd"
    IO.inspect({head, tail})
    <<x::float, y::32-little-signed>> = <<1.25::float, -7::32-little-signed>>
    IO.inspect({x, y})
  end
end

Binaries.main()
