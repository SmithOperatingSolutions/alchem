#!/usr/bin/env python3
"""JSON: every program runs as the pinned compiler runs it, but that text
is read as Elixir's JSON.decode reads it and a decoded value is written as
Elixir's term (runs 1 to 11, 13 and 14 print what the native compiler
prints, each string the programs hold decoded as Elixir 1.20.5 decodes
it, and those programs Elixir runs printing what it prints, but for an
integer past 64 bits; text that is not UTF-8 is no longer written in runs
1, 2 and 8, as Elixir refuses it), that a map
whose keys are tuples is not written, as in Elixir (the first run), a
date or time is written as its ISO 8601 text, as Elixir's JSON writes it,
where the pinned compiler wrote an object (iso), and a string's escapes
are Elixir's (go_escaped; one long string is compared with Elixir's text).

A program that fails ends with status 1, as Elixir's scripts do, where the
reference's ended with 2 (elixir_forms.ended)."""
from pathlib import Path
import re
import subprocess
import sys
import tempfile
from elixir_forms import elixir, ended


CALENDAR = re.compile(rb'\{\s*(?:"year":\s*(-?\d+),\s*"month":\s*(\d+),\s*"day":\s*(\d+))?,?\s*(?:"hour":\s*(\d+),\s*"minute":\s*(\d+),\s*"second":\s*(\d+),\s*"microsecond":\s*\[\s*(\d+),\s*(\d+)\s*\])?\s*(?:,\s*"time_zone":\s*"([^"]*)",\s*"utc_offset":\s*(-?\d+))?\s*\}')


def iso(m):
    """A date or time the pinned compiler wrote as an object, as Elixir's
    JSON writes it: its ISO 8601 text."""
    year, month, day, hour, minute, second, usec, digits, zone, offset = m.groups()
    if year is None and hour is None:return m.group(0)
    date = (b'-' if year.startswith(b'-') else b'') + year.lstrip(b'-').rjust(4, b'0') + b'-' + month.rjust(2, b'0') + b'-' + day.rjust(2, b'0') if year is not None else b''
    if hour is None:return b'"' + date + b'"'
    fraction = b'.' + usec.rjust(6, b'0')[:int(digits)] if int(digits) > 0 else b''
    time = hour.rjust(2, b'0') + b':' + minute.rjust(2, b'0') + b':' + second.rjust(2, b'0') + fraction
    if zone is None:return b'"' + (date + b'T' if date else b'') + time + b'"'
    o = int(offset)
    tail = b'Z' if o == 0 and zone == b'Etc/UTC' else (b'+' if o >= 0 else b'-') + f'{abs(o) // 3600:02d}:{abs(o) % 3600 // 60:02d}'.encode()
    return b'"' + date + b'T' + time + tail + b'"'


# An escape of a JSON string the pinned compiler wrote as Go's json.Marshal
# does: <, >, & and U+2028, U+2029 escaped, and \u00XX of lower-case
# digits. Elixir's JSON writes the first as they are and the digits in
# upper case. (An escape whose backslash is itself escaped, in the text of
# a decode's error, is not one.)
GO_ESCAPED = re.compile(rb'(?<!\\)\\u(003c|003e|0026|2028|2029|00[0-9a-f]{2})')
UNESCAPED = {b'003c': b'<', b'003e': b'>', b'0026': b'&', b'2028': '\u2028'.encode(), b'2029': '\u2029'.encode()}


def go_escaped(m):
    """A JSON escape of the pinned compiler as Elixir's JSON writes it."""
    code = m.group(1)
    return UNESCAPED.get(code, b'\\u' + code.upper())


def AS_ELIXIR(out):
    """What the pinned compiler printed, as Elixir writes it: an atom it
    quotes, too (scripts/windows-examples.py), a date or time as its ISO
    8601 text, where the pinned compiler wrote an object (iso), and a JSON
    string's escapes as Elixir's JSON writes them (go_escaped)."""
    made = CALENDAR.sub(iso, out.replace(b'ok(:hello world)', b'ok(:"hello world")'))
    return elixir(b'\n'.join(line if inspected(line) else GO_ESCAPED.sub(go_escaped, line) for line in made.split(b'\n')))


def inspected(line):
    """Whether a line is a value inspect wrote, a decode's result, whose
    strings inspect escapes as Elixir's does, and not JSON text."""
    return b'JSON.' in line or line.startswith((b'{:', b'ok(', b'error(', b'some(', b'none'))

