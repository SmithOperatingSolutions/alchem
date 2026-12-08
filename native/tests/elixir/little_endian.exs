defmodule LittleEndian do
  def main() do
    <<a::little-64>> = <<200, 0, 0, 0, 0, 0, 0, 0>>
    IO.inspect(a)
    <<b::little-signed-64>> = <<200, 0, 0, 0, 0, 0, 0, 0>>
    IO.inspect(b)
    <<c::little-signed-64>> = <<0xD4, 0xFE, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF>>
    IO.inspect(c)
    <<d::little-64, rest::binary>> = <<0x90, 0xEE, 0xFE, 0, 0, 0, 0, 0x70, 7>>
    IO.inspect({d, rest})
    <<e::little-signed-32, f::little-16, g::little-signed-16>> = <<0x90, 0xEE, 0xFE, 0xFF, 0xC8, 0x80, 0xD4, 0xFE>>
    IO.inspect({e, f, g})
    <<h::little-64>> = <<255, 255, 255, 255, 255, 255, 255, 127>>
    IO.inspect(h)
    IO.inspect(<<-300::little-signed-64>>)
    IO.inspect(<<200::little-64, 60000::little-16>>)
  end
end

LittleEndian.main()
