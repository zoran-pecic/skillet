# Intent: Door and window drawings from Claude (web and Code)
Status: draft · Priority: P2 · Author: Zoran

## Problem
Offers sent to end customers need a clean 2D drawing of every door and window. Today they are drawn by hand or in
Oknolab's sketch editor; Claude on the web cannot draw them in a consistent, professional style, so each request gives
a different-looking picture.

## Proposed outcome
- A skill, usable in claude.ai chat (uploaded as a zip or from the skillet marketplace) and in Claude Code, that turns a
  short request ("two-sash tilt-and-turn window, 1400 × 1500, glazing bar in the right sash") into one SVG drawing.
- Every drawing has the same professional look: front view, overall width × height in mm, opening symbols
  (fixed, side-hung, tilt-and-turn, sliding), frame and sash lines, optional glazing bars, a small title box.
- The style follows the user's reference drawings; new shapes reuse the same rules.
- The SVG can be dropped into an offer as is (prints cleanly on A4, no external fonts or images).

## Affected users and systems
skillet repo: a new plugin `drawings` (separate from `workflow`, so it can be installed on claude.ai on its own), its
marketplace entry, README/PLUGINS docs, and a zip build for Customize → Skills.

## Constraints
- Reference drawings committed to the repo contain no customer names, addresses or prices.
- The drawing is a self-contained SVG (no scripts, no external links), dimensions in mm.
- Works in claude.ai chat without code execution being required; with code execution it also returns a PNG rendered
  from the SVG (`scripts/svg_to_png.py`), for offers in Word, e-mail and chat apps.
- No push to main; lands through a PR the user merges.

## Out of scope
DXF/CAD output, 3D views, cutting lists and pricing (Oknolab does those), other products (shutters, gates).

## Open questions
1. ~~Reference drawings~~ settled: the 8 Oknolab demo templates rendered by Oknolab's own `sketchSvg`
   (`plugins/drawings/skills/door-window-drawing/examples/`, SVG + the window model as JSON). Style = Oknolab's.
2. View: inside or outside view, and which opening-symbol convention (lines pointing to hinges or handle)?
3. Title box content: position number, quantity, profile/system, glass?
4. Doors: which types (entrance, balcony, sliding, interior)?

## Links
Spec: – · Plan: – · PR: https://github.com/zoran-pecic/skillet/pull/1
