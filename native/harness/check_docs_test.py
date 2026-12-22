"""The documentation checks catch what they are for: each is given a seeded
defect and must report it, and the same input without the defect and must
not.

Run from native with python3 harness/check_docs_test.py build/dev/alchem.
"""
from pathlib import Path
import copy
import shutil
import sys

import check_docs as docs


def has(problems, part):
    return any(part in problem for problem in problems)


def examples(alchem):
    # A value shown under an alx> line is the value the expression gives.
    assert docs.alx_problems(alchem, 'alx> 1 + 1\n2') == []
    assert has(docs.alx_problems(alchem, 'alx> 1 + 1\n3'), "shows '3' and gives '2'")
    assert has(docs.alx_problems(alchem, 'alx> Map.get(%{"a" => 1}, "a")\nsome(1)'), "gives '1'")
    # What an expression writes comes before its value, as the shell shows it.
    assert docs.alx_problems(alchem, 'alx> total = 2\nalx> IO.puts(total)\n2\n:ok') == []
    # An example that does not compile, or fails, is a problem.
    assert has(docs.alx_problems(alchem, 'alx> String.nope("a")\n"a"'), 'undefined function String.nope')
    assert has(docs.alx_problems(alchem, 'alx> div(1, 0)\n0'), 'status 1')
    # A block is run: as statements, as a program, as a test file, as
    # definitions, as a script, and with a second file.
    assert docs.block_problems(alchem, 'assert(1 + 1 == 2)\n') == []
    assert has(docs.block_problems(alchem, 'assert(1 + 1 == 3)\n'), 'assertion failed')
    assert docs.block_problems(alchem, 'defmodule P do\n  def main() do\n    IO.puts("x")\n  end\nend\n', output='x\n') == []
    assert has(docs.block_problems(alchem, 'defmodule P do\n  def main() do\n    IO.puts("x")\n  end\nend\n', output='y\n'), 'not the output shown')
    assert docs.block_problems(alchem, 'defmodule PTest do\n  test "t" do\n    assert(true)\n  end\nend\n') == []
    assert has(docs.block_problems(alchem, 'defmodule PTest do\n  test "t" do\n    assert(1 == 2)\n  end\nend\n'), '1 failure')
    assert docs.block_problems(alchem, 'def twice(n: integer): integer do\n  n * 2\nend\n') == []
    assert has(docs.block_problems(alchem, 'def twice(n: integer): string do\n  n * 2\nend\n'), 'expected string, found integer')
    assert docs.block_problems(alchem, 'defmodule M do\n  def f(), do: 1\nend\n\nIO.inspect(M.f())\n', output='1\n') == []
    two = '# lib.alc\ndefmodule Lib do\n  def f(): integer do\n    1\n  end\nend\n\ndefmodule P do\n  import "lib.alc"\n  def main() do\n    assert(Lib.f() == %s)\n  end\nend\n'
    assert docs.block_problems(alchem, two % 1) == []
    assert has(docs.block_problems(alchem, two % 2), 'assertion failed')
    # A block marked refused is refused, with the message it shows.
    refused = 'x = 1 < "a"\n# refused: %s\n'
    assert docs.block_problems(alchem, refused % 'expected integer, found string', 'refused') == []
    assert has(docs.block_problems(alchem, refused % 'no such message', 'refused'), "refused, but not with 'no such message'")
    assert has(docs.block_problems(alchem, 'x = 1\n', 'refused'), 'marked refused, and alchem takes it')
    # A fragment is not run, and is counted against the most allowed; a
    # mark that is none is refused.
    page = '# Page\n\n```elixir fragment\nnot a program\n```\n\n```elixir\nassert(true)\n```\n\n```output\n```\n'
    data = {'topics': [], 'functions': [], 'examples': [], 'hello': 'defmodule H do\n  def main() do\n    IO.puts("h")\n  end\nend\n'}
    problems, counts = docs.examples(alchem, data=data, texts={'page.md': page}, allowed=1)
    assert problems == [] and counts['run'] == 2 and counts['fragment'] == ['page.md:3'], (problems, counts)
    problems, _ = docs.examples(alchem, data=data, texts={'page.md': page}, allowed=0)
    assert has(problems, '1 examples are marked fragment and FRAGMENTS allows 0'), problems
    problems, _ = docs.examples(alchem, data=data, texts={'page.md': page.replace('fragment', 'sketch')}, allowed=1)
    assert has(problems, "marked 'sketch'"), problems
    problems, _ = docs.examples(alchem, data=data, texts={'page.md': page.replace('assert(true)', 'assert(false)')}, allowed=1)
    assert has(problems, 'page.md:7: status 1'), problems
    # An example of the guide's own tables is run where it stands.
    topic = ['values', 'Basics', 'Values.', ['A note.'], [], [['an example', 'assert(1 == %s)\n']]]
    function = ['Enum.sum', 'Enum', ['Enum.sum(enum[integer]) -> integer'], [], 'The sum.', 'alx> Enum.sum([1, 2])\n%s']
    for value, wrong in (('1', False), ('2', True)):
        seeded = dict(data, topics=[topic[:5] + [[['an example', topic[5][0][1] % value]]]])
        assert has(docs.examples(alchem, data=seeded, texts={})[0], 'alchem syntax values: an example') == wrong
    for value, wrong in (('3', False), ('4', True)):
        seeded = dict(data, functions=[function[:5] + [function[5] % value]])
        assert has(docs.examples(alchem, data=seeded, texts={})[0], 'alchem doc Enum.sum') == wrong


