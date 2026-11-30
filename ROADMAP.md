# tam-grid roadmap

`tam-grid` is Tamlinux's pure-C17, zero-Python tabular data explorer and
editor inspired by VisiData, built on `libtam`.

- **Current version:** `1.1.0` (branch `dev`)
- **Progress:** 8 of 8 phases started (P0–P6 done; P7 partly done through 1.1.0)
- **Versioning:** Semantic versioning; pre-1.0 minor versions marked
  phases through `1.0.0`, post-1.0 patches fix defects/hotspots and minor
  versions add capabilities or structural performance improvements.

## Phase summary

| Phase | Versions | Goal | Plan | Status |
| --- | --- | --- | --- | --- |
| **P0** | 0.1.0 | Foundation, build/sanitizers, VT terminal engine, core data model, demo shell | [P0-workplan.md](plans/P0-workplan.md) | Done (2026-11-13) |
| **P1** | 0.2.0 | Native CSV/TSV parser, viewport rendering, grid navigation, atomic saver (MVP) | [P1-workplan.md](plans/P1-workplan.md) | Done (2026-11-13) |
| **P2** | 0.3.0 | Row selection bitset, regex search, filtering, and typed multi-column sorting | [P2-workplan.md](plans/P2-workplan.md) | Done (2026-11-13) |
| **P3** | 0.4.0 | In-place editing, clipboard/yank ring, undo/redo, and command replay log | [P3-editing-and-cmdlog.md](plans/P3-editing-and-cmdlog.md) | Done (2026-11-13) |
| **P4** | 0.5.0 | Frequency tables, aggregation summaries, Describe sheet, pivot/melt, joins | [P4-analytics-and-joins.md](plans/P4-analytics-and-joins.md) | Done (2026-11-13) |
| **P5** | 0.6.0 | Embedded C expression engine (`td_expr`) and derived/split columns | [P5-expressions.md](plans/P5-expressions.md) | Done (2026-11-13) |
| **P6** | 1.0.0 | Metasheets, command palette/help, terminal plotting, extended format loaders | [P6-metasheets-and-v1.md](plans/P6-metasheets-and-v1.md) | Done (2026-11-13) |
| **P7** | 1.0.1–1.2.0 | Benchmark harness, `libtam` safety fixes, and large-file performance optimization | [P7-performance-and-libtam.md](plans/P7-performance-and-libtam.md) | In progress |

## Phases and milestones

### Phase P0: Foundation and terminal engine (0.1.0) — [P0-workplan.md](plans/P0-workplan.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **0.1.0** | Build/sanitizer harness, double-buffered VT terminal engine (`td_term`), core `td_sheet`/`td_val` model, demo shell | Done (2026-11-13) |

### Phase P1: CSV/TSV loaders and grid navigation (0.2.0) — [P1-workplan.md](plans/P1-workplan.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **0.2.0** | Streaming/`mmap` CSV/TSV parser (file and `stdin`), viewport & status bar, navigation/column controls, atomic saver | Done (2026-11-13) |

### Phase P2: Selection, search, filtering, and sorting (0.3.0) — [P2-workplan.md](plans/P2-workplan.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **0.3.0** | Row selection bitset, POSIX regex search, filtered sheet extraction, typed single/multi-column sorting | Done (2026-11-13) |

### Phase P3: Editing, clipboard, undo/redo, and command log (0.4.0) — [P3-editing-and-cmdlog.md](plans/P3-editing-and-cmdlog.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **0.4.0** | In-place cell/bulk editing, cross-sheet yank ring, per-sheet undo/redo, command log (`D`) with CLI replay (`-p`/`-b`) | Done (2026-11-13) |

### Phase P4: Aggregation, frequency tables, pivot, and joins (0.5.0) — [P4-analytics-and-joins.md](plans/P4-analytics-and-joins.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **0.5.0** | Frequency tables (`F`/`gF`), column aggregators (`+`/`z+`), Describe (`I`), pivot (`W`), melt (`M`), joins (`&`) | Done (2026-11-13) |

### Phase P5: Native C expression engine (0.6.0) — [P5-expressions.md](plans/P5-expressions.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **0.6.0** | Embedded C AST expression evaluator (`td_expr`), computed columns (`=`/`g=`), delimiter/regex column split (`:`/`;`) | Done (2026-11-13) |

### Phase P6: Metasheets, plotting, and v1.0.0 (1.0.0) — [P6-metasheets-and-v1.md](plans/P6-metasheets-and-v1.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **1.0.0** | Metasheets (`S`/`C`/`O`/Dir), command palette/help (`Space`/`Ctrl+H`), Braille/ASCII plots, JSON/JSONL/INI/FWF/`--ps` | Done (2026-11-13) |

### Phase P7: Performance and libtam hardening (1.0.1–1.2.0) — [P7-performance-and-libtam.md](plans/P7-performance-and-libtam.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **1.0.1** | Benchmark harness (`make bench`, `docs/BENCHMARKS.md`) | Done (harness; load/agg work moved to 1.1.0) |
| **1.0.2** | `libtam` 0.10.0: preserve permissions and write through symlinks on save; refuse FIFOs on load | Done (2026-11-26) |
| **1.0.3** | `libtam` shared-code fixes: `SIGHUP` exits cleanly, JSON/INI/FWF load from pipes, `tam_write_all` output loop | Done (2026-11-26) |
| **1.0.4** | Build and test against `libtam` 0.20.7 floor | Done |
| **1.0.5** | Parse numbers via `tam_parse` (libtam P04) | Done |
| **1.0.6** | Rename command and repository from `tam-data` to `tam-grid` | Done (2026-11-30) |
| **1.1.0** | Streaming JSONL, single-pass `describe`, CSV pre-sizing with `madvise` | Done (2026-11-30) |
| **1.2.0** | String sort key caching, compact `td_val_t`, further JSONL/describe tuning, cold-start | Planned |

## How a milestone is done

A milestone is done when its acceptance checks in the phase plan pass
(`make test`, `make smoke`, and `make bench` where applicable) and Fred
has tried the build. Bump `VERSION`, update the phase plan, and update
this roadmap in the same change.
