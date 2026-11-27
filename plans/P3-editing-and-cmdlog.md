# P3: In-place editing, clipboard, undo/redo, and command log

- **Status:** done (0.4.0, 2026-11-13)
- **Versions:** 0.4.0

## Goal

Turn `tam-data` from an interactive explorer into a full tabular editor
with lossless undo/redo and reproducible command logs.

## Versions

- **0.4.0 (done):** Inline cell and bulk editing (`e`, `ge`, `zd`), row
  and column insertion/duplication, cross-sheet yank ring, per-sheet
  undo/redo (`U`/`R`), and tabular command log (`D`) with CLI replay
  (`-p`, `-b`).

## Acceptance

Unit tests and PTY smoke tests pass under ASan/UBSan (`make test`,
`make smoke`).

## Dependencies

`libtam` and libc only.

## Risks

None (completed; recorded retrospectively to pair every roadmap phase
with a plan).

## Open points

None.
