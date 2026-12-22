# Function values and closures

The self-hosted compiler supports anonymous functions that capture enclosing
bindings, and calls through function values, as the pinned language does.

## Forms

- `fn(x: integer, y: string): integer do body end` states its own types.
- `fn x, y -> body end` takes its parameter types from where it is used, and
  its result type from there too when the place gives one, else from its
  body. The places are those where the pinned compiler types a value against
  an expected type (see "Where a lambda takes its types" below).
- A capture is the short form of such a lambda: `&(&1 + &2)`, or without
  parentheses when it starts with a call, `&String.length(&1)`,
  `&Module.function(&1)`, `&helper(&1) + 1` or `&value.(&1)`. `&1` to `&6` are
  its parameters and their number is the highest one used. It needs the same
  typed context as `fn x -> ... end`.
- `&name` and `&name/arity` refer to a named function of the same module;
  `&Module.name` and `&Module.name/arity` to a public function of the module
  itself or one it imports directly. The arity must be the function's.
- `&String.length/1`, `&Enum.sum/1`, `&byte_size/1`, `&System.pid/0`: a library
  function or builtin by arity is the capture `&String.length(&1)`, with the
  same need for a typed context whose parameter count is the arity, and is
  rejected inside another capture.
- A function value is called as `f(1)` or `f.(1)`. Its type is
  `fn[argument, ..., result]`. A call that returns a function value may be
  called at once, `adder(10)(5)` or `adder(10).(5)`, when the parenthesis is on
  the same line.
- A body may hold bindings and IO.puts/IO.write statements before its value,
  and may itself contain lambdas.
- Lambdas capture the bindings around them. Bindings never change, so a capture
  is a copy made when the function value is created; the value may outlive the
  function that created it.
- A parameter that has the name of an enclosing binding is rejected, as upstream
  does ("closure parameter shadows an existing binding").
- As upstream: a capture cannot contain another capture, even inside a nested
  `fn`; `&N` is not visible inside a `fn` nested in the capture; a capture needs
  at least `&1`; and its parameter count must be the one expected.

## Where a lambda takes its types

The pinned compiler types every expression against the type its place
expects. The native compiler types most values from the inside out and lets
a part still unknown (`none`, `[]`) meet its type later, which a lambda
cannot do: its body needs its parameters' types. So a function type that is
expected is carried to the lambda in the environment, as records with no
name of type 21:

- at the position of an expression, what is expected of it (`nf_expecting`,
  `nw_expect`): the value of an annotated binding, each argument once the
  callee's parameter types are known, the elements of a list, the parts of a
  tuple, the values of a map, the fields of a struct literal or update, what
  stands in parentheses;
- at position 0, what the body being compiled is to give (`nf_ambient`): the
  result type of a function whose result holds a function type
  (`nf_bodied`), and the branches of an `if`, `unless`, `case` or `cond`
  that stands where a type is expected. A `fn` starts its body with a
  record of type 41 and its own result type, which counts the same way.

Only a type that holds a function type gets a record: every other value has
its type without one. A list, tuple or map literal gives its parts the
parts of the type expected of it (`nf_part`).

- **Result type.** `fn _ -> none end` where `fn[option[string],
  option[string]]` is expected has that result type: the body is held to it
  (`nf_seal`), and `return`, a nested lambda or a call that ends the body
  take it as their own expected type. A result type with a part still
  unknown (a generic call whose result variable is not settled yet) is not
  expected; the body gives it. A body that needed a type from its context
  and has none expected (`fn x -> [none, some(x)] end` as an argument of
  `Enum.map` bound without a type) is rejected, as the pinned compiler
  does; so are two branches ending such a body that each lack a part of
  their type (`if x > 0 do ok(x) else error("e") end`: each is a return of
  its own there, where in a binding the two settle each other).
- **Nested lambdas** take the result type of the lambda they end:
  `f: fn[integer, fn[integer, integer]] = fn x -> fn y -> x + y end end`.
