# P7: Performance optimization and libtam hardening

- **Status:** done (2026-11-30; landed through 1.2.0)
- **Versions:** 1.0.1 to 1.2.0

## Goal

Eliminate large-file load and aggregation hotspots with reproducible
benchmarks while keeping `tam-grid` aligned with `libtam` safety fixes.

## Versions

- **1.0.1 (done — harness only):** Reproducible benchmark harness
  (`make bench`, `docs/BENCHMARKS.md`). The load/agg items originally
  listed here landed as **1.1.0**.
- **1.0.2 (done 2026-11-26):** `libtam` 0.10.0 adoption: preserve file
  permissions and write through symlinks on save; refuse FIFOs on load.
- **1.0.3 (done 2026-11-26):** `libtam` shared-code fixes: `SIGHUP` ends
  `tam-grid`, JSON/INI/FWF load from pipes, output loop through
  `tam_write_all`.
- **1.0.4–1.0.6 (done):** libtam 0.20.7 floor, `tam_parse`, rename to
  `tam-grid`.
- **1.1.0 (done 2026-11-30):** Streaming JSONL loader (`src/json.c`),
  single-pass `describe_sheet` (`src/agg.c`), CSV row pre-sizing with
  `madvise(MADV_SEQUENTIAL)`. Peak RSS for `1M.jsonl` met (≤300 MiB);
  load-time and describe-time targets still open (see
  `docs/BENCHMARKS.md`).
- **1.2.0 (done 2026-11-30):** Default install prefix `~/.local`; string
  sort key caching; compact 16-byte `td_val_t`; JSONL object-line fast
  path with zero-copy strings; count-only describe distinct; single
  TTY-sized frame-buffer alloc. Measured in `docs/BENCHMARKS.md`.
  Absolute load (≤500 ms) and describe (<1 s) targets remain open as
  residual headroom beyond P7.

## Acceptance

- `make test` (ASan/UBSan) and `make smoke` pass.
- `make bench` confirms measured deltas in `docs/BENCHMARKS.md`.

## Dependencies

`libtam` (static) and libc only.

## Risks

- Compacting `td_val_t` affects every sheet operation; keep sanitizer
  coverage across all format loaders and expression paths.

## Open points

- None. Residual timing headroom past the ≤500 ms / <1 s goals is
  recorded in `work/WHATNOW` for a later phase if Fred wants it.
