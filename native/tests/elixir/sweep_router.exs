defmodule Router do
  def route("GET", "/"), do: {200, "home"}
  def route("GET", "/users/" <> id), do: {200, "user #{id}"}
  def route("POST", "/users"), do: {201, "created"}
  def route(_, _), do: {404, "not found"}
end

defmodule SweepRouter do
  def main do
    for {m, p} <- [{"GET", "/"}, {"GET", "/users/42"}, {"POST", "/users"}, {"DELETE", "/x"}] do
      {status, body} = Router.route(m, p)
      IO.puts("#{m} #{p} -> #{status} #{body}")
    end
  end
end

SweepRouter.main()
