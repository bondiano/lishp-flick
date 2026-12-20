# lishp-flick (simple)

A standalone, readable implementation of the Lishp interpreter in idiomatic
Flick 0.4. It implements the same language and passes `std.lsp` and every
example in `../examples/` without the compiler, super-instructions, macro
expansion cache, or manual continuation engine of the root project.

## Structure

- `src/Lishp/Value.fl`: `Value` ADT (`VInt BigInt`, `VList`), lexical `Env`
  frames (`Ref` + `HashMap`), formatting, and structural equality.
- `src/Lishp/Parser.fl`: linear-time index-based recursive-descent reader
  directly over source text.
- `src/Lishp/Parameters.fl`: parameter list parser (`(a b)` and `(a . rest)`).
- `src/Lishp/Operators.fl`: binary arithmetic, string concatenation, and
  comparison predicates.
- `src/Lishp/Eval.fl`: direct-style tree-walking evaluator using Flick effects
  (`EvalError`, `Ref`, `scope`/`defer` for macro binding restoration).
- `src/App/`: CLI (`Commands.fl`), REPL & `std.lsp` loader (`Handlers.fl`),
  cross-target stdin (`Stdin.fl`), and entry point (`Main.fl`).

## Build, test and verify

From the repository root:

```sh
flick fmt --check --project simple
flick check --project simple --warnings-as-errors

# Go target
flick build --project simple --target go --warnings-as-errors
flick test --project simple --target go
BIN=./simple/dist/flick-main ./verify.sh

# Flick VM target
flick build --project simple --target vm --warnings-as-errors
flick test --project simple --target vm
FVM=./simple/dist/main.fvm ./verify.sh --vm
```

Running expressions or the REPL directly:

```sh
./simple/dist/flick-main run --eval '(print (range 1 5))'
./simple/dist/flick-main repl
```
