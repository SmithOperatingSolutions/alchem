defmodule Ports do
  def collect(port, acc) do
    receive do
      {^port, {:data, data}} -> collect(port, acc <> data)
      {^port, {:exit_status, status}} -> {acc, status}
    after
      5000 -> {acc, -1}
    end
  end

  def sh(command) do
    port = Port.open({:spawn_executable, "/bin/sh"}, [:binary, :exit_status, :stderr_to_stdout, args: ["-c", command]])
    collect(port, "")
  end

  def main do
    IO.inspect(sh("echo one; echo two"))
    IO.inspect(sh("echo oops >&2; exit 4"))
    cat = Port.open({:spawn, "cat"}, [:binary])
    Port.command(cat, "ping\n")
    receive do
      {^cat, {:data, data}} when data != "" -> IO.puts(String.trim(data))
    end
    IO.inspect(Port.close(cat))
    IO.inspect(is_port(cat))
    echo = Port.open({:spawn, "echo hi"}, [:binary])
    receive do
      {_port, {:data, data}} -> IO.inspect(data)
    end
    IO.inspect(is_port(echo))
    try do
      Port.open({:spawn_executable, "/no/such/program"}, [:binary])
      IO.puts("opened")
    rescue
      _ -> IO.puts("cannot open")
    end
  end
end

Ports.main()
