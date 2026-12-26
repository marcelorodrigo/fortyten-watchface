import Toybox.Lang;
import Toybox.Math;
import Toybox.Weather;

// Pure logic: no WatchUi or Dc imports so every rule is unit-testable.
module FortyTenLogic {

    const SLOT_TOP_LEFT_1 = 0;
    const SLOT_TOP_LEFT_2 = 1;
    const SLOT_CENTRE = 2;
    const SLOT_BOTTOM_LEFT = 3;
    const SLOT_BOTTOM_RIGHT = 4;
    const SLOT_SUB_WINDOW = 5;
    const SLOT_COUNT = 6;

    const FIELD_BLANK = 0;
    const FIELD_STEPS = 1;
    const FIELD_HEART_RATE = 2;
    const FIELD_DATE = 3;
    const FIELD_TEMPERATURE = 4;
    const FIELD_TIME = 5;
    const FIELD_GOAL_RING = 6;
    const FIELD_BATTERY_PERCENT = 7;
    const FIELD_BATTERY_DAYS = 8;
    const FIELD_SUNRISE = 9;
    const FIELD_SUNSET = 10;
    const FIELD_CALORIES = 11;
    const FIELD_NOTIFICATIONS = 12;

    const SETTING_TOP_LEFT_1 = "slotTopLeft1";
    const SETTING_TOP_LEFT_2 = "slotTopLeft2";
    const SETTING_BOTTOM_LEFT = "slotBottomLeft";
    const SETTING_BOTTOM_RIGHT = "slotBottomRight";
    const SETTING_SUB_WINDOW = "slotSubWindow";
    const SETTING_THEME = "theme";
    const SETTING_SECONDS = "seconds";

    const THEME_NORMAL = 0;
    const THEME_INVERTED = 1;

    const PLACEHOLDER = "--";
    const PLACEHOLDER_TEMPERATURE = "--°";
    const PLACEHOLDER_TIME = "--:--";
    const PLACEHOLDER_PERCENT = "--%";

    const WEATHER_ICON_GENERIC = 0;
    const WEATHER_ICON_SUN = 1;
    const WEATHER_ICON_PARTLY_CLOUDY = 2;
    const WEATHER_ICON_CLOUDY = 3;
    const WEATHER_ICON_RAIN = 4;
    const WEATHER_ICON_SNOW = 5;
    const WEATHER_ICON_STORM = 6;
    const WEATHER_ICON_WIND = 7;
    const WEATHER_ICON_FOG = 8;