# (program, status, standard output, standard error, environment, standard input) as the pinned compiler runs it (but as the docstring says),
# but for the floats of runs 1, 8, 9 and 12: written as Elixir's JSON writes them (1.0, 1.0e-7), where the
# pinned compiler wrote Go's (1, 1e-07), so their round trips of floats hold (true where it printed false).
RUNS=[('defmodule Main do\n'
  '  def main() do\n'
  '    IO.puts(JSON.encode!(%{{1, "a"} => "a", {0, "b"} => "b"}))\n'
  '  end\n'
  'end\n',
  2,
  b'',
  b'<stdin>:3:13: protocol String.Chars not implemented for Tuple\n\nGot value:\n\n    {0, "b"}\n\n  at Main.main (<stdin>:3)\n',
  {},
  b''),
 ('defmodule Main do\n'
  '  struct P do\n'
  '    x: integer\n'
  '    name: string\n'
  '    tags: list[atom]\n'
  '    opt: option[float]\n'
  '  end\n'
  '  type Shape do\n'
  '    dot\n'
  '    circle(r: float)\n'
  '    rect(w: integer, h: integer)\n'
  '  end\n'
  '  def main() do\n'
  '    IO.puts(JSON.encode!(1..3))\n'
  '    IO.puts(JSON.encode!(1..10//3))\n'
  '    IO.puts(JSON.encode!(~D[2024-01-02]))\n'
  '    IO.puts(JSON.encode!(~T[10:11:12.5]))\n'
  '    IO.puts(JSON.encode!(~N[2024-01-02 10:11:12]))\n'
  '    IO.puts(JSON.encode!(~U[2024-01-02 10:11:12Z]))\n'
  '    IO.puts(JSON.encode!(MapSet.new([3, 1, 2])))\n'
  '    IO.puts(JSON.encode!(%P{x: 1, name: "a<b>&\u2028'
  '\\x01\\n\\t\\b\\f\\r\\"\\\\/é\\x7f", tags: [:a, :b], opt: none}))\n'
  '    IO.puts(JSON.encode!([Shape.dot, Shape.circle(1.5), Shape.rect(1, 2)]))\n'
  '    IO.puts(JSON.encode!({some(1), some(some(2))}))\n'
  '    r: result[integer, string] = ok(1)\n'
  '    IO.puts(JSON.encode!(r))\n'
  '    IO.puts(JSON.encode!(%{1 => "a", 2 => "b", 10 => "c"}))\n'
  '    IO.puts(JSON.encode!(Map.keys(%{1.5 => "a"})))\n'
  '    IO.puts(JSON.encode!(%{1.5 => "a", 2.0 => "b", 1.0e20 => "c"}))\n'
  '    IO.puts(JSON.encode!(%{true => "a", false => "b"}))\n'
  '    IO.puts(JSON.encode!(%{:b => 1, :a => 2}))\n'
  '    IO.puts(JSON.encode!([1.0, 1.5, 100000.0, 1000000.0, 1.0e20, 1.0e21, 1.0e22, 0.0001, 0.00001, 123456789.0, 1.0e-7, -0.0, 12345678.9, 5.0e-324, '
  '1.7976931348623157e308, 0.1, 1.0e6, 123456.7]))\n'
  '    e: list[integer] = []\n'
  '    m: map[string, integer] = %{}\n'
  '    IO.puts(JSON.encode!(%{"k" => [1, 2], "a" => e}, [pretty: true]))\n'
  '    IO.puts(JSON.encode!({e, %{"a" => m}, [e], "s", m}, [pretty: true]))\n'
  '    IO.puts(JSON.encode!(5, [pretty: false]))\n'
  '    f = fn(x: integer): integer do x end\n'
  '    IO.puts(inspect(JSON.encode({1, f})))\n'
  '    IO.puts(inspect(JSON.encode([some(f)])))\n'
  '    IO.puts(inspect(JSON.encode(~r/a/)))\n'
  '    IO.puts(inspect(JSON.encode("x")))\n'
  '    IO.puts(JSON.encode!(JSON.list([JSON.null, JSON.float(2.0), JSON.string("é"), JSON.object(%{"b" => JSON.integer(1), "a" => '
  'JSON.boolean(false)})])))\n'
  '    IO.puts(JSON.encode!({JSON.null, [JSON.integer(1)]}))\n'
  '    IO.puts(JSON.encode!("\\xc3\\xa9 ok \\xe2\\x82\\xac"))\n'
  '    IO.puts(JSON.encode!(Stream.map([1], fn x -> x end)))\n'
  '  end\n'
  'end\n',
  2,
  b'{"first":1,"last":3,"step":1}\n{"first":1,"last":10,"step":3}\n"2024-01-02"\n"10:11:12.5"\n"2024-01-02T10:11:12"\n"2024-01-02T10:11:12Z"\n[1,2'
  b',3]\n{"x":1,"name":"a<b>&\xe2\x80\xa8\\u0001\\n\\t\\b\\f\\r\\"\\\\/\xc3\xa9\x7f","tags":["a","b"],"opt":null}\n["dot",{"circle":[1.5]},{"rect":[1'
  b',2]}]\n[1,2]\n{"ok":[1]}\n{"1":"a","2":"b","10":"c"}\n[1.5]\n{"1.5":"a","2.0":"b","1.0e20":"c"}\n{"false":"b","true":"a"}\n{"a":2,"b":1}\n[1.0,1'
  b'.5,1.0e5,1.0e6,1.0e20,1.0e21,1.0e22,0.0001,1.0e-5,123456789.0,1.0e-7,-0.0,12345678.9,5.0e-324,1.7976931348623157e308,0.1,1.0e6,123456.7]\n{\n  "a"'
  b': [],\n  "k": [\n    1,\n    2\n  ]\n}\n[\n  [],\n  {\n    "a": {}\n  },\n  [\n    []\n  ],\n  "s",\n  {}\n]\n5\n{:error, "#Function<> cannot be w'
  b'ritten as JSON"}\n{:error, "#Function<> cannot be written as JSON"}\n{:error, "#Regexp<> cannot be written as JSON"}\n{:ok, "\\"x\\""}\n[null,2.0,'
  b'"\xc3\xa9",{"a":false,"b":1}]\n[null,[1]]\n"\xc3\xa9 ok \xe2\x82\xac"\n',
  b'<stdin>:45:13: #Function<> cannot be written as JSON\n  at Main.main (<stdin>:45)\n',
  {},
  b''),
 ('defmodule Main do\n'
  '  def main() do\n'
  '    IO.puts(JSON.encode!("\\xc3\\xa9 ok \\xe2\\x82\\xac"))\n'
  '    IO.puts(JSON.encode!(JSON.string("\\xc3\\xa9 ok \\x7f \\u2029")))\n'
  '    IO.puts(inspect(JSON.decode("\\"\\xff ok \\xe2\\x82\\"")))\n'
  '    IO.puts(inspect(JSON.decode("1e999")))\n'
  '    IO.puts(inspect(JSON.decode("-1e999")))\n'
  '    IO.puts(inspect(JSON.decode("1e-999")))\n'
  '    IO.puts(inspect(JSON.decode("[9223372036854775807, 9223372036854775808, -9223372036854775808, -9223372036854775809, -0, 0.0, -0.0, 1E2, '
  '1.5e+3]")))\n'
  '    IO.puts(inspect(JSON.encode(JSON.decode!("1e999"))))\n'
  '    IO.puts(inspect(JSON.encode([JSON.decode!("-1e999")])))\n'
  '    IO.puts(inspect(JSON.decode("\\"\\\\ud83d\\\\ude00 \\\\ud83d x \\\\ude00 \\\\ud83d\\\\u0041 \\\\u00e9\\\\u0000\\"")))\n'
  '    IO.puts(inspect(JSON.decode(" 1 ] x")))\n'
  '    IO.puts(inspect(JSON.decode("1 2")))\n'
  '    IO.puts(inspect(JSON.decode("")))\n'
  '    IO.puts(inspect(JSON.decode("  \\n")))\n'
  '    IO.puts(inspect(JSON.decode("[1,")))\n'
  '    IO.puts(inspect(JSON.decode("tru")))\n'
  '    IO.puts(inspect(JSON.decode("trux")))\n'
  '    IO.puts(inspect(JSON.decode("[1,]")))\n'
  '    IO.puts(inspect(JSON.decode("{\\"a\\":1,}")))\n'
  '    IO.puts(inspect(JSON.decode("{\\"a\\" 1}")))\n'
  '    IO.puts(inspect(JSON.decode("{\\"a\\":1 \\"b\\"}")))\n'
  '    IO.puts(inspect(JSON.decode("{a:1}")))\n'
  '    IO.puts(inspect(JSON.decode("[1 2]")))\n'
  '    IO.puts(inspect(JSON.decode("[01]")))\n'
  '    IO.puts(inspect(JSON.decode("[-]")))\n'
  '    IO.puts(inspect(JSON.decode("[1.]")))\n'
  '    IO.puts(inspect(JSON.decode("[1e]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"a\\nb\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\x\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\u12G4\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("\\x00")))\n'
  '    IO.puts(inspect(JSON.decode("\\xe9")))\n'
  '    IO.puts(inspect(JSON.decode("\\xa0")))\n'
  '    IO.puts(inspect(JSON.decode("\\x7f")))\n'
  '    IO.puts(inspect(JSON.decode("\'")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("\\\\")))\n'
  '    IO.puts(inspect(JSON.decode("{\\"a\\":1,\\"a\\":2,\\"b\\":[]}")))\n'
  '    IO.puts(inspect(JSON.decode("nul")))\n'
  '    IO.puts(inspect(JSON.decode("[nulx]")))\n'
  '    IO.puts(inspect(JSON.decode("[fals0]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate("[", 10000) <> String.duplicate("]", 10000)) == JSON.decode("[]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate("[", 10001))))\n'
  '    IO.puts(inspect(JSON.decode!("[1, 2.5, \\"x\\", null, true, {\\"k\\": {}}]")))\n'
  '    IO.puts(inspect(JSON.decode!("{")))\n'
  '  end\n'
  'end\n',
  2,
  b'"\xc3\xa9 ok \xe2\x82\xac"\n"\xc3\xa9 ok \x7f \xe2\x80\xa9"\n{:error, {:invalid_byte, 1, 255}}\n{:error, {:unexpected_sequence, 0, "1.0e999"}}\n{'
  b':error, {:unexpected_sequence, 0, "-1.0e999"}}\n{:ok, 0.0}\n{:ok, [9223372036854775807, 9.223372036854776e18, -9223372036854775808, -9.22337203685'
  b'4776e18, 0, 0.0, -0.0, 100.0, 1500.0]}\n',
  b'<stdin>:10:33: unexpected sequence "1.0e999" at position (byte offset) 0\n  at Main.main (<stdin>:10)\n',
  {},
  b''),
 ('defmodule Main do\n'
  '  def main() do\n'
  '    Enum.each(["}", "]", "{\\"a\\":}", "[}", "{]", "[1}", "{\\"a\\":1]", ",", ", ", ":1", " : ", "[,1]", "[:1]", "{,}", "{\\"a\\",1}", '
  '"{\\"a\\"::1}", "\\"\\\\u12\\"", "\\"\\\\u12", "\\"\\\\ud83d\\\\u12\\"", "\\"\\\\", "\\"\\\\u00e9\\\\ud800\\"", "é", "\\xe2\\x82\\xac", "\\u00a0", '
  '"\\u2028", "[\\u{1F600}]", "\\"a`b\\\\q\\"", "1 }", "1 ,", "1 :", "1\\x00", "[1]]", "[1],", "-", "1.", "1e", "1e+", "0x", "[0x]", "[1.e]", "[.5]", '
  '"[+1]", "-x", "[\\"\\t\\"]", "[\\"\\x7f\\"]", "\\"\\x01\\"", "[1] 2", "tru", "t", "n", "nulll", "truefalse", "[tRue]", "NaN", '
  '"\\"\\\\u00E9\\\\u000a\\\\/\\"", "[1 ,2 , 3 ]", "{ \\"a\\" : 1 , \\"b\\" : [ ] }", "\\t\\r\\n 7 \\t\\r\\n", "\\v1", "[\\"\\\\ud83d\\\\ude00\\", '
  '\\"\\\\ude00\\\\ud83d\\", \\"\\\\uD83D\\\\uDE00\\"]", "123456789012345678901234567890", "0.1e-2", "-0.0e0", "1E400", "-1E400", "4.9e-324", '
  '"2.5e-324", "1e-400", "00", "-01", "1.0", "100", "[[[[[[[[]]]]]]]]", "{\\"\\":{\\"\\":{}}}", '
  '"\\"\\\\u0000\\\\u001f\\\\u007f\\\\u0080\\\\uffff\\""], fn t -> IO.puts(inspect(JSON.decode(t))) end)\n'
  '  end\n'
  'end\n',
  0,
  b'{:error, {:invalid_byte, 0, 125}}\n{:error, {:invalid_byte, 0, 93}}\n{:error, {:invalid_byte, 5, 125}}\n{:error, {:invalid_byte, 1, 125}}\n{:err'
  b'or, {:invalid_byte, 1, 93}}\n{:error, {:invalid_byte, 2, 125}}\n{:error, {:invalid_byte, 6, 93}}\n{:error, {:invalid_byte, 0, 44}}\n{:error, {:i'
  b'nvalid_byte, 0, 44}}\n{:error, {:invalid_byte, 0, 58}}\n{:error, {:invalid_byte, 1, 58}}\n{:error, {:invalid_byte, 1, 44}}\n{:error, {:invalid_b'
  b'yte, 1, 58}}\n{:error, {:invalid_byte, 1, 44}}\n{:error, {:invalid_byte, 4, 44}}\n{:error, {:invalid_byte, 5, 58}}\n{:error, {:unexpected_end, 6'
  b'}}\n{:error, {:unexpected_end, 5}}\n{:error, {:unexpected_end, 12}}\n{:error, {:unexpected_end, 2}}\n{:error, {:unexpected_end, 14}}\n{:error, {:'
  b'invalid_byte, 0, 195}}\n{:error, {:invalid_byte, 0, 226}}\n{:error, {:invalid_byte, 0, 194}}\n{:error, {:invalid_byte, 0, 226}}\n{:error, {:inva'
  b'lid_byte, 1, 240}}\n{:error, {:invalid_byte, 5, 113}}\n{:error, {:invalid_byte, 1, 32}}\n{:error, {:invalid_byte, 1, 32}}\n{:error, {:invalid_by'
  b'te, 1, 32}}\n{:error, {:invalid_byte, 1, 0}}\n{:error, {:invalid_byte, 3, 93}}\n{:error, {:invalid_byte, 3, 44}}\n{:error, {:unexpected_end, 1}}'
  b'\n{:error, {:unexpected_end, 2}}\n{:error, {:unexpected_end, 2}}\n{:error, {:unexpected_end, 3}}\n{:error, {:invalid_byte, 1, 120}}\n{:error, {:i'
  b'nvalid_byte, 2, 120}}\n{:error, {:invalid_byte, 3, 101}}\n{:error, {:invalid_byte, 1, 46}}\n{:error, {:invalid_byte, 1, 43}}\n{:error, {:invalid'
  b'_byte, 1, 120}}\n{:error, {:invalid_byte, 2, 9}}\n{:ok, ["\\d"]}\n{:error, {:invalid_byte, 1, 1}}\n{:error, {:invalid_byte, 3, 32}}\n{:error, {:un'
  b'expected_end, 3}}\n{:error, {:unexpected_end, 1}}\n{:error, {:unexpected_end, 1}}\n{:error, {:invalid_byte, 4, 108}}\n{:error, {:invalid_byte, 4'
  b', 102}}\n{:error, {:invalid_byte, 2, 82}}\n{:error, {:invalid_byte, 0, 78}}\n{:ok, "\xc3\xa9\\n/"}\n{:ok, [1, 2, 3]}\n{:ok, %{"a" => 1, "b" => ['
  b']}}\n{:ok, 7}\n{:error, {:invalid_byte, 0, 11}}\n{:error, {:unexpected_sequence, 18, "\\\\ude00"}}\n{:ok, 1.2345678901234568e29}\n{:ok, 0.001}\n'
  b'{:ok, -0.0}\n{:error, {:unexpected_sequence, 0, "1.0e400"}}\n{:error, {:unexpected_sequence, 0, "-1.0e400"}}\n{:ok, 5.0e-324}\n{:ok, 5.0e-324}\n{'
  b':ok, 0.0}\n{:error, {:invalid_byte, 1, 48}}\n{:error, {:invalid_byte, 2, 49}}\n{:ok, 1.0}\n{:ok, 100}\n{:ok, [[[[[[[[]]]]]]]]}\n{:ok, %{"" => %{""'
  b' => %{}}}}\n{:ok, <<0, 31, 127, 194, 128, 239, 191, 191>>}\n',
  b'',
  {},
  b''),
 ('defmodule Main do\n'
  '  struct Item do\n'
  '    id: string\n'
  '    price: integer\n'
  '  end\n'
  '  struct Box[a] do\n'
  '    items: list[a]\n'
  '  end\n'
  '  def load(text: string): result[list[Item], string] do\n'
  '    JSON.decode_as(text)\n'
  '  end\n'
  '  def box(text: string): result[Box[Item], string] do\n'
  '    r: result[Box[Item], string] = JSON.decode_as(text)\n'
  '    r\n'
  '  end\n'
  '  def piped(text: string): string do\n'
  '    v: result[map[string, integer], string] = text |> JSON.decode_as()\n'
  '    inspect(v) <> (v |> JSON.encode!()) <> (%{"a" => 1} |> JSON.encode!([pretty: true]))\n'
  '  end\n'
  '  def main() do\n'
  '    IO.puts(inspect(load("[{\\"id\\": \\"a\\", \\"price\\": 3}]")))\n'
  '    IO.puts(inspect(load("[{\\"id\\": \\"a\\"}]")))\n'
  '    IO.puts(inspect(box("{\\"items\\": [{\\"id\\": \\"a\\", \\"price\\": 3}]}")))\n'
  '    IO.puts(piped("{\\"a\\": 1}"))\n'
  '    IO.puts(inspect(JSON.encode(load("[]"))))\n'
  '    IO.puts(inspect(Enum.map([1, 2], fn x -> JSON.encode!({x, "s"}) end)))\n'
  '    IO.puts(inspect(JSON.decode("[1]") == ok(JSON.list([JSON.integer(1)]))))\n'
  '    case JSON.decode!("{\\"a\\": [1, 2.5, \\"x\\"]}") do\n'
  '      JSON.object(m) -> IO.puts(inspect(Map.get(m, "a")))\n'
  '      _ -> IO.puts("other")\n'
  '    end\n'
  '    IO.puts(JSON.encode!(JSON.decode!("{\\"b\\": [1, {\\"c\\": null}], \\"a\\": \\"x\\"}"), [pretty: true]))\n'
  '  end\n'
  'end\n',
  0,
  b'{:ok, [%Item{id: "a", price: 3}]}\n{:error, "[0].price: missing"}\n{:ok, %Box{items: [%Item{id: "a", price: 3}]}}\n{:ok, %{"a" => 1}}{"ok":[{"a'
  b'":1}]}{\n  "a": 1\n}\n{:ok, "{\\"ok\\":[[]]}"}\n["[1,\\"s\\"]", "[2,\\"s\\"]"]\ntrue\n[1, 2.5, "x"]\n{\n  "a": "x",\n  "b": [\n    1,\n    {\n    '
  b'  "c": null\n    }\n  ]\n}\n',
  b'',
  {},
  b''),
 ('defmodule Main do\n'
  '  struct Item do\n'
  '    id: string\n'
  '    price: integer\n'
  '    tags: list[string]\n'
  '    note: option[string]\n'
  '  end\n'
  '  struct Pair[a] do\n'
  '    left: a\n'
  '    right: a\n'
  '  end\n'
  '  type Shape do\n'
  '    point\n'
  '    circle(r: float)\n'
  '    square(w: float, h: float)\n'
  '  end\n'
  '  def main() do\n'
  '    a: result[Range, string] = JSON.decode_as("{\\"first\\":1,\\"last\\":3,\\"step\\":1}")\n'
  '    IO.puts(inspect(a))\n'
  '    b: result[Date, string] = JSON.decode_as("{\\"year\\":2024,\\"month\\":1,\\"day\\":2}")\n'
  '    IO.puts(inspect(b))\n'
  '    b2: result[Date, string] = JSON.decode_as("[1]")\n'
  '    IO.puts(inspect(b2))\n'
  '    b3: result[DateTime, string] = JSON.decode_as(JSON.encode!(~U[2024-01-02 10:11:12Z]))\n'
  '    IO.puts(inspect(b3))\n'
  '    b4: result[Time, string] = JSON.decode_as("{\\"hour\\":1,\\"minute\\":2,\\"second\\":3}")\n'
  '    IO.puts(inspect(b4))\n'
  '    b5: result[NaiveDateTime, string] = JSON.decode_as(JSON.encode!(~N[2024-01-02 10:11:12.5]))\n'
  '    IO.puts(inspect(b5))\n'
  '    c: result[result[integer, string], string] = JSON.decode_as("{\\"ok\\":[1]}")\n'
  '    IO.puts(inspect(c))\n'
  '    c2: result[result[integer, string], string] = JSON.decode_as("{\\"error\\":[\\"e\\"]}")\n'
  '    IO.puts(inspect(c2))\n'
  '    c3: result[result[integer, string], string] = JSON.decode_as("{\\"nope\\":[\\"e\\"]}")\n'
  '    IO.puts(inspect(c3))\n'
  '    c4: result[result[integer, string], string] = JSON.decode_as("\\"ok\\"")\n'
  '    IO.puts(inspect(c4))\n'
  '    d: result[Pair[option[integer]], string] = JSON.decode_as("{\\"left\\": 1}")\n'
  '    IO.puts(inspect(d))\n'
  '    e: result[set[tuple[integer, string]], string] = JSON.decode_as("[[2,\\"b\\"],[1,\\"z\\"],[2,\\"a\\"],[1,\\"z\\"]]")\n'
  '    IO.puts(inspect(e))\n'
  '    f: result[map[float, integer], string] = JSON.decode_as("{\\"1.5\\":1,\\"inf\\":2,\\"-Inf\\":3,\\"1e2\\":4,\\"0x10\\":5, \\"1_0\\": 6, '
  '\\"100\\": 7, \\"NaN\\": 8}")\n'
  '    IO.puts(inspect(f))\n'
  '    g: result[map[integer, integer], string] = JSON.decode_as("{\\"1\\":1,\\"01\\":2,\\"-5\\":3,\\"+7\\":4}")\n'
  '    IO.puts(inspect(g))\n'
  '    h: result[map[integer, integer], string] = JSON.decode_as("{\\"1\\":1,\\"1.0\\":2}")\n'
  '    IO.puts(inspect(h))\n'
  '    i: result[map[boolean, list[integer]], string] = JSON.decode_as("{\\"true\\":[1],\\"false\\":[], \\"True\\": [2]}")\n'
  '    IO.puts(inspect(i))\n'
  '    j: result[map[atom, Shape], string] = JSON.decode_as("{\\"b\\":\\"point\\",\\"a\\":{\\"circle\\":[2]},\\"c\\":{\\"square\\":[1,2.5]}}")\n'
  '    IO.puts(inspect(j))\n'
  '    k: result[list[Shape], string] = JSON.decode_as("[\\"point\\", {\\"oval\\": [1]}]")\n'
  '    IO.puts(inspect(k))\n'
  '    k2: result[list[Shape], string] = JSON.decode_as("[\\"circle\\"]")\n'
  '    IO.puts(inspect(k2))\n'
  '    k3: result[list[Shape], string] = JSON.decode_as("[{\\"point\\": []}, {\\"point\\": [1]}]")\n'
  '    IO.puts(inspect(k3))\n'
  '    k4: result[list[Shape], string] = JSON.decode_as("[{\\"circle\\": 1}]")\n'
  '    IO.puts(inspect(k4))\n'
  '    k5: result[list[Shape], string] = JSON.decode_as("[{\\"circle\\": [1], \\"x\\": 2}]")\n'
  '    IO.puts(inspect(k5))\n'
  '    k6: result[Shape, string] = JSON.decode_as("{\\"square\\": [1.0, \\"x\\"]}")\n'
  '    IO.puts(inspect(k6))\n'
  '    k7: result[Shape, string] = JSON.decode_as("7")\n'
  '    IO.puts(inspect(k7))\n'
  '    k8: result[Shape, string] = JSON.decode_as("{}")\n'
  '    IO.puts(inspect(k8))\n'
  '    l: result[Item, string] = JSON.decode_as("{\\"id\\": \\"a\\", \\"price\\": 3, \\"tags\\": [\\"t\\", 3]}")\n'
  '    IO.puts(inspect(l))\n'
  '    l2: result[Item, string] = JSON.decode_as("{\\"id\\": \\"a\\", \\"tags\\": []}")\n'
  '    IO.puts(inspect(l2))\n'
  '    l3: result[Item, string] = JSON.decode_as("{\\"id\\": \\"a\\", \\"price\\": 3, \\"tags\\": [], \\"extra\\": 1, \\"note\\": null}")\n'
  '    IO.puts(inspect(l3))\n'
  '    l4: result[Item, string] = JSON.decode_as("[1]")\n'
  '    IO.puts(inspect(l4))\n'
  '    l5: result[list[Item], string] = JSON.decode_as("[{\\"id\\": \\"a\\", \\"price\\": 3, \\"tags\\": [], \\"note\\": 5}]")\n'
  '    IO.puts(inspect(l5))\n'
  '    m: result[tuple[integer, string], string] = JSON.decode_as("[1]")\n'
  '    IO.puts(inspect(m))\n'
  '    m2: result[list[tuple[integer, string]], string] = JSON.decode_as("[[1, \\"a\\"], [2]]")\n'
  '    IO.puts(inspect(m2))\n'
  '    m3: result[tuple[integer, string], string] = JSON.decode_as("{}")\n'
  '    IO.puts(inspect(m3))\n'
  '    n: result[integer, string] = JSON.decode_as("nope")\n'
  '    IO.puts(inspect(n))\n'
  '    n2: result[integer, string] = JSON.decode_as("1.5")\n'
  '    IO.puts(inspect(n2))\n'
  '    n3: result[float, string] = JSON.decode_as("2")\n'
  '    IO.puts(inspect(n3))\n'
  '    n4: result[option[boolean], string] = JSON.decode_as("null")\n'
  '    IO.puts(inspect(n4))\n'
  '    n5: result[option[boolean], string] = JSON.decode_as("1")\n'
  '    IO.puts(inspect(n5))\n'
  '    n6: result[JSON, string] = JSON.decode_as("{\\"k\\": 1}")\n'
  '    IO.puts(inspect(n6))\n'
  '    n7: result[atom, string] = JSON.decode_as("\\"hello world\\"")\n'
  '    IO.puts(inspect(n7))\n'
  '    n8: result[atom, string] = JSON.decode_as("5")\n'
  '    IO.puts(inspect(n8))\n'
  '    n9: result[string, string] = JSON.decode_as("null")\n'
  '    IO.puts(inspect(n9))\n'
  '    o: result[set[integer], string] = JSON.decode_as("[3, 1, 2, 3, 1]")\n'
  '    IO.puts(inspect(o))\n'
  '    o2: result[set[string], string] = JSON.decode_as("[\\"b\\", \\"a\\", 1]")\n'
  '    IO.puts(inspect(o2))\n'
  '    o3: result[set[float], string] = JSON.decode_as("[2, 1.5, 2.0]")\n'
  '    IO.puts(inspect(o3))\n'
  '    o4: result[set[boolean], string] = JSON.decode_as("[true, false, true]")\n'
  '    IO.puts(inspect(o4))\n'
  '    o5: result[set[atom], string] = JSON.decode_as("[\\"b\\", \\"a\\"]")\n'
  '    IO.puts(inspect(o5))\n'
  '    p: result[map[string, map[string, list[option[integer]]]], string] = JSON.decode_as("{\\"a\\": {\\"b\\": [1, null, \\"x\\"]}}")\n'
  '    IO.puts(inspect(p))\n'
  '    p2: result[map[string, integer], string] = JSON.decode_as("[]")\n'
  '    IO.puts(inspect(p2))\n'
  '    p3: result[list[integer], string] = JSON.decode_as("{}")\n'
  '    IO.puts(inspect(p3))\n'
  '    p4: result[map[string, Item], string] = JSON.decode_as("{\\"x.y\\": {\\"id\\": 1}}")\n'
  '    IO.puts(inspect(p4))\n'
  '    p5: result[map[string, Item], string] = JSON.decode_as("{\\"[0]\\": {}}")\n'
  '    IO.puts(inspect(p5))\n'
  '    p6: result[list[boolean], string] = JSON.decode_as("[true, 0]")\n'
  '    IO.puts(inspect(p6))\n'
  '    p7: result[float, string] = JSON.decode_as("\\"x\\"")\n'
  '    IO.puts(inspect(p7))\n'
  '    p8: result[list[integer], string] = JSON.decode_as(JSON.decode!("[1, 2]"))\n'
  '    IO.puts(inspect(p8))\n'
  '    p9: result[integer, string] = JSON.decode_as(JSON.string("s"))\n'
  '    IO.puts(inspect(p9))\n'
  '  end\n'
  'end\n',
  0,
  b'{:ok, 1..3}\n{:ok, ~D[2024-01-02]}\n{:error, "expected an object for Date, found a list"}\n{:ok, ~U[2024-01-02 10:11:12Z]}\n{:error, "microsecon'
  b'd: missing"}\n{:ok, ~N[2024-01-02 10:11:12.5]}\n{:ok, {:ok, 1}}\n{:ok, {:error, "e"}}\n{:error, "expected one of ok, error, found nope"}\n{:error'
  b', "ok: expected 1 fields, found 0"}\n{:error, "right: missing"}\n{:ok, MapSet.new([{1, "z"}, {2, "a"}, {2, "b"}])}\n{:error, "0x10: expected a '
  b'float as the key, found \\"0x10\\""}\n{:ok, %{-5 => 3, 1 => 1, 7 => 4}}\n{:error, "1.0: expected an integer as the key, found \\"1.0\\""}\n{:er'
  b'ror, "True: expected true or false as the key, found \\"True\\""}\n{:ok, %{a: Shape.circle(2.0), b: Shape.point, c: Shape.square(1.0, 2.5)}}\n{:'
  b'error, "[1]: expected one of point, circle, square, found oval"}\n{:error, "[0].circle: expected 1 fields, found 0"}\n{:error, "[1].point: expecte'
  b'd 0 fields, found 1"}\n{:error, "[0].circle: expected a list, found an integer"}\n{:error, "[0]: expected one of point, circle, square, found an o'
  b'bject"}\n{:error, "square[1]: expected a float, found a string"}\n{:error, "expected one of point, circle, square, found an integer"}\n{:error,'
  b' "expected one of point, circle, square, found an object"}\n{:error, "tags[1]: expected a string, found an integer"}\n{:error, "price: missing'
  b'"}\n{:ok, %Item{id: "a", price: 3, tags: [], note: nil}}\n{:error, "expected an object for Item, found a list"}\n{:error, "[0].note: expected a'
  b' string, found an integer"}\n{:error, "expected a list of 2, found one of 1"}\n{:error, "[1]: expected a list of 2, found one of 1"}\n{:error, '
  b'"expected a list, found an object"}\n{:error, "unexpected end of JSON binary at position (byte offset) 4"}\n{:error, "expected an integer, found a'
  b' float"}\n{:ok, 2.0}\n{:ok, nil}\n{:error, "expected a boolean, found an integer"}\n{:ok, %{"k" => 1}}\n{:ok, :"hello world"}\n{:error, "expected '
  b'a string, found an integer"}\n{:error, "expected a string, found null"}\n{:ok, MapSet.new([1, 2, 3])}\n{:error, "[2]: expected a string, found '
  b'an integer"}\n{:ok, MapSet.new([1.5, 2.0])}\n{:ok, MapSet.new([false, true])}\n{:ok, MapSet.new([:a, :b])}\n{:error, "a.b[2]: expected an intege'
  b'r, found a string"}\n{:error, "expected an object, found a list"}\n{:error, "expected a list, found an object"}\n{:error, "x.y.id: expected a s'
  b'tring, found an integer"}\n{:error, "[0].id: missing"}\n{:error, "[1]: expected a boolean, found an integer"}\n{:error, "expected a float, foun'
  b'd a string"}\n{:ok, [1, 2]}\n{:error, "expected an integer, found a string"}\n',
  b'',
  {},
  b''),
 ('defmodule Main do\n'
  '  def main() do\n'
  '    IO.puts(inspect(JSON.decode("\\"\\xff ok \\xe2\\x82\\"")))\n'
  '    IO.puts(inspect(JSON.decode("[9223372036854775807, 9223372036854775808, -9223372036854775808, -9223372036854775809, -0, 0.0, -0.0, 1E2, '
  '1.5e+3]")))\n'
  '    IO.puts(inspect(JSON.decode("\\"\\\\ud83d\\\\ude00 \\\\ud83d x \\\\ude00 \\\\ud83d\\\\u0041 \\\\u00e9\\\\u0000\\"")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"a\\nb\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\x\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\ \\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\`\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\\\xff\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\é\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\\\n\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\u12G4\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("[\\"\\\\u 123\\"]")))\n'
  '    IO.puts(inspect(JSON.decode("\\"\\\\u1")))\n'
  '    IO.puts(inspect(JSON.decode("\\"\\\\ux")))\n'
  '    IO.puts(inspect(JSON.decode("\\"\\\\u12\\x00")))\n'
  '    IO.puts(inspect(JSON.decode("{\\"a\\":1,\\"a\\":2,\\"b\\":[]}")))\n'
  '    IO.puts(inspect(JSON.decode("{\\"b\\":1,\\"a\\":{\\"z\\":[1,{\\"y\\":null}],\\"c\\":true},\\"\\":false}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate("[", 10000) <> String.duplicate("]", 10000)) == JSON.decode("[]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate("[", 10001))))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate("{\\"a\\":", 10001))))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate("[", 9000) <> String.duplicate("]", 8999))))\n'
  '    IO.puts(inspect(JSON.decode!("[1, 2.5, \\"x\\", null, true, {\\"k\\": {}}]")))\n'
  '    IO.puts(inspect(JSON.decode!("{")))\n'
  '  end\n'
  'end\n',
  2,
  b'{:error, {:invalid_byte, 1, 255}}\n{:ok, [9223372036854775807, 9.223372036854776e18, -9223372036854775808, -9.223372036854776e18, 0, 0.0, -0.0, 1'
  b'00.0, 1500.0]}\n{:error, {:invalid_byte, 20, 32}}\n{:error, {:invalid_byte, 3, 10}}\n{:error, {:invalid_byte, 3, 120}}\n{:error, {:invalid_byte,'
  b' 3, 32}}\n{:error, {:invalid_byte, 3, 96}}\n{:error, {:invalid_byte, 3, 255}}\n{:error, {:invalid_byte, 3, 195}}\n{:error, {:invalid_byte, 3, 10'
  b'}}\n{:error, {:unexpected_end, 5}}\n{:error, {:unexpected_sequence, 2, "\\\\u12G4"}}\n{:error, {:unexpected_sequence, 2, "\\\\u 123"}}\n{:error,'
  b' {:unexpected_end, 4}}\n{:error, {:unexpected_end, 4}}\n{:error, {:unexpected_end, 6}}\n{:ok, %{"a" => 1, "b" => []}}\n{:ok, %{"" => false, "a" '
  b'=> %{"c" => true, "z" => [1, %{"y" => nil}]}, "b" => 1}}\nfalse\n{:error, {:unexpected_end, 10001}}\n{:error, {:unexpected_end, 50005}}\n{:error'
  b', {:unexpected_end, 17999}}\n[1, 2.5, "x", nil, true, %{"k" => %{}}]\n',
  b'<stdin>:26:21: unexpected end of JSON binary at position (byte offset) 1\n  at Main.main (<stdin>:26)\n',
  {},
  b''),
 ('defmodule Main do\n'
  '  def main() do\n'
  '    big = "[" <> String.duplicate("1234, \\"abc\\", {\\"k\\": [true, null]}, ", 3000) <> "0]"\n'
  '    case JSON.decode(big) do\n'
  '      ok(JSON.list(l)) -> IO.puts(inspect(length(l)))\n'
  '      _ -> IO.puts("?")\n'
  '    end\n'
  '    wide = "{" <> Enum.join(Enum.map(1..3000, fn i -> "\\"k#{rem(i * 7919, 3001)}\\": #{i}" end), ",") <> "}"\n'
  '    case JSON.decode(wide) do\n'
  '      ok(JSON.object(m)) -> IO.puts(inspect({Enum.count(m), Map.get(m, "k5"), Enum.take(Map.keys(m), 5)}))\n'
  '      _ -> IO.puts("?")\n'
  '    end\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 5000) <> "\\"" <> String.duplicate("é\\\\n", 3000) <> "\\"") == JSON.decode("\\"" <> '
  'String.duplicate("é\\\\n", 3000) <> "\\"")))\n'
  '    IO.puts(inspect(JSON.decode("[" <> String.duplicate("9", 5000) <> "]") == JSON.decode("[1e5000]")))\n'
  '    IO.puts(inspect(JSON.decode!("{")))\n'
  '  end\n'
  'end\n',
  2,
  b'9001\n{3000, 2439, ["k1", "k10", "k100", "k1000", "k1001"]}\ntrue\nfalse\n',
  b'<stdin>:15:21: unexpected end of JSON binary at position (byte offset) 1\n  at Main.main (<stdin>:15)\n',
  {},
  b''),
 ('defmodule Main do\n'
  '  struct P do\n'
  '    x: integer\n'
  '    name: string\n'
  '    tags: list[atom]\n'
  '    opt: option[float]\n'
  '  end\n'
  '  type Shape do\n'
  '    dot\n'
  '    circle(r: float)\n'
  '    rect(w: integer, h: integer)\n'
  '  end\n'
  '  type Tree do\n'
  '    leaf\n'
  '    node(left: Tree, value: integer, right: Tree)\n'
  '  end\n'
  '  def main() do\n'
  '    IO.puts(JSON.encode!(1..3))\n'
  '    IO.puts(JSON.encode!(1..10//3))\n'
  '    IO.puts(JSON.encode!(~D[2024-01-02]))\n'
  '    IO.puts(JSON.encode!(~T[10:11:12.5]))\n'
  '    IO.puts(JSON.encode!(~N[2024-01-02 10:11:12]))\n'
  '    IO.puts(JSON.encode!(~U[2024-01-02 10:11:12Z]))\n'
  '    IO.puts(JSON.encode!(MapSet.new([3, 1, 2])))\n'
  '    IO.puts(JSON.encode!(%P{x: 1, name: "a<b>&\u2028'
  '\\x01\\n\\t\\b\\f\\r\\"\\\\/é\\x7f", tags: [:a, :b], opt: none}))\n'
  '    IO.puts(JSON.encode!([Shape.dot, Shape.circle(1.5), Shape.rect(1, 2)]))\n'
  '    IO.puts(JSON.encode!({some(1), some(some(2))}))\n'
  '    r: result[integer, string] = ok(1)\n'
  '    IO.puts(JSON.encode!(r))\n'
  '    q: result[integer, string] = error("bad")\n'
  '    IO.puts(JSON.encode!([q]))\n'
  '    IO.puts(JSON.encode!(%{1 => "a", 2 => "b", 10 => "c"}))\n'
  '    IO.puts(JSON.encode!(%{1.5 => "a", 2.0 => "b", 1.0e20 => "c"}))\n'
  '    IO.puts(JSON.encode!(%{true => "a", false => "b"}))\n'
  '    IO.puts(JSON.encode!(%{:b => 1, :a => 2}))\n'
  '    IO.puts(JSON.encode!([1.0, 1.5, 100000.0, 1000000.0, 1.0e20, 1.0e21, 1.0e22, 0.0001, 0.00001, 123456789.0, 1.0e-7, -0.0, 12345678.9, 5.0e-324, '
  '1.7976931348623157e308, 0.1, 1.0e6, 123456.7, 1234567.0, 0.001234, 100.5, -2.5e-10, 3.0e100]))\n'
  '    e: list[integer] = []\n'
  '    m: map[string, integer] = %{}\n'
  '    IO.puts(JSON.encode!(%{"k" => [1, 2], "a" => e}, [pretty: true]))\n'
  '    IO.puts(JSON.encode!({e, %{"a" => m}, [e], "s", m}, [pretty: true]))\n'
  '    IO.puts(JSON.encode!([Shape.dot, Shape.circle(1.5), Shape.rect(1, 2)], [pretty: true]))\n'
  '    IO.puts(JSON.encode!(%P{x: 1, name: "n", tags: [:a], opt: some(2.5)}, [pretty: true, pretty: false]))\n'
  '    IO.puts(JSON.encode!([r, q], [pretty: true]))\n'
  '    IO.puts(JSON.encode!(~U[2024-01-02 10:11:12Z], [pretty: true]))\n'
  '    IO.puts(JSON.encode!(5, [pretty: false]))\n'
  '    f = fn(x: integer): integer do x end\n'
  '    IO.puts(inspect(JSON.encode({1, f})))\n'
  '    IO.puts(inspect(JSON.encode([some(f)])))\n'
  '    IO.puts(inspect(JSON.encode(~r/a/)))\n'
  '    IO.puts(inspect(JSON.encode("x")))\n'
  '    IO.puts(JSON.encode!(JSON.list([JSON.null, JSON.float(2.0), JSON.string("é"), JSON.object(%{"b" => JSON.integer(1), "a" => '
  'JSON.boolean(false)})])))\n'
  '    IO.puts(JSON.encode!({JSON.null, [JSON.integer(1)]}))\n'
  '    IO.puts(JSON.encode!("\\xc3\\xa9 ok \\xe2\\x82\\xac"))\n'
  '    IO.puts(JSON.encode!(Tree.node(Tree.node(Tree.leaf, 1, Tree.leaf), 2, Tree.leaf)))\n'
  '    IO.puts(inspect(JSON.encode!(Enum.to_list(1..3000)) == "[" <> Enum.join(Enum.map(1..3000, fn i -> Integer.to_string(i) end), ",") <> "]"))\n'
  '    IO.puts(inspect(JSON.encode!(String.duplicate("é<\\n", 2000)) == "\\"" <> String.duplicate("é<\\\\n", 2000) <> "\\""))\n'
  '    IO.puts(JSON.encode!(true) <> JSON.encode!(false) <> JSON.encode!(:atom) <> JSON.encode!(-5) <> JSON.encode!(none_of()))\n'
  '    IO.puts(JSON.encode!(5, [ugly: true]))\n'
  '  end\n'
  '  def none_of(): option[integer] do none end\n'
  'end\n',
  2,
  b'{"first":1,"last":3,"step":1}\n{"first":1,"last":10,"step":3}\n"2024-01-02"\n"10:11:12.5"\n"2024-01-02T10:11:12"\n"2024-01-02T10:11:12Z"\n[1,2'
  b',3]\n{"x":1,"name":"a<b>&\xe2\x80\xa8\\u0001\\n\\t\\b\\f\\r\\"\\\\/\xc3\xa9\x7f","tags":["a","b"],"opt":null}\n["dot",{"circle":[1.5]},{"rect":[1'
  b',2]}]\n[1,2]\n{"ok":[1]}\n[{"error":["bad"]}]\n{"1":"a","2":"b","10":"c"}\n{"1.5":"a","2.0":"b","1.0e20":"c"}\n{"false":"b","true":"a"}\n{"a":2'
  b',"b":1}\n[1.0,1.5,1.0e5,1.0e6,1.0e20,1.0e21,1.0e22,0.0001,1.0e-5,123456789.0,1.0e-7,-0.0,12345678.9,5.0e-324,1.7976931348623157e308,0.1,1.0e6,123'
  b'456.7,1234567.0,0.001234,100.5,-2.5e-10,3.0e100]\n{\n  "a": [],\n  "k": [\n    1,\n    2\n  ]\n}\n[\n  [],\n  {\n    "a": {}\n  },\n  [\n    ['
  b']\n  ],\n  "s",\n  {}\n]\n[\n  "dot",\n  {\n    "circle": [\n      1.5\n    ]\n  },\n  {\n    "rect": [\n      1,\n      2\n    ]\n  }\n]\n{\n  '
  b'"x": 1,\n  "name": "n",\n  "tags": [\n    "a"\n  ],\n  "opt": 2.5\n}\n[\n  {\n    "ok": [\n      1\n    ]\n  },\n  {\n    "error": [\n      "ba'
  b'd"\n    ]\n  }\n]\n"2024-01-02T10:11:12Z"\n5\n{:error, "#Function<> cannot be written as JSON"}\n{:error, "#Function<> cannot be written as JSO'
  b'N"}\n{:error, "#Regexp<> cannot be written as JSON"}\n{:ok, "\\"x\\""}\n[null,2.0,"\xc3\xa9",{"a":false,"b":1}]\n[null,[1]]\n"\xc3\xa9 ok \xe2'
  b'\x82\xac"\n{"node":[{"node":["leaf",1,"leaf"]},2,"leaf"]}\ntrue\ntrue\ntruefalse"atom"-5null\n',
  b'<stdin>:58:13: expected a function, got: [ugly: true]\n  at Main.main (<stdin>:58)\n',
  {},
  b''),
 ('defmodule Main do\n'
  '  def part0(): list[string] do\n'
  '    ["[{\\"\\\\u00e9\\": 1e+21, \\"eb\\":\\x00 [[\\"\\\\ud83d\\\\ude00\\"], 1.5]}]", "[]", "5e-", "", "", "-1", "-\\x7f1", "{\\"1\\xe2\\x82\\" '
  ':\\x09{} ,\\x0a\\"a\\" :\\x09-0.0}", "{\\"0\\" :\\x091.5}", "{\\"k- y\\":[],\\"\\":[[\\"a\\"],-1]}", "1e+300", "\\"\\xe2\\x80\\xa8 '
  '3\\\\x\\"q\\\\\\\\\\\\\\"", "\\xc3\\x0a[-1, \\"\\xc3\\xa9]", "u5", "{\\"\\xc3\\xa9\\":\\"\\"}", "[{\\"\\xc3\\xa9\\" :\\x09{\\"\\" :\\x09{} '
  ',\\x0a\\"1\\" :\\x09{}} ,\\x0a\\"a\\" :\\x09[{\\"\\xc3\\xa9\\" :\\x09true} ,\\x0a1e+300 ,\\x0a[]] ,\\x0a\\"10\\" :\\x095e-324} ,\\x0a{\\"\\" '
  ':\\x09{\\"\\xc3\\xa9\\" :\\x09{\\"a\\" :\\x091.5 ,\\x0a\\"k y\\" :\\x09123456789.25}} ,\\x0a\\"10\\" :\\x09-0.0}]", "\\"\\xff", "[ru", '
  '"1e\\x09+21", "{\\"10\\": [{\\"10\\": \\"\\", \\"\\xc3\\xa9\\": {\\"b\\": -1, \\"\\": \\"\\xf0\\x9f\\x98\\x80\\", \\"\\xc3\\xa9\\": 1e+300}}], '
  '\\"1\\": 1.5, \\"k y\\": {\\"k y\\": []}}", "5e3,4", "]ull", "\\"\\\\u2028 \\\\\\"q\\\\\\"\\\\\\\\\\"", "{\\"\\xc3\\xa9\\": {\\"k y\\": [{\\"1\\": '
  '12345678901234567890, \\"\\": \\"\\"}], \\"b\\":4[], \\"a\\": []}}", "3.", "[123456789.25,\\"\\xf0\\x9f\\x98\\x80\\",\\"\\xc3\\xa9\\"]", '
  '"[{\\"10\\" :\\x09[{}] ,\\x0a\\"k\\xe2\\x82 y\\" :\\x09{} ,\\x0a\\"a\\" :x12345678901234567890}]", "true", '
  '"[1234567800123456789,\\"\\\\u0000\\\\u001f<>&\\"],[],false]", "{\\"10\\":{\\"b\\":[-0.0],\\"k y\\":[-0", "[false", "5xe-2,", "{\\"1\\" :\\x09true '
  ',\\x0a\\"\\\\u00e9\\" :\\x09[{\\"10\\" :\\x09\\"\\\\u00e9\\" ,\\x0ab\\" :\\x09\\"\\\\ud83d\\\\ude00\\" ,\\x0a\\"1\\" :\\x09{\\"k y\\" '
  ':\\x09\\"a\\"}}]}", "{\\"\\xc3\\xa9\\":false,\\"k y\\":\\"a\\"}", "{\\"\\xc3\\xa9\\" :\\x091e+300 ,\\x0a\\"1\\" :\\x09123456789.25 '
  ',\\x0a\\"b1e999\\" :\\x09{\\"\\" :\\x09[{} ,\\x0a{\\"k y\\" :\\x09null}]}}", "[{\\"10\\": [[]], \\"a\\": 1.5, \\"b\\": {\\"a\\": {\\"a\\": 1e+300, '
  '\\"b", "[{},[3.0,{}]]", "12345678901234567890", "{\\"b\\" :\\x09{\\"a\\" :\\x09{\\"k y", "1e+21", "{2nl}", "5\\"\\\\u83d\\\\u\\\\\\"de00\\"", '
  '"-2.5e-07", "[[\\"\\\\u00e9\\", {\\"k y\\": true}, [{\\"\\": nll, \\"1\\": ", "[-]", "[tru1e999e]", "\\"\\xf0", "\\\\ude00\\"a\\"", "7\\xc30", '
  '"t\\xc3\\xa9"]\n'
  '  end\n'
  '  def part1(): list[string] do\n'
  '    ["{\\"10\\":{\\"1\\":[{},[-0.0,null]],\\"b\\":{\\"k y\\":{\\"a\\":\\"\\xf0\\x9f\\x98\\x80\\",\\"10\\":1.5,\\"k '
  'y\\":\\"\\\\u0000\\\\u001f<>&\\"},\\"10\\":[1234567890123456789", "[\\x7f", "{\\"b\\" :\\x09{\\xc3 ,\\x0a\\"k y\\" :\\x09123456", "{\\\\\\"}", '
  '"{\\"k [\\": {\\"k y\\": [{\\"\\": -1, \\"\\xc3\\xa9\\": ", "123456789.25", "nul{}", "1.5", '
  '"{\\"\\":[{\\"\\xc3\\xa9\\":[-2.5e-07],\\"\\":[\\"\\xc3\\xa9\\"]}],\\"k y\\":{\\"\\":{\\"k '
  'y\\":3.0,\\"\\":5e-324},\\"b\\":{\\"b\\":[\\"\\xf0\\x9f\\x98\\x80\\",\\"\\xc3\\xa9\\",\\"\\xf0\\x9f\\x98\\x80\\"],\\"k y\\":5e-324}}}", '
  '"{\\"\\":{\\"\\\\u00e9\\":\\\\ud83d\\\\ude0\\",\\"10\\":", "}", "\\"a\\"", "\\"\\\\", "{\\\\q\\"k1\\":0}", "false", "[]", "[\\\\q]", "{\\"k '
  'y\\":[false,[{}],1e+300],\\"\\":[{\\"\\xc3\\xa9\\":[]},1\\\\qe+21]}", "{\\"k ", "5e-324", "{}", "\\"\\\\u00e9\\"", "17+\\\\udc00\\\\ud80:021", '
  '"-2.5", "{", "\\"\\xf0\\x9f\\x98\\x80nul\\"", "5e{-34", "{\\"\\xc3\\xa9\\": {\\"\\xc3\\xa9:-2.5e-07}}", "\\"\\\\u0000\\\\u001<>&\\"", "{}", '
  '"-2.5e", "[{\\"a\\":{},\\"\\xc3\\xa9\\"", "[{\\"\\":\\\\ude00 []}, []]", "1e+21e9991", "3.0", "{0}", "\\\\e", "tnurue", "{\\"-a\\" '
  ':\\x09[[-2.:e-07] ,\\x0a[]] ,\\x0a\\"\\" :\\x091.95 ,\\x0a\\"b\\" :\\x09{}}", "", "[\\"\\xe2\\x80\\xa8 \\\\\\"q\\\\\\"\\\\\\\\\\", {\\"a\\": '
  '{\\"\\xc3\\xa9\\": \\"\\", \\"b\\": {\\"\\xc3\\xa9\\": \\"\\xe2\\x80\\xa8 \\\\\\"q\\\\\\"\\\\\\\\\\", \\"10\\": true}}}, {}]", '
  '"[{\\"\\xc3\\xa9\\": 12345678901234567890, \\"a\\": \\"a\\"}, \\"\\xe2\\x80\\xa8 \\\\\\"q\\\\\\"\\\\\\\\\\"]", "{\\"k t\\" :\\x09{}}", "{\\"k y\\" '
  ':\\x09\\"\\\\u00e9\\"}", "{\\"k y\\":[{},[]],\\xe2\\x82\\"1\\":-.5e-07}", "[false, [[]]]", "\\"\\"", "{\\"a\\": -0.0, \\"1\\": {\\"a\\": '
  '[[\\"a\\", \\"\\xe2\\x80\\xa8 \\xc3\\\\\\"q\\\\\\"\\\\\\\\\\"], \\"\\xe2\\x80\\xa8 \\\\\\"q\\\\\\"\\\\\\\\\\", [0]], \\"\\xc3\\xa9\\": {\\"k y\\"4 '
  '[-0.0, \\"\\xe2\\x80\\xa8 \\\\\\"q\\\\\\"\\\\\\\\\\"], \\"\\": {\\"a\\": -0.0}}, \\"b\\": {\\"10\\": \\"\\\\u0000\\\\u001f<>&\\", \\"b\\": '
  '[1e+300], \\"\\xc3\\xa9\\": []}}, \\"\\xc3\\xa9\\": {\\": [1e+300, {\\"\\xc3\\xa9\\": -1, \\"b\\": 12345678901234567890, \\"10\\": 5e-324}, {}], '
  '\\"10\\": true}}", '
  '"[[[\\"\\\\u0000\\\\u001f<>&\\",{\\"1\\":\\"\\xf0\\x9f\\x98\\x80\\"},{\\"a\\":\\"\\\\u0000\\\\u001f<>&\\",\\"b\\":\\"\\xe2\\x80\\xa8 '
  '\\\\\\"q\\\\\\"\\\\\\\\", "\\"\\\\u0000\\\\u001f<>&\\""]\n'
  '  end\n'
  '  def part2(): list[string] do\n'
  '    ["[{\\"\\\\u00e9\\":123456789.25,\\"10\\"::false},null,{\\"\\":3.0}]", "-2.5e-0\\x0a", "{\\"k '
  'y\\":[[[\\"\\\\u0000\\\\u001f<>&\\",null],{\\"10\\":3.0},\\"\\\\u00e9\\"],0,{}],\\"\\\\u00e9\\":[{\\"1\\":0},{\\"10\\":[],\\"\\":{\\"k '
  'y\\"\\\\q:-1,\\"\\\\u00e9\\":\\"\\\\u0000\\\\u001f<>&\\",\\"10\\":\\"a\\"},\\"k '
  'y\\":[\\"\\\\u0000\\\\u001f<>&\\"]}-],\\"1\\":{\\"1\\":[[\\"\\\\u00e9\\",-1,1e+300],[2345678901234567890,\\"\\\\u00e9\\"],\\"\\\\u00e9\\"],\\"\\":1e+300}}", '
  '"\\x0a2als", "{}", "false", "\\"\\\\u2028 \\\\\\"q\\\\\\"\\\\\\\\\\"", "[]", "{\\\\\\"}", "1", "", "{\\"\\\\u00e9\\": [-2.5e-07], \\"a\\": '
  '12345678901234567890, \\"10\\": {\\"10\\": {\\"\\\\u00e9\\"", "[{", "", "\\"\\\\u00e91\\"", "{\\"k '
  'y\\":{\\"\\\\u00e9\\":-1,\\"\\":{\\"10\\":[1e+300,123456789.25,-2.5e-07]}},\\"\\\\u00e9\\":{\\"\\\\u00e9\\":{\\"b\\":{\\"\\":null}},\\"10\\":{\\"k '
  'y\\":{\\"\\\\u00e9\\":1e+300},\\"1\\":{\\"\\\\u00e9\\":123456789.25}},\\"a\\":[]},\\"1\\":-2.5e-07}", "false", "123456789012\\xa94567890", '
  '"[{\\"a\\":[{\\"a\\":-2.5e-07,\\"k '
  'y\\":1.5}],\\"\\xc3\\xa9\\":{\\"\\xc3\\xa9\\":{\\"\\xc3\\xa9\\":-0.0},\\"1\\":{\\"\\":123456789.25}},\\"1\\":{\\"\\xc3\\xa9\\":[],\\"a\\":0}},[{\\"10\\":\\"\\xe2\\x80\\xa8 '
  '\\\\\\"q\\\\\\"\\\\\\\\\\",\\"\\xc3\\xa9\\":{\\"1\\":true},\\"b\\":0},{\\"\\":[1e+300,null,123456789.25],\\"10\\":[\\"\\xc3\\xa9\\",123456789.25,\\"\\\\u0000\\\\u001f<>&\\"],\\"b\\":{}},[{\\"1\\":12345678901234567890,\\"k '
  'y\\":-1},true,{}]]]", "{\\x09\\"a\\":\\"\\\\u0000\\\\u001f<>&\\",\\"1\\"2.5e-07}", "\\xe2\\x82\\"\\\\u00e9\\"", "{\\"1\\" :\\x09{\\"\\" '
  ':\\x095e-324 ,\\x0a\\"1\\" :\\x09[123456789.25 ,\\x0a{\\"\\" :\\x09false}]} ,\\x0a\\"b\\" :\\x09[{\\"1\\" \\x09\\"\\\\u0000\\\\u001f<>&\\" '
  ',\\x0a\\"10\\" :\\x09[-2.5e-07]} ,\\x0a0 ,\\x0afalse]}", "\\\\ud83d{}", "\\"\\xe2\\x80\\xa8 \\\\q\\\\\\"\\\\\\\\\\"", "5e-", "[[0\\"\\\\u00e9\\" '
  ',\\x0a1+21] ,\\x0a[] ,\\x0a0]", "{}]", "{\\"10\\" :\\x09{}", "\\"\\\\u2028 \\\\\\"q\\\\\\"\\\\\\\\\\"", "-27\\\\q53-07", "1e+300", '
  '"\\"\\\\u0000\\\\u001f<>&6\\"", "1.5", "", "\\\\udc00\\\\ud800{{a\\":0,\\"\\":0}", ".-", "", "{\\"b\\":1e+300,\\"\\\\u00e9\\":1", "t:]ut", "1", '
  '"3\\"", "\\"\\\\u2028 \\\\\\"q\\\\\\"\\\\\\\\\\"", "[{}, 1e+", "[\\"\\"\\\\u12, {\\"\\xc3\\xa9\\": [], \\"b\\": {\\"1\\": 1e+21, \\"\\": '
  '{\\"10\\": 1e+21,", "", "-0\\\\ude00.0", "[{\\"\\": \\"a\\"}]", "1.5", "123456789", "{\\"b\\": 1e+300, \\"1\\": {\\"a\\": [1e+300,-1, {\\"1\\": '
  '\\"\\", \\"10\\": -1, \\"\\": \\"\\"}]}}"]\n'
  '  end\n'
  '  def one(t: string): integer do\n'
  '    r = JSON.decode(t)\n'
  '    IO.puts(inspect(r))\n'
  '    case r do\n'
  '      ok(v) ->\n'
  '        IO.puts(JSON.encode!(v))\n'
  '        IO.puts(JSON.encode!(v, [pretty: true]))\n'
  '        IO.puts(inspect(JSON.decode(JSON.encode!(v)) == r))\n'
  '        0\n'
  '      error(_) -> 1\n'
  '    end\n'
  '  end\n'
  '  def main() do\n'
  '    Enum.each(part0(), fn t -> one(t) end)\n'
  '    Enum.each(part1(), fn t -> one(t) end)\n'
  '    Enum.each(part2(), fn t -> one(t) end)\n'
  '  end\n'
  'end\n',
  0,
  b'{:error, {:invalid_byte, 24, 0}}\n{:ok, []}\n[]\n[]\ntrue\n{:error, {:unexpected_end, 3}}\n{:error, {:unexpected_end, 0}}\n{:error, {:unexpecte'
  b'd_end, 0}}\n{:ok, -1}\n-1\n-1\ntrue\n{:error, {:invalid_byte, 1, 127}}\n{:error, {:invalid_byte, 5, 34}}\n{:ok, %{"0" => 1.5}}\n{"0":1.5}\n{\n  "0'
  b'": 1.5\n}\ntrue\n{:ok, %{"" => [["a"], -1], "k- y" => []}}\n{"":[["a"],-1],"k- y":[]}\n{\n  "": [\n    [\n      "a"\n    ],\n    -1\n  ],\n  "k-'
  b' y": []\n}\ntrue\n{:ok, 1.0e300}\n1.0e300\n1.0e300\ntrue\n{:error, {:invalid_byte, 7, 120}}\n{:error, {:invalid_byte, 0, 195}}\n{:error, {:invali'
  b'd_byte, 0, 117}}\n{:ok, %{"\xc3\xa9" => ""}}\n{"\xc3\xa9":""}\n{\n  "\xc3\xa9": ""\n}\ntrue\n{:ok, [%{"10" => 5.0e-324, "a" => [%{"\xc3\xa9" =>'
  b' true}, 1.0e300, []], "\xc3\xa9" => %{"" => %{}, "1" => %{}}}, %{"" => %{"\xc3\xa9" => %{"a" => 1.5, "k y" => 123456789.25}}, "10" => -0.0}]}\n[{'
  b'"10":5.0e-324,"a":[{"\xc3\xa9":true},1.0e300,[]],"\xc3\xa9":{"":{},"1":{}}},{"":{"\xc3\xa9":{"a":1.5,"k y":123456789.25}},"10":-0.0}]\n[\n  {\n  '
  b'  "10": 5.0e-324,\n    "a": [\n      {\n        "\xc3\xa9": true\n      },\n      1.0e300,\n      []\n    ],\n    "\xc3\xa9": {\n      "": {},\n  '
  b'    "1": {}\n    }\n  },\n  {\n    "": {\n      "\xc3\xa9": {\n        "a": 1.5,\n        "k y": 123456789.25\n      }\n    },\n    "10": -0.0\n '
  b' }\n]\ntrue\n{:error, {:invalid_byte, 1, 255}}\n{:error, {:invalid_byte, 1, 114}}\n{:error, {:invalid_byte, 2, 9}}\n{:ok, %{"1" => 1.5, "10" => [%'
  b'{"10" => "", "\xc3\xa9" => %{"" => "\xf0\x9f\x98\x80", "b" => -1, "\xc3\xa9" => 1.0e300}}], "k y" => %{"k y" => []}}}\n{"1":1.5,"10":[{"10":"'
  b'","\xc3\xa9":{"":"\xf0\x9f\x98\x80","b":-1,"\xc3\xa9":1.0e300}}],"k y":{"k y":[]}}\n{\n  "1": 1.5,\n  "10": [\n    {\n      "10": "",\n      "'
  b'\xc3\xa9": {\n        "": "\xf0\x9f\x98\x80",\n        "b": -1,\n        "\xc3\xa9": 1.0e300\n      }\n    }\n  ],\n  "k y": {\n    "k y": []\n  '
  b'}\n}\ntrue\n{:error, {:invalid_byte, 3, 44}}\n{:error, {:invalid_byte, 0, 93}}\n{:ok, "\\u2028 \\"q\\"\\\\"}\n"\xe2\x80\xa8 \\"q\\"\\\\"'
  b'\n"\xe2\x80\xa8 \\"q\\"\\\\"\ntrue\n{:error, {:invalid_byte, 59, 91}}\n{:error, {:unexpected_end, 2}}\n{:ok, [123456789.25, "\xf0\x9f\x98\x80"'
  b', "\xc3\xa9"]}\n[123456789.25,"\xf0\x9f\x98\x80","\xc3\xa9"]\n[\n  123456789.25,\n  "\xf0\x9f\x98\x80",\n  "\xc3\xa9"\n]\ntrue\n{:error, {:invalid'
  b'_byte, 20, 32}}\n{:ok, true}\ntrue\ntrue\ntrue\n{:error, {:invalid_byte, 39, 44}}\n{:error, {:unexpected_end, 27}}\n{:error, {:unexpected_end, '
  b'6}}\n{:error, {:invalid_byte, 1, 120}}\n{:error, {:invalid_byte, 45, 98}}\n{:ok, %{"k y" => "a", "\xc3\xa9" => false}}\n{"k y":"a","\xc3\xa9":fa'
  b'lse}\n{\n  "k y": "a",\n  "\xc3\xa9": false\n}\ntrue\n{:ok, %{"1" => 123456789.25, "b1e999" => %{"" => [%{}, %{"k y" => nil}]}, "\xc3\xa9" => 1.0e'
  b'300}}\n{"1":123456789.25,"b1e999":{"":[{},{"k y":null}]},"\xc3\xa9":1.0e300}\n{\n  "1": 123456789.25,\n  "b1e999": {\n    "": [\n      {},\n     '
  b' {\n        "k y": null\n      }\n    ]\n  },\n  "\xc3\xa9": 1.0e300\n}\ntrue\n{:error, {:unexpected_end, 51}}\n{:ok, [%{}, [3.0, %{}]]}\n[{},[3'
  b'.0,{}]]\n[\n  {},\n  [\n    3.0,\n    {}\n  ]\n]\ntrue\n{:ok, 1.2345678901234567e19}\n1.2345678901234567e19\n1.2345678901234567e19\ntrue\n{:error'
  b', {:unexpected_end, 19}}\n{:ok, 1.0e21}\n1.0e21\n1.0e21\ntrue\n{:error, {:invalid_byte, 1, 50}}\n{:error, {:invalid_byte, 1, 34}}\n{:ok, -2.5e-'
  b'7}\n-2.5e-7\n-2.5e-7\ntrue\n{:error, {:invalid_byte, 34, 108}}\n{:error, {:invalid_byte, 2, 93}}\n{:error, {:invalid_byte, 2, 114}}\n{:error, {'
  b':unexpected_end, 2}}\n{:error, {:invalid_byte, 0, 92}}\n{:error, {:invalid_byte, 1, 195}}\n{:error, {:unexpected_end, 3}}\n{:error, {:unexpected'
  b'_end, 110}}\n{:error, {:invalid_byte, 1, 127}}\n{:error, {:invalid_byte, 8, 195}}\n{:error, {:invalid_byte, 1, 92}}\n{:error, {:unexpected_end, '
  b'32}}\n{:ok, 123456789.25}\n123456789.25\n123456789.25\ntrue\n{:error, {:invalid_byte, 1, 117}}\n{:ok, 1.5}\n1.5\n1.5\ntrue\n{:ok, %{"" => [%{"" =>'
  b' ["\xc3\xa9"], "\xc3\xa9" => [-2.5e-7]}], "k y" => %{"" => %{"" => 5.0e-324, "k y" => 3.0}, "b" => %{"b" => ["\xf0\x9f\x98\x80", "\xc3\xa9", "'
  b'\xf0\x9f\x98\x80"], "k y" => 5.0e-324}}}}\n{"":[{"":["\xc3\xa9"],"\xc3\xa9":[-2.5e-7]}],"k y":{"":{"":5.0e-324,"k y":3.0},"b":{"b":["'
  b'\xf0\x9f\x98\x80","\xc3\xa9","\xf0\x9f\x98\x80"],"k y":5.0e-324}}}\n{\n  "": [\n    {\n      "": [\n        "\xc3\xa9"\n      ],\n      "\xc3\xa9'
  b'": [\n        -2.5e-7\n      ]\n    }\n  ],\n  "k y": {\n    "": {\n      "": 5.0e-324,\n      "k y": 3.0\n    },\n    "b": {\n      "b": [\n   '
  b'     "\xf0\x9f\x98\x80",\n        "\xc3\xa9",\n        "\xf0\x9f\x98\x80"\n      ],\n      "k y": 5.0e-324\n    }\n  }\n}\ntrue\n{:error, {:inv'
  b'alid_byte, 14, 92}}\n{:error, {:invalid_byte, 0, 125}}\n{:ok, "a"}\n"a"\n"a"\ntrue\n{:error, {:unexpected_end, 2}}\n{:error, {:invalid_byte, 1,'
  b' 92}}\n{:ok, false}\nfalse\nfalse\ntrue\n{:ok, []}\n[]\n[]\ntrue\n{:error, {:invalid_byte, 1, 92}}\n{:error, {:invalid_byte, 42, 92}}\n{:error,'
  b' {:unexpected_end, 4}}\n{:ok, 5.0e-324}\n5.0e-324\n5.0e-324\ntrue\n{:ok, %{}}\n{}\n{}\ntrue\n{:ok, "\xc3\xa9"}\n"\xc3\xa9"\n"\xc3\xa9"\ntrue\n{'
  b':error, {:invalid_byte, 2, 43}}\n{:ok, -2.5}\n-2.5\n-2.5\ntrue\n{:error, {:unexpected_end, 1}}\n{:ok, "\xf0\x9f\x98\x80nul"}\n"\xf0\x9f\x98\x80'
  b'nul"\n"\xf0\x9f\x98\x80nul"\ntrue\n{:error, {:invalid_byte, 2, 123}}\n{:error, {:unexpected_end, 22}}\n{:error, {:unexpected_sequence, 7, "\\\\'
  b'u001<"}}\n{:ok, %{}}\n{}\n{}\ntrue\n{:error, {:unexpected_end, 5}}\n{:error, {:unexpected_end, 13}}\n{:error, {:invalid_byte, 5, 92}}\n{:error, '
  b'{:invalid_byte, 5, 101}}\n{:ok, 3.0}\n3.0\n3.0\ntrue\n{:error, {:invalid_byte, 1, 48}}\n{:error, {:invalid_byte, 0, 92}}\n{:error, {:invalid_by'
  b'te, 1, 110}}\n{:error, {:invalid_byte, 13, 58}}\n{:error, {:unexpected_end, 0}}\n{:ok, ["\\u2028 \\"q\\"\\\\", %{"a" => %{"b" => %{"10" => true,'
  b' "\xc3\xa9" => "\\u2028 \\"q\\"\\\\"}, "\xc3\xa9" => ""}}, %{}]}\n["\xe2\x80\xa8 \\"q\\"\\\\",{"a":{"b":{"10":true,"\xc3\xa9":"\xe2\x80\xa8 \\"'
  b'q\\"\\\\"},"\xc3\xa9":""}},{}]\n[\n  "\xe2\x80\xa8 \\"q\\"\\\\",\n  {\n    "a": {\n      "b": {\n        "10": true,\n        "\xc3\xa9": "'
  b'\xe2\x80\xa8 \\"q\\"\\\\"\n      },\n      "\xc3\xa9": ""\n    }\n  },\n  {}\n]\ntrue\n{:ok, [%{"a" => "a", "\xc3\xa9" => 1.2345678901234567e19},'
  b' "\\u2028 \\"q\\"\\\\"]}\n[{"a":"a","\xc3\xa9":1.2345678901234567e19},"\xe2\x80\xa8 \\"q\\"\\\\"]\n[\n  {\n    "a": "a",\n    "\xc3\xa9": 1.234'
  b'5678901234567e19\n  },\n  "\xe2\x80\xa8 \\"q\\"\\\\"\n]\ntrue\n{:ok, %{"k t" => %{}}}\n{"k t":{}}\n{\n  "k t": {}\n}\ntrue\n{:ok, %{"k y" =>'
  b' "\xc3\xa9"}}\n{"k y":"\xc3\xa9"}\n{\n  "k y": "\xc3\xa9"\n}\ntrue\n{:error, {:invalid_byte, 15, 226}}\n{:ok, [false, [[]]]}\n[false,[[]]]\n[\n '
  b' false,\n  [\n    []\n  ]\n]\ntrue\n{:ok, ""}\n""\n""\ntrue\n{:error, {:invalid_byte, 36, 92}}\n{:error, {:unexpected_end, 73}}\n{:ok, <<0, 31, '
  b'60, 62, 38>>}\n"\\u0000\\u001F<>&"\n"\\u0000\\u001F<>&"\ntrue\n{:error, {:invalid_byte, 29, 58}}\n{:ok, -2.5}\n-2.5\n-2.5\ntrue\n{:error, {:inval'
  b'id_byte, 97, 92}}\n{:error, {:invalid_byte, 2, 97}}\n{:ok, %{}}\n{}\n{}\ntrue\n{:ok, false}\nfalse\nfalse\ntrue\n{:ok, "\\u2028 \\"q\\"\\\\"}\n"'
  b'\xe2\x80\xa8 \\"q\\"\\\\"\n"\xe2\x80\xa8 \\"q\\"\\\\"\ntrue\n{:ok, []}\n[]\n[]\ntrue\n{:error, {:invalid_byte, 1, 92}}\n{:ok, 1}\n1\n1\ntrue\n{:er'
  b'ror, {:unexpected_end, 0}}\n{:error, {:unexpected_end, 72}}\n{:error, {:unexpected_end, 2}}\n{:error, {:unexpected_end, 0}}\n{:ok, "\xc3\xa91"'
  b'}\n"\xc3\xa91"\n"\xc3\xa91"\ntrue\n{:ok, %{"1" => -2.5e-7, "k y" => %{"" => %{"10" => [1.0e300, 123456789.25, -2.5e-7]}, "\xc3\xa9" => -1}, "\xc3'
  b'\xa9" => %{"10" => %{"1" => %{"\xc3\xa9" => 123456789.25}, "k y" => %{"\xc3\xa9" => 1.0e300}}, "a" => [], "\xc3\xa9" => %{"b" => %{"" => nil}}}}}'
  b'\n{"1":-2.5e-7,"k y":{"":{"10":[1.0e300,123456789.25,-2.5e-7]},"\xc3\xa9":-1},"\xc3\xa9":{"10":{"1":{"\xc3\xa9":123456789.25},"k y":{"\xc3\xa9":1'
  b'.0e300}},"a":[],"\xc3\xa9":{"b":{"":null}}}}\n{\n  "1": -2.5e-7,\n  "k y": {\n    "": {\n      "10": [\n        1.0e300,\n        123456789.25,\n '
  b'       -2.5e-7\n      ]\n    },\n    "\xc3\xa9": -1\n  },\n  "\xc3\xa9": {\n    "10": {\n      "1": {\n        "\xc3\xa9": 123456789.25\n      '
  b'},\n      "k y": {\n        "\xc3\xa9": 1.0e300\n      }\n    },\n    "a": [],\n    "\xc3\xa9": {\n      "b": {\n        "": null\n      }\n  '
  b'  }\n  }\n}\ntrue\n{:ok, false}\nfalse\nfalse\ntrue\n{:error, {:invalid_byte, 12, 169}}\n{:ok, [%{"1" => %{"a" => 0, "\xc3\xa9" => []}, "a" => '
  b'[%{"a" => -2.5e-7, "k y" => 1.5}], "\xc3\xa9" => %{"1" => %{"" => 123456789.25}, "\xc3\xa9" => %{"\xc3\xa9" => -0.0}}}, [%{"10" => "\\u2028 \\"q'
  b'\\"\\\\", "b" => 0, "\xc3\xa9" => %{"1" => true}}, %{"" => [1.0e300, nil, 123456789.25], "10" => ["\xc3\xa9", 123456789.25, <<0, 31, 60, 62, 38'
  b'>>], "b" => %{}}, [%{"1" => 1.2345678901234567e19, "k y" => -1}, true, %{}]]]}\n[{"1":{"a":0,"\xc3\xa9":[]},"a":[{"a":-2.5e-7,"k y":1.5}],"'
  b'\xc3\xa9":{"1":{"":123456789.25},"\xc3\xa9":{"\xc3\xa9":-0.0}}},[{"10":"\xe2\x80\xa8 \\"q\\"\\\\","b":0,"\xc3\xa9":{"1":true}},{"":[1.0e300,null,'
  b'123456789.25],"10":["\xc3\xa9",123456789.25,"\\u0000\\u001F<>&"],"b":{}},[{"1":1.2345678901234567e19,"k y":-1},true,{}]]]\n[\n  {\n    "1": {\n '
  b'     "a": 0,\n      "\xc3\xa9": []\n    },\n    "a": [\n      {\n        "a": -2.5e-7,\n        "k y": 1.5\n      }\n    ],\n    "\xc3\xa9": {\n  '
  b'    "1": {\n        "": 123456789.25\n      },\n      "\xc3\xa9": {\n        "\xc3\xa9": -0.0\n      }\n    }\n  },\n  [\n    {\n      "10": "'
  b'\xe2\x80\xa8 \\"q\\"\\\\",\n      "b": 0,\n      "\xc3\xa9": {\n        "1": true\n      }\n    },\n    {\n      "": [\n        1.0e300,\n      '
  b'  null,\n        123456789.25\n      ],\n      "10": [\n        "\xc3\xa9",\n        123456789.25,\n        "\\u0000\\u001F<>&"\n      ],\n     '
  b' "b": {}\n    },\n    [\n      {\n        "1": 1.2345678901234567e19,\n        "k y": -1\n      },\n      true,\n      {}\n    ]\n  ]\n]\ntrue\n{'
  b':error, {:invalid_byte, 27, 50}}\n{:error, {:invalid_byte, 0, 226}}\n{:error, {:invalid_byte, 74, 34}}\n{:error, {:invalid_byte, 0, 92}}\n{:erro'
  b'r, {:invalid_byte, 6, 113}}\n{:error, {:unexpected_end, 3}}\n{:error, {:invalid_byte, 3, 34}}\n{:error, {:invalid_byte, 2, 93}}\n{:error, {:unex'
  b'pected_end, 10}}\n{:ok, "\\u2028 \\"q\\"\\\\"}\n"\xe2\x80\xa8 \\"q\\"\\\\"\n"\xe2\x80\xa8 \\"q\\"\\\\"\ntrue\n{:error, {:invalid_byte, 3, 92}}\n{'
  b':ok, 1.0e300}\n1.0e300\n1.0e300\ntrue\n{:ok, <<0, 31, 60, 62, 38, 54>>}\n"\\u0000\\u001F<>&6"\n"\\u0000\\u001F<>&6"\ntrue\n{:ok, 1.5}\n1.5\n1.'
  b'5\ntrue\n{:error, {:unexpected_end, 0}}\n{:error, {:invalid_byte, 0, 92}}\n{:error, {:invalid_byte, 0, 46}}\n{:error, {:unexpected_end, 0}}\n{:err'
  b'or, {:unexpected_end, 22}}\n{:error, {:invalid_byte, 1, 58}}\n{:ok, 1}\n1\n1\ntrue\n{:error, {:invalid_byte, 1, 34}}\n{:ok, "\\u2028 \\"q\\"\\\\'
  b'"}\n"\xe2\x80\xa8 \\"q\\"\\\\"\n"\xe2\x80\xa8 \\"q\\"\\\\"\ntrue\n{:error, {:unexpected_end, 8}}\n{:error, {:invalid_byte, 3, 92}}\n{:error, {:u'
  b'nexpected_end, 0}}\n{:error, {:invalid_byte, 2, 92}}\n{:ok, [%{"" => "a"}]}\n[{"":"a"}]\n[\n  {\n    "": "a"\n  }\n]\ntrue\n{:ok, 1.5}\n1.5\n1.5'
  b'\ntrue\n{:ok, 123456789}\n123456789\n123456789\ntrue\n{:ok, %{"1" => %{"a" => [1.0e300, -1, %{"" => "", "1" => "", "10" => -1}]}, "b" => 1.0e300}}'
  b'\n{"1":{"a":[1.0e300,-1,{"":"","1":"","10":-1}]},"b":1.0e300}\n{\n  "1": {\n    "a": [\n      1.0e300,\n      -1,\n      {\n        "": "",\n    '
  b'    "1": "",\n        "10": -1\n      }\n    ]\n  },\n  "b": 1.0e300\n}\ntrue\n',
  b'',
  {},
  b''),
 ('defmodule Main do\n'
  '  def main() do\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "é")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "[1,é]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "\\"\\\\u12G4\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "\\"\\\\uzzzz\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "\\"\\\\u00e9\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "\\"\\\\q \\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "nulé")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "€")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "[\\"a\\" €]")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "{\\"a\\"€}")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "\\"\\\\ud83d\\\\ude00\\"")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 57) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 58) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 59) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 60) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 61) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 62) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 63) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 64) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 121) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 125) <> "\\"\\\\u12")))\n'
  '    IO.puts(inspect(JSON.decode(String.duplicate(" ", 127) <> "\\"\\\\u12")))\n'
  '  end\n'
  'end\n',
  0,
  b'{:error, {:invalid_byte, 57, 195}}\n{:error, {:invalid_byte, 58, 195}}\n{:error, {:invalid_byte, 59, 195}}\n{:error, {:invalid_byte, 60, 195}}\n'
  b'{:error, {:invalid_byte, 61, 195}}\n{:error, {:invalid_byte, 62, 195}}\n{:error, {:invalid_byte, 63, 195}}\n{:error, {:invalid_byte, 64, 195}}\n'
  b'{:error, {:invalid_byte, 121, 195}}\n{:error, {:invalid_byte, 125, 195}}\n{:error, {:invalid_byte, 127, 195}}\n{:error, {:invalid_byte, 60, 195'
  b'}}\n{:error, {:invalid_byte, 61, 195}}\n{:error, {:invalid_byte, 62, 195}}\n{:error, {:invalid_byte, 63, 195}}\n{:error, {:invalid_byte, 64, 195'
  b'}}\n{:error, {:invalid_byte, 65, 195}}\n{:error, {:invalid_byte, 66, 195}}\n{:error, {:invalid_byte, 67, 195}}\n{:error, {:invalid_byte, 124, 19'
  b'5}}\n{:error, {:invalid_byte, 128, 195}}\n{:error, {:invalid_byte, 130, 195}}\n{:error, {:unexpected_sequence, 58, "\\\\u12G4"}}\n{:error, {:unexp'
  b'ected_sequence, 59, "\\\\u12G4"}}\n{:error, {:unexpected_sequence, 60, "\\\\u12G4"}}\n{:error, {:unexpected_sequence, 61, "\\\\u12G4"}}\n{:error,'
  b' {:unexpected_sequence, 62, "\\\\u12G4"}}\n{:error, {:unexpected_sequence, 63, "\\\\u12G4"}}\n{:error, {:unexpected_sequence, 64, "\\\\u12G4"}}\n'
  b'{:error, {:unexpected_sequence, 65, "\\\\u12G4"}}\n{:error, {:unexpected_sequence, 122, "\\\\u12G4"}}\n{:error, {:unexpected_sequence, 126, "\\'
  b'\\u12G4"}}\n{:error, {:unexpected_sequence, 128, "\\\\u12G4"}}\n{:error, {:unexpected_sequence, 58, "\\\\uzzzz"}}\n{:error, {:unexpected_sequenc'
  b'e, 59, "\\\\uzzzz"}}\n{:error, {:unexpected_sequence, 60, "\\\\uzzzz"}}\n{:error, {:unexpected_sequence, 61, "\\\\uzzzz"}}\n{:error, {:unexpected'
  b'_sequence, 62, "\\\\uzzzz"}}\n{:error, {:unexpected_sequence, 63, "\\\\uzzzz"}}\n{:error, {:unexpected_sequence, 64, "\\\\uzzzz"}}\n{:error, {:un'
  b'expected_sequence, 65, "\\\\uzzzz"}}\n{:error, {:unexpected_sequence, 122, "\\\\uzzzz"}}\n{:error, {:unexpected_sequence, 126, "\\\\uzzzz"}}\n{:e'
  b'rror, {:unexpected_sequence, 128, "\\\\uzzzz"}}\n{:ok, "\xc3\xa9"}\n{:ok, "\xc3\xa9"}\n{:ok, "\xc3\xa9"}\n{:ok, "\xc3\xa9"}\n{:ok, "\xc3\xa9"}\n{:'
  b'ok, "\xc3\xa9"}\n{:ok, "\xc3\xa9"}\n{:ok, "\xc3\xa9"}\n{:ok, "\xc3\xa9"}\n{:ok, "\xc3\xa9"}\n{:ok, "\xc3\xa9"}\n{:error, {:invalid_byte, 59, 113}}'
  b'\n{:error, {:invalid_byte, 60, 113}}\n{:error, {:invalid_byte, 61, 113}}\n{:error, {:invalid_byte, 62, 113}}\n{:error, {:invalid_byte, 63, 113}}'
  b'\n{:error, {:invalid_byte, 64, 113}}\n{:error, {:invalid_byte, 65, 113}}\n{:error, {:invalid_byte, 66, 113}}\n{:error, {:invalid_byte, 123, 113}'
  b'}\n{:error, {:invalid_byte, 127, 113}}\n{:error, {:invalid_byte, 129, 113}}\n{:error, {:invalid_byte, 58, 117}}\n{:error, {:invalid_byte, 59, 11'
  b'7}}\n{:error, {:invalid_byte, 60, 117}}\n{:error, {:invalid_byte, 61, 117}}\n{:error, {:invalid_byte, 62, 117}}\n{:error, {:invalid_byte, 63, 11'
  b'7}}\n{:error, {:invalid_byte, 64, 117}}\n{:error, {:invalid_byte, 65, 117}}\n{:error, {:invalid_byte, 122, 117}}\n{:error, {:invalid_byte, 126, '
  b'117}}\n{:error, {:invalid_byte, 128, 117}}\n{:error, {:invalid_byte, 57, 226}}\n{:error, {:invalid_byte, 58, 226}}\n{:error, {:invalid_byte, 59,'
  b' 226}}\n{:error, {:invalid_byte, 60, 226}}\n{:error, {:invalid_byte, 61, 226}}\n{:error, {:invalid_byte, 62, 226}}\n{:error, {:invalid_byte, 63,'
  b' 226}}\n{:error, {:invalid_byte, 64, 226}}\n{:error, {:invalid_byte, 121, 226}}\n{:error, {:invalid_byte, 125, 226}}\n{:error, {:invalid_byte, 1'
  b'27, 226}}\n{:error, {:invalid_byte, 62, 226}}\n{:error, {:invalid_byte, 63, 226}}\n{:error, {:invalid_byte, 64, 226}}\n{:error, {:invalid_byte, '
  b'65, 226}}\n{:error, {:invalid_byte, 66, 226}}\n{:error, {:invalid_byte, 67, 226}}\n{:error, {:invalid_byte, 68, 226}}\n{:error, {:invalid_byte, '
  b'69, 226}}\n{:error, {:invalid_byte, 126, 226}}\n{:error, {:invalid_byte, 130, 226}}\n{:error, {:invalid_byte, 132, 226}}\n{:error, {:invalid_byt'
  b'e, 61, 226}}\n{:error, {:invalid_byte, 62, 226}}\n{:error, {:invalid_byte, 63, 226}}\n{:error, {:invalid_byte, 64, 226}}\n{:error, {:invalid_byt'
  b'e, 65, 226}}\n{:error, {:invalid_byte, 66, 226}}\n{:error, {:invalid_byte, 67, 226}}\n{:error, {:invalid_byte, 68, 226}}\n{:error, {:invalid_byt'
  b'e, 125, 226}}\n{:error, {:invalid_byte, 129, 226}}\n{:error, {:invalid_byte, 131, 226}}\n{:ok, "\xf0\x9f\x98\x80"}\n{:ok, "\xf0\x9f\x98\x80"}\n{:'
  b'ok, "\xf0\x9f\x98\x80"}\n{:ok, "\xf0\x9f\x98\x80"}\n{:ok, "\xf0\x9f\x98\x80"}\n{:ok, "\xf0\x9f\x98\x80"}\n{:ok, "\xf0\x9f\x98\x80"}\n{:ok, "\xf0'
  b'\x9f\x98\x80"}\n{:ok, "\xf0\x9f\x98\x80"}\n{:ok, "\xf0\x9f\x98\x80"}\n{:ok, "\xf0\x9f\x98\x80"}\n{:error, {:unexpected_end, 62}}\n{:error, {:unexp'
  b'ected_end, 63}}\n{:error, {:unexpected_end, 64}}\n{:error, {:unexpected_end, 65}}\n{:error, {:unexpected_end, 66}}\n{:error, {:unexpected_end, 6'
  b'7}}\n{:error, {:unexpected_end, 68}}\n{:error, {:unexpected_end, 69}}\n{:error, {:unexpected_end, 126}}\n{:error, {:unexpected_end, 130}}\n{:erro'
  b'r, {:unexpected_end, 132}}\n',
  b'',
  {},
  b''),
 ('defmodule Main do\n'
  '  def main() do\n'
  '    big = "[" <> String.duplicate("{\\"name\\": \\"x\\", \\"n\\": [1, 2.5, null, true]}, ", 2500) <> "0]"\n'
  '    case JSON.decode(big) do\n'
  '      ok(v) ->\n'
  '        t = JSON.encode!(v)\n'
  '        IO.puts(inspect({byte_size(t), String.slice(t, 0, 60), JSON.decode(t) == ok(v)}))\n'
  '      error(e) -> IO.puts(inspect(e))\n'
  '    end\n'
  '  end\n'
  'end\n',
  0,
  b'{87503, "[{\\"n\\":[1,2.5,null,true],\\"name\\":\\"x\\"},{\\"n\\":[1,2.5,null,true],\\"", true}\n',
  b'',
  {},
  b''),
 ('defmodule Main do\n'
  '  struct Item do\n'
  '    id: string\n'
  '    price: integer\n'
  '    tags: list[string]\n'
  '    note: option[string]\n'
  '  end\n'
  '  struct Order do\n'
  '    items: list[Item]\n'
  '    by: map[string, Item]\n'
  '    seen: set[integer]\n'
  '    at: Date\n'
  '    total: float\n'
  '    kind: Kind\n'
  '    span: Range\n'
  '  end\n'
  '  type Kind do\n'
  '    plain\n'
  '    gift(to: string, wrapped: boolean)\n'
  '  end\n'
  '  type Tree do\n'
  '    leaf\n'
  '    node(left: Tree, value: integer, right: Tree)\n'
  '  end\n'
  '  def round(order: Order): string do\n'
  '    text = JSON.encode!(order)\n'
  '    back: result[Order, string] = JSON.decode_as(text)\n'
  '    case back do\n'
  '      ok(again) -> inspect(again == order) <> " " <> text\n'
  '      error(reason) -> reason\n'
  '    end\n'
  '  end\n'
  '  def main() do\n'
  '    pen = %Item{id: "p", price: 3, tags: ["a", "b"], note: some("n")}\n'
  '    ink = %Item{id: "i", price: 9, tags: [], note: none}\n'
  '    IO.puts(round(%Order{items: [pen, ink], by: %{"p" => pen}, seen: MapSet.new([3, 1]), at: ~D[2024-02-29], total: 12.5, kind: Kind.gift("al", '
  'true), span: 1..9//2}))\n'
  '    IO.puts(round(%Order{items: [], by: %{}, seen: MapSet.new([]), at: ~D[1999-12-31], total: 1.0e21, kind: Kind.plain, span: 5..1}))\n'
  '    tree = Tree.node(Tree.node(Tree.leaf, 1, Tree.leaf), 2, Tree.node(Tree.leaf, 3, Tree.leaf))\n'
  '    grown: result[Tree, string] = JSON.decode_as(JSON.encode!(tree))\n'
  '    IO.puts(inspect(grown == ok(tree)) <> JSON.encode!(tree, [pretty: true]))\n'
  '    bad: result[Tree, string] = JSON.decode_as("{\\"node\\": [\\"leaf\\", 1, {\\"node\\": [\\"leaf\\", \\"x\\", \\"leaf\\"]}]}")\n'
  '    IO.puts(inspect(bad))\n'
  '    IO.puts(inspect(JSON.encode!(Enum.map(1..3, fn i -> {i, Integer.to_string(i), Float.from_integer(i) * 0.5} end))))\n'
  '  end\n'
  'end\n',
  0,
  (b'true {"items":[{"id":"p","price":3,"tags":["a","b"],"note":"n"},{"id":"i","price":9,"tags":[],"note":null}],"by":{"p":{"id":"p","price":3,"tags"'
   b':["a","b"],"note":"n"}},"seen":[1,3],"at":{"year":2024,"month":2,"day":29},"total":12.5,"kind":{"gift":["al",true]},"span":{"first":1,"last":9,"'
   b'step":2}}\ntrue {"items":[],"by":{},"seen":[],"at":{"year":1999,"month":12,"day":31},"total":1.0e21,"kind":"plain","span":{"first":5,"last":1,"st'
   b'ep":-1}}\ntrue{\n  "node": [\n    {\n      "node": [\n        "leaf",\n        1,\n        "leaf"\n      ]\n    },\n    2,\n    {\n      "node":'
   b' [\n        "leaf",\n        3,\n        "leaf"\n      ]\n    }\n  ]\n}\nerror("node[2].node[1]: expected an integer, found a string")\n"[[1,'
   b'\\"1\\",0.5],[2,\\"2\\",1.0],[3,\\"3\\",1.5]]"\n'),
  b'',
  {},
  b''),
 ('defmodule Main do\n  def main() do\n    IO.puts("before")\n    IO.puts(inspect(JSON.decode!("[1,")))\n  end\nend\n',
  2,
  b'before\n',
  b'<stdin>:4:21: unexpected end of JSON binary at position (byte offset) 3\n  at Main.main (<stdin>:4)\n',
  {},
  b''),
 ('defmodule Main do\n  def main() do\n    IO.puts("before")\n    IO.puts(inspect(JSON.decode!("")))\n  end\nend\n',
  2,
  b'before\n',
  b'<stdin>:4:21: unexpected end of JSON binary at position (byte offset) 0\n  at Main.main (<stdin>:4)\n',
  {},
  b''),
 ('defmodule Main do\n  def main() do\n    IO.puts("before")\n    IO.puts(inspect(JSON.encode!(1.0e308 * Float.from_integer(10))))\n  end\nend\n',
  2,
  b'before\n',
  b'<stdin>:4:42: bad argument in arithmetic expression\n  at Main.main (<stdin>:4)\n',
  {},
  b''),
 ('defmodule Main do\n'
  '  def main() do\n'
  '    IO.puts("before")\n'
  '    IO.puts(inspect(JSON.encode!([{1, fn(x: integer): integer do x end}])))\n'
  '  end\n'
  'end\n',
  2,
  b'before\n',
  b'<stdin>:4:21: #Function<> cannot be written as JSON\n  at Main.main (<stdin>:4)\n',
  {},
  b''),
 ('defmodule Main do\n  def main() do\n    IO.puts("before")\n    IO.puts(inspect(JSON.encode!(1, [pretty: true, ugly: false])))\n  end\nend\n',
  2,
  b'before\n',
  b'<stdin>:4:21: expected a function, got: [pretty: true, ugly: false]\n  at Main.main (<stdin>:4)\n',
  {},
  b''),
 ('defmodule Main do\n  def main() do\n    IO.puts("before")\n    IO.puts(inspect(JSON.encode!(~r/a/)))\n  end\nend\n',
  2,
  b'before\n',
  b'<stdin>:4:21: #Regexp<> cannot be written as JSON\n  at Main.main (<stdin>:4)\n',
  {},
  b''),
 ('defmodule Main do\n'
  '  def main() do\n'
  '    r = HTTP.json(201, JSON.object(%{"ok" => JSON.boolean(true), "n" => JSON.list([JSON.integer(1), JSON.null])}))\n'
  '    IO.puts(inspect({r.status, r.headers, r.body}))\n'
  '  end\n'
  'end\n',
  0,
  b'{201, [{"content-type", "application/json"}], "{\\"n\\":[1,null],\\"ok\\":true}"}\n',
  b'',
  {},
  b'')]
