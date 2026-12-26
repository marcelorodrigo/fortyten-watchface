# Forty Ten

The shared language for Forty Ten, a configurable watch face for the Garmin Instinct 2.

## Language

**Forty Ten**:
The watch face itself, distributed as `fortyten-watchface`; internally `FortyTen`.
_Avoid_: Face, app, watchface (as a name)

**Slot**:
One of the five fixed regions of the screen that shows a single **Field**: **Time** (stacked on the left), **Sub-window**, or the three stacked right rows (Right Row 1, Right Row 2, Right Row 3).
_Avoid_: Complication, widget, cell, area

**Field**:
The data item a **Slot** displays, chosen by the user in **Phone Settings** (blank, steps, battery %, battery days, heart rate, date, temperature, sunrise, sunset, calories, notification count, and in the **Sub-window** only the **Goal Ring**); the **Time** slot always shows the time.
_Avoid_: Data point, metric, option, complication

**Arc Metric**:
The metric the bezel arc fills toward, chosen in **Phone Settings**: blank, steps (against the daily step goal), battery % (against 100%), or activity minutes (against the weekly active-minutes goal).
_Avoid_: Gauge, progress bar, ring

**Goal Ring**:
The arc in the **Sub-window** showing progress toward the daily step goal, with the goal percentage as its centre text.
_Avoid_: Step ring, progress circle, gauge

**Sub-window**:
The circular 62×62 region in the top-right corner of the Instinct 2 display, drawn on the same surface as the rest of the screen; a **Slot** like any other.
_Avoid_: Sub-dial, circle, inset

**Placeholder**:
The fixed stand-in a **Slot** shows when its **Field** has no data (`--`), so the layout never shifts.
_Avoid_: Fallback, default value, N/A

**Phone Settings**:
The user's configuration of **Slots**, **Arc Metric**, **Theme**, and seconds, edited in the Garmin Connect app and read by the watch face from its properties.
_Avoid_: App settings, menu, config

**Theme**:
The colour sense of the face: `normal` (light on black) or `inverted` (black on light).
_Avoid_: Colour scheme, palette

**Low Power**:
The always-on state between wrist raises; timers and animations are unavailable and redraws happen once a minute.
_Avoid_: Sleep, standby, idle

**High Power**:
The brief state after a wrist raise or leaving an app; redraws every second and timers are allowed.
_Avoid_: Active, awake, gesture mode
