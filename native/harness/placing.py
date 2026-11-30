"""A program put where a gate will run it, so that it can be run at once.

A gate that builds and runs programs in several threads wrote each program
with Path.write_bytes. While the file is open for writing, another thread's
fork copies the open file to its child, which holds it until it runs its own
command; a program run in that moment is refused: "Text file busy"
(ETXTBSY). A gate that runs the program itself can try again, and some do.
One that runs it through scripts/limited cannot: the refusal comes back as
the status of the wrapper.

placed has a child write the file instead. This process never has it open
for writing, so no fork of it can hold it open, and the program runs the
first time.
"""
import subprocess


def placed(path, data):
    """path holding data, executable, written by a child process."""
    path.unlink(missing_ok=True)
    subprocess.run(['/bin/sh', '-c', 'cat > "$1" && chmod 700 "$1"', 'sh', str(path)], input=data, check=True)
    return path