def commands(alchem):
    data = docs.guide()
    assert docs.commands(alchem, data) == []

    def seeded(change):
        table = copy.deepcopy(data)
        change({c[0]: c for c in table['commands']}, table)
        return docs.commands(alchem, table)

    # A flag the help names and alchem does not take.
    problems = seeded(lambda by, _: by['build'][3].append(['zz', '', 'a flag of no command', '']))
    assert has(problems, 'alchem build: the help names -zz and alchem does not take it'), problems
    # A flag alchem takes and the help leaves out, of a command whose flags
    # the table gives and of alchem test, which reads its own.
    problems = seeded(lambda by, _: by['docs'][3].pop(0))
    assert has(problems, 'alchem docs: alchem takes -check and the help does not name it'), problems
    problems = seeded(lambda by, _: by['test'][3].pop(1))
    assert has(problems, 'alchem test: alchem takes -cover-functions and the help does not name it'), problems
    # A command the help does not list, and one alchem does not answer.
    problems = seeded(lambda by, table: table['commands'].remove(by['fmt']))
    assert has(problems, 'alchem help lists') and has(problems, 'alchem answers the commands'), problems
    problems = seeded(lambda by, table: table['commands'].append(['nope', 'alchem nope', 'A command of no alchem.', []]))
    assert has(problems, 'alchem help lists') and has(problems, 'alchem nope -h does not print the usage'), problems
    # The kinds of file a command takes are the ones its help names.
    problems = seeded(lambda by, _: by['fmt'].__setitem__(2, 'Format .alc files in place.'))
    assert has(problems, 'alchem fmt takes a .exs file and its help does not say so'), problems
    problems = seeded(lambda by, _: by['check'].__setitem__(2, 'Report compile errors of a .alc or .exs file.'))
    assert has(problems, 'alchem check does not take a .exs file'), problems
    # What -h prints is the usage the table gives.
    problems = seeded(lambda by, _: by['run'].__setitem__(2, 'Run something.'))
    assert has(problems, 'alchem run -h does not print the usage the table gives'), problems
    # A way of calling alchem that no summary names.
    problems = seeded(lambda by, _: by['version'].__setitem__(2, "Print the compiler's version."))
    assert has(problems, 'alchem answers --version'), problems


