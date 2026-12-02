"""What Elixir writes where the frozen Go reference wrote otherwise.

Several gates hold what the Go compiler's programs printed. Where the
native compiler writes a value as Elixir does and the reference did not, a
gate compares what it runs with the reference's text rewritten here
(elixir):

- a map whose keys are all atoms is written as Elixir writes it, as a
  keyword list: %{:a => 1} is %{a: 1};
- the atoms nil, true and false are written alone: :nil is nil;
- the empty atom is quoted, :"".

The rewriting reads brackets and not strings, so it is for the values
programs inspect, wherever they stand in what was printed (inside an
inspected string too).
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


def elixir(text):
    """The reference's text, str or bytes, as Elixir writes its values."""
    if isinstance(text, bytes):
        return elixir(text.decode('utf-8', 'surrogateescape')).encode('utf-8', 'surrogateescape')
    if text is None:
        return None
    return EMPTY.sub(':""', BARE.sub(lambda m: m.group(1), maps(text)))
