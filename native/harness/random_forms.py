"""Programs of forms within forms, each made from its number, for the
formatter's checks (harness/check_format.py): nested_forms.py has each form
within each other once, and these have them several deep and beside one
another, as no list of them does.

Every operand is written in brackets, so that what a program means does not
rest on what binds tighter: fmt takes away the brackets that say nothing and
must keep those that do. A number gives the same program each time.

    random_forms.py N        the program of the number N
"""
import random
import sys

LEAVES = ['n', '1', 'a', '"s"', ':k', '[]', 'nil', 'x.y', 'l', '-n', '@c', '"#{n}"', 'f(n)', '&f/1']
OPERATORS = ['+', '-', '*', '/', '<>', '++', '--', 'and', 'or', '&&', '||', '==', '<', '..', '=~']

# A form by what it is written as: E another expression, in brackets, O an
# operator. (Those written twice are twice as likely.)
FORMS = [
    'if E, do: E, else: E', 'if E, do: E, else: E', 'if E, do: E', 'unless E, do: E',
    'case E do\n1 -> E\n_ -> E\nend', 'cond do\nE -> E\ntrue -> E\nend',
    'with a <- E, do: E', 'with {:ok, a} <- E, b = E do\nE\nelse\n_ -> E\nend',
    'for x <- E, do: E', 'for x <- E, E, into: E do\nE\nend',
    'fn a -> E end', 'fn\n1 -> E\n_ -> E\nend',
    'E O E', 'E O E', 'E O E', 'E + E * E', 'not E', '! E', '-E', 'E in E', 'E not in E',
    '[E, E]', '{E, E}', '%{k: E, j: E}', '%{m | k: E}', 'E[E]', 'E..E//E',
    'g(E, E)', 'g(E, k: E, j: E)', 'g E, k: E', 'raise E', '&g(&1, a)',
    'E |> g() |> h(E)', 'E |> case do\n1 -> E\n_ -> E\nend',
    '"a#{H}b"', 'v = E', 'try do\nE\nrescue\n_ -> E\nend', '(S\nS)',
]


def expression(draw, depth):
    if depth <= 0 or draw.random() < .2:
        return draw.choice(LEAVES)
    made = []
    for part in draw.choice(FORMS):
        if part == 'E':
            made.append(f'({expression(draw, depth - 1)})')
        elif part == 'S':
            made.append(expression(draw, depth - 1))
        elif part == 'O':
            made.append(draw.choice(OPERATORS))
        elif part == 'H':
            # (What a #{...} holds, on one line and without a string.)
            held = expression(draw, depth - 2)
            made.append('n' if '\n' in held or '"' in held else held)
        else:
            made.append(part)
    return ''.join(made)


def program(number):
    draw = random.Random(number)
    lines = [expression(draw, draw.choice([2, 3, 3, 4])) for _ in range(draw.choice([1, 2]))]
    return 'defmodule M do\n  def f(n, a, l) do\n' + ''.join(f'    {line}\n' for line in lines) + '  end\nend\n'


def cases(count):
    """The first count programs, by name."""
    return {f'random__{number}': program(number) for number in range(count)}


if __name__ == '__main__':
    print(program(int(sys.argv[1])), end='')
