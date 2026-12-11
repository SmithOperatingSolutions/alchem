defmodule WrappedHeads do
  # mix format writes a head that does not fit its line with each
  # parameter on a line of its own.
  def joined(
        first,
        second
      ) do
    first <> "-" <> second
  end

  defp added(
         first_of_the_numbers_to_add,
         second_of_the_numbers_to_add,
         third_of_the_numbers_to_add \\ 100
       ) do
    first_of_the_numbers_to_add + second_of_the_numbers_to_add + third_of_the_numbers_to_add
  end

  def sized(
        {
          name_of_what_is_sized,
          tags_of_what_is_sized_which_are_counted_here
        },
        {low, high}
      ) do
    {name_of_what_is_sized, length(tags_of_what_is_sized_which_are_counted_here), high - low}
  end

  def picked(
        [first | _],
        fallback
      )
      when is_integer(fallback) do
    first + fallback
  end

  def picked(
        [],
        fallback
      ) do
    fallback
  end

  def main do
    IO.puts(joined("a", "b"))
    IO.inspect(added(1, 2))
    IO.inspect(added(1, 2, 3))
    IO.inspect(sized({"n", ["x", "y"]}, {2, 9}))
    IO.inspect({picked([4, 5], 1), picked([], 7)})
  end
end

WrappedHeads.main()
