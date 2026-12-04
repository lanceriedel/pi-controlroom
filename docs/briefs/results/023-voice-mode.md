# 023 — voice-mode · result

Status: DONE · 2026-12-04 · host: local (macOS) · pi 1.7.0 installed (`ls ~/.pi/pkg` → `pi-1.7.0`; extension API names pinned to its `docs/extensions.md`)

## What shipped
| # | deliverable | where |
|---|---|---|
| 1 | **`bin/controlroom-speak`** — Darwin-only neural TTS via the Shopify proxy (`tts-1-hd`), never `say`. `-v <voice>`, args or stdin, `--no-play` (prints one mp3 path per chunk), `--debug` (one stderr line per chunk: `cache miss → fetched N B in s s` / `cache hit`), `--cache-dir`, pure `--chunks` (chunk lengths, no network), `--key` (16-hex cache key), `--voices`. Exit 3 + one-line reason when not Darwin / no afplay / no key; 4 when the proxy returns no audio (JSON error body detected, temp file removed); 2 on usage. Chunker = sentence-boundary chunks ≤ 1,500 chars, over-long sentence hard-split at the last space. `CONTROLROOM_SPEAK_TEST=1` = no platform/key check, no network (a miss writes the chunk text to the cache path). Installed: `~/.local/bin/controlroom-speak → repo/bin/controlroom-speak`. `~/bin/speak` left untouched (it is the 24-line original, works as before). | `bin/controlroom-speak` (103 lines) |
| 2 | **`controlroom voice on\|off\|status\|test [--voice <name>]`** — `(023)` block in `bin/controlroom` (`voice_flag` / `voice_set` / `voice_bin` / `voice_platform` / `voice_cmd`, case arm `voice)`). `on`/`off` rewrite only the `voice:` line of this room's `docs/status/flags` (created if missing; other lines kept); `--voice` validated against `controlroom-speak --voices` and written to `~/.config/controlroom/voice`; `status` → `voice: off · voice: onyx · key: present · cache: 22 files, 13.9 MB · platform: ok` (key never printed); `on`/`test` refuse with exit 3 off macOS, `status` still prints. `status-page`'s flags parser now skips `key: value` lines so `voice: on` is not read as a page flag (tested with `voice: on` + `--no-landed --agents` in one file). | `bin/controlroom` |
| 3 | **Controller behaviour** — see "Which path and why". `voice on` → `cr5 voice-prompt on` → `prompt_controller("voice-on", VOICE_RULES, cap=False)` = the tick's own path (`herdr agent prompt <logs/.controller pane>`), logged `voice-on fired → prompted controller (…)`; `voice off` sends `VOICE_OFF` ("stop speaking"). Extension: `session_compact` handler → when the flag is on, `pi.sendMessage({customType:"controlroom-voice", …}, {deliverAs:"nextTurn"})` queues a one-line reminder that rides with the next prompt (the tick's post-compaction wake) and logs `voice-reminder — post-compaction`. Type-checked against pi 1.7.0's `types.d.ts` (tsc, 0 errors). | `bin/controlroom`, `extensions/controlroom.ts` |
| 4 | **Round wakes** — `rules()` = `RULES` + `VOICE_TAIL` (" Then speak the one-line summary with controlroom-speak (plain sentences, no paths or IDs).") while `voice_on()`; used for `wake`/`dream`/`watch-path --prompt` and the `[play]` collapse prompt; the tick-fallback `post-compaction` row text gets the same tail. Reconciliation logic untouched (only text appended). | `bin/controlroom` |
| 5 | **Human phrases** — "voice on", "voice off", "back to keyboard", "read it to me" (speak the last reply once, flag unchanged), "switch to <voice>" → `controlroom voice on --voice <name>`; voices listed as **verified against the proxy**: `alloy echo fable onyx nova shimmer ash sage coral` (the proxy's enum error for an invalid voice lists exactly these nine — the brief's six plus ash, sage, coral). | `prompts/controller.md`, `skills/controlroom/SKILL.md` |
| 6 | **Docs** — SKILL.md section **"Voice mode (macOS)"** (install, speak flags, phrases, what `voice on` does, the five spoken-text rules) + command-table row; `controlroom --help` header line; README: install line + optional `~/bin/speak` symlink note, "Voice mode (macOS, 023)" paragraph under Durability, CLI-table row, layout row. | `skills/controlroom/SKILL.md`, `README.md`, `bin/controlroom` header |
| 7 | **Tests** `tests/voice.sh` — 33 checks, `mktemp` scratch repo with its own `$HOME`, stub `herdr` (records prompts, answers `agent list` with one controller pane), stub `uname`, no network, no audio. | `tests/voice.sh` |
| 8 | this file + decision `D034` in memory | `docs/briefs/results/023-voice-mode.md`, `docs/briefs/memory/DECISIONS.md` |

