# 023 — voice-mode: `controlroom voice on|off|status|test` + `controlroom-speak` (macOS), spoken replies and spoken round summaries

host: local (macOS; the feature is Darwin-only by design) · requested by gs-controller (graph-search), approved by Lance · issued 2026-12-04

## Objective
Make the graph-search room's voice mode a packaged controlroom feature so every controller can do it the same way: a shipped TTS script, a per-room on/off flag, a global voice name, spoken-text rules the controller follows while the flag is on, and spoken one-line round summaries. Neural voices via the Shopify proxy only — **never macOS `say`** (Lance: it sounds like a computer).

## Memory that applies (verbatim; `controlroom memory` is the source)
- L032 the CLI is a symlink into this repo → every save is live in every room within 60 s: edit a WIP copy, `bash -n`, `controlroom tick --once --dry-run`, then atomic save. L045 test the exact invocation AND one flagged variant.
- L028 mechanism claims need a log line from that mechanism, not a pane glance. L011 destructive tests in a `mktemp -d` scratch repo. L019 an LLM cannot run slash commands. D031 briefs are contracts (this one has an Acceptance block — keep it green).
- L001 no `timeout` binary — `perl -e 'alarm N; exec @ARGV' -- cmd`. Secrets never printed (`PI_PROXY_API_KEY` is in the controller env; `voice status` says "key: present/absent", nothing more).

## Inputs
- `docs/briefs/inputs/voice/speak.sh` — the working 24-line script from `~/bin/speak` (proxy `https://proxy.shopify.ai/v1/audio/speech`, model `tts-1-hd`, cache `~/.cache/speak/<sha>.mp3` keyed by voice+text, ≤ 1,500-char sentence-boundary chunks, `afplay`; voice from `$SPEAK_VOICE` → `~/.config/controlroom/voice` → `onyx`).
- `docs/briefs/inputs/voice/voice-mode-prompt.md` — the spoken-text rules handed to a controller (plain sentences, no markdown/bullets/paths/URLs/IDs, numbers in words where natural, ≤ ~120 words unless a full report is asked, lead with state then what is needed from the human, end status updates with the next check-in time, "first / second / third" for long reports).
- `bin/controlroom` (flags live in `docs/status/flags` per room — see `status-page` for the parser; opt-out D-lines pattern), `extensions/controlroom.ts` (~100 lines: ctx watcher, flush/compaction prompts — read it to decide question 3), `prompts/controller.md`, `skills/controlroom/SKILL.md`, `README.md`.

## Deliverables
1. **`bin/controlroom-speak`** — `speak.sh` with: `-v <voice>`, stdin or args, `--no-play` (write mp3 path only, for tests), `--cache-dir`, exit 3 with a one-line reason when not Darwin or no `afplay` or no key. Chunking and cache key in small pure functions so they are testable (`CONTROLROOM_SPEAK_TEST=1 controlroom-speak --chunks < file` prints chunk lengths; no network). Install note: symlink next to `controlroom`; keep `~/bin/speak` working (if it exists and is not ours, leave it; README says `ln -s … ~/bin/speak` is optional).
2. **`controlroom voice on|off|status|test [--voice <name>]`** (CLI block with `(023)` markers): `on/off` writes `voice: on|off` to this room's `docs/status/flags` (create if missing, preserve other lines); `--voice` writes `~/.config/controlroom/voice`; `status` prints `voice: on|off · voice: onyx · key: present|absent · cache: N files, M MB · platform: ok|not macOS|no afplay`; `test` speaks one sentence (cache-miss then cache-hit path visible with `-v` debug line to stderr). On non-Darwin: `voice on` refuses with the reason; `status` still prints.
3. **Controller behaviour — pick the robust path and say which.** Read the extension first. Preferred: at `voice on`, the CLI prompts the room's controller (via the same prompt path the tick uses: `herdr agent prompt <controller pane>`) with the spoken-text rules + "while `controlroom voice status` says on, after each reply run `controlroom-speak` with the short spoken form"; at `voice off` it prompts "voice is off — stop speaking". The extension additionally injects a one-line reminder into the post-compaction prompt when the flag is on (so the behaviour survives compaction). Only attempt reply post-processing in the extension if pi's extension API exposes the assistant's final text and a hook after the turn — check the installed pi docs (`~/.pi/pkg/pi-*/docs/extensions.md`), pin the version you read (L015/L017 line).
4. **Round wakes**: in the tick's wake prompt text, when the flag is on, append "then speak the one-line summary with controlroom-speak". Automation rows themselves unchanged.
5. **Human phrases** in `prompts/controller.md` + SKILL.md: "voice on", "voice off", "back to keyboard", "read it to me" (speak the last reply once, flag unchanged), "switch to <voice>" (→ `controlroom voice on --voice <name>`); available proxy voices listed (alloy, echo, fable, onyx, nova, shimmer — verify against the proxy; don't guess).
6. **Docs**: SKILL.md section "Voice mode (macOS)" with the spoken-text rules; `controlroom --help` line; README one paragraph.
7. **Tests** (`tests/voice.sh`, run in a scratch repo, no network): chunking (a 4,000-char text → chunks ≤ 1,500 ending on sentence boundaries; one 1,600-char sentence → hard-split), cache key stable for same voice+text and different across voices, `voice status` with `uname` stubbed to Linux prints the non-mac message, `voice on` then `voice status` round-trips the flag, `--no-play` path.
8. `docs/briefs/results/023-voice-mode.md`: what shipped, which behaviour path (3) and why, test output, one verified `voice test` line from `logs/agents.log` (L028), `## Deviations`, `DONE 023`. Record one decision in memory (`controlroom decide … --from 'docs/briefs/results/023-voice-mode.md:"…"'`, ≤ 160 chars) — voice-mode design choice.

## Constraints
No new dependencies (bash 3.2, python3 stdlib, curl, afplay). Never print the key. Do not change the tick's reconciliation logic beyond appending text to the wake prompt. Time-box 3 h; ship 1 + 2 + 7 first (save), then 3–6. Don't touch other rooms (L037); gs-controller will switch on its own when told.

## Acceptance
```sh
test -x "$ROOT/bin/controlroom-speak"
cr_grep "$ROOT/bin/controlroom" "voice on|off|status|test"
cr_grep "$ROOT/skills/controlroom/SKILL.md" "Voice mode"
test -f "$ROOT/tests/voice.sh"
cr_grep "$RESULT" "chunk"
cr_has_section "$RESULT" "## Deviations"
cr_has_sentinel "$RESULT" 023
```
writes: bin/controlroom, bin/controlroom-speak, extensions/controlroom.ts, prompts/controller.md, skills/controlroom/SKILL.md, README.md, tests/**, docs/status/flags, docs/briefs/results/023*, docs/briefs/memory/**
