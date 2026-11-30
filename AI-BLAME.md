# AI blame

This file says how tam-grid records which AI did what: which harness and
model did each piece of work, what it was asked, and which commits came
of it. The repository follows the
[Tamlinux AI blame standard](https://github.com/greenermoose/tamlinux/blob/main/work/ai-blame-standard.md).

Work is handed from session to session in `work/`, as `work/README-work`
describes:

- `work/WHATNOW` says what was just done and what comes next, in detail.
  A new session reads it first.
- Each work session has one plain-text record, `work/W<number>-<name>`.
  It names the AI harness and model with the version checked at the
  time, quotes the prompts that steered the work, lists its commits, and
  says what failed.
- Commits made with AI help carry `Co-authored-by:`, `AI-Tool:` and
  `AI-Model:` trailers, so `git log` and `git blame` show which AI wrote
  each line.
- Transcripts are kept privately by the author.

## Before 2026-11-17

Until 2026-11-17 this repository kept its session records in `docs/ai/`.
They are now in `work/history/`, unchanged apart from links rewritten to
their new paths. The record of that period follows as it was.

Fred Horch directs this project. AI assistants have contributed planning,
implementation, review, and documentation. Attribution below distinguishes
verified transcripts from information available only in commit trailers.
An author name in Git alone is not evidence of human-only implementation.

### How to read this record

The [Tamlinux AI blame standard](https://github.com/greenermoose/tamlinux/blob/main/work/ai-blame-standard.md)
explains the record format. Guiding prompts, decisions, verification, and
evidence limitations are indexed in [work/history/README.md](work/history/README.md).
Transcripts are retained privately; public records omit their identifiers.

### Toolchain

| Tool | Version evidence | Model evidence | Scope |
| --- | --- | --- | --- |
| Antigravity (`agy`) | `1.5.3` in the 2026-11-08 commit trailers; later session CLI version unverified | `gemini-3.8-flash-high` and `gemini-4-argon-high` in initial commit trailers; later session model selections described in the records | Initial project, roadmap, workplans, naming, and milestone documentation |
| OpenCode (`opencode`) | `2.2.5` in commit `25b24c9` | `big-pickle` in that commit's trailers; transcript not found | Phase 0 implementation |
| Codex (`codex`) | `0.167.2`, checked by the runtime detector on 2026-11-12 | `gpt-6.1-sol`, detected from the current runtime | Publication preparation, documentation, licensing, demo capture, and verification |

Historical versions are attributed to their evidence, not presented as fresh
runtime checks. No model or tool version is assigned to an undocumented
session by assuming it matches a different session.

### Milestones

| Work | Commits / record | Authorship boundary |
| --- | --- | --- |
| Initial project, roadmap, Phase 0 workplan | `d6b593b`, `2b03cc4`, `d3c755a`; [foundation record](work/history/2026-11-08-foundation.md) | AI-assisted planning with Antigravity; prompts verified from retained transcripts |
| Phase 0 code and tests | `25b24c9`; [foundation record](work/history/2026-11-08-foundation.md) | OpenCode contribution recorded in commit trailers; implementation prompt and transcript not found |
| Rename to tam-data and document version milestones | `fcd4846`, `79d1d76`; [naming and roadmap record](work/history/2026-11-12-naming-and-roadmap.md) | Antigravity-assisted changes; retained prompts and model selections verified, CLI versions unverified |
| GPL licensing, publication preparation, and initial GitHub publication | [preparation record](work/history/2026-11-12-publication-preparation.md) | Codex-assisted documentation, verification, and repository publication on Fred's explicit request; existing application source unchanged |
| Rename to tam-grid | [rename record](work/W6-tam-grid) | Codex-assisted implementation and verification under Fred's direction |
| 1.1.0 performance (streaming JSONL, single-pass describe, CSV reserve) | [performance record](work/W7-performance-1.1.0) | Cursor-assisted implementation and verification under Fred's direction |
| 1.2.0 performance (sort keys, 16-byte `td_val_t`, JSONL object path, distinct set, `~/.local` install) | [performance record](work/W8-performance-1.2.0) | Cursor-assisted implementation and verification under Fred's direction |

### Publication preparation, 2026-11-15

Codex CLI 0.169.0 with `gpt-6.1-sol` removed local reference paths from
unpublished documentation and prepared publication. Existing implementation
authorship is unchanged. See the [session record](work/history/2026-11-15-publication.md).