## Which behaviour path (3) and why
**Chosen: prompt-the-controller + reminders. Not chosen: reply post-processing in the extension.**

pi 1.7.0 *does* expose what the brief asked me to check: `turn_end` gives `event.message` (the assistant message with its text content — the extension already reads it for the `/compact` detection), `agent_end` gives `event.messages`, and `agent_before_settle`/`agent_settled` are after-the-run hooks (`docs/extensions.md` "agent_start / agent_end / agent_before_settle / agent_settled", "turn_start / turn_end"). So the extension *could* run `controlroom-speak` on the final assistant text. I deliberately did not, because the spoken text is **not the reply**: the rules want a ≤ 120-word plain-sentence rewrite with no markdown, paths or IDs and numbers in words — only the model can write that, and speaking the raw printed reply (tables, backticks, `docs/briefs/results/023-…`) is exactly what Lance called "sounds like a computer". A regex strip would be lossy and still long. Asking the model to emit a marked spoken block for the extension to extract would work but adds a protocol the model can forget; the prompt path has the same failure mode with one fewer moving part, and the reminders (every round wake + post-compaction) are what make it survive. So:
- **`voice on` prompts the controller** through the tick's own `prompt_controller()` (same `herdr agent prompt <pane>` path, `cap=False`, `voice-on fired → prompted controller` in `agents.log`). Mid-turn the prompt is queued by pi and answered after the running tool (L022), which is fine: the controller runs `controlroom voice on` as a tool call and then gets the rules.
- **Survives compaction two ways**: the tick appends `VOICE_TAIL` to the fallback `post-compaction` row, and the extension's `session_compact` handler queues `[controlroom · voice] Voice mode is still ON …` with `deliverAs: "nextTurn"` (queued for the next user prompt, never starts a turn by itself — so it rides along with the post-compaction wake rather than costing an extra turn).
- **Round wakes** carry the tail while the flag is on, so the periodic summaries are spoken without the controller having to remember.
- `voice off` prompts "stop speaking" and the tail disappears from the next wake.

## Test output (`bash tests/voice.sh`, live CLI, 2026-12-04 13:05)
```
# 1 chunking
PASS  4,000-char text → ≥ 3 chunks
PASS  every chunk ≤ 1,500 chars
PASS  chunk lengths sum ≈ text (spaces at splits dropped)
PASS  each chunk ends with . ! or ?
PASS  1,600-char sentence → hard-split into 2 chunks ≤ 1,500
# 2 cache key
PASS  key is 16 hex chars
PASS  same voice+text → same key
PASS  different voice → different key
# 3 --no-play path (test mode: no network)
PASS  --no-play prints an mp3 path under the cache dir
PASS  first run is a cache miss
PASS  second run is a cache hit, same path
PASS  unknown voice → exit 2
PASS  empty input → exit 2
PASS  key never printed
# 4 controlroom voice (scratch repo /tmp/voice-test.I1R3wf/repo)
PASS  status before: voice off, key present, platform ok
PASS  status never prints the key
PASS  voice on exits 0
PASS  voice on writes voice: on to docs/status/flags
PASS  --voice nova written to ~/.config/controlroom/voice
PASS  voice on prompts the controller pane with the spoken-text rules
PASS  voice on logged to logs/agents.log
PASS  status round-trips: voice on · voice nova
PASS  voice off → flag off, other flags lines preserved
PASS  voice off prompts the controller to stop speaking
PASS  unknown subcommand → exit 2
PASS  unknown --voice refused with the list
# 5 non-mac (uname stubbed to Linux)
PASS  voice status prints platform: not macOS (Linux)
PASS  voice on refuses with exit 3 and the reason
PASS  voice test refuses with exit 3
PASS  controlroom-speak (no test mode) exits 3 on Linux
PASS  controlroom-speak (no test mode) exits 3 without a key
# 6 tick wake text carries the voice tail only while on
PASS  fired wake prompt ends with 'speak the one-line summary with controlroom-speak'
PASS  with voice off the wake prompt has no voice tail

voice.sh: 33 passed, 0 failed
```
Real chunk lengths for the 4,400-char generated text: `1447 1427 1124` (all ≤ 1,500, each ending on `. ! ?`); the 1,600-char single sentence → `1499 99`.

