"""Documentation checks: what the documentation says is what alchem does.

Run from native with python3 harness/check_docs.py build/dev/alchem.
docs/testing.md#documentation-checks states the standard these hold.

  examples   every example of spec/guide.json (the syntax topics, the
             library's functions and groups, the first program) and every
             elixir block of the written pages is built and run; an alx>
             line prints the value shown under it
  commands   the commands and flags the help names are the ones alchem
             takes, and no other
  discover   every function, topic, command and page can be found from an
             index, and every reference to one leads somewhere
  claims     each statement of spec/doc-claims.json is on the page it
             names, and its program gives the answer written beside it;
             a new or changed sentence of the built-in documentation
             comes with one

--only NAME runs one of them; --page PATH looks at one written page.
"""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import argparse
import errno
import json
import os
import re
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
REPOSITORY = ROOT.parent
GUIDE = ROOT / 'spec/guide.json'
CLAIMS = ROOT / 'spec/doc-claims.json'
UNBACKED_LIST = ROOT / 'spec/doc-unbacked.json'

# The most examples that may be marked as not run (fragment), and the most
# sentences of the built-in documentation that no program of
# spec/doc-claims.json wholly backs, which spec/doc-unbacked.json lists. Both only
# come down.
FRAGMENTS = 1
UNBACKED = 1910

# The pages alchem docs writes: their text is spec/guide.json's, checked
# there.
GENERATED = ('docs/agent-guide.md', 'docs/cli-reference.md', 'docs/library-reference.md', 'docs/syntax-reference.md')


def guide():
    return json.loads(GUIDE.read_text())


def pages():
    """The written pages, as paths from the repository's root."""
    found = [REPOSITORY / 'README.md', REPOSITORY / 'CONTRIBUTING.md', REPOSITORY / 'AGENTS.md', ROOT / 'README.md']
    found += sorted((REPOSITORY / 'docs').glob('*.md')) + sorted((ROOT / 'docs').glob('*.md'))
    return [str(path.relative_to(REPOSITORY)) for path in found]


# --- running an example -----------------------------------------------------

FILE = re.compile(r'^# ([\w./-]+\.alc)$')
TESTS = re.compile(r'^\s+(test "|doctest |describe "|property "|setup do|setup_all do)', re.M)
DEFINITION = re.compile(r'^((def|defp|defmacro|defprotocol|defimpl|defexception|struct|type|import|require|use) [A-Za-z_"(\[]|@[a-z_]+ )')


def modules(source):
    """The top-level pieces of an example: (file or None, text) for each
    module, and what is outside any module. A line `# name.alc` names the
    file of the module under it."""
    pieces, loose, lines, i, named = [], [], source.split('\n'), 0, None
    while i < len(lines):
        line = lines[i]
        if FILE.match(line) and i + 1 < len(lines) and lines[i + 1].startswith('defmodule '):
            named = FILE.match(line).group(1)
        elif line.startswith('defmodule ') or line.startswith('defprotocol ') or line.startswith('defimpl '):
            stop = i
            if not re.search(r',\s*do:', line):
                stop = next((j for j in range(i + 1, len(lines)) if lines[j] == 'end'), len(lines) - 1)
            pieces.append((named, '\n'.join(lines[i:stop + 1]) + '\n'))
            named, i = None, stop
        else:
            loose.append(line)
        i += 1
    return pieces, '\n'.join(loose).strip('\n')


def laid(source):
    """How an example is run: (kind, files, entry). A program has a module
    with main and is run; a test is a module of tests, run by alchem test;
    a body is statements, run as the body of main; definitions are a
    module's contents, or modules without main, and are checked; a script
    is modules with statements after them, run as alchem runs a .exs file."""
    pieces, loose = modules(source)
    files = {name: text for name, text in pieces if name}
    main = ''.join(text for name, text in pieces if not name)
    if main and loose:
        # Modules and statements after them: a script, as Elixir runs one.
        return 'script', {'example.exs': source}, 'example.exs'
    if main:
        if TESTS.search(main):
            return 'test', {**files, 'example_test.alc': main}, 'example_test.alc'
        if re.search(r'^\s+def main\b', main, re.M):
            return 'program', {**files, 'example.alc': main}, 'example.alc'
        return 'definitions', {**files, 'example.alc': main}, 'example.alc'
    first = next((line for line in loose.split('\n') if line.strip() and not line.startswith('#')), '')
    indented = ''.join('  ' + line + '\n' if line else '\n' for line in loose.split('\n'))
    if TESTS.search('\n' + indented):
        return 'test', {**files, 'example_test.alc': 'defmodule ExampleTest do\n' + indented + 'end\n'}, 'example_test.alc'
    if DEFINITION.match(first):
        return 'definitions', {**files, 'example.alc': 'defmodule Example do\n' + indented + 'end\n'}, 'example.alc'
    body = ''.join('    ' + line + '\n' if line else '\n' for line in loose.split('\n'))
    return 'body', {**files, 'example.alc': 'defmodule Example do\n  def main() do\n' + body + '  end\nend\n'}, 'example.alc'


def started(command, **options):
    """subprocess.run, once another thread's fork has let go of the program
    (ETXTBSY), as scripts/generate-corpus-cases.py waits."""
    for attempt in range(50):
        try:
            return subprocess.run(command, **options)
        except OSError as error:
            if error.errno != errno.ETXTBSY or attempt == 49:
                raise
            time.sleep(0.01)


