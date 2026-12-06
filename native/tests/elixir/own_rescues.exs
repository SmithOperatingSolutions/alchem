defmodule BadInput do
  defexception [:message]
end

defmodule ShopError do
  defexception message: "shop failed"
end

defmodule Parse do
  def parse(s) do
    case Integer.parse(s) do
      {n, ""} -> n
      _ -> raise BadInput, message: "bad: #{s}"
    end
  end

  def safe(s) do
    try do
      {:ok, parse(s)}
    rescue
      e -> {:error, Exception.message(e)}
    end
  end
end

defmodule OwnRescues do
  def main do
    IO.inspect(Parse.safe("12"))
    IO.inspect(Parse.safe("x"))
    try do
      raise ShopError
    rescue
      e in ShopError -> IO.puts("caught: #{e.message}")
    end
    try do
      raise ShopError, message: "out of stock"
    rescue
      e -> IO.inspect(e)
    end
    try do
      raise ShopError, message: "again"
    rescue
      e -> IO.puts(Exception.message(e))
    end
  end
end

OwnRescues.main()
