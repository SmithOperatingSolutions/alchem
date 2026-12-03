#!/usr/bin/env python3
"""What Alchem shares with Elixir gives what Elixir gives (#152, milestone 2).

Every example of docs/library-reference.md (alx> lines, a shown value after
each) is run as an Alchem program, each shown line printed with inspect,
and compared with what Elixir printed for the same lines as a script
(inspect with charlists: :as_lists, since Alchem has no charlists). Elixir's
answers are recorded in harness/elixir-cases.json.xz by
scripts/generate-elixir-cases.py, which needs Elixir; this gate does not.

An example Elixir runs must print here what it printed there, or be one of
DEPARTURES, which differ by design: each names a reason whose text is in
docs/elixir-parity.md, and must still differ (one that agrees is struck
from the list, so it only gets shorter). An example Elixir does not run
(Alchem's own functions and modules, typed forms) is counted, not compared.
"""
from concurrent.futures import ThreadPoolExecutor
import errno
import hashlib
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
from pathlib import Path
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
REFERENCE = ROOT.parent / 'docs/library-reference.md'
PARITY = ROOT.parent / 'docs/elixir-parity.md'
CASES = ROOT / 'harness/elixir-cases.json.xz'

# Why an example differs from Elixir by design: the text of
# docs/elixir-parity.md that says so.
REASONS = {
    'option': '`option[T]`: `some(value)` or `none`',
    'result': '`result[T,string]`',
    'ok option': '`{:ok, value}` / `:error` (`Map.fetch`, `Base.decode64`)',
    'rescue': '`rescue e ->` binds the message, not an exception',
    'typed': 'A function returns one type',
    'json': '`JSON.decode` gives a `JSON` value',
    'options as text': '`OptionParser.parse` returns every value as text',
    'ansi': '`IO.ANSI.format` gives a string',
    'clock': 'the BEAM\'s monotonic clock may start below zero',
    'stat': '`stat` and `write_stat` hold size, type, access, mtime and mode',
    'a list': '`query_decoder` (a list)',
    'pattern': 'A match pattern or specification is a function',
}

# Examples that differ from Elixir by design, by name, and why.
DEPARTURES = {
    'Registry/Registry.count_match/1': 'pattern',
    'Registry/Registry.match/1': 'pattern',
    'Registry/Registry.unregister_match/1': 'pattern',
    'Kernel/raise/1': 'rescue',
    'Enum/Enum.at/1': 'option',
    'Enum/Enum.fetch/1': 'option',
    'Enum/Enum.find/1': 'option',
    'Enum/Enum.find_index/1': 'option',
    'File/File.cd/1': 'result',
    'File/File.copy/1': 'result',
    'File/File.open!/1': 'option',
    'File/File.read_link/1': 'result',
    'File/File.write_stat/1': 'stat',
    'Date/Date.from_erl/1': 'result',
    'Time/Time.from_erl/1': 'result',
    'NaiveDateTime/NaiveDateTime.from_erl/1': 'result',
    'DateTime/DateTime.new/1': 'result',
    'Keyword/Keyword.pop_first/1': 'option',
    'System/System.delete_env/1': 'option',
    'System/System.fetch_env/1': 'ok option',
    'URI/URI.default_port/1': 'option',
    'URI/URI.query_decoder/1': 'a list',
    'String/String.next_grapheme_size/1': 'option',
    'List/List.first/1': 'option',
    'List/List.last/1': 'option',
    'List/List.pop_at/1': 'option',
    'Map/Map.fetch/1': 'option',
    'Map/Map.get/1': 'option',
    'Map/Map.pop/1': 'option',
    'Keyword/Keyword.fetch/1': 'option',
    'Keyword/Keyword.get/1': 'option',
    'Keyword/Keyword.pop/1': 'option',
    'Keyword/Keyword.validate/1': 'result',
    'String/String.at/1': 'option',
    'String/String.first/1': 'option',
    'String/String.last/1': 'option',
    'String/String.next_codepoint/1': 'option',
    'String/String.next_grapheme/1': 'option',
    'Regex/Regex.named_captures/1': 'option',
    'Regex/Regex.run/1': 'option',
    'Float/Float.parse/1': 'result',
    'Base/Base.decode16/1': 'ok option',
    'Base/Base.decode32/1': 'ok option',
    'Base/Base.decode64/1': 'ok option',
    'Base/Base.hex_decode32/1': 'ok option',
    'Base/Base.url_decode64/1': 'ok option',
    'JSON/JSON.decode!/1': 'json',
    'Date/Date.from_iso8601/1': 'result',
    'Time/Time.from_iso8601/1': 'result',
    'Time/Time.new/1': 'result',
    'NaiveDateTime/NaiveDateTime.from_iso8601/1': 'result',
    'NaiveDateTime/NaiveDateTime.new/1': 'result',
    'DateTime/DateTime.from_iso8601/1': 'result',
    'DateTime/DateTime.from_unix/1': 'result',
    'File/File.cp/1': 'result',
    'File/File.ln/1': 'result',
    'File/File.ls/1': 'result',
    'File/File.ls!/1': 'result',
    'File/File.mkdir/1': 'result',
    'File/File.mkdir_p/1': 'result',
    'File/File.rename/1': 'result',
    'File/File.rm/1': 'result',
    'File/File.rm_rf/1': 'result',
    'File/File.rmdir/1': 'result',
    'File/File.touch/1': 'result',
    'File/File.write/1': 'result',
    'Path/Path.safe_relative/1': 'ok option',
    'Path/Path.wildcard/1': 'result',
    'System/System.find_executable/1': 'option',
    'System/System.get_env/1': 'option',
    'System/System.monotonic_time/1': 'clock',
    'URI/URI.decode_www_form/1': 'result',
    'URI/URI.parse/1': 'option',
    'OptionParser/OptionParser.parse_head/1': 'options as text',
    'OptionParser/OptionParser.to_argv/1': 'options as text',
    'Process/Process.sleep/1': 'typed',
    'Node/Node.disconnect/1': 'typed',
    'IO.ANSI/IO.ANSI.format/1': 'ansi',
}


