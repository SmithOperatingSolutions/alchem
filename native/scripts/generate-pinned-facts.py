#!/usr/bin/env python3
"""Regenerate spec/pinned-facts.json: what the gate facts holds every copy
in the compiler and the tools to, read from the pinned compiler's source
(compiler/syntax/builtins.go of the module cache, mise run fetch).

    generate-pinned-facts.py

- reserved: the names of the library's namespaces (ReservedModule);
- retiring: the namespaces a program's module may take (RetiringModule);
- simple: the builtins a reference may name without its arity
  (Builtins), each with its number of parameters;
- version: the reference they are of, which the gate checks is the one
  adapters/alchem/go.mod names.

The gate reads this file and needs no Go; verify-derived.py makes it again
where the module cache is."""
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
import reference  # noqa: E402

OUT = ROOT / 'spec/pinned-facts.json'


def go_names(text, function):
    """The names of the case of a func NAME(name string) bool that returns true."""
    body = text[text.index(f'func {function}(name string) bool'):]
    case = body[body.index('case ') + 5:body.index(':\n')]
    return re.findall(r'"([^"]+)"', case)


def facts():
    source = (reference.tree() / 'compiler/syntax/builtins.go').read_text()
    builtins = source[source.rfind('= map[', 0, source.index('"File.exists":')):source.index('\n}\n', source.index('"File.exists":'))]
    simple = sorted([name, 1 + types.count(',')] for name, types in re.findall(r'"([^"]+)":\s*\{\[\]string\{([^}]*)\}', builtins))
    return {'version': reference.version(), 'reserved': go_names(source, 'ReservedModule'), 'retiring': go_names(source, 'RetiringModule'), 'simple': simple}


def main():
    OUT.write_text(json.dumps(facts(), indent=1) + '\n')
    print(f'wrote {OUT.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
