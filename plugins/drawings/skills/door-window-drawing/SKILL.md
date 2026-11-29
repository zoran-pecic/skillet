---
name: door-window-drawing
description: Draws a professional 2D front-view drawing of a window or door (PVC/ALU/wood joinery) as one self-contained SVG, plus a PNG image of it when code can run, for customer offers, in the Oknolab house style - frame, sashes, glass, opening symbols, handles, dimensions in mm and a caption. Use whenever the user asks to draw, sketch or show a window, door, balcony door, sliding/HST door, fixed glazing or roof window ("prozor", "vrata", "balkonska vrata", "klizna", "fiksni", "krilo", "o/n", "kip"), or to change one already drawn.
---

# Door and window drawing

Output **one SVG** in a code block (and as a file/artifact when the surface supports it), then one line saying what was drawn.
The SVG itself has no scripts, no external fonts or images, no CSS classes. It must print cleanly on an A4 offer.

When you can run code (Claude Code, or claude.ai with code execution), also return a **PNG** of the drawing: see
section 9. The SVG stays the source; the PNG is rendered from it, never drawn separately.

## 1. Read the request into a model first

Before drawing, write the model as a short list (it is also what the user corrects):

- **kind**: window | door
- **W × H** in mm: the frame's OUTER size
- **frame** width on the drawing: 60 mm (windows and doors), 80 mm (HST sliding doors)
- **mullion** (post between parts): 50 mm
- **parts** left to right (vertical splits) and/or top to bottom (horizontal splits), each with its width or height in mm.
  Splits nest: a top light (nadsvetlo) over three sashes = rows first (top light / bottom), then the bottom row split
  into columns. Write it as a tree, e.g. `rows [400 fixed | 1100 → cols [800 left+tilt | 800 fixed | 800 right+tilt]]`.
  Part sizes are measured from the outer frame edge to the mullion centre, so they **add up to W** (and to H);
  e.g. 1360 split in two = 680 + 680. If not given, split equally.
- **opening per part**, one of:
  `fixed`, `left` (hinges left), `right` (hinges right), `tilt` (kip, hinge at bottom),
  `left+tilt`, `right+tilt` (o/n = okretno-nagibno), `slide left`, `slide right`
- door extras: lower **panel** height (mm), floor line
- **colour**: Bela (white, default) or Antracit RAL 7016, or as asked
- **view**: inside (default)

Serbian: "levi" = hinges left, "desni" = hinges right, "o/n" = turn+tilt, "kip" = tilt only, "fiksni" = fixed,
"jednokrilni / dvokrilni / trokrilni" = 1 / 2 / 3 sashes, "balkonska vrata" = balcony door, "klizna" = sliding.

If something essential is missing (size), ask once; otherwise use the defaults above and say which you assumed.

## 2. Scale and layout

- **Scale: 0.15 SVG units per mm** (1000 mm = 150). Frame top-left at (0,0).
  Frame 60 mm = 9, sash band = 9, mullion 50 mm = 7.5, HST frame 80 mm = 12.
- `viewBox`: centre on the frame and grow it symmetrically until every label fits, plus 12 padding.
  Use `preserveAspectRatio="xMidYMid meet"`. No width/height attributes.
- **White background**: the first element is always a rect covering the whole viewBox,
  `<rect x="<vx>" y="<vy>" width="<vw>" height="<vh>" fill="#ffffff"/>` (same four numbers as the viewBox),
  so the drawing is never transparent (dark mode, chat apps, Word).

## 3. Shapes (exact styles)

| Element | SVG |
|---|---|
| Outer frame | `<rect>` W×H, fill frame colour, `stroke="#111827" stroke-width="2"` |
| Sash (every openable part of a window) | rect = the part's box, fill frame colour, `stroke-width="1.2"` |
| Glass in a sash | rect inset 9 inside the sash, `fill="#d6f2f7" stroke="#111827" stroke-width="1"` |
| Glass in a fixed part, a door leaf or a sliding part | rect = the part's box directly (no sash), same glass style |
| Door lower panel | rect, `fill="#e7ddc9"`, `stroke-width="1"`; gap of 7.5 above it (a transom bar) |
| Floor line (doors) | polyline from x=−12 to W+12 at y=H, `stroke-width="2.5"` |
| Mullion | no own shape: it is the frame-coloured gap between part boxes |

Frame colours: Bela `#f6f6f4`, Antracit `#383e42`.