def unindexed(d, packages):
    """The settings under which packages (path@version -> file -> text) are
    where a claim says they are: in a repository of their own, each version
    its tag, with an index and a checksum database that have nothing."""
    import fetch
    (d / 'nothing').mkdir()
    quiet = {'PATH': '/usr/bin:/bin', 'HOME': str(d), 'GIT_CONFIG_NOSYSTEM': '1', 'GIT_AUTHOR_NAME': 'A', 'GIT_AUTHOR_EMAIL': 'a@example.test', 'GIT_COMMITTER_NAME': 'A', 'GIT_COMMITTER_EMAIL': 'a@example.test'}
    for named, files in packages.items():
        path, version = named.split('@')
        repository = d / 'hosts' / path
        repository.mkdir(parents=True)
        for name, text in files.items():
            (repository / name).write_text(text)
        for command in (['init', '-q'], ['add', '-A'], ['commit', '-q', '-m', 'x'], ['tag', version]):
            subprocess.run(['git'] + command, cwd=repository, env=quiet, check=True, capture_output=True)
    (d / 'gitconfig').write_text(f'[url "file://{d}/hosts/"]\n\tinsteadOf = https://\n')
    key = fetch.keypair(b'a claim'.ljust(32, b'.'))
    return {'GOPROXY': f'file://{d}/nothing,direct', 'GOSUMDB': f'{fetch.verifier("claim.test", key[2])} file://{d}/nothing', 'GIT_CONFIG_GLOBAL': str(d / 'gitconfig'), 'GIT_CONFIG_NOSYSTEM': '1'}


def ran(alchem, kind, files, entry, timeout=120, packages=None, settings=None):
    """[status, stdout, stderr] of an example laid out in a directory of
    its own, with nothing of the machine's in its environment."""
    with tempfile.TemporaryDirectory(prefix='alchem-docs-') as d:
        work = Path(d) / 'work'
        (Path(d) / 'tmp').mkdir()
        for name, text in files.items():
            (work / name).parent.mkdir(parents=True, exist_ok=True)
            (work / name).write_text(text)
        env = {'PATH': '/usr/bin:/bin', 'HOME': d, 'TMPDIR': d + '/tmp', 'LANG': 'C.UTF-8', **(unindexed(Path(d), packages) if packages else {}), **(settings or {})}
        command = {'test': ['test', entry], 'definitions': ['check', entry], 'refused': ['check', entry], 'script': [entry]}.get(kind, ['run', entry])
        try:
            done = started([str(alchem)] + command, cwd=work, env=env, capture_output=True, timeout=timeout, stdin=subprocess.DEVNULL)
        except subprocess.TimeoutExpired:
            return ['timeout', '', '']
        tidy = lambda raw: raw.decode('utf-8', 'replace').replace(str(work) + os.sep, '').replace(d, 'DIR')
        return [done.returncode, tidy(done.stdout), tidy(done.stderr)]


def said_of(outcome):
    status, out, err = outcome
    return f'status {status}: ' + ' / '.join((out + err).strip().split('\n')[-6:])[:600]


# --- alx> examples ----------------------------------------------------------

def alx_entries(text):
    """[expression, lines shown under it] for each alx> line of an
    example; ...> continues the expression."""
    entries = []
    for line in text.split('\n'):
        if line.startswith('alx> '):
            entries.append([line[5:], []])
        elif line.startswith('...> ') and entries and not entries[-1][1]:
            entries[-1][0] += '\n' + line[5:]
        elif entries and (line.strip() or entries[-1][1]):
            entries[-1][1].append(line)
    for entry in entries:
        while entry[1] and not entry[1][-1].strip():
            entry[1].pop()
    return entries


def alx_program(entries):
    """The example as a program: each expression with a value shown prints
    a mark and then the value, as inspect writes it."""
    body = []
    for number, (text, shown) in enumerate(entries):
        body.append(f'IO.puts("@@{number}@@")\nIO.puts(inspect({text}))' if shown else text)
    body.append('IO.puts("@@end@@")')
    return 'defmodule Example do\n  def main() do\n' + ''.join('    ' + line + '\n' for line in '\n'.join(body).split('\n')) + '  end\nend\n'


def alx_problems(alchem, text):
    """What is wrong with an alx> example: it is refused, it fails, or an
    expression prints something other than the lines under it."""
    entries = alx_entries(text)
    if not entries:
        return ['no alx> line']
    outcome = ran(alchem, 'program', {'example.alc': alx_program(entries)}, 'example.alc')
    status, out, _ = outcome
    if '@@end@@\n' not in out or status != 0:
        return [said_of(outcome)]
    parts = re.split(r'@@(\d+|end)@@\n', out)
    printed = {parts[k]: parts[k + 1] for k in range(1, len(parts) - 1, 2)}
    problems = []
    for number, (expression, shown) in enumerate(entries):
        if shown and printed.get(str(number)) != '\n'.join(shown) + '\n':
            problems.append(f'{expression!r} shows {chr(10).join(shown)!r} and gives {(printed.get(str(number)) or "")[:-1]!r}')
    return problems


# --- blocks -----------------------------------------------------------------

