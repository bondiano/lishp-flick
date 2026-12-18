# Working on lishp-flick

A Lishp interpreter written in Flick 0.3+, targeting both Go (`--target go`)
and the built-in Flick VM (`--target vm`). `std.lsp` and `examples/` are
copied from [bondiano/lishp](https://github.com/bondiano/lishp) and must not
change.

## Checks

```sh
flick fmt --check --project .
flick check --project . --warnings-as-errors
flick build --project . --target go --warnings-as-errors
flick test --project . --target go
./verify.sh                                        # Go binary, byte for byte
flick build --project . --target vm --warnings-as-errors
flick test --project . --target vm                 # Engine (native)
flick test --project . --target vm --native off    # Engine (interpreted)
flick test --project . --target vm --vm-tier reference
./verify.sh --vm                                   # VM image, byte for byte
```

The compiler must be built from the same `flick-lang` checkout as
`packages/std`. A compiler older than `std` fails with `FLICK-P043`; build or
install from that checkout (`cargo install --path flick --force`) rather than
an older tag. The Go target needs `go` on `PATH` and the grant in `flick.toml`:
`[tools] "flick/go" = ["go"]` (without it the build fails with `FLICK-P029`).

## Where code goes

- `src/App/Main.fl`: the entry point only.
- `src/App/Stdin.fl`: cross-target `Terminal.Terminal` layer (native
  `flickrt.TerminalNode` via `@native inline ... when go`, lazy `/dev/stdin`
  line reader via `File.node` on VM and fallback targets).
- `src/App/Commands.fl`: every `cli` block and its flags, arguments and
  subcommands. No evaluation and no I/O here.
- `src/App/Handlers.fl`: the work behind the commands and the REPL.
- `src/Lishp/Value.fl`: value model (`VInt`/`VBigInt`, `VCons` lists, compiled
  `Expr` AST, `Store`, `Env`, `env_new`, printing and structural equality).
- `src/Lishp/Value/Env.fl`: pure positional frame (`F1`–`F3`, `FMany`) and
  `HashMap`-backed cell store lookup/mutation operations.
- `src/Lishp/Parser.fl`: single-pass index-based parser from text to cons-list
  values.
- `src/Lishp/Operators.fl`: unboxed `Int` fast-path binary operators and
  predicates with exact 32-bit overflow promotion to `BigInt`.
- `src/Lishp/Parameters.fl`: parameter list parsing and static frame-mutability
  analysis for `lambda`, `dambda` and `macro`.
- `src/Lishp/Compile.fl`: compiles function/macro bodies and cached macro
  expansions into `Expr` trees with lexical `(depth, slot)` addressing,
  super-instructions, and global call-site metadata.
- `src/Lishp/Eval/` (`Types.fl`, `Bind.fl`, `Call.fl`, `Raw.fl`, `Core.fl`,
  `Resume.fl`): pure direct-style evaluator with in-place tail-call
  optimization, guarded macro expansion caching, and lazy I/O continuations.
- `src/Lishp/Eval.fl`: thin `EvalEffects` driver bridging `Env (Ref EnvState)`
  and I/O operations (`print`, `read`, `load`) to `Lishp.Eval.Core` and
  `Lishp.Eval.Resume`.

## Conventions

- Standard library packages (`std`, `cli`) are declared explicitly in
  `flick.toml` and non-Prelude modules (`App`, `BigInt`, `Cli`, `EqHash`,
  `Fail`, `File`, `HashMap`, `Host`, `Layer`, `Platform`, `Ref`, `Terminal`,
  `Test`) are imported explicitly.
- Use multi-clause `fun` (`let f = fun | ... -> ...`) for constructor and
  keyword tables, and keep functions under the default linter limits (60
  lines, 10 branches, 4 nesting levels, 4 parameters, `short-functions =
  "require"`, `no-let-assert = true`).
- `special_raw` is a dispatcher: each arm calls a `special_*_raw` helper (or
  returns an `XStep`) and nothing else.
- `_` on a type of another module is fine. On `Value` in `Value.fl` it hides
  constructors: `[lint] allow = ["FLICK-T055"]` covers `truthy`, `repr` and
  `eq_value`.
- Pure modules (`Parser`, `Operators`, `Parameters`) return `Result` and
  propagate failures with postfix `?`. Evaluation raises `type error
  EvalError` directly in the effect row (`EvalEffects`) and lifts pure
  `Result EvalError` helpers with `?`.
- Effect rows are shared through named sets (`EvalServices`, `EvalEffects`,
  `AppServices`), written directly after the arrow (`->EvalEffects`) when a
  single set supplies the whole row and spread with `...` when extending it.
- Tests use `suite` / `test` blocks with `expect ... |> to.equal ...` and
  `to.fail_with ...`.

## Known non-FP spots

- `Env` wraps `Ref EnvState` (`{ store : Store; env : EnvRef }`) at the outer
  `Eval` / REPL / CLI boundary. Inside `Lishp.Eval.*`, all evaluation is pure
  over immutable values (`Store`, `EnvRef`) with local `mut` loop variables for
  in-place TCO and iterative scans; only `Eval.drive_pure` updates the `Ref`.
- Mutable macro expansion (`macro.mutable == true`) saves/restores overwritten
  bindings via `MacroUndo` (`UCell` / `UFrame`) on normal return and via
  `unwind_cont` on error or I/O failure. Pure macros run in immutable positional
  frames with no undo state.
