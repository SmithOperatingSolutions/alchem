# Maps whose keys are of more than one type: a design note

Status: proposed, not built. A decision is needed before any of it is done.

## Where it stands

Elixir takes `%{1 => :a, "b" => :c, d: 4}`, a map whose keys are an
integer, a string and an atom. Alchem refuses it. A map has one key type,
`map[K, V]`. The runtime's map hashes and compares keys that are integers,
floats, strings, booleans, atoms and tuples of them, all of one type
(docs/elixir-parity.md, "maps").

Maps of atom keys whose values have several types are already records
(alchem-records.md). This note is about keys of several types.

How common is it? In Elixir code, maps keyed by a mix of plain types are
rare in application logic. They turn up in data decoded from JSON
(string keys only, so not mixed), in caches keyed by `{type, id}` tuples
(one type), and in a few library idioms. The one common source, decoded
JSON, already has one key type.

## Options

### A. A dynamic key type

Add a key type that holds any plain value, written `term` or inferred
where literal keys disagree. Each key carries a tag word, and hashing and
comparison dispatch on it.

- Cost: a new type the checker carries through every `Map` function's
  signature, a tagged representation in the runtime map (hash, compare,
  inspect, JSON), and a rule for where a dynamic key meets a typed one
  (`Map.get(m, 1)` must tag the `1`). It touches the collector's map
  layout and every `Map` routine.
- Gain: the most Elixir-like. Any mix of plain keys works.
- Risk: a dynamic type is a hole in the checking that Alchem's positioning
  rests on ("types checked at compile time"). It would spread to the
  values read back, unless the value type stays fixed.

### B. Union key types over what the runtime already hashes

Type the map `map[integer | string | atom, V]`: an anonymous union of the
keys' types, inferred from the literal's keys or written in an `@type`.
Lower a union key to the tagged-tuple form that unions already use,
`{tag, payload}`. The runtime already hashes and compares tuples of plain
values, so the map itself is unchanged.

- Cost:
  - The checker infers the union from a literal's keys.
  - Each `Map` call with a plain key wraps it in its tag, and each key
    read back is unwrapped where its type is narrowed (a `case` on the
    key, `is_integer/1`).
  - `inspect`, JSON and `Map.keys` write the payload, not the tuple.
  - The front end (alchem-tagged), the checker and inspect change. The
    runtime map and the collector don't.
- Gain: every key stays typed, and the program reads as Elixir's does.
- Risk: a key whose type is only known at run time (an untyped parameter
  used as a key into such a map) needs its type inferred from its uses or
  written. Where neither works, it's refused with a location, as other
  inference gaps are.

### C. A documented difference

Keep refusing, with a clear message at the literal that suggests one key
type (`%{"1" => :a, "b" => :c}`) or a record. That's already the case,
and it costs nothing.

## Recommendation

B, scoped to keys whose types are known: literal keys, keys from typed
parameters, and keys in an `@type`. Anything else is refused with a
location.

It keeps every key typed, reuses the representation unions already have,
and leaves the runtime map and the collector alone. Elixir code that mixes
plain key types in a literal (`%{1 => :a, "b" => :c}`) then works as
written. Code that builds such a map from untyped values gets a refusal
that says where to write the type.

A is closer to Elixir, but it opens a dynamic hole in the checking and
costs much more. C costs nothing, but leaves a refusal that Elixir code
meets.

Rough size of B: the checker's union inference for map literals, the key
wrapping and unwrapping in the front end's rewrites, and inspect and JSON
of union keys. That's a pull request about the size of #396, with an
Elixir-compared program for literals, `Map.get`, `put`, `delete`,
`keys`, `to_list`, `for` over the map, patterns and `inspect`.