MARKS = ('fragment', 'refused')
REFUSAL = re.compile(r'^\s*# refused: (.+)$', re.M)


def block_problems(alchem, source, mark='', output=None):
    """What is wrong with an example written as a program, a test file,
    statements or definitions. One marked refused must be refused, with
    each message its `# refused:` lines give; output is what it must
    print."""
    if mark == 'fragment':
        return []
    kind, files, entry = laid(source)
    if mark == 'refused':
        outcome = ran(alchem, kind if kind in ('test', 'script') else 'refused', files, entry)
        if outcome[0] == 0:
            return ['marked refused, and alchem takes it']
        return [f'refused, but not with {message!r}: {said_of(outcome)}' for message in REFUSAL.findall(source) if message not in outcome[1] + outcome[2]]
    outcome = ran(alchem, kind, files, entry)
    if outcome[0] != 0:
        return [said_of(outcome)]
    if output is not None and outcome[1] != output:
        return [f'prints {outcome[1]!r}, not the output shown, {output!r}']
    return []


FENCE = re.compile(r'^```([^\n]*)\n(.*?)^```[ \t]*$', re.M | re.S)


def page_blocks(text):
    """(line, mark, source, output) of each elixir block of a page. The
    words after `elixir` mark a block; an `output` block straight after
    one is what it prints."""
    blocks = []
    found = list(FENCE.finditer(text))
    for index, match in enumerate(found):
        words = match.group(1).split()
        if not words or words[0] != 'elixir':
            continue
        after = found[index + 1] if index + 1 < len(found) else None
        output = None
        if after and after.group(1).strip() == 'output' and not text[match.end():after.start()].strip():
            output = after.group(2)
        blocks.append((text[:match.start()].count('\n') + 1, ' '.join(words[1:]), match.group(2), output))
    return blocks


def elixir_output(source):
    """[status, stdout] of a block run as a script by Elixir."""
    with tempfile.TemporaryDirectory(prefix='alchem-docs-') as d:
        (Path(d) / 'example.exs').write_text(source)
        done = subprocess.run(['elixir', 'example.exs'], cwd=d, capture_output=True, timeout=120, stdin=subprocess.DEVNULL)
    return [done.returncode, done.stdout.decode('utf-8', 'replace')]


def examples(alchem, only_page=None, data=None, texts=None, allowed=None, elixir=False):
    """Every example, run. Returns (problems, counts). texts is {page:
    text} of the written pages; with elixir, a script whose output is
    shown is given to Elixir too, which must print the same."""
    data = data or guide()
    if texts is None:
        texts = {page: (REPOSITORY / page).read_text() for page in pages() if page not in GENERATED}
    allowed = FRAGMENTS if allowed is None else allowed
    jobs = []
    if not only_page:
        for name, _, _, _, _, samples in data['topics']:
            for title, source in samples:
                mark = next((m for m in MARKS if title.endswith(f' ({m})')), '')
                jobs.append((f'alchem syntax {name}: {title}', 'block', source, mark, None))
        for function in data['functions']:
            if function[5]:
                jobs.append((f'alchem doc {function[0]}', 'alx', function[5], '', None))
        for group, text in data['examples']:
            if text.strip():
                jobs.append((f'alchem doc --group {group}', 'alx', '\n'.join(line[4:] if line.startswith('    ') else line for line in text.split('\n')), '', None))
        jobs.append(('alchem agent-guide: a first program', 'block', data['hello'], '', None))
    for page, text in texts.items():
        if only_page and page != only_page:
            continue
        for line, mark, source, output in page_blocks(text):
            jobs.append((f'{page}:{line}', 'block', source, mark, output))
    unknown = [f'{name}: marked {mark!r}; the marks are {", ".join(MARKS)}' for name, _, _, mark, _ in jobs if mark and mark not in MARKS]

    def one(job):
        name, form, source, mark, output = job
        found = alx_problems(alchem, source) if form == 'alx' else block_problems(alchem, source, mark, output)
        if elixir and form == 'block' and not mark and output is not None and laid(source)[0] == 'script':
            theirs = elixir_output(source)
            if theirs != [0, output]:
                found.append(f'Elixir gives status {theirs[0]} and {theirs[1]!r}, not the output shown')
        return [f'{name}: {problem}' for problem in found]

    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        problems = unknown + [problem for found in pool.map(one, jobs) for problem in found]
    counts = {'run': sum(1 for job in jobs if job[3] != 'fragment'),
              'fragment': [job[0] for job in jobs if job[3] == 'fragment'],
              'refused': sum(1 for job in jobs if job[3] == 'refused'),
              'values': sum(1 for job in jobs if job[1] == 'alx' for entry in alx_entries(job[2]) if entry[1])}
    if len(counts['fragment']) > allowed and not only_page:
        problems.append(f'{len(counts["fragment"])} examples are marked fragment and FRAGMENTS allows {allowed}: {counts["fragment"]}')
    return problems, counts


# --- commands -----------------------------------------------------------------

