defmodule JsonDates do
  def main do
    IO.puts(JSON.encode!(%{d: ~D[2024-01-02]}))
    IO.puts(JSON.encode!(~D[-0005-03-01]))
    IO.puts(JSON.encode!(~T[10:11:12]))
    IO.puts(JSON.encode!(~T[10:11:12.250]))
    IO.puts(JSON.encode!(~N[2024-01-02 10:11:12]))
    IO.puts(JSON.encode!(~N[2024-01-02 10:11:12.000001]))
    IO.puts(JSON.encode!(~U[2024-01-02 10:11:12Z]))
    IO.puts(JSON.encode!([~D[2024-01-02], ~D[2025-12-31]]))
    IO.puts(JSON.encode!(%{"when" => ~U[2024-01-02 10:11:12.5Z]}))
  end
end

JsonDates.main()
