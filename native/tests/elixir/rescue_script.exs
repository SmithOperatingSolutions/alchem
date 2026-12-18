try do
  Map.fetch!(%{a: 1}, :zz)
rescue
  e in KeyError -> IO.inspect(e.key)
end

try do
  [head | _] = Enum.take([1], 0)
  IO.inspect(head)
rescue
  e in MatchError -> IO.inspect(e.term)
end
