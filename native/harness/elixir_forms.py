"""What Elixir writes where the frozen Go reference wrote otherwise.

Several gates hold what the Go compiler's programs printed. Where the
native compiler writes a value as Elixir does and the reference did not, a
gate compares what it runs with the reference's text rewritten here
(elixir):

- a map whose keys are all atoms is written as Elixir writes it, as a
  keyword list: %{:a => 1} is %{a: 1};
- the atoms nil, true and false are written alone: :nil is nil;
- the empty atom is quoted, :"";
- a list of integers that are all printable is a charlist: [72, 105] is
  ~c"Hi";
- a list of {true, value} and {false, value} pairs is a keyword list, since
  true and false are atoms: [{true, 1}] is [true: 1].

The rewriting reads brackets and not strings, so it is for the values
programs inspect, wherever they stand in what was printed (inside an
inspected string too).

And a few functions give what Elixir's give where the reference's did not
(STARTED): Agent.start and start_link give {:ok, agent}, Task.start and
start_link {:ok, task}, Registry.start_link {:ok, registry}, Task.yield and
shutdown {:ok, value}, {:exit, reason} or nil, and Task.Supervisor's
functions what Elixir's give (start_link {:ok, supervisor}, start_child
{:ok, pid}, children pids, terminate_child :ok), as Registry's do
(register {:ok, pid}, lookup {pid, value} pairs, unregister :ok), and
Logger's (level an atom; the console on standard output, each message after
an empty line), and / (a float, of integers too). A text that calls one is one the
reference's word no longer holds for (started), and a program written for
the reference that binds a name to such a start is given to the compiler
binding the name to what the result holds (bound).
"""
import re

KEY = re.compile(r':([A-Za-z_][A-Za-z0-9_@]*[?!]?)')
BARE = re.compile(r'(?:^|(?<=[\s\[{(])):(nil|true|false)(?![\w?!@])', re.M)
EMPTY = re.compile(r'(?:^|(?<=[\s\[{(])):(?=[,}\])]|$)', re.M)
OPEN = '{[('
CLOSE = '}])'


def closing(text, start):
    """Where the bracket opened at start is closed, or -1."""
    depth = 0
    for i in range(start, len(text)):
        if text[i] in OPEN:
            depth += 1
        elif text[i] in CLOSE:
            depth -= 1
            if depth == 0:
                return i
    return -1


def entries(inner):
    """The entries of a map's text, split at the commas outside brackets."""
    parts, depth, start = [], 0, 0
    for i, c in enumerate(inner):
        if c in OPEN:
            depth += 1
        elif c in CLOSE:
            depth -= 1
        elif depth == 0 and inner.startswith(', ', i):
            parts.append(inner[start:i])
            start = i + 2
    parts.append(inner[start:])
    return parts


def keyword(inner):
    """A map's entries as Elixir writes them when every key is an atom."""
    if not inner:
        return inner
    parts = entries(inner)
    written = []
    for part in parts:
        key, arrow, value = part.partition(' => ')
        found = KEY.fullmatch(key)
        if not arrow or not found:
            return inner
        written.append(f'{found.group(1)}: {value}')
    return ', '.join(written)


def maps(text):
    out, i = [], 0
    while True:
        j = text.find('%{', i)
        if j < 0:
            out.append(text[i:])
            return ''.join(out)
        k = closing(text, j + 1)
        if k < 0:
            out.append(text[i:])
            return ''.join(out)
        out.append(text[i:j])
        out.append('%{' + keyword(maps(text[j + 2:k])) + '}')
        i = k + 1


INTEGERS = re.compile(r'\[(-?\d+(?:, -?\d+)*)\]')
ESCAPES = {7: '\\a', 8: '\\b', 9: '\\t', 10: '\\n', 11: '\\v', 12: '\\f', 13: '\\r', 27: '\\e', 34: '\\"', 92: '\\\\'}


def charlist(found):
    """A list of integers as Elixir writes it: ~c"..." when every one is
    printable (32 to 126, 7 to 13 and 27)."""
    values = [int(v) for v in found.group(1).split(', ')]
    if not all(32 <= v <= 126 or 7 <= v <= 13 or v == 27 for v in values):
        return found.group(0)
    shown = ''.join(ESCAPES.get(v, '\\#' if v == 35 and i + 1 < len(values) and values[i + 1] == 123 else chr(v)) for i, v in enumerate(values))
    return '~c"' + shown + '"'


PAIRED = re.compile(r'\{(?:true|false), ')


