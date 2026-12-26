# Watch-face data set excludes SensorHistory fields

The readable fields are limited to data watch faces are sanctioned to read without `SensorHistory`: time, date, steps/calories, heart rate (via `ActivityMonitor`), battery percentage and battery days, notification count, weather, and sunrise/sunset. Body battery and stress are left out, and `Positioning` is the only permission requested, for last-known position to compute sunrise/sunset.

**Considered Options**: include body battery and stress with the `SensorHistory` permission (the compiler accepts it for an `instinct2` watch face) vs. leave them out.

Garmin's permissions table leaves the Watch Face column blank for `SensorHistory`, so an app using it may be rejected from the Connect IQ Store later; and the face is sideload-first, so a store rejection would block distribution. Revisit if Garmin sanctions the permission for watch faces.