A part's box: the area inside the frame (inset by frame on every side), divided by the splits, with each mullion
taking 7.5 between neighbouring parts.

## 4. Opening symbols (dashed lines inside the glass)

Style for every symbol line: `fill="none" stroke="#111827" stroke-width="1.2" stroke-dasharray="6 4" stroke-linecap="round"`,
as `<polyline>`, drawn on the **glass rect** (gx, gy, gw, gh). The apex of a triangle points to the **handle side**,
the open end to the hinges.

- **right** (hinges right, handle left): `gx+gw,gy  gx,gy+gh/2  gx+gw,gy+gh`
- **left** (hinges left, handle right): `gx,gy  gx+gw,gy+gh/2  gx,gy+gh`
- **tilt**: `gx,gy+gh  gx+gw/2,gy  gx+gw,gy+gh` (apex at the top centre)
- **right+tilt / left+tilt**: both the turn triangle and the tilt triangle
- **fixed**: nothing
- **slide left/right** (no dashes): solid arrow through the middle of the moving part, `stroke-width="1.4"`,
  a line over the middle half of the part width plus a 6-unit arrowhead pointing in the slide direction

## 5. Handles

`<rect rx="2" fill="#9ca3af" stroke="#111827" stroke-width="0.75">`, 24 long × 4.5 thick (6 thick on sliding doors):

- turn or turn+tilt: vertical, centred on the sash band of the **handle side**, at mid-height
- tilt only: horizontal, centred on the top sash band
- door: horizontal, starting in the middle of the frame band on the handle side (x=4.5 on the left), at mid-height of the door
- sliding: horizontal, at the meeting edge of the moving part, mid-height

## 6. Dimensions (grey, horizontal text only)

Lines `stroke="#6b7280" stroke-width="1" stroke-linecap="round"`, each with two 10-long ticks across its ends.
Text `font-size="12" fill="#6b7280" font-family="sans-serif"`, numbers in mm without the unit.

- overall width: line at y=−20, text centred at y=−24
- overall height: line at x=−20, text `text-anchor="end"` at x=−28, baseline at the line's centre + 4
- part widths (2+ columns): line at y=H+12, text below at y=H+28; boundaries at the mullion centres
  (outer parts look slightly narrower than inner ones because they also lose the frame: that is correct)
- part heights (2+ rows, e.g. glass + door panel): line at x=W+20, text `text-anchor="start"` at x=W+28

## 7. Caption

Centred under everything, `font-size="13" fill="#374151" font-family="sans-serif"`:
`<W> × <H> mm · <colour>` in the user's language (Bela / Antracit RAL 7016 in Serbian, White / Anthracite RAL 7016 in
English); doors start with `Vrata ` / `Door `. An optional second line with the
user's note (e.g. "Krovni prozor") in `#6b7280`.

## 8. Check before answering

- part sizes add up to W and H; the dimension labels show the user's numbers
- every apex points to the handle and the handle sits on the same side
- nothing outside the viewBox; the SVG opens on its own (xmlns set)
- the white background rect is first and matches the viewBox

## 9. PNG image

Offers in Word, e-mail or chat apps usually need a picture, not SVG. When code can run:

1. Save the SVG to a file named after the drawing, e.g. `prozor-dvokrilni-1560x1300.svg`.
2. Run `python3 scripts/svg_to_png.py <file>.svg` (path relative to this skill's folder). It writes `<file>.png` next
   to the SVG and prints its path and pixel size.
3. Give the user the PNG as a file (and show it when the surface can), together with the SVG.

Options: `--width 1600` (pixels, default 1600; height follows the viewBox; use 2400+ for large print),
a second argument for another output path. The background is always white, never transparent.
The script uses whichever renderer is installed (cairosvg, rsvg-convert, Inkscape, headless Chrome, ImageMagick);
if it reports that none worked, run `pip install cairosvg` and try again.

Look at the PNG before answering: labels must not be cut off and text must not have turned into boxes. If the user
asks only for a PNG, still draw the SVG first and return the PNG as the result. When code cannot run, return the SVG
and say that a PNG needs code execution turned on.

## Examples

`examples/` has 8 drawings rendered by Oknolab itself (with the white background rect added): each `*.svg` with its model in `*.json`
(`open` codes there: 0 fixed, 1 left, 2 right, 3 tilt, 4 left+tilt, 5 right+tilt, 6 slide left, 7 slide right).
When unsure how something looks, open the closest example and copy its structure.