def boolean_keywords(text):
    """The reference's text with its lists of {true, value} and {false, value}
    pairs written as Elixir writes them, as keyword lists: true and false
    are atoms."""
    out, i = [], 0
    while i < len(text):
        if text.startswith('[{', i):
            end = closing(text, i)
            pairs = []
            for part in (entries(text[i + 1:end]) if end > 0 else []):
                inner = entries(part[1:-1]) if PAIRED.match(part) and closing(part, 0) == len(part) - 1 else []
                if len(inner) != 2:
                    pairs = []
                    break
                pairs.append(f'{inner[0]}: {boolean_keywords(inner[1])}')
            if pairs:
                out.append('[' + ', '.join(pairs) + ']')
                i = end + 1
                continue
        out.append(text[i])
        i += 1
    return ''.join(out)


def charlists(text):
    """The reference's text, str or bytes, with its lists of printable integers
    written as Elixir writes them (charlist), but in MapSet.new([...]), and
    its lists of {boolean, value} pairs as keyword lists (boolean_keywords).
    Inside an inspected string the charlist's quotes and backslashes are
    escaped as the string's are."""
    if isinstance(text, bytes):
        return charlists(text.decode('utf-8', 'surrogateescape')).encode('utf-8', 'surrogateescape')
    if text is None:
        return None
    text = boolean_keywords(text)
    out, i, quoted = [], 0, False
    while i < len(text):
        c = text[i]
        if quoted and c == '\\':
            out.append(text[i:i + 2]); i += 2; continue
        if c == '"':
            quoted = not quoted
        if c == '[':
            # A MapSet writes its items as a list, never a charlist.
            found = None if text.endswith('MapSet.new(', 0, i) else INTEGERS.match(text, i)
            if found:
                written = charlist(found)
                if quoted and written != found.group(0):
                    written = written.replace('\\', '\\\\').replace('"', '\\"')
                out.append(written); i = found.end(); continue
        out.append(c); i += 1
    return ''.join(out)


def unlaid(text):
    """Text IO.inspect laid out at 80 columns, as Elixir's does, back on one
    line, as the reference wrote it: a line break inside brackets, and the
    spaces after it, are taken out after an opening bracket and before a
    closing one, and are one space after a comma."""
    if isinstance(text, bytes):
        return unlaid(text.decode('utf-8', 'surrogateescape')).encode('utf-8', 'surrogateescape')
    if text is None:
        return None
    out, depth, quoted, i = [], 0, False, 0
    while i < len(text):
        c = text[i]
        if quoted:
            out.append(c)
            if c == '\\' and i + 1 < len(text):
                out.append(text[i + 1]); i += 2; continue
            if c == '"':
                quoted = False
            i += 1; continue
        if c == '"':
            quoted = True
        elif c in '[{(':
            depth += 1
        elif c in ']})':
            depth = max(depth - 1, 0)
        elif c == '\n' and depth > 0:
            j = i + 1
            while j < len(text) and text[j] == ' ':
                j += 1
            before = ''.join(out).rstrip()[-1:]
            out.append('' if before in '[{(' or text[j:j + 1] in ']})' else ' ')
            i = j; continue
        out.append(c); i += 1
    return ''.join(out)


WRAPPED = re.compile(r'(some|ok|error)\(')


def quoted_closing(text, start):
    """Where the bracket opened at start is closed, past the strings within
    it, or -1."""
    depth, i = 0, start
    while i < len(text):
        c = text[i]
        if text.startswith('\\"', i):
            # A string inspected within a string: to its escaped close.
            end = text.find('\\"', i + 2)
            while end > 0 and text[end - 1] == '\\' and text[end - 2:end] == '\\\\':
                end = text.find('\\"', end + 2)
            i = (end + 2) if end >= 0 else len(text)
            continue
        if c == '\\':
            i += 2
            continue
        if c == '"':
            i += 1
            while i < len(text) and text[i] != '"':
                i += 2 if text[i] == '\\' else 1
        elif c in OPEN:
            depth += 1
        elif c in CLOSE:
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


def _closing(text, i, slashes):
    """Where the bracket opened at i closes, strings passed over: a quote
    delimits one where as many backslashes stand before it as before the
    list's own (a list within an inspected string); -1 for none."""
    depth, quoted, k = 0, False, i
    while k < len(text):
        c = text[k]
        if c == '"':
            n = 0
            while k - n - 1 >= 0 and text[k - n - 1] == '\\':
                n += 1
            if n == slashes:
                quoted = not quoted
        elif not quoted:
            if c in '([{':
                depth += 1
            elif c in ')]}':
                depth -= 1
                if depth == 0:
                    return k
        k += 1
    return -1


