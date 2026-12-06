defmodule Slug do
  def slugify(title) do
    title
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9\s-]/, "")
    |> String.split()
    |> Enum.join("-")
  end
  def unique(slug, taken), do: unique(slug, taken, 1)
  defp unique(slug, taken, n) do
    candidate = if n == 1, do: slug, else: "#{slug}-#{n}"
    if candidate in taken, do: unique(slug, taken, n + 1), else: candidate
  end
end

defmodule SweepSlug do
  def main do
    IO.puts(Slug.slugify("Hello, World! It's Elixir"))
    IO.puts(Slug.unique("post", ["post", "post-2"]))
    IO.puts(Slug.unique("new", []))
  end
end

SweepSlug.main()