def examples():
    """(name, [[text, shown]]) for every alx> example of the reference."""
    out = []
    module = function = None
    block = None
    count = 0
    for line in REFERENCE.read_text().split('\n'):
        if block is None and line.startswith('## '):
            module = line[3:]
        elif block is None and line.startswith('### '):
            function, count = line[4:], 0
        elif block is None and line.startswith('```elixir'):
            block = []
        elif block is not None and line == '```':
            entries = []
            for text in block:
                if text.startswith('alx> '):
                    entries.append([text[5:], False])
                elif text.startswith('...> ') and entries:
                    entries[-1][0] += '\n' + text[5:]
                elif text.strip() and entries:
                    entries[-1][1] = True
            if entries:
                count += 1
                out.append((f'{module}/{function}/{count}', entries))
            block = None
        elif block is not None:
            block.append(line)
    return out


def key(entries):
    return hashlib.sha256(json.dumps(entries).encode()).hexdigest()[:16]


def alchem_program(entries):
    body = '\n'.join(f'IO.puts(inspect({text}))' if shown else text for text, shown in entries)
    return 'defmodule T do\n  def main() do\n' + ''.join('    ' + line + '\n' for line in body.split('\n')) + '  end\nend\n'


def elixir_script(entries):
    return '\n'.join(f'IO.puts(inspect({text}, charlists: :as_lists))' if shown else text for text, shown in entries) + '\n'


def run(command, cwd, stdin=None, timeout=120, path='/usr/bin:/bin'):
    """Status and output of a program run in its directory, with its
    temporary files there too and the directory's name taken out."""
    tmp = Path(cwd) / 'tmp'
    tmp.mkdir(exist_ok=True)
    env = {'PATH': path, 'HOME': str(cwd), 'TMPDIR': str(tmp), 'LANG': 'C.UTF-8'}
    for attempt in range(50):
        try:
            r = subprocess.run(command, cwd=cwd, input=stdin, capture_output=True, timeout=timeout, env=env)
            break
        except subprocess.TimeoutExpired:
            return ['timeout', '']
        except OSError as error:
            # Another thread's fork may still hold the program open for
            # writing until its child execs (ETXTBSY), as in
            # scripts/verify-darwin.py.
            if error.errno != errno.ETXTBSY or attempt == 49:
                raise
            time.sleep(0.01)
    return [r.returncode, r.stdout.decode('utf-8', 'replace').replace(str(cwd), 'DIR')]


def recorded():
    return json.loads(lzma.decompress(CASES.read_bytes()))


def ours(alchem, entries):
    """What the example gives built as alx builds it: through the front end,
    which reads what Elixir writes ({:ok, agent} = Agent.start(...))."""
    with tempfile.TemporaryDirectory(prefix='alchem-elixir-parity-') as d:
        source = Path(d) / 't.alc'
        source.write_text(alchem_program(entries))
        program = Path(d) / 'p'
        built = subprocess.run([str(alchem), 'build', '-o', str(program), str(source)], capture_output=True, env={'PATH': '/usr/bin:/bin', 'HOME': d}, cwd=d, timeout=300)
        if built.returncode:
            return ['refused', (built.stdout + built.stderr).decode('utf-8', 'replace').replace(str(d), 'DIR')[:300]]
        work = Path(d) / 'work'
        work.mkdir()
        return run([str(program)], work, b'')


def verify(compiler):
    held = recorded()
    answers = held['cases']
    cases = examples()
    missing = [name for name, entries in cases if key(entries) not in answers]
    assert not missing, f'{len(missing)} examples have no recorded Elixir answer (run scripts/generate-elixir-cases.py): {missing[:5]}'
    text = PARITY.read_text()
    unsaid = {reason: said for reason, said in REASONS.items() if said not in text}
    assert not unsaid, f'docs/elixir-parity.md does not say {unsaid}'
    assert set(DEPARTURES.values()) <= set(REASONS), set(DEPARTURES.values()) - set(REASONS)
    names = {name for name, _ in cases}
    assert set(DEPARTURES) <= names, f'departures of no example: {sorted(set(DEPARTURES) - names)}'
    compared = [(name, entries) for name, entries in cases if answers[key(entries)][0] == 0]
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-elixir-parity-') as top:
        alchem = Path(top) / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        with ThreadPoolExecutor(8) as pool:
            got = list(pool.map(lambda case: ours(alchem, case[1]), compared))
    wrong = []
    for (name, entries), (status, out) in zip(compared, got):
        theirs = answers[key(entries)][1]
        if status != 0:
            wrong.append(f'{name}: Alchem gives status {status} {out[:200]!r}')
        elif name in DEPARTURES and out == theirs:
            wrong.append(f'{name}: agrees with Elixir now; strike it from DEPARTURES')
        elif name not in DEPARTURES and out != theirs:
            wrong.append(f'{name}: Alchem {out[:200]!r}, Elixir {theirs[:200]!r}')
    for line in wrong:
        print('FAIL', line)
    assert not wrong, f'{len(wrong)} of {len(compared)} examples'
    departed = sum(name in DEPARTURES for name, _ in compared)
    print(f'PASS elixir_parity: {len(compared) - departed} examples of the library reference print what Elixir {held["elixir"]} prints, '
          f'{departed} differ by a departure docs/elixir-parity.md gives, {len(cases) - len(compared)} Elixir does not run')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
