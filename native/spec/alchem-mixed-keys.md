# Maps whose keys are of more than one type

Elixir takes `%{1 => :a, "b" => :c, d: 4}`, a map whose keys are an
integer, a string and an atom. Alchem takes it too, for keys that are
integers, floats, strings, atoms and booleans in any mix. This is what
is built, where it stops, and why.

## The type

A map whose keys are of several plain types has the type
`map[Binary.switch, V]`. `Binary.switch` is the type Alchem already has
for a value that is one of several plain types (a list such as
`[1, "a", :b]` is a `list[Binary.switch]`). Each key keeps its own type:
`is_integer(k)` and the like test it, and `inspect` writes it as
written.

The checker gives a map this type when:

- a literal's keys are of more than one plain type,
  `%{1 => :a, "b" => :c, d: 4}`;
- `Map.put` or `Map.put_new` gives a map of one plain key type a key of
  another, `Map.put(%{1 => :a}, "b", :c)`, as Elixir's maps widen;
- a map is made from pairs whose keys are of several types:
  `Map.new([{1, :a}, {"x", :b}])`, `Enum.into(pairs, %{})`, and a fold
  (`Enum.reduce`, `reduce_while`, `map_reduce`) whose accumulator starts
  as `%{}` and is given such keys with `Map.put`.

Values of several plain types in such a map are `Binary.switch` too,
`%{1 => "one", :two => 2}`.

## How it is held

The runtime's map is not changed. For the compiler the map is a
`map[string, V]`: each key is a string that stands for it, written so
that the strings' order is the order Elixir keeps a map's keys in
(integers by value, then floats by value, then atoms and booleans by
name, then strings):

| key | string |
| --- | --- |
| integer `n` | `1a` and 19 digits of `n + 2^63` when `n < 0`, else `1b` and 19 digits of `n` |
| float `x` with bits `b` | `2a` and 19 digits of `-1 - b` when `b < 0`, else `2b` and 19 digits of `b` |
| atom, `true`, `false` | `3` and the name |
| string `s` | `4` and `s` |

So `Map.keys`, `Map.to_list`, `for` over the map, `Enum` over it and
`inspect` give the keys in Elixir's order, and two maps with the same
pairs are equal however they were made.

The front end writes each key where it is given: a literal key or one
of a known type through `Kernel._key_integer` and the rest, a key of
type `Binary.switch` through `Kernel._key_switch`, and a `key:` key as
its string. Keys read back (`Map.keys`, `Map.to_list`, `Enum` and `for`
over the map) are made values again by `Kernel._key_out`.

## What is taken

- Literals with `=>` keys and `key:` keys, `%{1 => :a, d: 4}`.
- `Map.get` (with a default too), `fetch`, `fetch!`, `has_key?`, `put`,
  `put_new`, `delete`, `update`, `update!`, `pop`, `pop!`, `replace`,
  `replace!`, `get_lazy`, `put_new_lazy`, `pop_lazy`, `get_and_update`,
  `get_and_update!`, `take`, `drop`, `split`, `keys`, `values`,
  `to_list`, `merge/2`, `equal?`, `new/1`, and `map[key]`.
- `Map.filter`, `reject`, `split_with`, `merge/3`, `intersect/2`,
  `replace_lazy` and `from_keys` (of a list of such keys): a callback is
  given each key as it was written (`Kernel._keyed_filter` and the rest).
- `{key, value} in m` and `not in`, as `Enum.member?` of its pairs.
- `Enum` and `Stream` functions over the map, which see its pairs
  `{key, value}` with the key as it was written; `Enum.into(pairs, %{})`;
  `for {k, v} <- m`, with guards on the key.
- `%{m | key => value}`, raising `KeyError` for a key the map does not
  have.
- Patterns with literal keys, `%{1 => x}`, `%{"b" => y, d: z}`, in `=`,
  `case` and function heads.
