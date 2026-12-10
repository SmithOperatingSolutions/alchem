"""Where the native compiler follows Elixir and the pinned Go compiler does
not (docs/elixir-parity.md, "Elixir is the reference"), for the checks that
still run the pinned compiler beside the native one: the macOS corpus
(scripts/verify-darwin.py) and the Windows reference
(scripts/windows-examples.py reference).

- inspect writes a string as Elixir does (\\e, \\d, \\#{, \\uXXXX for the
  invisible characters, <<...>> for one String.printable? refuses), where
  the pinned compiler writes Go's strconv.Quote;
- inspect writes a UTC DateTime with a space, ~U[2026-01-01 00:00:00Z];
- chunk_every keeps the elements behind its last full chunk;
- atoms and maps of atoms are written as Elixir writes them, %{a: 1} and
  nil (harness/elixir_forms.py).

agrees(pinned, native) holds when each line native prints is the pinned
one, with any of its quoted strings written as Elixir writes them (a
quoted string inside one, inspect of inspect, too) and its ~U sigils with
a space.
What cannot be read off the text is in ELIXIR: what Elixir prints for it.
"""
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'harness'))
from elixir_forms import elixir as elixir_values  # noqa: E402
from elixir_forms import started  # noqa: E402,F401

INVISIBLE = [(0xA0, 0xA0), (0x34F, 0x34F), (0x61C, 0x61C), (0x2000, 0x200F), (0x2028, 0x202E),
             (0x205F, 0x2064), (0x2066, 0x2069), (0xFEFF, 0xFEFF), (0xFFF9, 0xFFFC)]
LETTERS = {7: 'a', 8: 'b', 9: 't', 10: 'n', 11: 'v', 12: 'f', 13: 'r', 27: 'e', 127: 'd'}
GO = {'a': 7, 'b': 8, 'f': 12, 'n': 10, 'r': 13, 't': 9, 'v': 11, '\\': 92, '"': 34}

# Examples whose answer is Elixir's and not the pinned compiler's, by name.
ELIXIR = {
    'lib/Enum/Enum.chunk_every/1': b'[[10, 20], [30, 40], ~c"2"]\n[[5, 6, 7], [6, 7, 8], ~c"\\a\\b"]\n',
    # (to_argv writes a string after its switch whatever it says.)
    'lib/OptionParser/OptionParser.to_argv/1': b'["--name", "ada", "--debug", "true", "--color", "false"]\n',
    # (A Duration shows only its non-zero amounts, and its microseconds as
    # {count, digits}, as Elixir's does.)
    # (Alchem's Duration.microseconds gives Elixir's {count, digits}, 6 digits.)
    'lib/Duration/Duration.microseconds/1': b'{3, 6}\n',
    # (URI.new reads RFC 3986 as Erlang's :uri_string does: an escape that is
    # not one is kept in the path, where the reference's Go URLs refused it.)
    'lib/URI/URI.new/1': b'"valid"\n',
    # (JSON.decode gives Elixir's terms, which inspect writes as Elixir does.)
    'lib/JSON/JSON.decode/1': b'{:ok, [1, true]}\n"invalid"\n',
    'lib/JSON/JSON.decode!/1': b'%{"a" => nil}\n',
    'lib/Duration/Duration.from_iso8601/1': b'{:ok, %Duration{year: 2, month: 1, day: 4, hour: 3, minute: 7, second: 1, microsecond: {500000, 1}}}\n"invalid"\n',
}


def _chars(data):
    """(code point, its bytes) per character; None for a byte that is not UTF-8."""
    i = 0
    while i < len(data):
        for width in (1, 2, 3, 4):
            try:
                c = data[i:i + width].decode('utf-8')
            except UnicodeDecodeError:
                continue
            if len(c) == 1:
                yield ord(c), data[i:i + width]
                i += width
                break
        else:
            yield None, data[i:i + 1]
            i += 1


def _printable(data):
    for c, _ in _chars(data):
        if c is None:
            return False
        if not (0x20 <= c <= 0x7E or c in LETTERS or 0xA0 <= c <= 0xD7FF or 0xE000 <= c <= 0xFFFD or 0x10000 <= c <= 0x10FFFF):
            return False
    return True


