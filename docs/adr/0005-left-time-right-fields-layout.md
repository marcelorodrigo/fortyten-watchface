# Left time and three stacked right rows

The face uses a left-anchored stacked time above three right-hand rows of icon-plus-value fields, and a configurable bezel arc, replacing the previous six-slot top/bottom layout.

**Considered Options**: keep the seven top/bottom slots and calendar-style date list vs. left stacked time with three configurable right rows.

The reference Instinct 2 face puts the time large on the left and a column of three readings on the right under the Sub-window; the left layout also leaves room under the minutes for optional seconds, matching the existing partial-update path.

**Consequences**: the Slot set is now Time, Sub-window, and three right rows; old slot settings are ignored and the new defaults are steps, temperature, battery %, heart rate in the Sub-window, and steps for the arc. The arc is always drawn and its progress comes from the Arc Metric (steps vs daily step goal, battery % vs 100%, or activity minutes vs the weekly goal — the only active-minutes goal Connect IQ exposes). The arc never carries text; slot boxes stay inside its radius. Seconds, when enabled, draw `FONT_XTINY` under the minutes.
