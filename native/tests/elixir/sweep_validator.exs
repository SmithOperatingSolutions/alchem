defmodule Validator do
  def validate(user) do
    errors =
      []
      |> check(String.length(user.name) > 0, "name is required")
      |> check(user.age >= 18, "must be an adult")
      |> check(String.contains?(user.email, "@"), "email is invalid")
    if errors == [], do: {:ok, user}, else: {:error, Enum.reverse(errors)}
  end
  defp check(errors, true, _), do: errors
  defp check(errors, false, message), do: [message | errors]
end

defmodule SweepValidator do
  def main do
    IO.inspect(Validator.validate(%{name: "ann", age: 30, email: "a@b.c"}))
    IO.inspect(Validator.validate(%{name: "", age: 12, email: "nope"}))
  end
end

SweepValidator.main()
