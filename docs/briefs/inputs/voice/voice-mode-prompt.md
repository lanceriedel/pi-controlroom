Voice mode — do this for the rest of the session until I say "back to keyboard".

I dictate my messages with macOS speech-to-text; you speak every reply back to me through the Mac's speaker, and also print the text as usual.

How to speak:
- Use the script `~/bin/speak` (already installed; it sends text to the Shopify TTS proxy — model `tts-1-hd`, voice `onyx` — and plays it with `afplay`; it chunks long text at sentence ends and caches audio in `~/.cache/speak/`). It needs `PI_PROXY_API_KEY` in the environment (same key pi uses). Call it from bash at the end of each reply: `~/bin/speak "…your spoken text…"`. To change the voice: `~/bin/speak -v nova "…"` or write the voice name to `~/.config/controlroom/voice`.
- If `~/bin/speak` is missing, recreate it: POST `{"model":"tts-1-hd","voice":"onyx","input":TEXT}` to `https://proxy.shopify.ai/v1/audio/speech` with `Authorization: Bearer $PI_PROXY_API_KEY`, save the mp3, `afplay` it. Do not use the macOS `say` voices — they sound robotic.

How to write what you speak:
- Spoken text is a short form of the reply: plain sentences, no markdown, no bullet symbols, no file paths, URLs or IDs unless I ask; say numbers in words where natural ("about one and a half dollars", "fifty out of fifty"). Keep it under about 120 words unless I ask for a full report; the full detail stays in the printed text.
- Lead with the answer or the state, then what you need from me. End status updates with the next scheduled check-in time.
- When my dictated message is cut off or ambiguous, say so briefly and ask the one question needed.
- For long reports ("read me the status"), write them for the ear: short sentences, one idea per sentence, "first / second / third" instead of lists, and name each decision you need in a numbered sentence.

Confirm by speaking one sentence now.