# Flags alchem reads and its help leaves out, with why: -child is what
# alchem test gives the alchem that runs one of its files.
HIDDEN = {'test': {'child'}}
# Flags alchem took once, asked of every command beside the ones the
# table names: none is read without being documented.
RETIRED = ('race', 'shutdown-timeout', 'max-call-depth', 'child', 'v', 'verbose', 'o', 'output', 'watch', 'fix', 'write')
MARK = 'flag provided but not defined: -'
PROGRAM = 'defmodule Kind do\n  def main() do\n    IO.puts("ran")\n  end\nend\n'
SCRIPT = 'IO.puts("ran")\n'
TEST = 'defmodule KindTest do\n  test "runs" do\n    assert(1 + 1 == 2)\n  end\nend\n'
# The commands given a file, and how each is given one of a kind.
TAKES = {
    'build': lambda name: ['build', '-o', 'out', name],
    'run': lambda name: ['run', name],
    'check': lambda name: ['check', name],
    'fmt': lambda name: ['fmt', '--check', name],
    'test': lambda name: ['test', name],
    'doc': lambda name: ['doc', name],
    '': lambda name: [name],
}


def asked(alchem, arguments, files=None):
    """[status, stdout, stderr] of alchem given the arguments in an empty
    directory, or one holding the files."""
    with tempfile.TemporaryDirectory(prefix='alchem-docs-') as d:
        for name, text in (files or {}).items():
            (Path(d) / name).write_text(text)
        env = {'PATH': '/usr/bin:/bin', 'HOME': d, 'TMPDIR': d, 'LANG': 'C.UTF-8'}
        try:
            done = started([str(alchem)] + arguments, cwd=d, env=env, capture_output=True, timeout=60, stdin=subprocess.DEVNULL)
        except subprocess.TimeoutExpired:
            return ['timeout', '', '']
        return [done.returncode, done.stdout.decode('utf-8', 'replace'), done.stderr.decode('utf-8', 'replace')]


def usage_of(command):
    spec = __import__('runpy').run_path(str(ROOT / 'scripts/generate-guide-data.py'))
    return spec['usage'](*command)


def dispatched():
    """The commands tools/alchem.alc and tools/alchem-guide.alc answer."""
    main = (ROOT / 'tools/alchem.alc').read_text()
    main = main[main.index('\n  def main() do'):]
    names = set(re.findall(r'^\s+\["([a-z-]+)" \| \w+\] ->', main, re.M))
    documents = re.search(r'def documents\?\(command: string\): boolean do\n\s+command in \[([^\]]*)\]', (ROOT / 'tools/alchem-guide.alc').read_text())
    return names | set(re.findall(r'"([a-z-]+)"', documents.group(1)))


def commands(alchem, data=None):
    """What the help says of the commands that alchem does not do, and
    what alchem does that the help does not say."""
    data = data or guide()
    table = {c[0]: c for c in data['commands']}
    problems = []
    general = asked(alchem, ['help'])[1]
    listed = re.findall(r'^  ([a-z-]+) ', general, re.M)
    if listed != list(table):
        problems.append(f'alchem help lists {listed} and the table has {list(table)}')
    answered = dispatched()
    if {name for name in answered if not name.startswith('-')} != set(table):
        problems.append(f'alchem answers the commands {sorted(answered)} and the table has {sorted(table)}')
    for name in sorted(answered):
        if name.startswith('-') and not any(f'alchem {name}' in c[2] for c in table.values()):
            problems.append(f'alchem answers {name} and no command\'s summary says so')
    # Every flag any command is said to take, here or in spec/guide.json,
    # and the ones alchem took once, are asked of every command.
    names = sorted({flag[0] for c in list(table.values()) + guide()['commands'] for flag in c[3]} | set(RETIRED))
    jobs = [(name, flag) for name in table for flag in names]

    def takes(job):
        name, flag = job
        return MARK + flag + '\n' not in asked(alchem, [name, f'-{flag}=1'])[2]

    def said(name):
        return (asked(alchem, [name, '-h']), asked(alchem, ['help', name]))

    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        taken = dict(zip(jobs, pool.map(takes, jobs)))
        helps = dict(zip(table, pool.map(said, table)))
    for name, command in table.items():
        documented = {flag[0] for flag in command[3]}
        accepted = {flag for flag in names if taken[(name, flag)]}
        for flag in sorted(documented - accepted):
            problems.append(f'alchem {name}: the help names -{flag} and alchem does not take it')
        for flag in sorted(accepted - documented - HIDDEN.get(name, set())):
            problems.append(f'alchem {name}: alchem takes -{flag} and the help does not name it')
        for flag in sorted(HIDDEN.get(name, set()) - accepted):
            problems.append(f'alchem {name}: -{flag} is listed as read and not documented, and is not read: strike it from HIDDEN')
        wanted = usage_of(command)
        dashed, helped = helps[name]
        if dashed != [0, '', wanted]:
            problems.append(f'alchem {name} -h does not print the usage the table gives: {dashed}')
        if helped != [0, wanted, '']:
            problems.append(f'alchem help {name} does not print the usage the table gives: {helped}')
        if not wanted.startswith(f'usage: alchem {name}'):
            problems.append(f'alchem {name}: the usage does not start with the command')
    # The kinds of file each command takes are the kinds its help names.
    files = {'kind.alc': PROGRAM, 'kind.exs': SCRIPT, 'kind_test.alc': TEST}
    for name, arguments in TAKES.items():
        if name and name not in table:
            continue
        text = (table[name][1] + ' ' + table[name][2]) if name else general
        for kind, given in (('.alc', 'kind_test.alc' if name == 'test' else 'kind.alc'), ('.exs', 'kind.exs')):
            status = asked(alchem, arguments(given), files)[0]
            shown = f'alchem {name}'.strip() + (' FILE' if not name else '')
            if status == 0 and kind not in text:
                problems.append(f'{shown} takes a {kind} file and its help does not say so')
            if status != 0 and kind in text:
                problems.append(f'{shown} does not take a {kind} file ({given}: status {status}) and its help names {kind}')
    return problems