    const _WEEKDAYS = ["", "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];

    // Indexed by Weather.CONDITION_* value (0..53).
    const _WEATHER_ICONS = [
        WEATHER_ICON_SUN, WEATHER_ICON_PARTLY_CLOUDY, WEATHER_ICON_CLOUDY, WEATHER_ICON_RAIN,
        WEATHER_ICON_SNOW, WEATHER_ICON_WIND, WEATHER_ICON_STORM, WEATHER_ICON_SNOW,
        WEATHER_ICON_FOG, WEATHER_ICON_FOG, WEATHER_ICON_SNOW, WEATHER_ICON_RAIN,
        WEATHER_ICON_STORM, WEATHER_ICON_GENERIC, WEATHER_ICON_RAIN, WEATHER_ICON_RAIN,
        WEATHER_ICON_SNOW, WEATHER_ICON_SNOW, WEATHER_ICON_RAIN, WEATHER_ICON_RAIN,
        WEATHER_ICON_CLOUDY, WEATHER_ICON_RAIN, WEATHER_ICON_PARTLY_CLOUDY, WEATHER_ICON_PARTLY_CLOUDY,
        WEATHER_ICON_RAIN, WEATHER_ICON_RAIN, WEATHER_ICON_RAIN, WEATHER_ICON_RAIN,
        WEATHER_ICON_STORM, WEATHER_ICON_FOG, WEATHER_ICON_FOG, WEATHER_ICON_RAIN,
        WEATHER_ICON_STORM, WEATHER_ICON_FOG, WEATHER_ICON_SNOW, WEATHER_ICON_FOG,
        WEATHER_ICON_STORM, WEATHER_ICON_FOG, WEATHER_ICON_FOG, WEATHER_ICON_FOG,
        WEATHER_ICON_SUN, WEATHER_ICON_STORM, WEATHER_ICON_STORM, WEATHER_ICON_SNOW,
        WEATHER_ICON_RAIN, WEATHER_ICON_RAIN, WEATHER_ICON_SNOW, WEATHER_ICON_RAIN,
        WEATHER_ICON_SNOW, WEATHER_ICON_RAIN, WEATHER_ICON_SNOW, WEATHER_ICON_SNOW,
        WEATHER_ICON_PARTLY_CLOUDY, WEATHER_ICON_GENERIC
    ];

    function defaultFields() as Array<Number> {
        return [
            FIELD_DATE,
            FIELD_TEMPERATURE,
            FIELD_TIME,
            FIELD_STEPS,
            FIELD_HEART_RATE,
            FIELD_GOAL_RING
        ];
    }

    function resolveFields(settings as Dictionary) as Array<Number> {
        var defaults = defaultFields();
        return [
            _resolveField(
                settings,
                SETTING_TOP_LEFT_1,
                defaults[SLOT_TOP_LEFT_1] as Number,
                false
            ),
            _resolveField(
                settings,
                SETTING_TOP_LEFT_2,
                defaults[SLOT_TOP_LEFT_2] as Number,
                false
            ),
            defaults[SLOT_CENTRE] as Number,
            _resolveField(
                settings,
                SETTING_BOTTOM_LEFT,
                defaults[SLOT_BOTTOM_LEFT] as Number,
                false
            ),
            _resolveField(
                settings,
                SETTING_BOTTOM_RIGHT,
                defaults[SLOT_BOTTOM_RIGHT] as Number,
                false
            ),
            _resolveField(
                settings,
                SETTING_SUB_WINDOW,
                defaults[SLOT_SUB_WINDOW] as Number,
                true
            )
        ];
    }

    function _resolveField(
        settings as Dictionary,
        key as String,
        defaultField as Number,
        allowGoalRing as Boolean
    ) as Number {
        var value = settings.get(key);
        if (!(value instanceof Number)) {
            return defaultField;
        }
        var field = value as Number;
        if (field < FIELD_BLANK || field > FIELD_NOTIFICATIONS) {
            return defaultField;
        }
        if (field == FIELD_TIME) {
            return defaultField;
        }
        if (field == FIELD_GOAL_RING && !allowGoalRing) {
            return defaultField;
        }
        return field;
    }

    function resolveTheme(settings as Dictionary) as Number {
        if (settings.get(SETTING_THEME) == THEME_INVERTED) {
            return THEME_INVERTED;
        }
        return THEME_NORMAL;
    }

    function resolveSeconds(settings as Dictionary) as Boolean {
        var value = settings.get(SETTING_SECONDS);
        if (value instanceof Lang.Boolean) {
            return value as Boolean;
        }
        return false;
    }

    function dataCacheKey(minute as Number, needsSun as Boolean) as Number {
        return minute * 2 + (needsSun ? 1 : 0);
    }

    function shouldRefreshCache(cachedKey as Number?, currentKey as Number) as Boolean {
        return cachedKey != currentKey;
    }

    function formatDate(dayOfWeek as Number?, day as Number?, month as Number?) as String {
        if (dayOfWeek == null || day == null || month == null ||
            dayOfWeek < 1 || dayOfWeek > 7 ||
            day < 1 || day > 31 ||
            month < 1 || month > 12) {
            return PLACEHOLDER;
        }
        var weekday = _WEEKDAYS[dayOfWeek] as String;
        return Lang.format("$1$ $2$.$3$", [weekday, day.format("%02d"), month.format("%02d")]);
    }

    function formatTime(hour as Number?, minute as Number?) as String {
        if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
            return PLACEHOLDER_TIME;
        }
        return Lang.format("$1$:$2$", [hour.format("%02d"), minute.format("%02d")]);
    }