def _parts(text, slashes):
    """text apart at its commas outside brackets and strings."""
    parts, depth, quoted, start = [], 0, False, 0
    for k, c in enumerate(text):
        if c == '"':
            n = 0
            while k - n - 1 >= 0 and text[k - n - 1] == '\\':
                n += 1
            if n == slashes:
                quoted = not quoted
        elif not quoted:
            if c in '([{':
                depth += 1
            elif c in ')]}':
                depth -= 1
            elif c == ',' and depth == 0:
                parts.append(text[start:k]); start = k + 1
    parts.append(text[start:])
    return [part.strip() for part in parts]


def keyworded(text):
    """A list of {:ok, x} and {:error, e} alone as Elixir writes it, a
    keyword list: [ok: 1, error: "bad"]. Lists within it first."""
    out, i = [], 0
    while i < len(text):
        if text[i] == '[':
            slashes = 0
            while i - slashes - 1 >= 0 and text[i - slashes - 1] == '\\':
                slashes += 1
            # The quotes within are escaped as those around the list are.
            before = text.rfind('"', 0, i)
            level = 0
            while before - level - 1 >= 0 and text[before - level - 1] == '\\':
                level += 1
            inside = before >= 0 and text.count('"', 0, i) % 2 == 1
            marks = 2 * level + 1 if inside else 0
            close = _closing(text, i, marks)
            if close > i and text[close] == ']':
                inner = keyworded(text[i + 1:close])
                items = _parts(inner, marks) if inner.strip() else []
                keys = []
                for item in items:
                    m = re.match(r'\{:(ok|error), (.*)\}$', item, re.S)
                    if not m or _closing(item, 0, marks) != len(item) - 1 or len(_parts(m.group(2), marks)) != 1:
                        keys = None
                        break
                    keys.append(m.group(1) + ': ' + m.group(2))
                out.append('[' + (', '.join(keys) if keys else inner) + ']')
                i = close + 1
                continue
        out.append(text[i]); i += 1
    return ''.join(out)


def ended(status):
    """The status of a run the reference ended with status: a program that
    fails (an uncaught raise, throw or exit, a failed assert, a value that
    does not match) ends with 1, as Elixir's scripts end, where the
    reference ended it with 2. No recorded program ends with 2 otherwise."""
    return 1 if status == 2 else status


def options(text):
    """The reference's options and results as Elixir writes them: some(x) is
    x and none nil, ok(x) is {:ok, x} and error(e) {:error, e}, wherever
    they stand (inside an inspected string too, or one right after another,
    as inspect(a) <> inspect(b) writes them)."""
    if isinstance(text, bytes):
        return options(text.decode('utf-8', 'surrogateescape')).encode('utf-8', 'surrogateescape')
    if text is None:
        return None
    out, i, after = [], 0, False
    while i < len(text):
        before = text[i - 1] if i > 0 else ' '
        free = after or not (before.isalnum() or before in '_.:@')
        m = WRAPPED.match(text, i)
        if m and free:
            close = quoted_closing(text, m.end() - 1)
            if close >= 0:
                inner = options(text[m.end():close])
                word = m.group(1)
                out.append(inner if word == 'some' else '{:' + word + ', ' + inner + '}')
                i, after = close + 1, True
                continue
        if free and before not in '"/' and text.startswith('none', i):
            rest = text[i + 4:]
            # Not a word of a sentence, none was, nor a name, none.txt.
            prose = rest[:1] in (' ', '.', '-', "'") and rest[1:2].isalpha() and not rest[1:].startswith(('none', 'nil', 'some(', 'ok(', 'error(', 'true', 'false'))
            if (not (rest[:1].isalnum() or rest[:1] in ('_', '(', '?', '!')) and not prose) or rest.startswith(('none', 'some(', 'ok(', 'error(')):
                out.append('nil')
                i, after = i + 4, True
                continue
        out.append(text[i]); i += 1; after = False
    return keyworded(''.join(out))


def tested(text):
    """options of what a test run printed, but a test's name and a failure's
    right: string, which the test file wrote as it is."""
    if isinstance(text, bytes):
        return tested(text.decode('utf-8', 'surrogateescape')).encode('utf-8', 'surrogateescape')
    if text is None:
        return None
    kept = re.compile(r'\s*(right: +"|\d+\) test |at test )')
    return ''.join(line if kept.match(line) else options(line) for line in text.splitlines(keepends=True))