# --- discover -----------------------------------------------------------------

# Functions the checker's table names (spec/check-data.tsv) that are not
# documented, with why. One the table loses, or that gains an entry, is
# struck, so the list only gets shorter.
UNDOCUMENTED = {
    'Binary.build': 'what a <<...>> of sized parts is compiled to',
    'Keyword.get_and_put': 'what Keyword.get_and_update is compiled to where its function gives {got, new}',
    'Map.get_and_put': 'what Map.get_and_update is compiled to where its function gives {got, new}',
    'List.zip_lists': 'what List.zip is compiled to where lists are asked for',
    'Registry.via_register': 'what a {:via, Registry, {registry, key}} name is compiled to',
    'Registry.via_server': 'what a {:via, Registry, {registry, key}} name is compiled to',
}
# Functions with no example that are not called with no argument to see
# that the compiler knows them: the program that shows it does, and a part
# of what the compiler says of it.
KNOWN_BY = {
    'NIF.callback': ('defmodule Example do\n  use NIF\n  def main() do\n    IO.inspect(NIF.callback(&Example.main/0))\n  end\nend\n', 'Example.main/0 is no callback'),
}
# The most functions that may have no example. It only comes down.
NO_EXAMPLE = 18
# Where a reader starts looking for a feature: each page must name it.
# A page is `syntax TOPIC`, `doc NAME` (a module or function), `help` or
# `help COMMAND`, `guide` (alchem agent-guide) or a written page's path.
FINDABLE = {
    'BigInt': ['syntax values', 'syntax operators', 'syntax maps', 'syntax ranges', 'doc JSON.encode', 'doc JSON.encode!',
               'doc Map', 'doc MapSet', 'doc Integer', 'doc Bitwise', 'guide', 'README.md', 'docs/language-spec.md',
               'docs/stdlib.md', 'docs/elixir-parity.md'],
    'nil': ['syntax values', 'syntax operators', 'syntax if', 'syntax maps', 'syntax option-result', 'guide',
            'README.md', 'docs/language-spec.md', 'docs/stdlib.md'],
    '.exs': ['help', 'help fmt', 'syntax program', 'guide', 'docs/tooling.md'],
    'rescue': ['syntax try', 'doc raise', 'docs/language-spec.md'],
}
LINK = re.compile(r'(?<!\!)\[[^\]]{0,200}\]\(([^)\s]+)\)')
HEADING = re.compile(r'^#{1,6} +(.+?)\s*$', re.M)


def anchors(text):
    """The anchors of a page's headings, as GitHub makes them."""
    seen, found = {}, set(re.findall(r'<a (?:id|name)="([^"]+)">', text))
    for title in HEADING.findall(FENCE.sub('', text)):
        slug = re.sub(r'[^\w\- ]', '', re.sub(r'`|\[([^\]]*)\]\([^)]*\)', lambda m: m.group(1) or '', title).lower()).replace(' ', '-')
        found.add(slug if slug not in seen else f'{slug}-{seen[slug]}')
        seen[slug] = seen.get(slug, 0) + 1
    return found


def link_problems(texts):
    """Links between the pages that lead nowhere, and pages no index leads
    to. texts is {path from the repository's root: text}."""
    problems, leads = [], {page: set() for page in texts}
    for page, text in texts.items():
        for target in LINK.findall(FENCE.sub('', text)):
            if re.match(r'[a-z][a-z0-9+.-]*:', target):
                continue
            path, _, anchor = target.partition('#')
            there = os.path.normpath(os.path.join(os.path.dirname(page), path)) if path else page
            if there not in texts and not (REPOSITORY / there).exists():
                problems.append(f'{page}: the link {target} leads to no file')
            elif anchor and there in texts and anchor not in anchors(texts[there]):
                problems.append(f'{page}: the link {target} leads to no heading of {there}')
            elif there in texts:
                leads[page].add(there)
    reached, queue = {'README.md'}, ['README.md']
    while queue:
        for there in leads.get(queue.pop(), ()):
            if there not in reached:
                reached.add(there)
                queue.append(there)
    for page in sorted(set(texts) - reached):
        problems.append(f'{page}: no page reached from README.md links to it')
    return problems


def page_text(data, page, said=None, texts=None):
    """The text of a page FINDABLE or a claim names; a written page is
    one of texts where they are given."""
    kind, _, name = page.partition(' ')
    if kind == 'syntax':
        return ' '.join(' '.join([t[2]] + t[3] + [source for _, source in t[5]]) for t in data['topics'] if t[0] == name)
    if kind == 'doc':
        return ' '.join(m[2] for m in data['modules'] if m[0] == name) + ' '.join(' '.join(f[2]) + ' ' + f[4] + ' ' + f[5] for f in data['functions'] if f[0] == name)
    if kind == 'help':
        return ' '.join(c[1] + ' ' + c[2] + ' ' + ' '.join(flag[2] for flag in c[3]) for c in data['commands'] if c[0] == name) if name else (said or {}).get('help', '')
    if kind == 'guide':
        return (said or {}).get('guide', ' '.join(data['differences']))
    if texts is not None:
        return texts.get(page)
    if page.endswith('.md') and (REPOSITORY / page).is_file():
        return (REPOSITORY / page).read_text()
    return None


