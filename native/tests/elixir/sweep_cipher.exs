defmodule Cipher do
  def caesar(text, shift) do
    text
    |> String.to_charlist()
    |> Enum.map(fn
      c when c in ?a..?z -> rem(c - ?a + shift, 26) + ?a
      c when c in ?A..?Z -> rem(c - ?A + shift, 26) + ?A
      c -> c
    end)
    |> List.to_string()
  end
end

defmodule SweepCipher do
  def main do
    IO.puts(Cipher.caesar("Hello, World", 3))
    IO.puts(Cipher.caesar(Cipher.caesar("abc xyz", 5), 21))
  end
end

SweepCipher.main()
