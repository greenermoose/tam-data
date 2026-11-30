# `tam-grid` Benchmarks & Performance Baselines

This document records reproducible performance baselines for `tam-grid` using the C17 benchmark harness in [`bench/bench_tam_grid.c`](../bench/bench_tam_grid.c) and tracks optimization targets.

## Running the Harness

```sh
# Fast developer check (startup + 100k-row datasets; informational)
make bench-quick

# Full suite (startup + 100k and 1M-row datasets)
make bench

# Export machine-readable JSON/CSV
./build/bench_tam-grid --full --json build/bench/baseline.json --csv build/bench/baseline.csv
```

## Methodology

- **Build:** Release `-O2 -std=c17` (`build/tam-grid` and `build/bench_tam-grid`, no sanitizers).
- **Startup Latency (`0–2 ms` primary target):**
  - **Primary metric (`pty-first-frame`):** Parent opens a 24×80 PTY via `posix_openpt()`, forks/execs `tam-grid` with `TERM=xterm-256color`, measures `CLOCK_MONOTONIC` elapsed time until the first rendered frame bytes arrive on the PTY master fd, then sends `'q'` and reaps the child via `wait4()`.
  - **Secondary metric (`cli`):** `fork()` + `execvp()` + `wait4()` wall time for `--version`, `-b --demo`, and `-b small.csv`.
  - **Warm vs. Cold:** Warm runs execute 3–5 warmup iterations followed by 40 measured runs (`--full`). Cold runs evict clean page-cache pages for both `build/tam-grid` and the input file via `posix_fadvise(..., POSIX_FADV_DONTNEED)` before each of 10 iterations (no root required).
- **Large-File Load & Peak RSS:** Each loader runs in an isolated child process so `wait4()` `ru_maxrss` reports exact peak RSS without cross-run contamination. Synthetic datasets (6 columns: `id, group, score, amount, date, note`) are deterministically generated into `build/bench/`.
- **Core Analytical Hotspots:** Measured in-process on loaded 100k-row and 1M-row CSV sheets after column typing (`int64`, `str`, `float`, `currency`, `date`, `str`).

---

## `v1.0.0` Baseline Results

**Environment:** `Linux 7.2.11-arch1-1.1 x86_64`, `tam-data 1.0.0` (`v1.0.0-dirty`).

### Suite 1: Startup Latency (Target: `0–2 ms` PTY First-Frame)

| Case | Mode | Iters | Min (ms) | Median (ms) | P95 (ms) | Max (ms) | Peak RSS (KiB) |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `pty-first-frame --demo` | warm | 40 | 0.76 | **0.81** | 1.23 | 1.58 | 2704 |
| `pty-first-frame --demo` | cold | 10 | 1.98 | **2.38** | 3.82 | 3.82 | 2696 |
| `pty-first-frame small.csv` | warm | 40 | 0.77 | **1.01** | 1.51 | 1.53 | 2712 |
| `pty-first-frame small.csv` | cold | 10 | 2.08 | **2.46** | 2.97 | 2.97 | 2704 |
| `cli --version` | warm | 40 | 0.71 | 0.75 | 1.20 | 1.50 | 2572 |
| `cli --version` | cold | 10 | 1.68 | 1.82 | 2.45 | 2.45 | 2576 |
| `cli -b --demo` | warm | 40 | 0.67 | 0.79 | 1.50 | 1.68 | 2576 |
| `cli -b small.csv` | warm | 40 | 0.74 | 0.78 | 1.18 | 1.47 | 2520 |

**Takeaway:** Warm PTY first-frame startup (`0.81–1.01 ms` median, `1.23–1.51 ms` p95) meets the `0–2 ms` target; cold-cache startup sits right at `~2.4 ms` median.

### Suite 2: Large-File Load & Peak RSS (`100k` & `1M` Rows)

| Dataset | Scale | File (MiB) | Load (ms) | Throughput (MiB/s) | Peak RSS (MiB) | `mmap`/buf (MiB) | Arena (MiB) | Cells (MiB) |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `100k.csv` (`mmap`) | 100k | 4.8 | 17.24 | 275.9 | 25.4 | 4.8 | 0.06 | 18.0 |
| `100k_quoted.csv` (`mmap`) | 100k | 6.7 | 21.92 | 304.0 | 28.6 | 6.7 | 1.69 | 18.0 |
| `100k.tsv` (`strict_tsv`) | 100k | 4.8 | 17.85 | 266.5 | 25.4 | 4.8 | 0.06 | 18.0 |
| `100k.jsonl` (`heap+ast`) | 100k | 9.7 | **212.27** | 45.8 | **109.1** | 0.0 | 4.62 | 18.0 |
| `100k.csv` (`fd/stdin`) | 100k | 4.8 | 20.78 | 228.9 | 25.4 | 4.8 | 0.06 | 18.0 |
| `1M.csv` (`mmap`) | 1M | 48.5 | **141.85** | 342.1 | **202.1** | 48.5 | 0.06 | 144.0 |
| `1M.tsv` (`strict_tsv`) | 1M | 48.5 | 142.56 | 340.4 | 202.1 | 48.5 | 0.06 | 144.0 |
| `1M.jsonl` (`heap+ast`) | 1M | 98.1 | **2071.67** | 47.4 | **1037.6** | 0.0 | 45.81 | 144.0 |
| `1M.csv` (`fd/stdin`) | 1M | 48.5 | 157.47 | 308.1 | 202.0 | 48.5 | 0.06 | 144.0 |

