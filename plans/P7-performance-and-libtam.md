# P7: Performance optimization and libtam hardening

- **Status:** in progress (current version 1.0.3)
- **Versions:** 1.0.1 to 1.1.0

## Goal

Eliminate large-file load and aggregation hotspots with reproducible
benchmarks while keeping `tam-grid` aligned with `libtam` safety fixes.

## Versions

- **1.0.1 (in progress):** Reproducible benchmark harness (`make bench`,
  `docs/BENCHMARKS.md`, done); remaining: streaming JSONL loader
  (`src/json.c`), single-pass `describe_sheet` (`src/agg.c`), and CSV
  row pre-sizing with `madvise(MADV_SEQUENTIAL)`.
- **1.0.2 (done 2026-11-26):** `libtam` 0.10.0 adoption: preserve file
  permissions and write through symlinks on save; refuse FIFOs on load.
- **1.0.3 (done 2026-11-26):** `libtam` shared-code fixes: `SIGHUP` ends
  `tam-grid`, JSON/INI/FWF load from pipes, output loop through
  `tam_write_all`.
- **1.1.0 (planned):** String sort key caching, compact 16-byte
  `td_val_t` cell layout, and cold-start render tuning.

## Acceptance

- `make test` (ASan/UBSan) and `make smoke` pass.
- `make bench` confirms target deltas in `docs/BENCHMARKS.md`.

## Dependencies

`libtam` (static) and libc only.

## Risks

- Compacting `td_val_t` affects every sheet operation; keep sanitizer
  coverage across all format loaders and expression paths.

## Open points

- Whether remaining 1.0.1 performance work lands as 1.0.4 or 1.1.0.
