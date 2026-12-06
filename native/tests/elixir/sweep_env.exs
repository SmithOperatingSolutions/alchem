defmodule Env do
  def lookup(env, key) do
    case Map.fetch(env, key) do
      {:ok, value} -> value
      :error -> raise ArgumentError, "unbound: #{key}"
    end
  end
  def safe(env, key) do
    try do
      {:ok, lookup(env, key)}
    rescue
      e in ArgumentError -> {:error, e.message}
    end
  end
end

defmodule SweepEnv do
  def main do
    env = %{"x" => 1, "y" => 2}
    IO.inspect(Env.lookup(env, "x"))
    IO.inspect(Env.safe(env, "y"))
    IO.inspect(Env.safe(env, "z"))
    result =
      try do
        String.to_integer("abc")
      rescue
        ArgumentError -> -1
      end
    IO.inspect(result)
  end
end

SweepEnv.main()