    function formatSeconds(second as Number?) as String {
        if (second == null || second < 0 || second > 59) {
            return PLACEHOLDER;
        }
        return second.format("%02d");
    }

    function formatSteps(steps as Number?) as String {
        if (steps == null || steps < 0) {
            return PLACEHOLDER;
        }
        return steps.format("%d");
    }

    function formatHeartRate(heartRate as Number?) as String {
        if (heartRate == null || heartRate <= 0 || heartRate == 255) {
            return PLACEHOLDER;
        }
        return heartRate.format("%d");
    }

    function formatBatteryPercent(battery as Numeric?) as String {
        if (battery == null || battery < 0 || battery > 100) {
            return PLACEHOLDER_PERCENT;
        }
        var percent = Math.round(battery).toNumber();
        return Lang.format("$1$%", [percent.format("%d")]);
    }

    function formatBatteryDays(days as Numeric?) as String {
        if (days == null || days < 0) {
            return PLACEHOLDER;
        }
        var rounded = Math.round(days).toNumber();
        return Lang.format("$1$d", [rounded.format("%d")]);
    }

    function formatCount(count as Number?) as String {
        if (count == null || count < 0) {
            return PLACEHOLDER;
        }
        return count.format("%d");
    }

    function formatTemperature(tempC as Numeric?) as String {
        if (tempC == null) {
            return PLACEHOLDER_TEMPERATURE;
        }
        var rounded = Math.round(tempC).toNumber();
        return Lang.format("$1$°", [rounded.format("%d")]);
    }

    function weatherIcon(condition as Number?) as Number {
        if (condition == null) {
            return WEATHER_ICON_GENERIC;
        }
        var c = condition as Number;
        if (c < 0 || c >= _WEATHER_ICONS.size()) {
            return WEATHER_ICON_GENERIC;
        }
        return _WEATHER_ICONS[c] as Number;
    }

    function goalProgress(steps as Number?, goal as Number?) as Float {
        if (steps == null || goal == null || steps <= 0 || goal <= 0) {
            return 0.0;
        }
        var progress = steps.toFloat() / goal.toFloat();
        if (progress > 1.0) {
            return 1.0;
        }
        return progress;
    }

    function formatGoalPercent(steps as Number?, goal as Number?) as String {
        if (steps == null || goal == null || steps < 0 || goal <= 0) {
            return PLACEHOLDER_PERCENT;
        }
        var percent = Math.round((steps.toFloat() * 100.0) / goal.toFloat()).toNumber();
        return Lang.format("$1$%", [percent.format("%d")]);
    }

    function formatField(field as Number, snapshot as Dictionary) as String {
        if (field == FIELD_BLANK) {
            return "";
        }
        if (field == FIELD_DATE) {
            return formatDate(
                snapshot.get(:dayOfWeek) as Number?,
                snapshot.get(:day) as Number?,
                snapshot.get(:month) as Number?
            );
        }
        if (field == FIELD_TIME) {
            return formatTime(
                snapshot.get(:hour) as Number?,
                snapshot.get(:minute) as Number?
            );
        }
        if (field == FIELD_STEPS) {
            return formatSteps(snapshot.get(:steps) as Number?);
        }
        if (field == FIELD_HEART_RATE) {
            return formatHeartRate(snapshot.get(:heartRate) as Number?);
        }
        if (field == FIELD_TEMPERATURE) {
            return formatTemperature(snapshot.get(:temperature) as Numeric?);
        }
        if (field == FIELD_GOAL_RING) {
            return formatGoalPercent(
                snapshot.get(:steps) as Number?,
                snapshot.get(:goal) as Number?
            );
        }
        if (field == FIELD_BATTERY_PERCENT) {
            return formatBatteryPercent(snapshot.get(:battery) as Numeric?);
        }
        if (field == FIELD_BATTERY_DAYS) {
            return formatBatteryDays(snapshot.get(:batteryDays) as Numeric?);
        }
        if (field == FIELD_CALORIES) {
            return formatCount(snapshot.get(:calories) as Number?);
        }
        if (field == FIELD_NOTIFICATIONS) {
            return formatCount(snapshot.get(:notifications) as Number?);
        }
        if (field == FIELD_SUNRISE) {
            return formatTime(
                snapshot.get(:sunriseHour) as Number?,
                snapshot.get(:sunriseMinute) as Number?
            );
        }
        if (field == FIELD_SUNSET) {
            return formatTime(
                snapshot.get(:sunsetHour) as Number?,
                snapshot.get(:sunsetMinute) as Number?
            );
        }
        return PLACEHOLDER;
    }

