defmodule Main do
  # Path.safe_relative follows the symbolic links on the way.
  def main do
    File.rm_rf!("root")
    File.mkdir_p!("root/in/deep")
    File.ln_s!("in/deep", "root/down")
    File.ln_s!("../..", "root/in/up")
    File.ln_s!("..", "root/in/top")
    File.ln_s!("/etc", "root/etc")
    File.ln_s!("loop", "root/loop")
    File.ln_s!("missing", "root/dangling")

    for path <- [
          "in/deep",
          "down/x",
          "down/../x",
          "in/up/x",
          "in/top/x",
          "in/top/down/x",
          "etc/passwd",
          "loop/x",
          "dangling/x",
          "in/../../x",
          "none/such"
        ] do
      IO.inspect({path, Path.safe_relative(path, "root"), Path.safe_relative("root/" <> path)})
    end

    IO.inspect(Path.safe_relative(Path.expand("root/in"), Path.expand("root")))
    IO.inspect(Path.safe_relative("in/x", Path.expand("root")))
  end
end

Main.main()