def differ(seen, wanted):
    """The first lines that differ between two outputs, for a gate's
    message."""
    def lines(v):
        if isinstance(v, (tuple, list)):
            return [x for part in v for x in lines(part)]
        if isinstance(v, bytes):
            v = v.decode('utf-8', 'replace')
        return str(v).split('\n')
    return [(a, b) for a, b in zip(lines(seen), lines(wanted)) if a != b][:3]


def optioned(value):
    """options of each text a value holds: in tuples, lists and dicts, as
    gates keep what was printed."""
    if isinstance(value, (str, bytes)):
        return options(value)
    if isinstance(value, tuple):
        return tuple(optioned(v) for v in value)
    if isinstance(value, list):
        return [optioned(v) for v in value]
    if isinstance(value, dict):
        return {k: optioned(v) for k, v in value.items()}
    return value


FAR_DATE = re.compile(r'Date\.new!\((-?\d+), (-?\d+), (-?\d+)\)')
FAR_NAIVE = re.compile(r'NaiveDateTime\.new!\((-?\d+), (-?\d+), (-?\d+), (-?\d+), (-?\d+), (-?\d+), \{(-?\d+), (-?\d+)\}\)')
FAR_UTC = re.compile(r'#DateTime<(-?\d{5,}-[^<> ]+ [^<> ]+Z)>')


def padded(value, width):
    """An integer in at least width characters, zeros after its sign, as
    the reference wrote the fields of a date (Go's %0Nd)."""
    return ('-' if value < 0 else '') + str(abs(value)).rjust(width - (value < 0), '0')


def sigiled(text):
    """What alchem prints, str or bytes, with its dates of a year of more
    than four digits written as the reference wrote them, in a sigil. Elixir
    has no sigil for such a year, and inspect writes what Elixir does: the
    call that makes the date, Date.new!(10000, 1, 1) and
    NaiveDateTime.new!(10000, 1, 1, 0, 0, 0, {0, 0}), and a UTC DateTime as
    #DateTime<10000-01-01 00:00:00Z>. A gate that holds the reference's
    text of dates moved that far (harness/speed.py) compares it with this.
    The microseconds were written as the first precision characters, six at
    most, of the value in six digits."""
    if isinstance(text, bytes):
        return sigiled(text.decode('utf-8', 'surrogateescape')).encode('utf-8', 'surrogateescape')
    def day(year, month, date):
        return f'{padded(year, 5 if year < 0 else 4)}-{padded(month, 2)}-{padded(date, 2)}'
    def naive(found):
        year, month, date, hour, minute, second, value, precision = map(int, found.groups())
        fraction = '.' + padded(value, 6)[:min(precision, 6)] if precision > 0 else ''
        return f'~N[{day(year, month, date)} {padded(hour, 2)}:{padded(minute, 2)}:{padded(second, 2)}{fraction}]'
    text = FAR_DATE.sub(lambda found: '~D[' + day(*map(int, found.groups())) + ']', text)
    return FAR_UTC.sub(lambda found: '~U[' + found.group(1) + ']', FAR_NAIVE.sub(naive, text))


def elixir(text):
    """The reference's text, str or bytes, as Elixir writes its values."""
    if isinstance(text, bytes):
        return elixir(text.decode('utf-8', 'surrogateescape')).encode('utf-8', 'surrogateescape')
    if text is None:
        return None
    # (A list of options is no charlist: options after charlists.)
    return options(unoptioned(text))


def unoptioned(text):
    """elixir but for options and results."""
    if isinstance(text, bytes):
        return unoptioned(text.decode('utf-8', 'surrogateescape')).encode('utf-8', 'surrogateescape')
    if text is None:
        return None
    return charlists(EMPTY.sub(':""', BARE.sub(lambda m: m.group(1), maps(text))))


def elixir_tested(text):
    """elixir of what a test run printed, a failure's right: value as the
    test file wrote it (tested)."""
    if isinstance(text, bytes):
        return elixir_tested(text.decode('utf-8', 'surrogateescape')).encode('utf-8', 'surrogateescape')
    if text is None:
        return None
    return tested(charlists(EMPTY.sub(':""', BARE.sub(lambda m: m.group(1), maps(text)))))