- **Elements after the first.** With no type expected, the later elements
  of a list and values of a map are expected to have the type of the first
  (`[fn(a: integer): integer do a + 1 end, fn y -> y * 2 end]`), and the
  later branches of an `if`, `case` or `cond` the type of the first
  (`nf_led`). A first branch that is itself a lambda with no type waits for
  the others, as the pinned compiler holds such a branch back: it is
  compiled once with lambdas standing for values of unknown type, only to
  find where it ends (`nf_hinting`, type 30), then again expecting what the
  other branches gave (`nf_settling`). A list does not wait: its first
  element must have its type, as upstream has it.
- **Branches that want a type of one another.** What holds for a lambda
  holds for the other values that have their type from what is expected
  of them (`nf_wants`): `JSON.decode_as(text)` and a library function
  called with `[]` (`Enum.max([])`, `Enum.map_every([], 2, fn v -> v
  end)`), alone, as the last call of a pipe or in parentheses. Such a
  branch waits for the others when it comes first and is
  expected to give their type when it comes later; two of them alone
  settle nothing and are rejected, as upstream (`cannot infer the result
  type`, `empty list requires an expected list type`). A call on `[]` may
  compile alone with a type nothing gave it: `Enum.map_every([], 2, fn v
  -> v end)` as a list of the empty tuple, the result of a lambda that
  gives its parameter of unknown type; a call that ends its block as what
  the function gives (`nf_tail`); `Enum.sum([])` as an integer. Where two
  branches of an `if`, or two arms of a `case` or `cond`, both compile
  and their types do not meet (`nf_clash`), the later ones are compiled
  again expected to give the first's type (`nf_lead`), and failing that
  the first expected to give theirs (`nf_turned`); a call that ends a
  block expected to give a type its own value is not of is compiled
  again with that type as its own expected one (`nf_fitted`). Arms
  compiled one by one (`pa_arms`, `pk_arms`) are compiled by `np_arms` or
  `nk_cond_arms` when two of them clash (`pa_clash`). The branches of
  `try` and `with` wait for one another (`nf_trial`); they are not
  compiled again when they clash, but a clash that leaves the form without
  a value starts the trial, where a call on `[]` that took its type from
  nothing stands for a value of unknown type (`nf_fitted`).
- **A sum or product of no numbers.** `Enum.sum([])` and
  `Enum.product([])` are of integers unless a float is expected of the
  call (an annotated binding, the last call of a pipe that is its value,
  a branch as above): the pinned compiler gives `[]` the element type the
  result has (`enum[a] -> a`), and `v: float = Enum.sum([])` is `0.0`
  (`ne_asked`, `ny_listed`). Unlike upstream, `Enum.sum([])` with nothing
  expected of it is taken, as an integer.
