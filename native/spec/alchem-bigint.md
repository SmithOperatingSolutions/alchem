# BigInt: integers past 64 bits

An `integer` is a signed 64-bit word, and arithmetic past it fails. `BigInt`
is the type of an integer of any size: a type of the library
(`library/BigInt.alc`), which a program gives a value, with the operators
chosen by that type where the program is checked. An integer does not grow
by itself: a raw word has no bit to say it is a pointer, and making room for
one would change and slow every integer.

## The value

```
type BigInt do
  small(value: integer)
  big(negative: boolean, limbs: list[integer])
end
```

- `small` wherever the number fits 64 bits, `big` only past them.
- `limbs` are 30 bits each, the lowest first, and the highest is not zero.

So a number is held one way, and `==`, `Enum.uniq`, `Enum.member?` and a
match against a variant compare numbers. A limb times a limb and two
carries is below 2**60: every number the functions work with fits a checked
64-bit integer. They use `+ - *`, masks, and shifts to the right of numbers
that are not negative; nothing shifts to the left, since `<<<` in the
library loses the bits past the 64th without a word. Every loop over the
limbs is a call in tail position.

## The limit

Elixir 1.20.5 on Erlang/OTP 29 holds an integer of at most 4,194,240 bits:
`1 <<< 4194239` is made and `1 <<< 4194240` raises `SystemLimitError`, "a
system limit has been reached"; the largest value is `2**4194240 - 1`, of
1,262,593 digits, and the lowest its negation. It was found by halving
between a shift Elixir makes and one it refuses, and is the size of the
result whatever made it: a product, a power, a shift and a text past it are
all refused, and one that reaches it exactly is made.

4,194,240 bits are 139,808 limbs. A result of more limbs raises Elixir's
error with Elixir's message (`_norm`), and where the size is known from the
operands it is raised before anything is made:

| | refused before the result is made |
| --- | --- |
| `multiply` | the bits of the two together, less one, are past the limit (a product has that many or one more; the one more is found once it is made) |
| `pow` | the power times the base's logarithm, taken at most 4/65536 too low, is past the limit; or the power is past 4,194,240 |
| `shift_left` | the bits and the count together are past the limit |
| `from_string`, `parse` | more than 1,262,593 digits, whatever `max_digits:` allows |

## Time

For comparable sizes of at least 48 limbs on the longer side, multiplication
uses Karatsuba. Each split replaces four half-size products with three.
A single limb takes one pass. Uneven products and long division take time
by the product of the sizes. Reading and writing decimal digits still take
time by the square of the size. Before Karatsuba, on one machine, for
numbers of 10,000 digits, beside Elixir:

| | Alchem | Elixir |
| --- | --- | --- |
| a product of two | 16 ms | 0.19 ms |
| a quotient of 20,000 digits by 10,000 | 55 ms | 0.26 ms |
| reading the digits | 6.3 ms | 0.14 ms |
| writing the digits (`BigInt.to_string`) | 11 ms | 0.75 ms |
| 1000! | 3.2 ms | 0.09 ms |

A value may come from anyone, so:

- `from_string` and `parse` read at most 4,300 digits (about a millisecond)
  and raise `ArgumentError` past that, unless `max_digits:` allows more.
  The zeros a number starts with are not counted. Elixir reads any number
  of digits.
- `BigInt.to_string(a)` writes every digit. With `max_digits:` it raises
  `ArgumentError` past the given number of digits, excluding the sign.
  A lower bound from the bit count rules out oversized inputs before
  conversion. The exact decimal length decides close cases.
- `inspect` writes `#BigInt<...>` above 512 limbs (15,360 bits), including
  inside collections. This bounds the cost of each implicit inspection.
- Nothing takes the same time whatever the numbers are. It is not for the
  keys of cryptography.

## Operators chosen by type

The checker (`tools/alchem-typing.alc`, `big_value` and the functions
beside it) gives the compiler the library's function wherever a side of an
operator is a BigInt, as it does for a number that is an integer or a float
(`number_value`), the way arithmetic of a float is chosen by its sides:

