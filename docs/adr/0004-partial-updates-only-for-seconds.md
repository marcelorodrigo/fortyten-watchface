# Partial updates only for optional seconds

Instinct 2 supports `onPartialUpdate` (20 ms per-second budget, tiny clip region), so the face redraws the seconds digits through it only when the user turns seconds on; with seconds off (the default) the callback returns before touching the `Dc`.

**Consequences**: the default face updates once a minute in Low Power, which is the cheapest behaviour on the 1-bit MIP display. Seconds cost per-second partial redraws and a clipped `Dc` region that must stay well inside the 20 ms budget or partial updates are disabled for the app's lifetime.