- **A call given an empty list alone.** `hd([])`, `Enum.max([])`,
  `Enum.sum([])` or `[] |> hd()` has the type its place asks for
  (`nf_emptied`), as the pinned compiler unifies what the call gives with
  what is expected before it types the list:
  - a part of a list, a tuple or a map whose type is known, and an element
    after the first of a list (`nf_expecting`, `nl_led`): `[1.5,
    Enum.sum([])]` is `[1.5, 0.0]`;
  - the right operand of an arithmetic operator, a comparison or `<>`,
    which is expected to give what the left one gave (`nf_operand`); a left
    operand takes no type from its operator, and `Enum.product([]) + 1.5`
    is refused as upstream refuses it;
  - the body of a `try` beside a `rescue` that gives a type (the sum of an
    untyped empty list is marked as open, `ne_open`);
  - an argument of a function that says nothing of its parameters before
    its arguments are compiled, as the compiler's own do: the call is
    compiled again with an integer expected of that argument, then a float,
    a string and a boolean, and the first the function takes is the
    parameter's type (`nf_guessed`). `String.duplicate(hd([]), 3)` fails
    when it runs, as `hd` of an empty list does. A function that takes all four
    says nothing of the list, and `IO.inspect(Enum.max([]))` is refused;
    so is a call with more behind it (`IO.inspect(hd([]) + 1)`), and one
    given more than the list (`Integer.to_string(Enum.reduce([], 0, f))`),
    whose value is of another argument's type, but not one whose result
    has its type variables from the list (`List.update_at([], 0, f)`,
    `nf_led_call`); `hd` and `tl` of such a call, whose list has no type
    of its own yet, give it the type expected of them (`nk_kernel`). So is
    a call that holds a lambda, or a pipe into one
    (`String.duplicate(then(7, fn _ -> hd([]) end), 2)`, `nf_guess_lambda`),
    which takes the type as a lambda's parameter takes its own; inside a
    guess such a call is not guessed again. No type is given where the
    pinned library's parameter is `enum[...]` or has a type variable no
    parameter before has (`abs(hd([]))`, `max(hd([]), 1)`), unless what is
    expected of the call settles it and the result has it (`x: integer =
    abs(hd([]))`), nor to the argument of `length`; the tables are made from
    the pinned registrations (`scripts/generate-enumerable-params.py`).
- **A call that holds a lambda, in a list.** One call with a lambda in it
  (the function a generic call is given, fetched out of a keyword list:
  `Enum.map([1], Keyword.fetch!([k: fn v -> v + 1 end], :k))`) that does
  not compile without its type is expected to give the type the list
  before it has, at its own `(` (`nf_called_late`): as an element after
  the first (`nl_led`), as the tail behind a `|` (`wc_cons`) and as the
  right operand of `++`. A list written after `++` takes the left list's
  type once that has no part unknown; a list before `++` or `--` takes no
  type from a binding, as the pinned compiler types an operator's left
  operand alone (`nf_expecting`).
- **`Map.get`, `fetch`, `has_key?`, `put` and `delete`.** A key or value
  that waits for its type (an `if` or `case` between two lambdas, a call
  that holds one) takes the map's key or value type (`nm_typed`); a lambda
  written there takes none, as in the pinned compiler.
- **`min` and `max`** give a second argument that waits the type of the
  first (`nk_kernel`), as the pinned compiler types them in order.
- **`some`, `ok` and `error`.** An argument that waits and is no lambda
  itself (a list or map of lambdas, a call that gives one) takes the part
  of the option or result expected of the constructor, also as an element
  of an expected list (`no_held`); a lambda written there takes none.
- **`JSON.decode_as` in a list** after the first element decodes to that
  element's type (`nl_led`).
- **A `try` that holds an empty list** takes an annotated binding's type,
  whatever that type is (`nf_expecting`): its body and arms may all be
  calls on one.
- **Arguments that hold a lambda.** An argument that does not compile and
  holds `fn` or `&` (a list of lambdas, an `if` between two, a lambda in
  parentheses) is set aside as a lambda argument is (`nf_late`), and
  compiled when the parameter's type is known (`nf_valued`). A generic
  parameter that is a bare type variable takes no lambda, also when the
  call's expected type settles the variable (`nu_unshaped`). Such an
  argument that is no lambda itself takes the type only where what is
  expected of the call and the arguments before it settle it
  (`nu_early`): the pinned compiler types the arguments in the order they
  are written, and `Map.fetch!(%{1 => fn v -> v + 1 end}, 1)` is refused,
  whose key type the argument after the map settles. A parameter the
  pinned library writes `enum[...]` gives its argument no type
  (`en_need`), and `Enum.fetch!([fn v -> v + 1 end], 0)` is refused
  whatever is expected of it.
