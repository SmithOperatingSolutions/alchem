# Inferring shared parameter types

For `same(a, b)` the calls `same(1, 2)` and `same("a", "b")` support
one signature `fn[t, t, boolean]`. For `twice(f, x)` the callback and
the argument can share `t` in `fn[fn[t, t], t, t]`. A call such as
`same(1, nil)` supplies different types and cannot justify that equality.

## Approaches

* Giving each parameter a fresh variable keeps independent arguments
  independent. The body cannot compare the two variables or apply a
  callback whose input is unrelated to the argument.
* Equating positions from the first call accepts the examples initially.
  An unrelated pair can happen to have the same type once. A later call
  then fails even when the body could accept it.
* Equating positions that agree at every concrete call lets a later
  counterexample separate them. Record only the relationships needed for
  generalization. Reuse the existing result key based on the full parameter
  signature so a split forces a new walk. Ignore guesses and keep explicit
  annotations authoritative.

The third approach preserves independent parameters and requires no new
runtime representation. Test both call orders, a late split, and a
callback whose output has a different type from its input. A body that
actually requires equal types must still reject incompatible arguments.
