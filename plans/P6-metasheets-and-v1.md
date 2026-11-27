# P6: Metasheets, help system, terminal plotting, and v1.0.0

- **Status:** done (1.0.0, 2026-11-13)
- **Versions:** 1.0.0

## Goal

Complete core VisiData parity with metasheets, command palette, terminal
plotting, and extended format loaders.

## Versions

- **1.0.0 (done):** Metasheets (`S`/`gS`, `C`/`gC`, `O`, Directory
  sheet), searchable command palette and help (`Space`, `Ctrl+H`),
  Braille/ASCII terminal plotting (`.`/`g.`), and JSON, JSONL, INI,
  fixed-width, and `--ps` loaders.

## Acceptance

Full test suite (`make test`), smoke tests (`make smoke`), and baseline
benchmarks (`docs/BENCHMARKS.md`) pass.

## Dependencies

`libtam` and libc only.

## Risks

None (completed; recorded retrospectively).

## Open points

None.
