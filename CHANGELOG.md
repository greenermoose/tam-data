# Changelog

All notable changes to `tam-grid` are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.0] - 2026-11-30

### Changed
- Default `make install` prefix is `~/.local` (binary in `~/.local/bin`).
- Cache evaluated sort keys before merge-sorting (`sort_col(str)` 1M
  3015 → 2057 ms).
- Shrink `td_val_t` from 24 to 16 bytes (1M×6 cells 144 → 91.6 MiB).
- Stream common JSONL object lines without a per-line AST; zero-copy
  unescaped strings (`1M.jsonl` load 1478 → 845 ms, RSS 291 → 199 MiB).
- Count describe distinct values without per-key mallocs (`describe_sheet`
  1M 2207 → 1763 ms).
- Open the terminal at the real TTY size so frame buffers allocate once.

## [1.1.0] - 2026-11-30

### Changed
- Stream JSONL loads through `mmap` and a per-line scratch arena with a
  column-name index (`1M.jsonl` peak RSS 1037.6 → 290.7 MiB).
- Compute Describe (`I`) stats in one pass per column instead of ten
  aggregator rescans (`1M` describe 4464 → 2207 ms).
- Pre-size CSV row capacity from a newline estimate and advise
  `MADV_SEQUENTIAL` on mapped CSV files.

## [1.0.6] - 2026-11-30

### Changed
- Rename the command and repository from `tam-data` to `tam-grid`.
- Read existing configuration and write default settings under the new name.

## [1.0.3] - 2026-11-26

### Fixed
- A hung-up terminal ends tam-data instead of spinning at full CPU.
- JSON, INI and fixed-width files from a pipe, FIFO or process
  substitution load (libtam `tam_fd_read_all`).
- Terminal output stops on a zero-byte write instead of looping
  (`tam_write_all`).

## [1.0.0] - 2026-11-13

### Added
- **Phase 6 — Metasheets, Help, Plotting & Extended Loaders:**
  - Metasheets: Sheets (`S`/`gS`), Columns (`C`/`gC`), Options (`O` with `tam_ini` persistence via `tam_xdg_path`), and Directory browser sheet.
  - Searchable command palette (`Space`) and interactive help sheet (`Ctrl+H`).
  - Terminal scatter plots and bar charts (`.`/`g.`) using Unicode Braille (`U+2800`..`U+28FF`) with automatic ASCII/block fallback for Linux virtual consoles (`TERM=linux`).
  - Extended zero-Python format loaders: JSON (`.json`), JSON Lines (`.jsonl`), INI (`.ini` via `tam_ini`), fixed-width tables (`.fwf`), and process table inspection (`--ps` via `tam_exec`).
  - CLI end-to-end smoke tests (`tests/smoke.sh` / `make smoke`).
- **Phase 5 (`v0.6.0`) — Native C Expression Engine:**
  - Embedded AST expression evaluator (`td_expr`) supporting column references, arithmetic/relational/logical/ternary operators, and built-in string, math, and date functions.
  - Computed columns (`=`), selected-cell expression assignment (`g=`), and delimiter/regex column splitting (`:`/`;`).
- **Phase 4 (`v0.5.0`) — Aggregation, Frequency Tables, Pivot & Joins:**
  - 12 column aggregators (`+`/`z+`) with persistent footer summaries.
  - Frequency tables (`F`/`gF`) with histogram bars and `Enter` drill-down, statistical Describe sheet (`I`), Pivot (`W`), Melt (`M`), and multi-mode sheet joins (`&`).
- **Phase 3 (`v0.4.0`) — Editing, Clipboard, Undo/Redo & Command Log:**
  - In-place cell/row/column editing, duplication, and deletion; cross-sheet yank ring (`y`/`p`/`d`); lossless per-sheet undo/redo (`U`/`R`); command log (`D`) with `.vd` script export and CLI replay (`-p`/`-b`).
- **Phase 2 (`v0.3.0`) — Selection, Search, Filtering & Sorting:**
  - Row selection bitset (`s`/`u`/`t`/`gs`/`gu`/`gt`), POSIX regex selection and search (`|`/`\`/`/`/`?`/`n`/`N`), filtered sheet extraction (`"`), and stable typed single/multi-column sorting (`[`/`]`/`g[`/`g]`).

## [0.2.0] - 2026-11-12

### Added
- **Phase 1 — CSV/TSV Viewer MVP:** `mmap`-backed RFC 4180 CSV/TSV parser, `stdin` support, viewport & status bar renderer, grid/value navigation, column controls, and atomic saving (`Ctrl+S`) via `tam_fs_write_atomic`.
- **Phase 0 — Foundation:** Strict C11 build with `libtam`, ASan/UBSan test harness, `td_term` double-buffered VT renderer, arena allocator, and core sheet/value data model.