## Verified live (L028 — log lines from the mechanism)
`logs/agents.log`:
```
[12-04 13:05] voice test — ok (voice onyx, cache miss, 1 chunk)
[12-04 13:05] voice test — ok (voice onyx, cache hit, 1 chunk)
```
stderr of the two runs (`--debug`): `speak: chunk 1/1 bffb1c18e1787c0c cache miss → fetched 70656 B in 4 s (71 chars, voice onyx)` then `speak: chunk 1/1 bffb1c18e1787c0c cache hit (70656 B, voice onyx)`. The sentence was played through the speaker (afplay). `controlroom voice status` on this room: `voice: off · voice: onyx · key: present · cache: 22 files, 13.9 MB · platform: ok`.

L032 save protocol followed: edited `logs/scratch/controlroom.wip`, `bash -n`, `controlroom tick --once --dry-run` (`tick: nothing to do`), the full test suite against the WIP, a `status-page` flagged-variant run (L045) with `voice: on` in `flags`, then atomic `mv` into `bin/controlroom`; suite re-run against the live symlinked CLI (33/33). Proxy voice list verified by posting an invalid voice (the error enumerates the accepted ones; key not shown anywhere).

Not exercised live: `voice on` in *this* room (it would prompt wC:p1 — Lance's controller — and start it speaking; L037 says don't touch a room's UI uninvited) and the extension's `session_compact` reminder (needs a real compaction in a voice-on controller). Both are covered by tests/type-check: the prompt path by the stub-herdr round-trip (the same `prompt_controller()` the tick uses), the extension by `tsc` against pi 1.7.0's `types.d.ts`. gs-controller will switch on when told; its first `voice-reminder — post-compaction` line in its `agents.log` is the live proof.

## Design notes
- Flag file: `docs/status/flags` is also the `status-page` default-flags file (whitespace-tokenised). Rather than a second file, `key: value` lines are now ignored by that parser — one per-room settings file, as the brief asked.
- Voice name is global (`~/.config/controlroom/voice`) per the brief; `--voice` works on every subcommand (`status --voice nova` just sets it).
- `voice on|off` prompts outside the 6/h cap (`cap=False`), like flush rows — the human asked for it, it should not wait behind a backlog. If no controller pane is known (`logs/.controller` missing or stale) it says so and points at SKILL.md instead of failing — the flag is still set.
- The spoken-form rules live once in `bin/controlroom` (`VOICE_RULES`, what the controller is told) and are mirrored in SKILL.md + `prompts/controller.md` so a fresh controller knows the phrases before voice is ever turned on.
- `controlroom-speak` never prints the key; a JSON error body from the proxy is shown truncated to 200 chars (the proxy's error messages do not echo the bearer).

## Deviations
- **Debug flag is `--debug`, not `-v`.** The brief says "cache-miss then cache-hit path visible with `-v` debug line to stderr", but `-v <voice>` is also specified as the voice flag; I kept `-v` for the voice (compatible with `~/bin/speak`) and added `--debug` for the stderr line. `voice test` passes `--debug`.
- **Nine voices, not six.** The proxy accepts `alloy echo fable onyx nova shimmer ash sage coral`; the brief said to verify rather than guess, so the docs list all nine.
- **Post-compaction reminder lives in both the tick and the extension.** The brief says "the extension additionally injects a one-line reminder into the post-compaction prompt"; the post-compaction prompt is actually the tick's `POST_TEXT` row (the extension never sends one), so the tick appends `VOICE_TAIL` to that row and the extension queues its own one-line reminder with `nextTurn` (no extra turn). Either path alone keeps voice alive across compaction.
- **`voice on` not run in this room; extension reminder not seen live** (see "Verified live") — covered by the stub-herdr round-trip test and `tsc` type-check instead.
- `tests/voice.sh` takes an optional path to a WIP `bin/controlroom` so the suite can run before the atomic save (L032); `controlroom-speak` under test is always the repo's.
- `voice status` cache size is in MB with one decimal (`13.9 MB`) — the brief's `M MB` read literally.
- **Process slip (S001):** my partial save of this file carried the `DONE 023` sentinel while Status said IN PROGRESS, which can trigger a land; the controller steered (S001, ACKed) — the partial save must never carry the sentinel, only the final one with Status: DONE. Recorded as a lesson.

DONE 023
