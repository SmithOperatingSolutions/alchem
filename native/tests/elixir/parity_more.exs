defmodule ParityMore do
  require Logger

  def sigil_p(text, modifiers) do
    parts = String.split(text, "/")
    if (modifiers == ~c"r") do
      Enum.reverse(parts)
    else
      parts
    end
  end

  def main() do
    count = 0
    unless (count > 0) do
      IO.puts("empty")
    end
    label = unless (count == 0) do
      "some"
    else
      "none"
    end
    IO.puts(label)
    IO.puts(inspect(~c(hé!)))
    name = "usr"
    IO.puts(inspect(~p(#{name}/local/bin)r))
    # Durations and shifting.
    IO.puts("#{Date.to_string(Date.shift(~D[2026-01-31], Duration.new!(month: 1)))} #{Duration.to_iso8601(Duration.add(Duration.new!(year: 1), Duration.new!(minute: 90)))}")
    moment = ~U[2026-03-28T11:00:00Z]
    IO.puts("#{DateTime.to_iso8601(DateTime.shift(moment, Duration.new!(day: 1)))} | #{DateTime.compare(moment, ~U[2026-03-28T11:00:00Z])}")
    # Addresses, versions and command-line switches.
    uri = URI.parse("https://example.com:8443/a?b=1")
    IO.puts("#{inspect(uri.host)} #{inspect(uri.port)} #{URI.to_string(uri)} #{Version.match?("2.3.1", "~> 2.1")}")
    {options, rest, invalid} = OptionParser.parse(["--jobs=4", "-v", "file", "--nope"], strict: [jobs: :integer, verbose: :boolean], aliases: [v: :verbose])
    IO.puts("#{inspect(options)} #{inspect(rest)} #{inspect(invalid)}")
    Logger.configure(level: :error)
    Logger.info("not written")
    IO.puts(Logger.level())
  end
end

ParityMore.main()
