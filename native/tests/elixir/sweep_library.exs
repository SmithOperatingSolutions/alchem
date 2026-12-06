defmodule Library do
  defmodule Book do
    defstruct title: "", author: "", year: 0, available: true
  end
  def new, do: []
  def add(books, title, author, year), do: [%Book{title: title, author: author, year: year} | books]
  def checkout(books, title) do
    Enum.map(books, fn b -> if b.title == title, do: %Book{b | available: false}, else: b end)
  end
  def available(books), do: books |> Enum.filter(& &1.available) |> Enum.map(& &1.title) |> Enum.sort()
  def by_author(books), do: Enum.group_by(books, & &1.author, & &1.title)
  def oldest(books), do: Enum.min_by(books, & &1.year)
end

defmodule SweepLibrary do
  def main do
    books = Library.new() |> Library.add("Dune", "Herbert", 1965) |> Library.add("Emma", "Austen", 1815) |> Library.add("Persuasion", "Austen", 1817)
    books = Library.checkout(books, "Emma")
    IO.inspect(Library.available(books))
    IO.inspect(Library.by_author(books) |> Enum.sort())
    IO.puts(Library.oldest(books).title)
  end
end

SweepLibrary.main()
