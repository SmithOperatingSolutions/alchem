defmodule OptionMatches do
  def main() do
    ages = %{"ann" => 31, "bo" => 25}
    for name <- ["ann", "cy"] do
      case Map.get(ages, name) do
        nil -> IO.puts("#{name}: unknown")
        age -> IO.puts("#{name}: #{age + 1}")
      end
    end
    for name <- ["bo", "dee"] do
      case Map.fetch(ages, name) do
        {:ok, age} -> IO.puts("#{name} is #{age}")
        :error -> IO.puts("no #{name}")
      end
    end
    case Enum.find([1, 2, 3], fn x -> x > 5 end) do
      nil -> IO.puts("none over five")
      n -> IO.inspect(n)
    end
    {:ok, found} = Map.fetch(ages, "bo")
    IO.inspect(found)
    total = with {:ok, a} <- Map.fetch(ages, "ann"), {:ok, b} <- Map.fetch(ages, "zed") do
      a + b
    else
      :error -> -1
    end
    IO.inspect(total)
    case List.first([7, 8]) do
      nil -> IO.puts("empty")
      7 -> IO.puts("seven first")
      _ -> IO.puts("other")
    end
  end
end

OptionMatches.main()
