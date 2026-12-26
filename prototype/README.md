# Prototype: big-time digit style

**Question**: which digit style reads best as the big `HH:MM` on the Instinct 2's 176×176, 1-bit, semi-octagon MIP screen?

**Verdict**: D — Quicksand Bold (tall, geometric-rounded, lightest of the modern rounded set, crispest at 1-bit). See `out/variant-D-quicksand.png` and `out/sheet-modern.png`.

**Follow-up for main**: author the `0-9` + `:` glyphs as a hand-tuned 1-bit BMFont based on Quicksand Bold shapes (OFL, `fonts/Quicksand[wght].ttf`); filter the font resource to those 11 glyphs to keep memory tiny.

Captured as primary source on this branch (`prototype/font`); not merged to main.

## Default state

`default_face.py` renders the out-of-the-box screen with the winning Quicksand Bold digits and the six default Fields: Date (top-left line 1), Weather (top-left line 2), Time (centre), Battery (bottom-left), Sunrise (bottom-right), Steps (sub-window). Outputs: `out/default-face.png` (1:1) and `out/default-face-x3.png` (labelled).
