# lishp-flick

The [lishp](https://github.com/bondiano/lishp) Lisp interpreter rewritten in
[Flick](https://github.com/bondiano/flick-lang), targeting both the Go backend
(a standalone native binary) and the built-in Flick VM. `std.lsp` and every
example of the original work unchanged.

The interpreter reads Lishp source at run time: it is the same dynamically
typed language, not a translation of the examples into Flick. The command
line itself is a Flick `cli` block, and `flick build --target go` or
`flick build --target vm` builds the whole program.

## Build and run

### Go target

```sh
flick build --project . --target go
./dist/flick-main run examples/test_factorial.lsp     # reads a number on stdin
./dist/flick-main run --eval '(print (range 1 5))'    # (1 2 3 4)
./dist/flick-main repl
```

### Flick VM target

```sh
flick build --project . --target vm
flick run --target vm dist/main.fvm -- run examples/test_factorial.lsp
flick run --project . --target vm -- run --eval '(print (range 1 5))'
flick build --project . --target vm --exe             # standalone Quickbin executable
```

`flick run --project . -- run examples/test_simple.lsp` builds and runs in
one step on the default target (`go`), and `flick test --target go` /
`flick test --target vm` run the test suite on either target.

## Where `std.lsp` comes from

`std.lsp` is loaded before every expression and file, in this order: the path
in `LISHP_STD_PATH`, then `./std.lsp`, then `~/.lishp/std.lsp`. None found
means the program runs without it, as in the original.

## The language

- `src/Lishp/Value.fl`: the value model (numbers, strings, symbols, lists,
  lexical `lambda`, dynamic `dambda`, `macro`, special forms, operators,
  predicates), `EvalError`, and `HashMap`-backed lexical environments behind
  `Ref`s.
- `src/Lishp/Parser.fl`: reads source text into values.
- `src/Lishp/Operators.fl` & `src/Lishp/Parameters.fl`: binary operators,
  predicates, and parameter lists.
- `src/Lishp/Eval.fl`: direct-style evaluator using typed `EvalError`,
  service-row aliases (`EvalServices`, `EvalEffects`), and scoped `defer`
  cleanup during macro expansion.
- `src/App/`: the `run`/`repl` command line (`Commands.fl`, `Handlers.fl`,
  `Main.fl`) and the cross-target stdin layer (`Stdin.fl`).

### Differences from the original

- Integers are arbitrary-precision (`BigInt`); the original uses `i64` and
  wraps or panics at its bounds. Arithmetic, division and comparison behave
  the same below that bound.
- Floats print through Flick's `show`; the original prints Rust's `Display`.
  They agree on everyday values and can differ in exponent form (`1e+21`).
- Error messages are worded differently, and `run` reports an undefined
  variable as an error where the original exits quietly.
- `read` at end of input returns `nil` instead of failing with an I/O error.

## Tests

```sh
flick test --project . --target go      # 20 tests on the Go backend
flick test --project . --target vm      # 20 tests on the Flick VM
./verify.sh                             # examples on the Go binary, byte for byte
./verify.sh --vm                        # examples on the VM image, byte for byte
```

## Credit

`std.lsp`, `examples/` and the language itself come from
[bondiano/lishp](https://github.com/bondiano/lishp). The Flick compiler is
[bondiano/flick-lang](https://github.com/bondiano/flick-lang).