def reference_problems(data, texts):
    """`alchem syntax NAME` and `alchem doc NAME` written anywhere, and the
    see-also names of the topics, that name nothing."""
    topics = {t[0] for t in data['topics']}
    named = {m[0].lower() for m in data['modules']} | {f[0].lower() for f in data['functions']}
    words = {'--all', '--group', '--json', '--search', '--check', '-h'}
    problems = []
    for name, _, _, _, see, _ in data['topics']:
        for other in see:
            if other not in topics and other.lower() not in named:
                problems.append(f'alchem syntax {name}: see also {other}, which is no topic, module or function')
    own = {'spec/guide.json': json.dumps(data, ensure_ascii=False)}
    for page, text in {**own, **texts}.items():
        for kind, name in re.findall(r'alchem (syntax|doc) ([A-Za-z_:][\w.:?!-]*)', text):
            name = name.rstrip('.:')
            if name in words or name.startswith('-') or name in ('Module', 'Module.function', 'file.alc', 'topic', 'NAME', 'TOPIC', 'MODULE', 'CMD') or name.endswith('.alc') or '/' in name:
                continue
            if kind == 'syntax' and name not in topics:
                problems.append(f'{page}: alchem syntax {name} names no topic')
            # A module the library has not is the reader's own, or an
            # example's; a function of a library module must be one.
            modules = {m[0].lower() for m in data['modules']}
            if kind == 'doc' and name.lower() not in named and name.lower().rpartition('.')[0] in modules:
                problems.append(f'{page}: alchem doc {name} names no function of the library')
    return problems


def checker_functions():
    """The names of the library's functions in the checker's table."""
    names = set()
    for line in (ROOT / 'spec/check-data.tsv').read_text().split('\n'):
        if line.startswith('L\t'):
            names.add(line.split('\t')[2])
    return names


def internal(name):
    return name.rpartition('.')[2].startswith('_')


def discover(alchem, data=None, texts=None, known=None, findable=None, bare_allowed=None):
    """What a reader cannot find: a function, topic, module or command an
    index leaves out, a reference or a link that leads nowhere, a page no
    index reaches, a feature its starting pages do not name."""
    data = data or guide()
    problems = []
    if texts is None:
        texts = {page: (REPOSITORY / page).read_text() for page in pages()}
        # The standard gives the numbers these checks hold.
        standard = squeezed(texts['native/docs/testing.md'])
        for said in (f'the most fragments there may be ({FRAGMENTS})', f'the most functions with no example ({NO_EXAMPLE})', f'have none yet ({UNBACKED})'):
            if said not in standard:
                problems.append(f'native/docs/testing.md does not say {said!r}, which is what harness/check_docs.py holds')
    index = asked(alchem, ['syntax'])[1]
    for topic in data['topics']:
        if not re.search(rf'^  {re.escape(topic[0])} ', index, re.M):
            problems.append(f'alchem syntax does not list the topic {topic[0]}')
        if not topic[5]:
            problems.append(f'alchem syntax {topic[0]} has no example')
    modules = asked(alchem, ['doc'])[1]
    full = json.loads(asked(alchem, ['doc', '--all', '--json'])[1] or '[]')
    shown = {m['name']: {f['name'] for f in m['functions'] or []} for m in full}
    for module in data['modules']:
        if not re.search(rf'^  {re.escape(module[0])} ', modules, re.M):
            problems.append(f'alchem doc does not list the module {module[0]}')
    for function in data['functions']:
        if function[0] not in shown.get(function[1], set()):
            problems.append(f'alchem doc {function[1]} does not list {function[0]}')
        if not function[2] or not function[4].strip():
            problems.append(f'alchem doc {function[0]} lacks a signature or a description')
    documented = {f[0] for f in data['functions']}
    known = checker_functions() if known is None else known
    for name in sorted(known - documented):
        if not internal(name) and name not in UNDOCUMENTED:
            problems.append(f'{name} is a library function of spec/check-data.tsv with no entry in spec/guide.json: document it, or list it in UNDOCUMENTED with why')
    for name in sorted(UNDOCUMENTED):
        if name in documented or name not in known:
            problems.append(f'{name} is listed in UNDOCUMENTED and is documented, or is gone: strike it')
    bare = [f for f in data['functions'] if not f[5]]
    bare_allowed = NO_EXAMPLE if bare_allowed is None else bare_allowed
    if len(bare) > bare_allowed:
        problems.append(f'{len(bare)} functions have no example and NO_EXAMPLE allows {bare_allowed}: {[f[0] for f in bare]}')

    def missing(function):
        # A function with no example to run is at least one the compiler knows.
        if function[0] in KNOWN_BY:
            program, said = KNOWN_BY[function[0]]
            outcome = ran(alchem, 'refused', {'example.alc': program}, 'example.alc')
            return said not in outcome[1] + outcome[2]
        name = function[0] if '.' in function[0] else 'Kernel.' + function[0]
        outcome = ran(alchem, 'refused', {'example.alc': f'defmodule Example do\n  def main() do\n    {name}()\n  end\nend\n'}, 'example.alc')
        return re.search(r'undefined function|is not imported|unknown module', outcome[1] + outcome[2]) is not None

    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        for function, gone in zip(bare, pool.map(missing, bare)):
            if gone:
                problems.append(f'alchem doc {function[0]} documents a function the compiler does not know')
    problems += reference_problems(data, texts)
    problems += link_problems(texts)
    said = {'help': asked(alchem, ['help'])[1], 'guide': asked(alchem, ['agent-guide'])[1]}
    for feature, starts in (FINDABLE if findable is None else findable).items():
        for page in starts:
            text = page_text(data, page, said, texts)
            if text is None:
                problems.append(f'{feature}: FINDABLE names the page {page}, which is none')
            elif feature.lower() not in text.lower():
                problems.append(f'{page} does not mention {feature}, and a reader looking for it starts there')
    return problems


