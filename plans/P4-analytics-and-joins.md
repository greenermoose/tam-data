# P4: Aggregation, frequency tables, pivot, and joins

- **Status:** done (0.5.0, 2026-11-13)
- **Versions:** 0.5.0

## Goal

Deliver VisiData's signature analytical workflows in native C17.

## Versions

- **0.5.0 (done):** Frequency tables (`F`/`gF`) with histograms and
  drill-down, built-in C column aggregators (`+`/`z+`), statistical
  Describe sheet (`I`), pivot (`W`) and melt (`M`), and stack-based
  sheet joins (`&`).

## Acceptance

Unit tests and analytical workflow checks pass under ASan/UBSan.

## Dependencies

`libtam` and libc only.

## Risks

None (completed; recorded retrospectively).

## Open points

None.
