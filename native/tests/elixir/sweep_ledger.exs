defmodule Ledger do
  def balance(entries) do
    Enum.reduce(entries, 0, fn
      {:credit, amt}, acc -> acc + amt
      {:debit, amt}, acc -> acc - amt
    end)
  end
  def report(entries) do
    entries
    |> Enum.group_by(fn {kind, _} -> kind end, fn {_, amt} -> amt end)
    |> Enum.map(fn {kind, amts} -> "#{kind}: #{Enum.sum(amts)}" end)
    |> Enum.sort()
  end
end

defmodule SweepLedger do
  def main do
    entries = [{:credit, 100}, {:debit, 30}, {:credit, 50}]
    IO.inspect(Ledger.balance(entries))
    Enum.each(Ledger.report(entries), &IO.puts/1)
  end
end

SweepLedger.main()