- `==` and `!=` between such maps, and `map_size`.
- `inspect` and `IO.inspect` of the map, written as Elixir writes it:
  `%{1 => :a, :d => 4, "b" => :c}`, or `%{a: 1, b: 2}` when every key is
  an atom; and of a tuple, list, keyword list or map that holds such maps,
  at any depth. The checker writes a function of the value's type that
  makes its text (`AlchemTyping.keyed_show`), which `IO.inspect` lays out
  as Elixir does. `pretty:`, `width:` and `label:` are taken, and a value
  piped in.
- `Enum.sort` (with `:asc` or `:desc`), `Enum.min` and `Enum.max` of the
  keys, `Map.keys(m)`, in Elixir's term order: numbers by value (an integer
  before a float equal to it), then atoms and booleans by name, then
  strings by their bytes (`Kernel._switch_le?`).
- `JSON.encode!` of the map: each key as its text, in the map's order, and
  values of several plain types as JSON's numbers, booleans and strings.
- `is_integer`, `is_float`, `is_number`, `is_binary`, `is_atom` and
  `is_boolean` of a key read from it, in a guard or as a value.

## What is refused, and why

Each refusal names the place and this file.

- **Keys of several types where one is not plain**, such as a tuple and
  an integer, `%{{1, 2} => :a, 3 => :b}`: `Binary.switch` holds plain
  values alone, and a key that is a tuple would need its own string
  form for every shape of tuple. A map of tuple keys alone, and a map of
  several key types whose values are maps of tuple keys, are taken.
- **`%{m | key: value}`** of such a map: the update is written with
  `=>`, `%{m | :key => value}`, which Elixir takes too.
- **Other `Map` functions** (`Map.new/2` of such a map, `Map.intersect/3`
  and the rest), and **`JSON` functions other than `encode!`, and
  `Keyword`, `MapSet` and `List` functions** given such a map: their
  callbacks or results would see the strings that stand for the keys.
  `Enum` over the map takes the same work and gives Elixir's values.
- **A set of such keys**, `MapSet.new(Map.keys(m))`: a set is a map of its
  values, and the runtime's maps are not keyed by values of several types.
- **`inspect` with `limit:`, `base:` and the other options**: the text
  is written by a function of the value's type, which takes the options
  that lay it out alone (`pretty:`, `width:` and `label:`).
- **`inspect` of a struct that holds such a map and holds itself**, a
  `%Link{m: map, next: link}`: the function that writes a value is made
  from its type, and that type has no end. It is refused where it
  stands. A struct that does not hold itself is written as Elixir writes
  it, alone and within lists, tuples, maps and other structs, where it
  may be nil, and in the failure of a `case` that takes no clause for
  it.
- **A match that fails on such a map, or on a struct that holds one**:
  `MatchError`'s message is `pattern match failed` and does not name the
  value.
- **A key taken from a written list of several plain types**,
  `Enum.reduce([1, "a"], %{}, fn k, acc -> Map.put(acc, k, true) end)`:
  such a list is a union of its own shapes, as before, so that its
  elements can be matched against any pattern (`[_ | _]`, `{_, _}`); a
  map is not keyed by that union. Write the pairs,
  `[{1, true}, {"a", true}]`, whose places are of the keys' type. A
  written list given to `Map.take`, `Map.drop` and `Map.split` of such a
  map is a list of its keys' type.

## Tests

- `native/tests/fixtures/union_keys_test.alc`: the ExUnit tests, each
  with Elixir 1.20's answer; the same file runs under Elixir as it is.
- `native/tests/fixtures/union_keys_more_test.alc`: the Map functions with
  callbacks, term order, `inspect` of values that hold such maps, and JSON.
- `native/tests/elixir/mixed_keys.alc`, `mixed_keys_more.alc` and
  `keyed_in_struct.alc` (structs that hold such maps), with their `.exs`
  and `.stdout`: programs whose output is compared with Elixir's.
