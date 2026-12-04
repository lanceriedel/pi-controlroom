# Briefs

Files are the protocol. The controller writes a brief here (`NNN-slug.md`, zero-padded, chronological),
launches a worker with `controlroom launch <name> docs/briefs/NNN-slug.md "worker: <name>"`,
and the worker writes its result to `docs/briefs/results/NNN-slug.md`. The live board is `STATUS.md`.

Each brief contains: objective · inputs (with paths) · constraints (time-boxed compute) · deliverable · where to write results.

Newest first; the last 8 are shown, older briefs are folded below.

| Brief | Stream | Needs external resources? |
|---|---|---|
| [023-voice-mode](023-voice-mode.md) | Voice mode (macOS): `controlroom voice on/off/status/test`, packaged `controlroom-speak` (proxy TTS), spoken replies + round summaries | Shopify proxy TTS; afplay |
| [022-portfolio-doc](022-portfolio-doc.md) | Exec-level portfolio of all ten control-room projects: table + per-project what/why/status/demos/results/learnings/next | reads nine local repos |
| [021-talk-edit](021-talk-edit.md) | Presentation editor pass: one idea per slide, takeaway lines, rewrite lancedocs/verification/Torrent/costs/future slides, rebuild | npx marp-cli |
| [020-talk-deck](020-talk-deck.md) | Lance's ~25-min talk for ~50 engineers: 18 Marp slides + speaker notes, real captures, sources per number | npx marp-cli |
| [019-judge](019-judge.md) | LLM completion gate at land: grade result vs brief with quoted evidence; `must:` requirements block; after 018 | pi -p (cheap model) |
| [018-acceptance-checks](018-acceptance-checks.md) | `## Acceptance` blocks + `writes:` scope + mandatory Deviations + re-anchor prompt + steer ACKs; `check`, `land` enforces | no |
| [015-status-page](015-status-page.md) | `controlroom status-page [--publish]`: project page from STATUS/health with brief links → GitHub Pages + publishers.sh; auto after launch/land | gh API (Pages) |
| [014-prompt-uptake](014-prompt-uptake.md) | Tick detects error-aborted controller turns after a prompt and re-prompts; defer prompts right after machine wake | no |
| [013-tobi-comparison](013-tobi-comparison.md) | Lance-facing doc: pi-controlroom 0.2.0 vs Tobi's harness — features, pros/cons, proven vs on paper | no |
| [012-close-the-loop](012-close-the-loop.md) | Fix 011 blockers/should-fix, 009 bugs (stuck? cache-warm, flush<75, init collision), heartbeat gate, Boot round-wake; re-grade S3/S6 | no |
| [011-code-review](011-code-review.md) | Pre-commit review of the 0.2.0 diff (seams, tick safety, prompt path, memory CLI, extension, docs drift) | no |
| [010-tobi-scorecard](010-tobi-scorecard.md) | Feature-by-feature grade vs Tobi's ULTIMATE reference + durability verdict | no |
| [009-durability-tests](009-durability-tests.md) | Scenario tests S1–S10: fresh boot, tick restart, real stuck worker, pause/drain, mid-turn queue, compaction loop, 2nd room, dream, rate cap | no — local Herdr |
| [008-compaction-extension](008-compaction-extension.md) | `extensions/controlroom.ts` flush-at-75% + shell fallback | no |
| [007-dream-propose](007-dream-propose.md) | `prompts/dream.md`, `dream --check`, `promote/reject` | no |

<details><summary>6 older briefs</summary>

| Brief | Stream | Needs external resources? |
|---|---|---|
| [006-wake-automations](006-wake-automations.md) | `wake`, `watch-path`, `cancel`; controller self-prompting w/ rate cap | no |
| [005-tick-stuck-pause](005-tick-stuck-pause.md) | `controlroom tick` reconciler (launchd) · AUTOMATIONS.md watch rows · `health` with `stuck?` · `pause/play` | no — local launchd |
| [004-boot-and-memory](004-boot-and-memory.md) | Controller Boot section · `memory/DECISIONS,LESSONS` · `decide/lesson/supersede/memory/land` · strip MEMORY line | no |
| [003-durable-design](003-durable-design.md) | Design doc: durable control room (memory · tick/automations · dream · pause · landed) → `docs/design/durable-controlroom.md` | no |
| [002-pulse-notify](002-pulse-notify.md) | macOS notification when a Mana pulse/daily radar has "Needs you" items (launchd poller) | no — local only |
| [001-mana-install](001-mana-install.md) | Install Shopify Mana into Obsidian vault `~/Documents/mana` | yes — `dev` toolchain, Shopify GitHub, network |

</details>