- **A pipe from more than one word.** Where a type is expected of a value
  that is a pipe, it is expected of the pipe's last call (`nw_last_call`),
  also where the first value is more than one word: `-7 |> then(f)`,
  `:a |> f()`, `%{1 => 2} |> f()`, `1 + 2 |> f()`, `if c do a else b end
  |> f()` (`nw_last_wide`). A comparison or another operator that binds
  less than a pipe before the `|>` leaves the value as it was. A `(` or
  `-` that starts the next line, or a `!` or `&` there that is no `!=` or
  `&&`, begins the next statement, as the pinned parser reads it
  (`newLine`), so the call before it is still the value's last call
  (`nw_operator`): `xs: list[integer] = wrap(fn n -> to_string(n) end)`
  followed by `(IO.puts("a"))` types the `fn` from `list[integer]` (#212).
  A `+` or another binary operator there goes on with the value.
- **Pipes.** `fn x -> x + 1 end |> apply(1)`, `[fn ...] |> each(1)` and an
  `if` or `case` piped the same way: a left side that does not compile and
  is a lambda, `&(...)`, a bracketed value or a block form waits as the
  call's first argument (`nf_pipe_late`). So does a stage that holds a
  lambda and does not compile, the value piped into it computed first
  (`nf_pipe_call`): the pinned compiler reads `[5] |> Enum.flat_map(f) |>
  List.first(d)` as `List.first(Enum.flat_map([5], f), d)`. A pipe in
  parentheses that waits takes the type at its last call. A pipe that
  does not compile and ends in a call to a function the compiler builds in
  is compiled again with an integer, a float, a string and a boolean
  expected of the stage before that call (`nf_pipe_guessed`), as a written
  argument is (`nf_guessed`): `[] |> hd() |> Float.from_integer()`. An
  empty list piped into `hd` or `tl` is one of what is expected of them.
- **Calls that end a block.** A call that is a block's whole last statement
  and does not compile is compiled again with the block's expected type as
  the call's own (`nf_tail`): `def f(): list[integer] do Enum.filter([],
  fn y -> y > 1 end) end`. `Enum.map`, `Enum.filter` and `Enum.reduce`
  over a list take what is expected of the call: filter the type of an
  empty list, map the callback's result type, reduce the accumulator's.
  `Enum.f([], ...)` and `List.f([], ...)` are accepted where the call has
  an expected type and rejected elsewhere, as upstream. A `try` or `with`
  that is the value of a binding without a type, or an argument, expects
  nothing, so its body does not take the result type of the function it
  is in (`nf_free_value`).

- **Forms.** Of a function with several forms, a lambda fits those whose
  function type has as many parameters as the lambda is written with
  (`nf_arities`): `twice(fn x, y -> x + y end, 3)` takes the form whose
  parameter is `fn[integer, integer, integer]`.
- **Generic structs.** A literal of a generic struct where an instance is
  expected (an annotation, the function's result) takes the instance's type
  arguments for its fields (`nf_goal`), so a lambda in a field whose type
  names a parameter has its types: `def kind(w: fn[p, string]): Kind[p] do
  %Kind{write: fn props -> w.(props) end} end`.

## Calling a value

`value.(arguments)` calls any value that is a function: `(fn(a: integer):
integer do a + 1 end).(1)`, `elem(pair, 0).(3)`, `hd(list).(4)`,
`handlers["a"].(5)`, `Map.fetch!(handlers, "a").(4)`. After a call's `)` a
`(` on the same line calls too: `hd(list)(4)`. As upstream: not after
`end` (`fn ... end.(1)`, `if ... end.(1)`); a field's call
`value.field.(1)` only after a name or names joined by dots (`v.run.(1)`,
`box.op.run.(1)`, not `(v).run.(1)`, `mk().run.(1)` or `list[0].run.(1)`);
and a pipe's target is the call alone (`x |> elem(0).(3)` is rejected).

## Annotated bindings

`name: type = value` binds name with the declared type. The value must be
compatible with it (`x: option[integer] = none`, `l: list[integer] = []`), and a
lambda or capture as the value takes its types from a `fn[...]` annotation.

## Pipes

`left |> name(args)` calls name with left as its first argument, for every kind
of call: functions of the module and of imported modules, function values
(`x |> f()` and `x |> f.()`), library functions including those with optional
arguments (`255 |> Integer.to_string(16)`), builtins such as `elem` and
`byte_size`, and constructors. Lambdas and captures among the other arguments
take their types as usual.

- A pipe binds looser than `+`, `-` and `<>` and tighter than comparisons:
  `1 + 2 |> inc()` pipes 3, and `2 |> inc() == 3` compares the piped result.
- The target must be a call: `x |> inc`, `x |> inc() + 1` and `x |> adder(1)()`
  are rejected, as upstream does.
- left is evaluated before the other arguments. A pipeline may continue on the
  following lines, each starting with `|>`.
- `text |> IO.puts()`, `IO.write()` or `IO.warn()` ends a pipeline as a
  statement, wherever those statements are allowed. It has no value, so it
  cannot be bound, passed or returned.

The piped value waits in a frame slot under an environment record with no
name, which starts and ends at the target's `(`; the argument list that opens
there takes it as its first argument. The target is also compiled without the
record: a call that compiles to the same code did not take the value and is
rejected, which covers calls that read no arguments. Pipes inside arguments
nest seven deep (the expression nesting limit); a chain is not nesting.
`harness/pipes.py` checks these against the pinned upstream outcomes.

## Native limits beyond the pinned language

- Parameters and captured bindings together use the live slots of a function
  (250), and every enclosing binding is captured.
- What a body is to give (a function's or a `fn`'s result type that holds a
  function type) is found by the lambda wherever it stands in the body, not
  only where the body ends. The value of a binding without annotation and
  an argument are shut off from it; an operand, a condition or the subject
  of a `case` is not, so `if (fn x -> x end).(1) > 0 do ...` inside a
  function that returns `fn[integer, integer]` compiles where upstream
  rejects it. Telling the end of a body from the rest needs the statement's
  extent before it is compiled.
- `--x` is rejected as upstream rejects it; `- -x` is the same there.
- Pattern parameters and multi-clause `fn` are not implemented. A lambda body
  that ends in an output statement has no value natively.

## Representation

A function value is a pointer to a record whose first word is the code address,
followed by its captured values. A caller evaluates arguments left to right,
loads them into the usual argument registers, puts the record in R10 and calls
through its first word. A lambda's entry copies each capture from the record
into the frame slots after its parameters, so its body compiles like any other
function body. A function-table slot already has the record's shape with no
captures, so `&name` is the slot's address and allocates nothing; named
functions ignore R10. Enum.map, Enum.filter and Enum.reduce call callbacks the
same way.

Lambda code is emitted inside its enclosing function behind a jump, then a
record of 8+8n bytes is allocated from the checked arena (exit71 when exhausted)
and filled. Lambdas have the same entry as functions: the stack limit and the count
of active calls.
The body scanner that finds a function's closing `end` counts an unannotated
`fn` as a block opener; `fn(` (annotated, closed by its `do`) and `fn[` (a type)
are not.

An argument list is parsed before its callee's parameter types are applied, so
a lambda or capture argument is first recorded as deferred: its source position
and its offset in the argument code. Once the callee's types are known, each
deferred argument is compiled and its code placed at that offset, last argument
first, which keeps evaluation left to right. Callees that give no types reject
deferred arguments. A capture's parameters are environment records that start
at its `&` and have the placeholder index as length, so no name matches them;
`&N` reads record N-1. A library function by arity is compiled from the text of
its capture, `&String.length(&1)`, built from the name in the source; that text
names nothing of the enclosing function, so it captures nothing. A function value called at once waits on the stack while
its arguments are evaluated and is popped into R10 for the call.

`harness/closures.py` checks annotated and inferred lambdas, captures and
references, lambdas in every argument position with evaluation order, calls of
call results, annotated bindings, arena and frame limits and
rejections. `harness/modules.py` checks references and captures of imported
functions. Each program's outcome equals the pinned upstream `alchem run`.