# --- claims -------------------------------------------------------------------

def squeezed(text):
    return ' '.join(text.split())


def sentences(text):
    """(start, end) of each sentence of a squeezed text. One ends at a full
    stop before a space: a name may end in ! or ?."""
    found, start = [], 0
    for end in [m.end() for m in re.finditer(r'(?<![. ])\.(?= )', text)] + [len(text)]:
        if text[start:end].strip():
            found.append((start + (text[start:start + 1] == ' '), end))
        start = end
    return found


def statements(data):
    """(page, text) of what a claim can back: the notes of the syntax
    topics, the descriptions alchem doc gives of modules and functions, and
    the differences from Elixir."""
    found = [(f'syntax {topic[0]}', note) for topic in data['topics'] for note in topic[3]]
    found += [(f'doc {module[0]}', module[2]) for module in data['modules']]
    found += [(f'doc {function[0]}', function[4]) for function in data['functions']]
    return found + [('guide', line) for line in data['differences']]


SENDS_ON = re.compile(r'See (also )?alchem (syntax|doc) \S+\.?')


def unbacked(data, claimed):
    """{page: its sentences with words that no phrase of a claim holds}. A
    claim vouches for the words of its phrase, not for the ones around
    them. (A sentence that only sends the reader on is not one: discover
    follows it.)"""
    bound = {}
    for claim in claimed:
        for page, phrases in claim.get('pages', {}).items():
            bound.setdefault(page, []).extend(squeezed(phrase) for phrase in phrases)
    found = {}
    for page, text in statements(data):
        text = squeezed(text)
        words = {i for i, c in enumerate(text) if c.isalnum()}
        for phrase in bound.get(page, []):
            for m in re.finditer(re.escape(phrase), text) if phrase else ():
                words -= set(range(m.start(), m.end()))
        for start, end in sentences(text):
            if not words.isdisjoint(range(start, end)) and not SENDS_ON.fullmatch(text[start:end]):
                found.setdefault(page, []).append(text[start:end])
    return found


def held():
    return json.loads(CLAIMS.read_text())


def listed_unbacked():
    return json.loads(UNBACKED_LIST.read_text())


def unbacked_problems(data, claimed, known, allowed=None):
    """The sentences no claim backs are the ones listed: another is new, or
    its words changed, and comes with a program."""
    allowed = UNBACKED if allowed is None else allowed
    found = unbacked(data, claimed)
    problems = []
    for page in sorted(set(found) | set(known)):
        now, then = found.get(page, []), known.get(page, [])
        problems += [f'{page}: {text!r} is new or changed, and no claim of spec/doc-claims.json holds all of it: run the program it describes and add it as a claim' for text in now if text not in then]
        problems += [f'{page}: {text!r} is listed in spec/doc-unbacked.json, and is gone or has a claim: strike it (--strike)' for text in then if text not in now]
    count = sum(len(texts) for texts in known.values())
    if count > allowed:
        problems.append(f'{count} sentences are not held by a claim and UNBACKED allows {allowed}: back each new one with a program')
    return problems


def strike():
    """Take out of the list the sentences that are gone or have a claim. It
    adds none."""
    found = unbacked(guide(), held())
    kept = {page: [text for text in texts if text in found.get(page, [])] for page, texts in listed_unbacked().items()}
    kept = {page: texts for page, texts in kept.items() if texts}
    UNBACKED_LIST.write_text(json.dumps(kept, indent=1, ensure_ascii=False) + '\n')
    return sum(len(texts) for texts in kept.values())


