# Syntax migration scripts (history)

These scripts moved Nova programs from the old syntax (braces, semicolons, `main()`) to the current one, one step
at a time, in October 2026. Every step has been applied to the repository, so they are not meant to be run again.
They are kept as a record of how the syntax changed; [docs/SYNTAX.md](../../docs/SYNTAX.md) describes the result.

| Script | Step |
|---|---|
| `step1_condition_parens.py` | `if`, `elif` and `while` conditions in parentheses |
| `step2_ignite.py` | the entry point `main() { ... }` becomes `ignite { ... }` |
| `step3_indentation.py` | braces and semicolons become `:` and indentation |
| `step5_tensor_types.py` | tensors get the `Tensor` type instead of `int` |
| `step7_orbit_constructors.py` | `orbit` modules and constructors |
| `cleanup_operators.py` | after step 6: tensor built-in calls as operators and short names |
