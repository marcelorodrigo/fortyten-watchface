# Prototype: big-time digit style

**Question**: which digit style reads best as the big `HH:MM` on the Instinct 2's 176×176, 1-bit, semi-octagon MIP screen?

**Verdict**: D — Quicksand Bold (tall, geometric-rounded, lightest of the modern rounded set, crispest at 1-bit). See `out/variant-D-quicksand.png` and `out/sheet-modern.png`.

**Follow-up for main**: author the `0-9` + `:` glyphs as a hand-tuned 1-bit BMFont based on Quicksand Bold shapes (OFL, `fonts/Quicksand[wght].ttf`); filter the font resource to those 11 glyphs to keep memory tiny.

Captured as primary source on this branch (`prototype/font`); not merged to main.