def discover(alchem):
    data = docs.guide()
    pages = {'README.md': '# Read me\n\n[The guide](docs/guide.md#running) and `alchem syntax values`.\n',
             'docs/guide.md': '# Guide\n\n## Running\n\nSee `alchem doc Enum.map`, and [back](../README.md).\n'}
    assert docs.discover(alchem, data, pages, findable={}) == []

    def seeded(change, texts=pages, **more):
        table = copy.deepcopy(data)
        change(table)
        return docs.discover(alchem, table, texts, **dict({'findable': {}}, **more))

    def without(table, name):
        table['functions'] = [f for f in table['functions'] if f[0] != name]

    # A function of the library with no entry; an entry of no function.
    problems = seeded(lambda table: without(table, 'Enum.map'))
    assert has(problems, 'Enum.map is a library function of spec/check-data.tsv with no entry'), problems
    problems = seeded(lambda table: table['functions'].append(['Enum.nope', 'Enum', ['Enum.nope() -> integer'], [], 'Nothing.', '']), bare_allowed=99)
    assert has(problems, 'alchem doc Enum does not list Enum.nope') and has(problems, 'alchem doc Enum.nope documents a function the compiler does not know'), problems
    # An entry with no description, a topic with no example, a topic the
    # index does not list.
    problems = seeded(lambda table: [f for f in table['functions'] if f[0] == 'Enum.map'][0].__setitem__(4, ''))
    assert has(problems, 'alchem doc Enum.map lacks a signature or a description'), problems
    problems = seeded(lambda table: table['topics'][0].__setitem__(5, []))
    assert has(problems, 'has no example'), problems
    problems = seeded(lambda table: table['topics'].append(['nowhere', 'Basics', 'A topic of no alchem.', [], [], [['x', 'assert(true)\n']]]))
    assert has(problems, 'alchem syntax does not list the topic nowhere'), problems
    # More functions without an example than are allowed.
    problems = seeded(lambda table: None, bare_allowed=docs.NO_EXAMPLE - 1)
    assert has(problems, 'functions have no example and NO_EXAMPLE allows'), problems
    # A see-also and a written reference that name nothing.
    problems = seeded(lambda table: table['topics'][0][4].append('nothing-here'))
    assert has(problems, 'see also nothing-here, which is no topic, module or function'), problems
    for text, said in (('`alchem syntax nope`', 'alchem syntax nope names no topic'), ('`alchem doc Enum.nope`', 'alchem doc Enum.nope names no function of the library')):
        problems = seeded(lambda table: None, dict(pages, **{'docs/guide.md': pages['docs/guide.md'] + text + '\n'}))
        assert has(problems, said), problems
    # A link to no file, a link to no heading, a page no index reaches.
    for text, said in (('[gone](gone.md)', 'the link gone.md leads to no file'), ('[top](../README.md#nowhere)', 'leads to no heading of README.md')):
        problems = seeded(lambda table: None, dict(pages, **{'docs/guide.md': pages['docs/guide.md'] + text + '\n'}))
        assert has(problems, said), problems
    problems = seeded(lambda table: None, dict(pages, **{'docs/alone.md': '# Alone\n'}))
    assert has(problems, 'docs/alone.md: no page reached from README.md links to it'), problems
    # A feature the page a reader starts at does not name.
    problems = seeded(lambda table: None, findable={'BigInt': ['syntax values', 'doc JSON.encode']})
    assert problems == [], problems
    problems = seeded(lambda table: None, findable={'BigInt': ['help fmt'], 'nil': ['docs/guide.md'], 'x': ['no page']})
    assert has(problems, 'help fmt does not mention BigInt') and has(problems, 'docs/guide.md does not mention nil') and has(problems, 'FINDABLE names the page no page'), problems
    # The anchors of headings are the ones a page shown from Markdown has.
    assert docs.anchors('# IO.ANSI\n\n## :math\n\n## Formatter checks\n\n## A `code` title\n\n## Twice\n\n## Twice\n') == {'ioansi', 'math', 'formatter-checks', 'a-code-title', 'twice', 'twice-1'}