    // Boxes come from the drawing surface size and the Sub-window bounding box;
    // padding scales with the screen so a different resolution keeps the layout.
    function slotBoxes(width as Number, height as Number, subscreen as Dictionary?) as Array<Dictionary> {
        var pad = width / 16;
        if (pad < 1) {
            pad = 1;
        }
        var minSide = width < height ? width : height;
        var corner = minSide / 4;
        var lineHeight = height / 9;
        if (lineHeight < 1) {
            lineHeight = 1;
        }
        var gap = pad / 4;
        if (gap < 1) {
            gap = 1;
        }

        var sx = 0;
        var sy = 0;
        var sw = 0;
        var sh = 0;
        if (subscreen != null) {
            sx = (subscreen.get(:x) as Number?) as Number;
            sy = (subscreen.get(:y) as Number?) as Number;
            sw = (subscreen.get(:width) as Number?) as Number;
            sh = (subscreen.get(:height) as Number?) as Number;
        } else {
            sw = width / 3;
            sh = height / 3;
            sx = width - sw;
            sy = 0;
        }

        var leftX = pad;
        var leftWidth = sx - pad * 2;
        if (leftWidth < 1) {
            leftWidth = 1;
        }
        var line1Y = corner - leftX;
        if (line1Y < pad) {
            line1Y = pad;
        }
        var line2Y = line1Y + lineHeight + gap;

        var bottomWidth = width / 2 - pad * 2;
        if (bottomWidth < 1) {
            bottomWidth = 1;
        }
        var bottomY = height - (corner - pad) - lineHeight;

        var centreX = width / 8;
        var centreWidth = width - centreX * 2;
        var centreY = sy + sh + gap;
        if (line2Y + lineHeight + gap > centreY) {
            centreY = line2Y + lineHeight + gap;
        }
        var centreHeight = bottomY - gap - centreY;
        if (centreHeight < 1) {
            centreHeight = 1;
        }

        return [
            {:x => leftX, :y => line1Y, :width => leftWidth, :height => lineHeight},
            {:x => leftX, :y => line2Y, :width => leftWidth, :height => lineHeight},
            {:x => centreX, :y => centreY, :width => centreWidth, :height => centreHeight},
            {:x => pad, :y => bottomY, :width => bottomWidth, :height => lineHeight},
            {:x => width - pad - bottomWidth, :y => bottomY, :width => bottomWidth, :height => lineHeight},
            {:x => sx, :y => sy, :width => sw, :height => sh}
        ];
    }

    // Small box right of the minute digits, clipped during partial updates.
    function secondsBox(width as Number, height as Number, subscreen as Dictionary?) as Dictionary {
        var centre = slotBoxes(width, height, subscreen)[SLOT_CENTRE] as Dictionary;
        var pad = width / 16;
        if (pad < 1) {
            pad = 1;
        }
        var boxWidth = width / 8;
        if (boxWidth < 1) {
            boxWidth = 1;
        }
        var boxHeight = (centre.get(:height) as Number) / 3;
        if (boxHeight < 1) {
            boxHeight = 1;
        }
        var boxY = (centre.get(:y) as Number) +
            ((centre.get(:height) as Number) - boxHeight) / 4;
        return {
            :x => width - pad - boxWidth,
            :y => boxY,
            :width => boxWidth,
            :height => boxHeight
        };
    }
}