def quote(data):
    """inspect of the bytes as a string, as Elixir writes it."""
    if not _printable(data):
        return '<<' + ', '.join(str(b) for b in data) + '>>'
    items = list(_chars(data))
    out = ['"']
    for k, (c, piece) in enumerate(items):
        if c in (34, 92):
            out.append('\\' + chr(c))
        elif c == 35 and k + 1 < len(items) and items[k + 1][0] == 123:
            out.append('\\#')
        elif c in LETTERS:
            out.append('\\' + LETTERS[c])
        elif any(a <= c <= b for a, b in INVISIBLE):
            out.append('\\u%04X' % c)
        else:
            out.append(piece.decode())
    out.append('"')
    return ''.join(out)


def _unquote(text, i):
    """The bytes of the Go-quoted string at text[i] and where it ends, or None."""
    out = bytearray()
    j = i + 1
    while j < len(text):
        ch = text[j]
        if ch == '"':
            return bytes(out), j + 1
        if ch == '\n':
            return None
        if ch != '\\':
            out += ch.encode('utf-8', 'surrogateescape')
            j += 1
            continue
        e = text[j + 1] if j + 1 < len(text) else ''
        if e in GO:
            out.append(GO[e])
            j += 2
        elif e in ('x', 'u', 'U'):
            width = {'x': 2, 'u': 4, 'U': 8}[e]
            digits = text[j + 2:j + 2 + width]
            if len(digits) != width or not re.fullmatch(r'[0-9a-fA-F]+', digits):
                return None
            v = int(digits, 16)
            if e == 'x':
                out.append(v)
            else:
                out += chr(v).encode('utf-8', 'surrogatepass')
            j += 2 + width
        else:
            return None
    return None


def elixir(text, nested=False):
    """The text with its Go-quoted strings and ~U sigils as Elixir writes them."""
    text = re.sub(r'(~U\[-?\d{4,}-\d\d-\d\d)T', r'\1 ', text)
    out = []
    i = 0
    while i < len(text):
        got = _unquote(text, i) if text[i] == '"' else None
        if got is None:
            out.append(text[i])
            i += 1
            continue
        data, i = got
        if nested:
            try:
                data = elixir(data.decode('utf-8'), True).encode()
            except UnicodeDecodeError:
                pass
        out.append(quote(data))
    return ''.join(out)


def _pieces(line):
    """The line as text between quoted strings and, for each quoted string,
    the ways it may be written: as the pinned compiler wrote it, as Elixir
    writes it, and with Elixir's writing of a quoted string inside it."""
    line = re.sub(r'(~U\[-?\d{4,}-\d\d-\d\d)T', r'\1 ', line)
    pieces = []
    i = start = 0
    while i < len(line):
        got = _unquote(line, i) if line[i] == '"' else None
        if got is None:
            i += 1
            continue
        pieces.append([line[start:i]])
        token = line[i:got[1]]
        pieces.append(list(dict.fromkeys([token, elixir(token), elixir(token, True)])))
        i = start = got[1]
    pieces.append([line[start:]])
    return pieces


def _matches(pieces, native, k=0, at=0):
    if k == len(pieces):
        return at == len(native)
    return any(native.startswith(way, at) and _matches(pieces, native, k + 1, at + len(way)) for way in pieces[k])


def agrees(pinned, native, name=''):
    """Whether native is what the pinned compiler printed, but where Alchem
    follows Elixir: each quoted string the pinned compiler printed is
    there as it was or as Elixir writes it (a message of the library keeps
    Go's quoting, inspect is Elixir's), and each ~U sigil has its space."""
    if name in ELIXIR:
        return native == ELIXIR[name]
    pinned = elixir_values(pinned)
    if pinned == native:
        return True
    a = pinned.decode('utf-8', 'surrogateescape').split('\n')
    b = native.decode('utf-8', 'surrogateescape').split('\n')
    return len(a) == len(b) and all(x == y or _matches(_pieces(x), y) for x, y in zip(a, b))