### Suite 3: Core Analytical Hotspots (`100k` & `1M` Rows)

| Operation | 100k (ms) | 100k (rows/s) | 1M (ms) | 1M (rows/s) |
| :--- | ---: | ---: | ---: | ---: |
| `expr_eval(score*1.5+id)` | 9.25 | 10,811,581 | 92.92 | 10,762,356 |
| `freq_sheet(group)` | 17.70 | 5,648,771 | 240.51 | 4,157,838 |
| `agg(sum+mean+med+stdev)` | 18.02 | 5,549,180 | 254.47 | 3,929,781 |
| `select_regex(col)` | 23.47 | 4,260,002 | 313.97 | 3,185,048 |
| `sort_col(float)` | 50.90 | 1,964,540 | 734.89 | 1,360,744 |
| `sort_col(str)` | 192.84 | 518,575 | **3014.64** | 331,714 |
| `describe_sheet` | 262.40 | 381,101 | **4464.16** | 224,006 |

---

## `v1.1.0` Results (after streaming JSONL, single-pass describe, CSV reserve)

**Environment:** `Linux 7.3.5-arch1-1.1 x86_64`, `tam-grid 1.1.0`.

### Suite 2: Large-File Load & Peak RSS

| Dataset | Scale | File (MiB) | Load (ms) | Peak RSS (MiB) | Notes |
| :--- | :--- | ---: | ---: | ---: | :--- |
| `1M.csv` (`mmap`) | 1M | 48.5 | **115.09** | **194.9** | was 141.85 ms / 202.1 MiB |
| `1M.jsonl` (`mmap+stream`) | 1M | 98.1 | **1478.53** | **290.7** | was 2071.67 ms / 1037.6 MiB |

### Suite 3: Core Analytical Hotspots

| Operation | 1M before (ms) | 1M after (ms) |
| :--- | ---: | ---: |
| `describe_sheet` | **4464.16** | **2206.74** |

### Target status

| Item | Target | Result |
| :--- | :--- | :--- |
| `1M.jsonl` peak RSS | ≤300 MiB | **290.7 MiB** (met) |
| `1M.jsonl` load time | ≤500 ms | **1478 ms** (improved; still above target) |
| `describe_sheet` 1M×6 | &lt;1 s | **2207 ms** (improved ~2×; still above target) |
| CSV pre-sizing / `madvise` | fewer reallocs | **115 ms** / **194.9 MiB** (improved) |

Remaining load-time and describe headroom stay on the roadmap for **1.2.0** together with string sort key caching and a compact `td_val_t`.

---

## `v1.2.0` Results (sort keys, 16-byte `td_val_t`, JSONL object path, distinct set)

**Environment:** `Linux 7.3.5-arch1-1.1 x86_64`, `tam-grid 1.2.0`.

### Suite 1: Startup Latency

| Case | Mode | Median (ms) | Notes |
| :--- | :--- | ---: | :--- |
| `pty-first-frame --demo` | warm | **0.77** | was 0.81 |
| `pty-first-frame --demo` | cold | **2.28** | was 2.38 |

### Suite 2: Large-File Load & Peak RSS

| Dataset | Scale | Load (ms) | Peak RSS (MiB) | Cells (MiB) | Notes |
| :--- | :--- | ---: | ---: | ---: | :--- |
| `1M.csv` (`mmap`) | 1M | **125.71** | **149.3** | **91.6** | was 115 ms / 194.9 MiB / 144 MiB cells |
| `1M.jsonl` (`mmap+stream`) | 1M | **844.59** | **199.2** | **91.6** | was 1478 ms / 290.7 MiB |

### Suite 3: Core Analytical Hotspots

| Operation | 1M before 1.2.0 (ms) | 1M after (ms) |
| :--- | ---: | ---: |
| `sort_col(str)` | **3014.64** | **2056.90** |
| `describe_sheet` | **2206.74** | **1762.72** |

### Target status

| Item | Target | Result |
| :--- | :--- | :--- |
| `sizeof(td_val_t)` | 16 | **16** (met) |
| `1M.jsonl` peak RSS | ≤300 MiB | **199.2 MiB** (met) |
| `1M.jsonl` load time | ≤500 ms | **845 ms** (improved; still above target) |
| `describe_sheet` 1M×6 | &lt;1 s | **1763 ms** (improved; still above target) |
| `sort_col(str)` 1M | faster than ~3 s | **2057 ms** (~32% faster) |
| Cold PTY first-frame | toward warm 0–2 ms | **2.28 ms** median |

Residual absolute timing targets (JSONL ≤500 ms, describe &lt;1 s) remain open beyond P7.

---

## Identified Hotspots & Optimization Roadmap

1. **JSONL Streaming Loader (`v1.1.0` — landed):** mmap + per-line scratch arena + column-name index. Peak RSS met; further load-time work remains.
2. **`describe_sheet` Single-Pass (`v1.1.0` — landed):** one pass per column for count/nulls/errors/distinct/min/max/sum/mean/median/stdev. Faster than ten passes; distinct+median on wide string columns still dominate.
3. **CSV Row Pre-Sizing & `madvise` (`v1.1.0` — landed):** `madvise(MADV_SEQUENTIAL)` on mmap and `td_sheet_reserve_rows` from a newline estimate.
4. **String Sort, Compact Cells, JSONL Object Path (`v1.2.0` — landed):** cached sort keys, 16-byte `td_val_t`, object-line JSONL without AST, count-only distinct, single TTY buffer alloc. Absolute ≤500 ms / &lt;1 s targets still open.