def claim_problems(alchem, claim, data, said=None):
    """What is wrong with one claim: a phrase that is not on its page, or
    a program that does not give the answer written."""
    problems = []
    name = claim.get('claim', '?')
    for page, phrases in claim.get('pages', {}).items():
        text = page_text(data, page, said)
        if text is None:
            problems.append(f'{name}: {page} is no page')
            continue
        for phrase in phrases:
            if squeezed(phrase) not in squeezed(text):
                problems.append(f'{name}: {page} no longer says {phrase!r}: say what is true there and bind the claim to it, or strike the claim')
    if not claim.get('pages'):
        problems.append(f'{name}: names no page')
    kind, files, entry = laid(claim['program'])
    if 'refused' in claim:
        # alchem check refuses it, or alchem run where the claim says so:
        # a module without main is checked and not run.
        by = 'program' if claim.get('by') == 'run' else 'refused'
        outcome = ran(alchem, kind if kind in ('test', 'script') else by, files, entry, packages=claim.get('packages'), settings=claim.get('settings'))
        if outcome[0] == 0 or claim['refused'] not in outcome[1] + outcome[2]:
            problems.append(f'{name}: the program is to be refused with {claim["refused"]!r}: {said_of(outcome)}')
        return problems
    outcome = ran(alchem, kind, files, entry, packages=claim.get('packages'), settings=claim.get('settings'))
    if 'says' in claim and claim['says'] not in outcome[2]:
        problems.append(f'{name}: the program is to say {claim["says"]!r} on standard error: {outcome[2]!r}')
    if 'fails' in claim:
        if outcome[0] == 0 or claim['fails'] not in outcome[2]:
            problems.append(f'{name}: the program is to fail with {claim["fails"]!r}: {said_of(outcome)}')
    elif outcome[0] != 0:
        problems.append(f'{name}: {said_of(outcome)}')
    if 'prints' in claim and outcome[1] != claim['prints']:
        problems.append(f'{name}: the program prints {outcome[1]!r}, not {claim["prints"]!r}')
    if 'prints_has' in claim and claim['prints_has'] not in outcome[1]:
        problems.append(f'{name}: the program prints {outcome[1]!r}, which lacks {claim["prints_has"]!r}')
    return problems


def elixir_problems(claim):
    """A claim marked elixir is a script Elixir runs to the same output."""
    with tempfile.TemporaryDirectory(prefix='alchem-docs-') as d:
        (Path(d) / 'claim.exs').write_text(claim['program'])
        done = subprocess.run(['elixir', 'claim.exs'], cwd=d, capture_output=True, timeout=120, stdin=subprocess.DEVNULL)
    out = done.stdout.decode('utf-8', 'replace')
    if done.returncode != 0 or out != claim.get('prints', out):
        return [f'{claim.get("claim", "?")}: Elixir gives status {done.returncode} and {out!r}, not {claim.get("prints")!r}']
    return []


def claims(alchem, data=None, listed=None, known=None, elixir=False, allowed=None):
    """What the claims find wrong, and how many sentences none of them backs."""
    data = data or guide()
    listed = held() if listed is None else listed
    known = listed_unbacked() if known is None else known
    said = {'help': asked(alchem, ['help'])[1], 'guide': asked(alchem, ['agent-guide'])[1]}
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        problems = [problem for found in pool.map(lambda claim: claim_problems(alchem, claim, data, said), listed) for problem in found]
        if elixir:
            problems += [problem for found in pool.map(elixir_problems, [c for c in listed if c.get('elixir')]) for problem in found]
    problems += unbacked_problems(data, listed, known, allowed)
    return problems, sum(len(texts) for texts in known.values())


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('alchem', type=Path)
    parser.add_argument('--only', choices=('examples', 'commands', 'discover', 'claims'))
    parser.add_argument('--page')
    parser.add_argument('--elixir', action='store_true', help='also give Elixir the claims and scripts that are Elixir programs')
    parser.add_argument('--strike', action='store_true', help='take the sentences that are gone or have a claim out of spec/doc-unbacked.json, and check nothing')
    args = parser.parse_args()
    if args.strike:
        print(f'{strike()} sentences not held by a claim; set UNBACKED and docs/testing.md to it')
        return
    alchem = args.alchem.resolve()
    failed = []
    if args.only in (None, 'examples'):
        problems, counts = examples(alchem, args.page, elixir=args.elixir)
        failed += problems
        print(f'examples: {counts["run"]} run, {counts["values"]} values shown under alx> lines compared, {counts["refused"]} refused as marked, {len(counts["fragment"])} fragments not run; {len(problems)} wrong', flush=True)
    if args.only in (None, 'commands') and not args.page:
        problems = commands(alchem)
        failed += problems
        print(f'commands: {len(guide()["commands"])} commands and their flags asked of alchem, with the kinds of file each takes; {len(problems)} wrong', flush=True)
    if args.only in (None, 'discover') and not args.page:
        problems = discover(alchem)
        failed += problems
        data = guide()
        print(f'discover: {len(data["topics"])} topics, {len(data["modules"])} modules and {len(data["functions"])} functions listed by their indexes, {len(pages())} pages linked, {len(FINDABLE)} features named where a reader starts; {len(problems)} wrong', flush=True)
    if args.only in (None, 'claims') and not args.page:
        problems, left = claims(alchem, elixir=args.elixir)
        failed += problems
        listed = held()
        by_elixir = f', {sum(1 for c in listed if c.get("elixir"))} of them by Elixir too' if args.elixir else ''
        total = sum(len(sentences(squeezed(text))) for _, text in statements(guide()))
        print(f'claims: {len(listed)} statements held by a program each{by_elixir}; {left} of the {total} sentences of the built-in documentation are not wholly held by one (at most {UNBACKED}); {len(problems)} wrong', flush=True)
    for line in failed:
        print('FAIL ' + line)
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