| written | given to the compiler |
| --- | --- |
| `a + b`, `a - b`, `a * b` | `BigInt.add(a, b)`, `subtract`, `multiply` |
| `a < b`, `<=`, `>`, `>=` | `BigInt.lt(a, b)`, `le`, `gt`, `ge` |
| `a == b`, `a != b` | themselves: a number is held one way |
| `Float.from_integer(a)`, `:erlang.float(a)` | `BigInt.to_float(a)` rounds to nearest, ties to even |
| `Integer.undigits(ds)` or `Integer.undigits(ds, base)` where a BigInt is expected | `BigInt.undigits` with the same arguments |
| `trunc(x)` where a BigInt is expected | `BigInt.from_float(x)` truncates toward zero |
| `a ** n` | `BigInt.pow(a, n)`, n an integer |
| `a <<< n`, `a >>> n` | `BigInt.shift_left(a, n)`, `shift_right`, n an integer |
| `&&&`, `&#124;&#124;&#124;`, `^^^`, `~~~` and their Bitwise functions | combine 30-bit limbs with sign extension |
| `-a` | `BigInt.negate(a)` |
| `div`, `rem`, `abs`, `max`, `min`, `to_string`, `Integer.to_string`, `Integer.pow`, `Integer.gcd`, `Integer.digits` | the function of that name of `BigInt` |
| `Enum.sum`, `product`, `sort`, `max`, `min`, `join` of a list of them | `BigInt.sum` and the rest |
| `"#{a}"`, `IO.puts(a)` | `BigInt.to_string(a)` |
| an integer where a BigInt is expected, or beside one in an operator | `BigInt.new(n)` |
| an integer written past 64 bits (decimal) | `BigInt.from_string("...")`, a BigInt whatever is expected |
| a binary, octal or hexadecimal integer past 64 bits | `BigInt.big(sign, limbs)` from its digits |
| an integer written as a pattern over a BigInt | `BigInt.small(n)` or `BigInt.big(sign, limbs)` |

A BigInt endpoint or step selects `BigInt.range`. The result stores the
first and last values and the nonzero step. As for dates, the checker gives
enumerable functions a stream. Each traversal starts from the first value.
`Range.size` and `Enum.count` return the count as a BigInt. Membership
compares bounds and residues, even if the distance between the bounds
would exceed the size limit.

Maps and `MapSet` compare BigInt keys by numeric value with `BigInt._cmp`,
including BigInts inside tuple keys. Equal values share one entry.

Up to 15,360 bits, `inspect` writes a BigInt as the integer it is in a
list, a tuple, a map or a struct: the runtime of inspect
(`spec/integer-parse-x86_64.s`, `ins_bigint`) knows the type by its name,
which no type of a program can have, and makes the digits of a `big` from
its limbs, nine at a time.

`BigInt.t()` is the type as Elixir spells one, so a program written for
Elixir gives it in a `@spec` and is the same text for both.

The operator is chosen by its sides alone: `a * b` of two integers is
64-bit arithmetic even where its result is given to a BigInt, and fails
past 64 bits with `integer overflow: use a BigInt operand for results outside 64-bit range`.
Use `BigInt.new(a) * b` or `a * BigInt.new(b)` to widen the multiplication.
With `BigInt.new(a * b)`, the product must already fit in 64 bits.

## What is refused

Each with its place and what to write (`harness/fixtures.py`,
`refused_big`):

- a BigInt where an integer is asked: an index, a count,
  the power of `**`, a shift count (`BigInt.to_integer`,
  `BigInt.shift_left`);
- a float or any other type on the other side of an operator, and `/`;
- an integer written past 64 bits where a signed 64-bit integer is expected;
- a module of a program named `BigInt`.

## Tests

- `tests/fixtures/bigint_values_test.alc`, written by
  `scripts/generate-bigint-tests.py` from `scripts/bigint-tests.tsv`: 1,082
  rows of operands and what Elixir printed for each operation on them,
  around the ends of the limbs, around 2**63 either way, and a slice of
  random pairs of a fixed seed. The Elixir job asks Elixir again.
- `tests/fixtures/bigint_module_test.alc`: the value's two forms, the limit on
  each operation, the digits read, a text of a million digits refused at
  once.
- `tests/fixtures/bigint_operators_test.alc`: the operators.
- `tests/elixir/bigint_operators` and `bigint_random`: programs that are
  the same text for Elixir and for alchem, compared with what Elixir
  prints.
