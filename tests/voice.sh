#!/bin/bash
# tests/voice.sh — (023) voice mode: controlroom-speak chunking/cache key/--no-play + `controlroom voice` flag round-trip. No network, no audio, no live files (L011: everything in a mktemp scratch repo with its own HOME).
#   bash tests/voice.sh [path/to/bin/controlroom]      exit 0 = all pass; prints PASS/FAIL per check
set -u
HERE=$(cd "$(dirname "$0")/.." && pwd); CR=${1:-$HERE/bin/controlroom}; case "$CR" in /*) ;; *) CR="$PWD/$CR";; esac; SPEAK=$HERE/bin/controlroom-speak   # arg = a WIP copy of bin/controlroom (L032); speak is always the repo's
pass=0; fail=0
ok(){ pass=$((pass+1)); echo "PASS  $1"; }
bad(){ fail=$((fail+1)); echo "FAIL  $1 — $2"; }
check(){ if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1" "$2"; fi; }

T=$(mktemp -d /tmp/voice-test.XXXXXX); export HOME="$T/home"; mkdir -p "$HOME" "$T/bin"; export CONTROLROOM_SPEAK_CACHE="$T/cache"; export CONTROLROOM_SPEAK_TEST=1
unset SPEAK_VOICE TTS_API_KEY; export PI_PROXY_API_KEY="test-key-never-printed"
REPO="$T/repo"; mkdir -p "$REPO/docs/briefs/memory" "$REPO/logs"; (cd "$REPO" && git init -q && git commit -q --allow-empty -m init)
# stub herdr: records prompts, answers `agent list` with one controller pane (so `voice on` exercises the real prompt path without touching a live room)
cat > "$T/bin/herdr" <<'SH'
#!/bin/sh
case "$1 $2" in
  "agent list") echo '{"result":{"agents":[{"name":"controller","pane_id":"wT:p1","workspace_id":"wT","agent_status":"idle"}]}}' ;;
  "agent prompt") printf '%s\n' "$3" >> "$HERDR_LOG"; printf '%s\n' "$4" >> "$HERDR_LOG" ;;
  *) echo '{"result":{}}' ;;
esac
SH
chmod +x "$T/bin/herdr"; export HERDR_LOG="$T/herdr.log"; echo wT:p1 > "$REPO/logs/.controller"
export PATH="$T/bin:$PATH"; export HERDR_ENV=1 HERDR_PANE_ID=wT:p1 HERDR_WORKSPACE_ID=wT

echo "# 1 chunking"
python3 -c '
import random; random.seed(7); ws=["alpha","beta","gamma","delta","epsilon","zeta","eta"]
s=" ".join(" ".join(random.choice(ws) for _ in range(random.randint(6,18))).capitalize()+random.choice(".!?") for _ in range(70))
s=s[:4000]; s=s[:max(s.rfind("."),s.rfind("!"),s.rfind("?"))+1]; open("'"$T"'/long.txt","w").write(s); open("'"$T"'/onesent.txt","w").write("word "*320)   # 4,000 chars of sentences · one 1,600-char sentence with no terminator
'
"$SPEAK" --chunks < "$T/long.txt" > "$T/lens.txt"
check "4,000-char text → ≥ 3 chunks" '[ "$(wc -l < "$T/lens.txt" | tr -d " ")" -ge 3 ]'
check "every chunk ≤ 1,500 chars" '! awk "\$1>1500{f=1} END{exit !f}" "$T/lens.txt"'
check "chunk lengths sum ≈ text (spaces at splits dropped)" '[ $(( $(awk "{s+=\$1} END{print s}" "$T/lens.txt") + $(wc -l < "$T/lens.txt") )) -ge $(wc -c < "$T/long.txt") ]'
# every chunk ends on a sentence boundary: reproduce the chunks via the test writer (--no-play writes the chunk text to the cache)
"$SPEAK" --no-play --cache-dir "$T/c1" < "$T/long.txt" > "$T/paths.txt"
ends=$(for f in $(cat "$T/paths.txt"); do tail -c 1 "$f"; done | tr -d '\n')
check "each chunk ends with . ! or ?" '[ -n "$ends" ] && [ -z "$(printf "%s" "$ends" | tr -d ".!?")" ]'
"$SPEAK" --chunks < "$T/onesent.txt" > "$T/lens2.txt"
check "1,600-char sentence → hard-split into 2 chunks ≤ 1,500" '[ "$(wc -l < "$T/lens2.txt" | tr -d " ")" -eq 2 ] && ! awk "\$1>1500{f=1} END{exit !f}" "$T/lens2.txt"'

echo "# 2 cache key"
k1=$("$SPEAK" --key -v onyx "Hello there. General Kenobi."); k2=$("$SPEAK" --key -v onyx "Hello there. General Kenobi."); k3=$("$SPEAK" --key -v nova "Hello there. General Kenobi.")
check "key is 16 hex chars" 'printf "%s" "$k1" | grep -qE "^[0-9a-f]{16}$"'
check "same voice+text → same key" '[ "$k1" = "$k2" ]'
check "different voice → different key" '[ "$k1" != "$k3" ]'

echo "# 3 --no-play path (test mode: no network)"
p1=$("$SPEAK" --no-play --debug -v onyx "One sentence." 2> "$T/dbg1.txt"); p2=$("$SPEAK" --no-play --debug -v onyx "One sentence." 2> "$T/dbg2.txt")
check "--no-play prints an mp3 path under the cache dir" 'case "$p1" in "$CONTROLROOM_SPEAK_CACHE"/*.mp3) [ -s "$p1" ];; *) false;; esac'
check "first run is a cache miss" 'grep -q "cache miss" "$T/dbg1.txt"'
check "second run is a cache hit, same path" 'grep -q "cache hit" "$T/dbg2.txt" && [ "$p1" = "$p2" ]'
check "unknown voice → exit 2" '"$SPEAK" --no-play -v robot "x"; [ $? -eq 2 ]'
check "empty input → exit 2" 'printf "" | "$SPEAK" --no-play; [ $? -eq 2 ]'
check "key never printed" '! grep -q "test-key-never-printed" "$T/dbg1.txt" "$T/dbg2.txt"'

echo "# 4 controlroom voice (scratch repo $REPO)"
cd "$REPO"
st=$("$CR" voice status); check "status before: voice off, key present, platform ok" 'printf "%s" "$st" | grep -q "^voice: off · voice: onyx · key: present · cache: .* files, .* MB · platform: ok$"'
check "status never prints the key" '! printf "%s" "$st" | grep -q "test-key-never-printed"'
"$CR" voice on --voice nova > "$T/on.txt" 2>&1; rc=$?
check "voice on exits 0" '[ $rc -eq 0 ]'
check "voice on writes voice: on to docs/status/flags" 'grep -qx "voice: on" docs/status/flags'
check "--voice nova written to ~/.config/controlroom/voice" '[ "$(cat "$HOME/.config/controlroom/voice")" = nova ]'
check "voice on prompts the controller pane with the spoken-text rules" 'grep -q "^wT:p1$" "$HERDR_LOG" && grep -q "controlroom · voice\] Voice mode is ON" "$HERDR_LOG" && grep -q "controlroom-speak" "$HERDR_LOG"'
check "voice on logged to logs/agents.log" 'grep -q "voice on — voice nova" logs/agents.log'
st=$("$CR" voice status); check "status round-trips: voice on · voice nova" 'printf "%s" "$st" | grep -q "^voice: on · voice: nova · key: present"'
printf -- '--no-landed --agents\n' >> docs/status/flags; "$CR" voice off >/dev/null 2>&1
check "voice off → flag off, other flags lines preserved" 'grep -qx "voice: off" docs/status/flags && grep -qx -- "--no-landed --agents" docs/status/flags && [ "$(grep -c "^voice:" docs/status/flags)" -eq 1 ]'
check "voice off prompts the controller to stop speaking" 'grep -q "Voice mode is OFF" "$HERDR_LOG"'
check "unknown subcommand → exit 2" '"$CR" voice dance; [ $? -eq 2 ]'
check "unknown --voice refused with the list" '"$CR" voice on --voice robot 2>&1 | grep -q "one of: alloy echo fable onyx nova shimmer ash sage coral"'

echo "# 5 non-mac (uname stubbed to Linux)"
printf '#!/bin/sh\necho Linux\n' > "$T/bin/uname"; chmod +x "$T/bin/uname"
check "voice status prints platform: not macOS (Linux)" '"$CR" voice status | grep -q "platform: not macOS (Linux)"'
check "voice on refuses with exit 3 and the reason" 'out=$("$CR" voice on 2>&1); [ $? -eq 3 ] && printf "%s" "$out" | grep -q "voice on refused: not macOS"'
check "voice test refuses with exit 3" '"$CR" voice test >/dev/null 2>&1; [ $? -eq 3 ]'
check "controlroom-speak (no test mode) exits 3 on Linux" 'CONTROLROOM_SPEAK_TEST=0 "$SPEAK" --no-play "hi" 2>&1 | grep -q "not macOS"; CONTROLROOM_SPEAK_TEST=0 "$SPEAK" --no-play "hi" >/dev/null 2>&1; [ $? -eq 3 ]'
rm -f "$T/bin/uname"
check "controlroom-speak (no test mode) exits 3 without a key" 'env -u PI_PROXY_API_KEY -u TTS_API_KEY CONTROLROOM_SPEAK_TEST=0 "$SPEAK" --no-play "hi" >/dev/null 2>&1; [ $? -eq 3 ]'

echo "# 6 tick wake text carries the voice tail only while on"
"$CR" wake 1m "round: test" --prompt >/dev/null 2>&1; "$CR" voice on >/dev/null 2>&1; : > "$HERDR_LOG"
python3 - <<'PY'
import re,os,datetime as dt   # make the wake due now
p="docs/briefs/AUTOMATIONS.md"; t=open(p).read(); past=(dt.datetime.now()-dt.timedelta(minutes=2)).strftime("%Y-%m-%d %H:%M")
t=re.sub(r"(\| A\d+ \| wake \| armed \| )[^|]+(\|)",lambda m:m.group(1)+past+" "+m.group(2),t); open(p,"w").write(t)
PY
perl -e 'alarm 60; exec @ARGV' -- "$CR" tick --once >/dev/null 2>&1
check "fired wake prompt ends with 'speak the one-line summary with controlroom-speak'" 'grep -q "speak the one-line summary with controlroom-speak" "$HERDR_LOG"'
"$CR" voice off >/dev/null 2>&1; : > "$HERDR_LOG"; "$CR" wake 1m "round: test 2" --prompt >/dev/null 2>&1
python3 - <<'PY'
import re,datetime as dt
p="docs/briefs/AUTOMATIONS.md"; t=open(p).read(); past=(dt.datetime.now()-dt.timedelta(minutes=2)).strftime("%Y-%m-%d %H:%M")
t=re.sub(r"(\| A\d+ \| wake \| armed \| )[^|]+(\|)",lambda m:m.group(1)+past+" "+m.group(2),t); open(p,"w").write(t)
PY
perl -e 'alarm 60; exec @ARGV' -- "$CR" tick --once >/dev/null 2>&1
check "with voice off the wake prompt has no voice tail" 'grep -q "round: test 2" "$HERDR_LOG" && ! grep -q "controlroom-speak" "$HERDR_LOG"'

echo; echo "voice.sh: $pass passed, $fail failed (scratch: $T)"
[ $fail -eq 0 ] && rm -rf "$T"
[ $fail -eq 0 ]