# programs the pinned compiler rejects
REJECTS=['defmodule Main do\n  def main() do\n    x = JSON.decode_as("1")\n    IO.puts(inspect(x))\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(inspect(JSON.decode_as("1")))\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    x: result[fn[integer, integer], string] = JSON.decode_as("1")\n    IO.puts("x")\n  end\nend\n',
 'defmodule Main do\n'
 '  def main() do\n'
 '    x: result[map[tuple[integer, integer], integer], string] = JSON.decode_as("1")\n'
 '    IO.puts("x")\n'
 '  end\n'
 'end\n',
 'defmodule Main do\n  def main() do\n    x: result[list[map[string, set[regex]]], string] = JSON.decode_as("1")\n    IO.puts("x")\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    x: result[integer, integer] = JSON.decode_as("1")\n    IO.puts("x")\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    x: integer = JSON.decode_as("1")\n    IO.puts("x")\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    x: result[integer, string] = JSON.decode_as(1)\n    IO.puts("x")\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    x: result[integer, string] = JSON.decode_as("1", "2")\n    IO.puts("x")\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(JSON.encode!(1, 2))\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(JSON.encode!(1, [pretty: 1]))\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(JSON.encode!())\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(JSON.encode(1))\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(inspect(JSON.encode(1, [pretty: true])))\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(inspect(JSON.decode(1)))\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(inspect(JSON.integer("1")))\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(inspect(JSON.nothing))\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    x: result[stream[integer], string] = JSON.decode_as("1")\n    IO.puts("x")\n  end\nend\n',
 'defmodule Main do\n  def main() do\n    IO.puts(JSON.encode!(fn x -> x end))\n  end\nend\n',
 'defmodule Main do\n'
 '  def get(t: string): result[integer, string] do\n'
 '    case JSON.decode_as(t) do\n'
 '      ok(v) -> ok(v)\n'
 '      error(e) -> error(e)\n'
 '    end\n'
 '  end\n'
 '  def main() do\n'
 '    IO.puts(inspect(get("1")))\n'
 '  end\n'
 'end\n']