def claims(alchem):
    listed = [{'claim': 'nil is a value', 'pages': {'syntax values': ['nil is a value, as in Elixir'], 'doc Map.get': ['The value of a key, or nil when the key is absent']},
               'program': 'IO.inspect(Map.get(%{"a" => 1}, "z"))\n', 'prints': 'nil\n', 'elixir': True}]
    data = {'topics': [['values', 'Basics', 'Values.', ['nil is a value, as in Elixir. A float has a point.'], [], []]],
            'functions': [['Map.get', 'Map', ['Map.get(map[k,v], k) -> option[v]'], [], 'The value of a key, or nil when the key is absent. The map is not changed.', '']],
            'modules': [['Map', 'Collections', 'Maps from keys to values.']], 'differences': []}
    known = {'syntax values': ['A float has a point.'], 'doc Map.get': ['The map is not changed.'], 'doc Map': ['Maps from keys to values.']}

    def found(claim=None, table=None, listing=None, **more):
        return docs.claims(alchem, table or data, listed if claim is None else [claim], known=known if listing is None else listing, **dict({'allowed': 3}, **more))[0]

    def seeded(**change):
        return found(dict(listed[0], **change))

    assert found() == [], found()
    # The page no longer says it; the page is none.
    assert has(seeded(pages={'syntax values': ['There is no nil']}), "syntax values no longer says 'There is no nil'")
    assert has(seeded(pages={'syntax nowhere': ['nil is a value']}), 'syntax nowhere')
    assert has(seeded(pages={}), 'names no page')
    # The program no longer gives the answer.
    assert has(seeded(prints='none\n'), "prints 'nil\\n', not 'none\\n'")
    assert has(seeded(program='IO.inspect(1 < "a")\n'), 'status 1')
    pages = listed[0]['pages']
    assert has(found({'claim': 'refused', 'pages': pages, 'program': 'x = 1\n', 'refused': 'never'}), 'is to be refused')
    assert has(found({'claim': 'fails', 'pages': pages, 'program': 'x = 1\n', 'fails': 'never'}), 'is to fail')
    assert found({'claim': 'fails', 'pages': pages, 'program': 'x = div(1, 0)\n', 'fails': 'bad argument in arithmetic expression'}) == []

    # A sentence no claim touches and the list does not hold: a new one, or
    # one whose words changed, beside a claimed one, in the description of
    # a function and in that of a module. The claim's own sentence does not
    # vouch for the ones around it.
    def edited(change):
        table = copy.deepcopy(data)
        change(table)
        return found(table=table)

    problems = edited(lambda t: t['topics'][0][3].__setitem__(0, 'nil is a value, as in Elixir. There is no nil. A float has a point.'))
    assert has(problems, "syntax values: 'There is no nil.' is new or changed"), problems
    problems = edited(lambda t: t['functions'][0].__setitem__(4, 'The value of a key, or nil when the key is absent. The map is changed.'))
    assert has(problems, "doc Map.get: 'The map is changed.' is new or changed"), problems
    assert has(problems, "doc Map.get: 'The map is not changed.' is listed"), problems
    problems = edited(lambda t: t['modules'][0].__setitem__(2, 'Maps from strings.'))
    assert has(problems, "doc Map: 'Maps from strings.' is new or changed"), problems
    # A claim holds the words of its phrase, not the rest of the sentence.
    problems = edited(lambda t: t['topics'][0][3].__setitem__(0, 'There is a none, though nil is a value, as in Elixir. A float has a point.'))
    assert has(problems, "syntax values: 'There is a none, though nil is a value, as in Elixir.' is new or changed"), problems
    # A sentence that only sends the reader on is held by the references.
    assert edited(lambda t: t['topics'][0][3].append('See alchem doc Map.')) == []
    # A difference from Elixir is one too.
    assert has(edited(lambda t: t['differences'].append('Nothing is as in Elixir.')), "guide: 'Nothing is as in Elixir.' is new or changed")
    # A sentence with a claim is struck from the list, and the list is no
    # longer than allowed.
    problems = found(listing=dict(known, **{'syntax values': ['A float has a point.', 'nil is a value, as in Elixir.']}), allowed=4)
    assert has(problems, "syntax values: 'nil is a value, as in Elixir.' is listed"), problems
    assert has(found(allowed=2), '3 sentences are not held by a claim and UNBACKED allows 2'), found(allowed=2)
    # The pages as they stand: each finding this standard began with, put
    # back, is reported.
    guide = docs.guide()
    assert docs.unbacked_problems(guide, docs.held(), docs.listed_unbacked()) == []
    table = copy.deepcopy(guide)
    notes = [t for t in table['topics'] if t[0] == 'values'][0][3]
    notes[:] = [note.replace('nil is a value, as in Elixir', 'There is no nil') for note in notes]
    assert has(docs.unbacked_problems(table, docs.held(), docs.listed_unbacked()), "syntax values: 'There is no nil: ")
    for page, said in (('values', 'There is no nil.'), ('operators', '&& and || take booleans.')):
        table = copy.deepcopy(guide)
        [t for t in table['topics'] if t[0] == page][0][3].append(said)
        assert has(docs.unbacked_problems(table, docs.held(), docs.listed_unbacked()), f'syntax {page}: {said!r} is new or changed')
    table = copy.deepcopy(guide)
    [f for f in table['functions'] if f[0] == 'JSON.encode'][0][4] = 'Writes any value as JSON.'
    assert has(docs.unbacked_problems(table, docs.held(), docs.listed_unbacked()), "doc JSON.encode: 'Writes any value as JSON.' is new or changed")

    # Elixir answers a claim marked as its program too.
    if shutil.which('elixir'):
        assert found(elixir=True) == []
        other = dict(listed[0], program='IO.inspect(7 % 2)\n', prints='1\n')
        assert has(found(other, elixir=True), 'Elixir gives status 1')
        assert found(other) == []


def main():
    alchem = Path(sys.argv[1]).resolve()
    for check in (examples, commands, discover, claims):
        check(alchem)
        print(f'{check.__name__}: its seeded defects are reported', flush=True)


if __name__ == '__main__':
    main()
