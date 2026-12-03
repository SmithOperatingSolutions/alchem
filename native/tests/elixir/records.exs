defmodule Records do
  @type person :: %{name: String.t(), age: integer}

  def make(name, age) do
    %{name: name, age: age}
  end

  def birthday(p) do
    %{p | age: p.age + 1}
  end

  def describe(p) do
    "#{p.name} (#{p.age})"
  end

  def main() do
    ann = %{name: "Ann", age: 31}
    IO.inspect(ann)
    IO.puts(describe(ann))
    IO.inspect(birthday(ann))
    people = [ann, make("Bo", 15)]
    IO.inspect(Enum.map(people, fn p -> p.name end))
    IO.inspect(Enum.sort_by(people, fn p -> p.age end))
    for p <- people do
      case p do
        %{age: a, name: n} when a >= 18 -> IO.puts("#{n} is an adult")
        %{name: n} -> IO.puts("#{n} is a minor")
      end
    end
    %{name: first} = hd(people)
    IO.puts(first)
    IO.inspect(Map.get(ann, :name))
    IO.inspect(Map.put(ann, :age, 40))
    IO.inspect(Map.keys(ann))
    IO.inspect(Map.has_key?(ann, :age))
    IO.inspect(Map.get(ann, :age, 0))
    IO.inspect(Map.update(ann, :age, 0, fn a -> a + 10 end))
    case Map.fetch(ann, :name) do
      {:ok, n} -> IO.puts("name " <> n)
      :error -> IO.puts("no name")
    end
    IO.inspect(ann == %{name: "Ann", age: 31})
  end
end

Records.main()
