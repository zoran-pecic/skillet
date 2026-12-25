---
name: verify
description: Checks a change to the skillet repo end to end - manifests, guard hook, version bumps, references, and a real try-out of the changed skill. Use before every commit in this repo and when asked "does it work?".
---

# Verify skillet

1. Run `./scripts/check.sh`. Every line must say `ok` and the last line `READY`. Fix what fails; don't edit the check to pass.
2. **Try each changed skill for real**, in a fresh Claude that hasn't seen this chat, from a scratch folder with made-up data:
   `claude -p --plugin-dir <skillet>/plugins/<plugin> "<a request the way Zoran would type it, without naming the skill>"`
   It passes when the skill triggers by itself and the answer follows it. If `claude -p` can't run here, say "not tried".
3. Drawings changed: render one example with `scripts/svg_to_png.py` from the skill's folder and look at the PNG.
4. Read the diff once for customer names, addresses, prices and secrets. This repo is public.

Report: what ran, the last lines of output, what was not tried.
