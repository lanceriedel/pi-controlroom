# 023 — judge · docs/briefs/023-voice-mode.md vs docs/briefs/results/023-voice-mode.md

2026-12-04 13:12 · model `openai/gpt-6.1-sol` · `controlroom judge 023` · 46 s · 4 file read(s)

## Requirements
| requirement | source | verdict | evidence |
|---|---|---|---|
| Packaged neural voice mode | Objective: “Make the graph-search room's voice mode a packaged controlroom feature so every controller can do it the same way…” | PASS | “`bin/controlroom-speak` — Darwin-only neural TTS via the Shopify proxy (`tts-1-hd`), never `say`.” |
| Per-room flag and global voice | Objective: “a per-room on/off flag, a global voice name” | PASS | “Voice name is global (`~/.config/controlroom/voice`) per the brief” |
| WIP validation and atomic save | Memory that applies: “edit a WIP copy, `bash -n`, `controlroom tick --once --dry-run`, then atomic save.” | N-A | “then atomic `mv` into `bin/controlroom`”; save sequence cannot be verified from final files. |
| Exact and flagged invocation testing | Memory that applies: “L045 test the exact invocation AND one flagged variant.” | PASS | “a `status-page` flagged-variant run (L045) with `voice: on` in `flags`” |
| Mechanism evidence | Memory that applies: “L028 mechanism claims need a log line from that mechanism, not a pane glance.” | PASS | “[12-04 13:05] voice test — ok (voice onyx, cache hit, 1 chunk)” |
| Scratch destructive tests | Memory that applies: “L011 destructive tests in a `mktemp -d` scratch repo.” | N-A | “33 checks, `mktemp` scratch repo with its own `$HOME`”; execution isolation is a process constraint. |
| No LLM slash-command execution | Memory that applies: “L019 an LLM cannot run slash commands.” | PASS | `extensions/controlroom.ts`: “ctx.compact({ onError: (err) => void event("ext-error", `compact: ${err.message}`) });” |
| Acceptance kept green | Memory that applies: “D031 briefs are contracts (this one has an Acceptance block — keep it green).” | PASS | “DONE 023”; mechanical acceptance was independently checked by the CLI. |
| No timeout dependency | Memory that applies: “L001 no `timeout` binary — `perl -e 'alarm N; exec @ARGV' -- cmd`.” | N-A | none found; invocation history is unavailable. |
| Secret-safe status | Memory that applies: “Secrets never printed” | PASS | “PASS  status never prints the key” |
| Script arguments and output options | Deliverables: “`-v <voice>`, stdin or args, `--no-play` (write mp3 path only, for tests), `--cache-dir`” | PASS | “PASS  --no-play prints an mp3 path under the cache dir” |
| Platform, player and key failure gates | Deliverables: “exit 3 with a one-line reason when not Darwin or no `afplay` or no key.” | PARTIAL | `bin/controlroom-speak`: “[ "$PLAY" = 0 ] || command -v afplay >/dev/null 2>&1 || { echo "controlroom-speak: no afplay on PATH" >&2; exit 3; }” |
| Pure chunk and cache functions | Deliverables: “Chunking and cache key in small pure functions so they are testable” | PASS | `bin/controlroom-speak`: “speak_key(){   # speak_key <voice> <chunk> → 16 hex chars; stable for the same voice+text, different across voices” |
| No-network chunk mode | Deliverables: “`CONTROLROOM_SPEAK_TEST=1 controlroom-speak --chunks < file` prints chunk lengths; no network” | PASS | `bin/controlroom-speak`: “if [ "$MODE" = chunks ]; then speak_chunks | awk '{print length($0)}'; exit 0; fi” |
| Installation and existing speak preserved | Deliverables: “Install note: symlink next to `controlroom`; keep `~/bin/speak` working” | PASS | “Installed: `~/.local/bin/controlroom-speak → repo/bin/controlroom-speak`.” |
| CLI command block | Deliverables: “**`controlroom voice on|off|status|test [--voice <name>]`** (CLI block with `(023)` markers)” | PASS | “`(023)` block in `bin/controlroom`” |
| Flag creation and preservation | Deliverables: “`on/off` writes `voice: on|off` to this room's `docs/status/flags` (create if missing, preserve other lines)” | PASS | “PASS  voice off → flag off, other flags lines preserved” |
| Persist voice selection | Deliverables: “`--voice` writes `~/.config/controlroom/voice`” | PASS | “PASS  --voice nova written to ~/.config/controlroom/voice” |
| Status fields | Deliverables: “`status` prints `voice: on|off · voice: onyx · key: present|absent · cache: N files, M MB…” | PASS | “`voice: off · voice: onyx · key: present · cache: 22 files, 13.9 MB · platform: ok`” |
| Test sentence and cache diagnostics | Deliverables: “`test` speaks one sentence (cache-miss then cache-hit path visible with `-v` debug line to stderr).” | PARTIAL | “**Debug flag is `--debug`, not `-v`.**” |
| Non-Darwin CLI behavior | Deliverables: “On non-Darwin: `voice on` refuses with the reason; `status` still prints.” | PASS | “PASS  voice status prints platform: not macOS (Linux)” |
| Choose behavior path and explain | Deliverables: “**Controller behaviour — pick the robust path and say which.** Read the extension first.” | PASS | “**Chosen: prompt-the-controller + reminders. Not chosen: reply post-processing in the extension.**” |
| Extension-first exploration order | Deliverables: “Read the extension first.” | N-A | none found; reading order cannot be established from final files. |
| On/off controller prompt path | Deliverables: “the CLI prompts the room's controller (via the same prompt path the tick uses…” | PASS | “PASS  voice on prompts the controller pane with the spoken-text rules” |
| Compaction reminder | Deliverables: “The extension additionally injects a one-line reminder into the post-compaction prompt when the flag is on” | PARTIAL | “the tick appends `VOICE_TAIL` to that row and the extension queues its own one-line reminder with `nextTurn` (no extra turn).” |
| API inspection and version pin | Deliverables: “check the installed pi docs (`~/.pi/pkg/pi-*/docs/extensions.md`), pin the version you read” | PASS | “pi 1.7.0 installed (`ls ~/.pi/pkg` → `pi-1.7.0`; extension API names pinned to its `docs/extensions.md`)” |
| Voice-enabled round wake text | Deliverables: “when the flag is on, append "then speak the one-line summary with controlroom-speak".” | PASS | “PASS  fired wake prompt ends with 'speak the one-line summary with controlroom-speak'” |
| Automation rows unchanged | Deliverables: “Automation rows themselves unchanged.” | PARTIAL | “Reconciliation logic untouched (only text appended).” |
| Human phrases in both prompt documents | Deliverables: “**Human phrases** in `prompts/controller.md` + SKILL.md” | PASS | “"read it to me" (speak the last reply once, flag unchanged)” |
| Verify available proxy voices | Deliverables: “available proxy voices listed (alloy, echo, fable, onyx, nova, shimmer — verify against the proxy; don't guess).” | PASS | `bin/controlroom-speak`: “# the proxy's enum (2026-12-04: "Input should be 'nova', 'shimmer', 'echo', 'onyx', 'fable', 'alloy', 'ash', 'sage' or 'coral'")” |
| Skill rules, help and README docs | Deliverables: “SKILL.md section "Voice mode (macOS)" with the spoken-text rules; `controlroom --help` line; README one paragraph.” | PASS | “README: install line + optional `~/bin/speak` symlink note, "Voice mode (macOS, 023)" paragraph under Durability” |
| Required chunking tests | Deliverables: “chunking (a 4,000-char text → chunks ≤ 1,500 ending on sentence boundaries…” | PASS | “PASS  1,600-char sentence → hard-split into 2 chunks ≤ 1,500” |
| Cache stability and voice differentiation tests | Deliverables: “cache key stable for same voice+text and different across voices” | PASS | “PASS  different voice → different key” |
| Linux, flag round-trip and no-play tests | Deliverables: “`voice status` with `uname` stubbed to Linux prints the non-mac message…” | PASS | “PASS  status round-trips: voice on · voice nova” |
| Report, output, deviations and sentinel | Deliverables: “what shipped, which behaviour path (3) and why, test output… `## Deviations`, `DONE 023`.” | PASS | “voice.sh: 33 passed, 0 failed” |
| Verified voice-test log line | Deliverables: “one verified `voice test` line from `logs/agents.log` (L028)” | PASS | “[12-04 13:05] voice test — ok (voice onyx, cache miss, 1 chunk)” |
| Sourced design decision in memory | Deliverables: “Record one decision in memory (`controlroom decide … --from…” | PASS | `docs/briefs/memory/DECISIONS.md`: “← docs/briefs/results/023-voice-mode.md:"Not chosen: reply post-processing in the extension"” |
| No new dependencies | Constraints: “No new dependencies (bash 3.2, python3 stdlib, curl, afplay).” | PARTIAL | “`bin/controlroom-speak` (103 lines)”; inspected script uses standard system utilities, but all changed code was not inspected. |
| Reconciliation logic unchanged | Constraints: “Do not change the tick's reconciliation logic beyond appending text to the wake prompt.” | PARTIAL | “Reconciliation logic untouched (only text appended).”; no before/after comparison is available. |
| Time-box and staged shipping | Constraints: “Time-box 3 h; ship 1 + 2 + 7 first (save), then 3–6.” | N-A | none found; elapsed work and save ordering cannot be verified from final files. |
| Other rooms untouched | Constraints: “Don't touch other rooms (L037); gs-controller will switch on its own when told.” | N-A | “gs-controller will switch on when told”; room-interaction history is unavailable. |

## Undeclared deviations
- Missing-player gate: “exit 3 with a one-line reason when not Darwin or no `afplay` or no key.” `bin/controlroom-speak` instead permits missing `afplay` with `--no-play`: “[ "$PLAY" = 0 ] || command -v afplay >/dev/null 2>&1”.

## Unsupported claims
- none

## Verdict
ACCEPT WITH NOTES
The feature, documentation, tests, design explanation and sourced decision are delivered; live compaction limitations and debug changes are declared.
For ACCEPT, enforce the specified missing-afplay gate even with `--no-play`, or explicitly declare and justify that exception.

## Cost
26,007 in · 2,747 out (cache r 7,959 / w 18,042) · $0.0734 · openai/gpt-6.1-sol · 46 s
