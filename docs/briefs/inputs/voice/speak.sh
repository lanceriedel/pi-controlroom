#!/usr/bin/env bash
# speak [-v voice] "text" | speak < file — neural TTS via the Shopify proxy (same as the demo videos), played with afplay.
set -euo pipefail
VOICE="${SPEAK_VOICE:-$(cat ~/.config/controlroom/voice 2>/dev/null || echo onyx)}"
while [ $# -gt 0 ]; do case "$1" in -v) VOICE="$2"; shift 2;; *) break;; esac; done
TEXT="${*:-$(cat)}"
KEY="${TTS_API_KEY:-${PI_PROXY_API_KEY:-}}"; [ -n "$KEY" ] || { echo "no PI_PROXY_API_KEY" >&2; exit 2; }
# split into ≤ 1,500-char chunks on sentence ends so long updates stream
python3 - "$TEXT" <<'PY' > /tmp/speak.chunks
import re,sys
t=re.sub(r'\s+',' ',sys.argv[1]).strip(); out=[]; cur=''
for s in re.split(r'(?<=[.!?])\s+', t):
    if len(cur)+len(s) > 1500 and cur: out.append(cur); cur=''
    cur=(cur+' '+s).strip()
if cur: out.append(cur)
print('\x1e'.join(out))
PY
IFS=$'\x1e' read -r -d '' -a CHUNKS < <(cat /tmp/speak.chunks; printf '\0') || true
i=0; for c in "${CHUNKS[@]}"; do
  h=$(printf '%s|%s' "$VOICE" "$c" | shasum | cut -c1-16); f=~/.cache/speak/$h.mp3
  [ -s "$f" ] || curl -s -m 90 -X POST https://proxy.shopify.ai/v1/audio/speech -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
     -d "$(python3 -c 'import json,sys; print(json.dumps({"model":"tts-1-hd","voice":sys.argv[1],"input":sys.argv[2]}))' "$VOICE" "$c")" -o "$f" || true
  [ -s "$f" ] && afplay "$f"
done