# files laid out in the directory the programs run in
FILES={}


def verify(compiler):
    with tempfile.TemporaryDirectory(prefix='alchem-json_library-') as d:
        out=Path(d)/'out'
        for path,data in FILES.items():
            (Path(d)/path).parent.mkdir(parents=True,exist_ok=True);(Path(d)/path).write_bytes(data)
        for source,status,stdout,stderr,env,stdin in RUNS:
            result=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120)
            assert (result.returncode,result.stderr)==(0,b''),(source,result.returncode,result.stderr)
            out.unlink(missing_ok=True);out.write_bytes(result.stdout);out.chmod(0o700)
            run=subprocess.run([str(out)],capture_output=True,env={'PATH':'',**env},input=stdin,cwd=d,timeout=120)
            assert (run.returncode,run.stdout,run.stderr)==(ended(status),AS_ELIXIR(stdout),stderr),(source,run)
        for source in REJECTS:
            result=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=120)
            assert (result.returncode,result.stdout)==(65,b''),(source,result.returncode)
        extra=""
    print(f'PASS json_library: {len(RUNS)} programs run as the pinned compiler runs them, {len(REJECTS)} rejected{extra}; the JSON type, decode as in Elixir with its reasons, encode by the type of a value (structs, variants, maps, sets, tuples, options, results, ranges, dates), pretty, decode_as into each of them with the path of what does not fit, 150 mutated texts')


if __name__=='__main__':verify(Path(sys.argv[1]).resolve())
