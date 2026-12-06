defmodule Config do
  @defaults [port: 4000, host: "localhost", debug: false]
  def build(overrides \\ []) do
    Keyword.merge(@defaults, overrides)
  end
  def url(config) do
    "http://#{config[:host]}:#{config[:port]}"
  end
end

defmodule SweepConfig do
  def main do
    config = Config.build(port: 8080)
    IO.puts(Config.url(config))
    IO.inspect(Keyword.get(config, :debug))
    IO.inspect(Keyword.keys(config))
    IO.inspect(Config.build())
  end
end

SweepConfig.main()
