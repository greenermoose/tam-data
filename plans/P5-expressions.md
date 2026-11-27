# P5: Native C expression engine and derived columns

- **Status:** done (0.6.0, 2026-11-13)
- **Versions:** 0.6.0

## Goal

Provide computed columns and cell transformations without a Python
interpreter.

## Versions

- **0.6.0 (done):** Embedded AST expression evaluator (`td_expr`) with
  column references, arithmetic/relational/logical/ternary operators,
  string/math/date builtins, computed columns (`=`/`g=`), and delimiter
  or regex column splitting (`:`/`;`).

## Acceptance

Expression evaluator unit tests and derived-column checks pass under
ASan/UBSan.

## Dependencies

`libtam` and libc only.

## Risks

None (completed; recorded retrospectively).

## Open points

None.
