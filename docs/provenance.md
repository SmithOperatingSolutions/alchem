# Provenance

Alchem borrows Elixir's ideas: module and function names, the shape of its standard library, pipes, pattern matching and the conventions of its documentation. Names, signatures and the behaviour they describe are what make the two familiar to the same people; they are not copied text. Alchem's documentation, examples and code are written for Alchem.

Elixir is distributed under the Apache License 2.0, the license Alchem uses. Alchem is not Elixir, is not affiliated with or endorsed by the Elixir team, and "Elixir" is used here only to describe what Alchem resembles.

## Checking for copied text

`tools/provenance` compares Alchem's documentation with an Elixir source tree, word for word:

```bash
git clone --depth 1 --branch v1.20.5 https://github.com/elixir-lang/elixir /tmp/elixir
alchem run tools/provenance/provenance.alc --elixir /tmp/elixir
```

It reads the guide's text, which `alchem doc` and `alchem syntax` show (`native/spec/guide.json`), the comments of the library's sources (`native/library`), `docs/` and the README, and reports every run of 10 or more consecutive words, compared case-insensitively without punctuation, that also appears in Elixir's `.ex`, `.exs` and Markdown files. Its exit status is 1 when it finds one. The generated reference pages are skipped because they repeat the sources it does read.

## Result

Against the sources of Elixir 1.20.5's library the check reports one passage: the values of the `Keyword.equal?` example (`a: 1, b: 2` against `b: 2, a: 1`), which have no other natural form.

The first run found no shared prose. It found short examples whose values matched Elixir's: calls on `[1, 2, 3]`, keyword lists of `a:`, `b:` and `c:`, and a few distinctive ones such as the date in the `Calendar.strftime` example and `Integer.extended_gcd(240, 46)`. Those examples were given different values; every example is still run by the documentation tests.

At 8 words the remaining matches are lists of names that any description of the same thing would use, such as calendar field names and the ANSI colour names, and examples like `List.flatten([[1], [2, 3]])` that have no other natural form.

## Code of others

The power of floats (`**`, `Float.pow` and `:math.pow`: the routine `fl_pow` and its tables in `native/spec/float-x86_64.s`, and the runtimes made of it, `native/implementations/alchem/native-float-data.alc` and `native-runtimes-arm64.alc`) is a port of `pow` from Arm's [optimized-routines](https://github.com/ARM-software/optimized-routines) (`math/scalar/ha/pow.c`, `pow_log_data.c` and `exp_data.c`, commit 38b7e2be), Copyright (c) 2018-2026, Arm Limited. It is offered under the MIT License or the Apache License 2.0 with the LLVM exception, and is used here under the second, beside Alchem's own Apache License 2.0; by the exception, a program Alchem compiles, which carries the routine, owes no notice of it. The C is written out in assembly; what was changed is said beside the routine.


The tables by which `inspect` decides whether an atom beyond ASCII is written as it is (`native/spec/atom-ranges.json`, and the runtimes made of it, `native/implementations/alchem/native-parse-data.alc` and `native-runtimes-arm64.alc`) are read from Elixir 1.20.5 on Erlang/OTP 29 by `native/scripts/generate-atom-ranges.py`: the characters of identifiers and their scripts from the compiled module `String.Tokenizer` of Elixir, which makes them from Unicode 17.0.0's data files (UAX #31 and the identifier status and scripts of UTS #39), and the canonical combining classes and primary composites from Erlang's `:unicode_util`, made from the same version's `UnicodeData.txt` and `CompositionExclusions.txt`. Elixir and Erlang/OTP are offered under the Apache License 2.0, and Unicode's data under the Unicode License v3, which allows its use with its copyright notice: Copyright © 1991-2025 Unicode, Inc.

The functions of `:math` that Erlang takes from the C library (`exp`, `log`, `log2`, `log10`, `sinh`, `cosh`, `tanh`, `asinh`, `acosh`, `atanh`, `erf` and `erfc`, in `native/library/ErlangMath.alc`) give the bits glibc 2.39 gives on x86-64 with FMA, where Elixir runs on Linux:

- `exp`, `log` and `log2`, with their tables, are ports of `exp.c`, `log.c`, `log2.c`, `exp_data.c`, `log_data.c` and `log2_data.c` from Arm's [optimized-routines](https://github.com/ARM-software/optimized-routines) (`math/` and `math/scalar/`, commit 38b7e2be), Copyright (c) 2018-2026, Arm Limited, under the same terms as `pow` above. glibc's `exp`, `log` and `log2` are the same code and the same tables.
- `expm1`, `log1p`, `sinh`, `cosh`, `tanh`, `asinh`, `acosh`, `atanh`, `erf`, `erfc` and `log10` are ports of fdlibm 5.3 (`s_expm1.c`, `s_log1p.c`, `e_sinh.c`, `e_cosh.c`, `s_tanh.c`, `s_asinh.c`, `e_acosh.c`, `e_atanh.c`, `s_erf.c`, `e_log10.c`), which carry this notice, kept in the source beside them: "Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved. Developed at SunSoft, a Sun Microsystems, Inc. business. Permission to use, copy, modify, and distribute this software is freely granted, provided that this notice is preserved."
- To give glibc's bits, the polynomials of `expm1`, `log1p`, `erf` and `erfc` are worked out in the order glibc 2.39's copies of those files work them out (an arrangement of the same constants, the files carrying Sun's notice alone), and each multiplication that glibc's compiler fuses into the addition after it in the files glibc builds for FMA (`exp`, `log`, `log2`, `expm1`, `log1p`) is fused here too (`ErlangMath._fma`). No code was taken from glibc's own LGPL files: its `atanh`, `log` and `log2` were read only to see that they compute what fdlibm's and optimized-routines' do.
