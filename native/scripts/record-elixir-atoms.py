#!/usr/bin/env python3
"""Record the atoms Elixir has when it starts a script: spec/elixir-atoms.txt,
those that are one word of up to twelve letters, as the name of an option or a
key is. The rest are names of its compiler's own and are left out. Needs
Elixir.

    record-elixir-atoms.py [--check] [ELIXIR]

With --check nothing is written: it ends 1 when the recording is not what
this Elixir has."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

FILE = Path(__file__).resolve().parents[1] / 'spec/elixir-atoms.txt'
# Every atom of the virtual machine by its number, read as the external form
# of an atom held in its table.
SCRIPT = r'''
defmodule Main do
  def main, do: :ok
end

for i <- 0..(:erlang.system_info(:atom_count) - 1) do
  try do
    Atom.to_string(:erlang.binary_to_term(<<131, 75, i::24>>))
  rescue
    ArgumentError -> ""
  end
end
|> Enum.filter(&(&1 =~ ~r/^[a-z]{1,12}$/))
|> Enum.uniq()
|> Enum.sort()
|> Enum.each(&IO.puts/1)
'''


def main():
    args = [a for a in sys.argv[1:] if a != '--check']
    elixir = args[0] if args else shutil.which('elixir')
    if not elixir:
        raise SystemExit('elixir is not on the path')
    with tempfile.TemporaryDirectory() as d:
        script = Path(d) / 'atoms.exs'
        script.write_text(SCRIPT)
        words = subprocess.run([elixir, script], capture_output=True, text=True, check=True, timeout=300).stdout
    if '--check' in sys.argv[1:]:
        if words != FILE.read_text():
            raise SystemExit('spec/elixir-atoms.txt is not what this Elixir has: record-elixir-atoms.py writes it')
        print(f'{len(words.split())} atoms are as recorded')
    else:
        FILE.write_text(words)
        print(f'recorded {len(words.split())} atoms')


if __name__ == '__main__':
    main()