STARTED = re.compile(r'(?<![\w.])(?:Agent\.start(?:_link)?|Task\.start(?:_link)?|Task\.yield|Task\.shutdown|Task\.async_stream|Registry\.\w+|Task\.Supervisor\.\w+|Logger\.\w+|File\.(?:read|read_binary|read_link|write|append|rm|rm_rf|rmdir|mkdir|mkdir_p|cd|cwd|cp|cp_r|copy|rename|touch|ln|ln_s|ls|stat|lstat|open|sync|chmod|chown|chgrp|write_stat))\(')
AGENT = re.compile(r'^(\s*)(?:\{:ok, ([a-z_]\w*)\}|([a-z_]\w*)) = (Agent\.start(?:_link)?\()', re.M)
TYPED = re.compile(r'^(\s*)([a-z_]\w*): (agent|registry)\[([^\n=]*)\] = ((?:Agent\.start(?:_link)?|Registry\.start_link)\([^\n]*)$', re.M)
TASK = re.compile(r'^(\s*)([a-z_]\w*)(?:: task\[[^\n=]*\])? = (Task\.start(?:_link)?\()', re.M)


# What is not code in a text, for the search of a division: strings,
# comments, sigils and captures written name/arity.
HIDDEN = re.compile(r'"(?:[^"\\]|\\.)*"|#[^\n]*|~[a-zA-Z](?:/[^/\n]*/|\([^)\n]*\)|\[[^\]\n]*\]|\{[^}\n]*\}|\|[^|\n]*\||<[^>\n]*>)|&[\w.?!]+/\d+')


# OptionParser's parse written as Elixir's, with strict:, switches: or
# aliases:: each value of its switch's type, where the reference's was text.
SWITCHES = re.compile(r'\b(?:strict|switches): \[')


# A version's pre-release holds a number as an integer and inspect writes
# a version as Elixir's does, where the reference's held and wrote text.
VERSIONS = re.compile(r'\bVersion\.parse|%Version\{')


# A URI's path is nil where there is none, as Elixir's, an option where the
# reference's was text: a URI written with its path as text is not one.
URI_PATH = re.compile(r'%URI\{[^}]*\bpath: "')


def started(text):
    """Whether a text calls a function whose result follows Elixir where the
    reference's did not, or divides: / gives a float, as Elixir's, where the
    reference's divided integers to an integer; or that expects the
    reference's failure of Map.fetch!, "map key not found", where Elixir's
    KeyError names the key and the map; or writes a URI's path as text."""
    return 'map key not found' in text or bool(STARTED.search(text)) or bool(SWITCHES.search(text)) or bool(VERSIONS.search(text)) or bool(URI_PATH.search(text)) or '/' in HIDDEN.sub('', text)


def bound(text):
    """A program written for the reference, with each name bound to the
    start of an agent, a task or a registry bound to what the start gives
    beside :ok, as the compiler reads it: the variant the front end makes of
    {:ok, name} (tools/alchem-tagged.alc), or a tuple."""
    text = AGENT.sub(lambda m: f'{m[1]}GenServer.On_start__tagged.ok__1({m[2] or m[3]}) = {m[4]}', text)
    text = TASK.sub(r'\1{_, \2} = \3', text)
    return TYPED.sub(r'\1started_\2: GenServer.On_start__tagged[\3[\4]] = \5\n\1GenServer.On_start__tagged.ok__1(\2) = started_\2', text)


def matched(text):
    """A program written for the reference with each name bound to the start
    of an agent, a task or a registry matched to {:ok, name}, as Elixir
    writes it."""
    text = re.sub(r'^(\s*)([a-z_]\w*) = ((?:Agent|Task)\.start(?:_link)?\()', r'\1{:ok, \2} = \3', text, flags=re.M)
    return re.sub(r'^(\s*)([a-z_]\w*): registry\[([^\n=]*)\] = (Registry\.start_link\([^\n]*)$', r'\1started_\2: GenServer.on_start[registry[\3]] = \4\n\1{:ok, \2} = started_\2', text, flags=re.M)


def rebundled(bundle, change):
    """A bundle (tools/alchem-bundle.alc: "#alchem-bundle N", a line
    "# length path" for each file, then the files) with change made to the
    text of each file."""
    first, rest = bundle.split(b'\n', 1)
    count = int(first.split()[1])
    lines = rest.split(b'\n', count)
    heads, body = lines[:count], lines[count]
    files, at = [], 0
    for head in heads:
        _, size, path = head.split(b' ', 2)
        files.append((path, body[at:at + int(size)]))
        at += int(size)
    files = [(path, change(text.decode('utf8', 'surrogateescape')).encode('utf8', 'surrogateescape')) for path, text in files]
    return first + b'\n' + b''.join(b'# %d %s\n' % (len(text), path) for path, text in files) + b''.join(text for _, text in files)
