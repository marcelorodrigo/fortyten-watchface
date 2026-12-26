import Toybox.Lang;
import Toybox.Test;
import Toybox.Weather;

(:debug)
function _insideOctagon(box as Dictionary, width as Number, height as Number, cut as Number) as Boolean {
    var x = box.get(:x) as Number;
    var y = box.get(:y) as Number;
    var w = box.get(:width) as Number;
    var h = box.get(:height) as Number;
    var right = x + w;
    var bottom = y + h;
    if (x < 0 || y < 0 || right > width || bottom > height) {
        return false;
    }
    if (x + y < cut) {
        return false;
    }
    if ((width - right) + y < cut) {
        return false;
    }
    if (x + (height - bottom) < cut) {
        return false;
    }
    if ((width - right) + (height - bottom) < cut) {
        return false;
    }
    return true;
}

(:debug)
function _rectanglesOverlap(a as Dictionary, b as Dictionary) as Boolean {
    var ax = a.get(:x) as Number;
    var ay = a.get(:y) as Number;
    var aw = a.get(:width) as Number;
    var ah = a.get(:height) as Number;
    var bx = b.get(:x) as Number;
    var by = b.get(:y) as Number;
    var bw = b.get(:width) as Number;
    var bh = b.get(:height) as Number;
    return ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by;
}

(:test)
function testDateFormat(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.formatDate(4, 24, 12), "WED 24.12");
    Test.assertEqual(FortyTenLogic.formatDate(1, 1, 2), "SUN 01.02");
    Test.assertEqual(FortyTenLogic.formatDate(7, 9, 3), "SAT 09.03");
    Test.assertEqual(FortyTenLogic.formatDate(null, 24, 12), "--");
    Test.assertEqual(FortyTenLogic.formatDate(4, null, 12), "--");
    Test.assertEqual(FortyTenLogic.formatDate(4, 24, null), "--");
    Test.assertEqual(FortyTenLogic.formatDate(0, 24, 12), "--");
    Test.assertEqual(FortyTenLogic.formatDate(4, 0, 0), "--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_DATE, {}), "--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_DATE, {
        :dayOfWeek => 4,
        :day => 24,
        :month => 12
    }), "WED 24.12");
    return true;
}

(:test)
function testPlaceholders(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.PLACEHOLDER, "--");
    Test.assertEqual(FortyTenLogic.PLACEHOLDER_TEMPERATURE, "--°");
    Test.assertEqual(FortyTenLogic.PLACEHOLDER_TIME, "--:--");
    Test.assertEqual(FortyTenLogic.PLACEHOLDER_PERCENT, "--%");

    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_STEPS, {}), "--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_HEART_RATE, {}), "--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_TEMPERATURE, {}), "--°");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_TIME, {}), "--:--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_GOAL_RING, {}), "--%");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_BLANK, {}), "");
    return true;
}

(:test)
function testValueFormatting(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.formatTime(21, 57), "21:57");
    Test.assertEqual(FortyTenLogic.formatTime(9, 5), "09:05");
    Test.assertEqual(FortyTenLogic.formatTime(null, 5), "--:--");
    Test.assertEqual(FortyTenLogic.formatHour(21), "21");
    Test.assertEqual(FortyTenLogic.formatHour(9), "09");
    Test.assertEqual(FortyTenLogic.formatHour(null), "--");
    Test.assertEqual(FortyTenLogic.formatHour(24), "--");
    Test.assertEqual(FortyTenLogic.formatHour(-1), "--");
    Test.assertEqual(FortyTenLogic.formatMinute(57), "57");
    Test.assertEqual(FortyTenLogic.formatMinute(5), "05");
    Test.assertEqual(FortyTenLogic.formatMinute(null), "--");
    Test.assertEqual(FortyTenLogic.formatMinute(60), "--");
    Test.assertEqual(FortyTenLogic.formatMinute(-1), "--");
    Test.assertEqual(FortyTenLogic.validTime(21, 57), true);
    Test.assertEqual(FortyTenLogic.validTime(0, 0), true);
    Test.assertEqual(FortyTenLogic.validTime(null, 57), false);
    Test.assertEqual(FortyTenLogic.validTime(21, null), false);
    Test.assertEqual(FortyTenLogic.validTime(24, 57), false);
    Test.assertEqual(FortyTenLogic.validTime(21, 60), false);
    Test.assertEqual(FortyTenLogic.validTime(-1, 57), false);
    Test.assertEqual(FortyTenLogic.formatSteps(0), "0");
    Test.assertEqual(FortyTenLogic.formatSteps(3261), "3261");
    Test.assertEqual(FortyTenLogic.formatSteps(null), "--");
    Test.assertEqual(FortyTenLogic.formatHeartRate(72), "72");
    Test.assertEqual(FortyTenLogic.formatHeartRate(null), "--");
    Test.assertEqual(FortyTenLogic.formatHeartRate(255), "--");
    Test.assertEqual(FortyTenLogic.formatTemperature(null), "--°");
    Test.assertEqual(FortyTenLogic.formatTemperature(-2), "-2°");
    Test.assertEqual(FortyTenLogic.formatTemperature(21.4), "21°");
    Test.assertEqual(FortyTenLogic.formatTemperature(21.6), "22°");
    return true;
}

(:test)
function testGoalRing(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.goalProgress(4000, 8000), 0.5);
    Test.assertEqual(FortyTenLogic.goalProgress(9000, 8000), 1.0);
    Test.assertEqual(FortyTenLogic.goalProgress(null, 8000), 0.0);
    Test.assertEqual(FortyTenLogic.goalProgress(4000, null), 0.0);
    Test.assertEqual(FortyTenLogic.goalProgress(4000, 0), 0.0);
    Test.assertEqual(FortyTenLogic.formatGoalPercent(4000, 8000), "50%");
    Test.assertEqual(FortyTenLogic.formatGoalPercent(3261, 8000), "41%");
    Test.assertEqual(FortyTenLogic.formatGoalPercent(null, 8000), "--%");
    Test.assertEqual(FortyTenLogic.formatGoalPercent(4000, null), "--%");
    Test.assertEqual(FortyTenLogic.formatGoalPercent(4000, 0), "--%");
    return true;
}

(:test)
function testDefaultFields(logger as Test.Logger) as Boolean {
    var fields = FortyTenLogic.defaultFields();
    Test.assertEqual(fields.size(), FortyTenLogic.SLOT_COUNT);
    Test.assertEqual(fields[FortyTenLogic.SLOT_RIGHT_1], FortyTenLogic.FIELD_STEPS);
    Test.assertEqual(fields[FortyTenLogic.SLOT_RIGHT_2], FortyTenLogic.FIELD_TEMPERATURE);
    Test.assertEqual(fields[FortyTenLogic.SLOT_RIGHT_3], FortyTenLogic.FIELD_BATTERY_PERCENT);
    Test.assertEqual(fields[FortyTenLogic.SLOT_SUB_WINDOW], FortyTenLogic.FIELD_HEART_RATE);
    Test.assertEqual(fields[FortyTenLogic.SLOT_TIME], FortyTenLogic.FIELD_TIME);
    return true;
}

(:test)
function testFormatBatteryCaloriesNotifications(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.formatBatteryPercent(78.4), "78%");
    Test.assertEqual(FortyTenLogic.formatBatteryPercent(100.0), "100%");
    Test.assertEqual(FortyTenLogic.formatBatteryPercent(0.0), "0%");
    Test.assertEqual(FortyTenLogic.formatBatteryPercent(null), "--%");
    Test.assertEqual(FortyTenLogic.formatBatteryPercent(-1.0), "--%");
    Test.assertEqual(FortyTenLogic.formatBatteryPercent(101.0), "--%");

    Test.assertEqual(FortyTenLogic.formatBatteryDays(38.2), "38d");
    Test.assertEqual(FortyTenLogic.formatBatteryDays(38.6), "39d");
    Test.assertEqual(FortyTenLogic.formatBatteryDays(0.0), "0d");
    Test.assertEqual(FortyTenLogic.formatBatteryDays(null), "--");
    Test.assertEqual(FortyTenLogic.formatBatteryDays(-1.0), "--");

    Test.assertEqual(FortyTenLogic.formatCount(420), "420");
    Test.assertEqual(FortyTenLogic.formatCount(0), "0");
    Test.assertEqual(FortyTenLogic.formatCount(null), "--");
    Test.assertEqual(FortyTenLogic.formatCount(-1), "--");

    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_BATTERY_PERCENT, {}), "--%");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_BATTERY_DAYS, {}), "--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_CALORIES, {}), "--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_NOTIFICATIONS, {}), "--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_BATTERY_PERCENT, {:battery => 78.4}), "78%");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_BATTERY_DAYS, {:batteryDays => 38.2}), "38d");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_CALORIES, {:calories => 420}), "420");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_NOTIFICATIONS, {:notifications => 3}), "3");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_SUNRISE, {}), "--:--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_SUNSET, {}), "--:--");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_SUNRISE, {
        :sunriseHour => 7,
        :sunriseMinute => 36
    }), "07:36");
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_SUNSET, {
        :sunsetHour => 19,
        :sunsetMinute => 5
    }), "19:05");
    return true;
}

(:test)
function testWeather(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.formatField(FortyTenLogic.FIELD_TEMPERATURE, {:temperature => -2.4}), "-2°");
    Test.assertEqual(FortyTenLogic.weatherIcon(null), FortyTenLogic.WEATHER_ICON_GENERIC);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_UNKNOWN), FortyTenLogic.WEATHER_ICON_GENERIC);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_CLEAR), FortyTenLogic.WEATHER_ICON_SUN);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_PARTLY_CLOUDY), FortyTenLogic.WEATHER_ICON_PARTLY_CLOUDY);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_CLOUDY), FortyTenLogic.WEATHER_ICON_CLOUDY);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_RAIN), FortyTenLogic.WEATHER_ICON_RAIN);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_SNOW), FortyTenLogic.WEATHER_ICON_SNOW);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_HAIL), FortyTenLogic.WEATHER_ICON_SNOW);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_CLOUDY_CHANCE_OF_SNOW), FortyTenLogic.WEATHER_ICON_SNOW);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_THUNDERSTORMS), FortyTenLogic.WEATHER_ICON_STORM);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_WINDY), FortyTenLogic.WEATHER_ICON_WIND);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_FOG), FortyTenLogic.WEATHER_ICON_FOG);
    for (var condition = 0; condition <= Weather.CONDITION_UNKNOWN; condition++) {
        var kind = FortyTenLogic.weatherIcon(condition);
        Test.assert(kind >= FortyTenLogic.WEATHER_ICON_GENERIC && kind <= FortyTenLogic.WEATHER_ICON_FOG);
    }
    Test.assertEqual(FortyTenLogic.weatherIcon(-1), FortyTenLogic.WEATHER_ICON_GENERIC);
    Test.assertEqual(FortyTenLogic.weatherIcon(Weather.CONDITION_UNKNOWN + 1), FortyTenLogic.WEATHER_ICON_GENERIC);
    return true;
}

(:test)
function testResolveFields(logger as Test.Logger) as Boolean {
    var defaults = FortyTenLogic.defaultFields();
    var resolved = FortyTenLogic.resolveFields({});
    Test.assertEqual(resolved.size(), FortyTenLogic.SLOT_COUNT);
    for (var i = 0; i < FortyTenLogic.SLOT_COUNT; i++) {
        Test.assertEqual(resolved[i], defaults[i]);
    }

    var unknown = FortyTenLogic.resolveFields({
        FortyTenLogic.SETTING_RIGHT_1 => 999,
        FortyTenLogic.SETTING_RIGHT_2 => FortyTenLogic.FIELD_TIME,
        FortyTenLogic.SETTING_SUB_WINDOW => "bogus"
    });
    Test.assertEqual(unknown[FortyTenLogic.SLOT_RIGHT_1], FortyTenLogic.FIELD_STEPS);
    Test.assertEqual(unknown[FortyTenLogic.SLOT_RIGHT_2], FortyTenLogic.FIELD_TEMPERATURE);
    Test.assertEqual(unknown[FortyTenLogic.SLOT_RIGHT_3], FortyTenLogic.FIELD_BATTERY_PERCENT);
    Test.assertEqual(unknown[FortyTenLogic.SLOT_SUB_WINDOW], FortyTenLogic.FIELD_HEART_RATE);
    Test.assertEqual(unknown[FortyTenLogic.SLOT_TIME], FortyTenLogic.FIELD_TIME);

    var forbiddenGoalRing = FortyTenLogic.resolveFields({
        FortyTenLogic.SETTING_RIGHT_1 => FortyTenLogic.FIELD_GOAL_RING,
        FortyTenLogic.SETTING_RIGHT_2 => FortyTenLogic.FIELD_GOAL_RING,
        FortyTenLogic.SETTING_RIGHT_3 => FortyTenLogic.FIELD_GOAL_RING
    });
    Test.assertEqual(forbiddenGoalRing[FortyTenLogic.SLOT_RIGHT_1], FortyTenLogic.FIELD_STEPS);
    Test.assertEqual(forbiddenGoalRing[FortyTenLogic.SLOT_RIGHT_2], FortyTenLogic.FIELD_TEMPERATURE);
    Test.assertEqual(forbiddenGoalRing[FortyTenLogic.SLOT_RIGHT_3], FortyTenLogic.FIELD_BATTERY_PERCENT);

    var goalRingInSubWindow = FortyTenLogic.resolveFields({
        FortyTenLogic.SETTING_SUB_WINDOW => FortyTenLogic.FIELD_GOAL_RING
    });
    Test.assertEqual(goalRingInSubWindow[FortyTenLogic.SLOT_SUB_WINDOW], FortyTenLogic.FIELD_GOAL_RING);

    var chosen = FortyTenLogic.resolveFields({
        FortyTenLogic.SETTING_RIGHT_1 => FortyTenLogic.FIELD_BLANK,
        FortyTenLogic.SETTING_RIGHT_2 => FortyTenLogic.FIELD_BATTERY_PERCENT,
        FortyTenLogic.SETTING_RIGHT_3 => FortyTenLogic.FIELD_BATTERY_DAYS,
        FortyTenLogic.SETTING_SUB_WINDOW => FortyTenLogic.FIELD_SUNSET
    });
    Test.assertEqual(chosen[FortyTenLogic.SLOT_RIGHT_1], FortyTenLogic.FIELD_BLANK);
    Test.assertEqual(chosen[FortyTenLogic.SLOT_RIGHT_2], FortyTenLogic.FIELD_BATTERY_PERCENT);
    Test.assertEqual(chosen[FortyTenLogic.SLOT_RIGHT_3], FortyTenLogic.FIELD_BATTERY_DAYS);
    Test.assertEqual(chosen[FortyTenLogic.SLOT_SUB_WINDOW], FortyTenLogic.FIELD_SUNSET);
    Test.assertEqual(chosen[FortyTenLogic.SLOT_TIME], FortyTenLogic.FIELD_TIME);
    return true;
}

(:test)
function testResolveArcMetric(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.resolveArcMetric({}), FortyTenLogic.ARC_STEPS);
    Test.assertEqual(
        FortyTenLogic.resolveArcMetric({FortyTenLogic.SETTING_ARC_METRIC => FortyTenLogic.ARC_BLANK}),
        FortyTenLogic.ARC_BLANK
    );
    Test.assertEqual(
        FortyTenLogic.resolveArcMetric({FortyTenLogic.SETTING_ARC_METRIC => FortyTenLogic.ARC_STEPS}),
        FortyTenLogic.ARC_STEPS
    );
    Test.assertEqual(
        FortyTenLogic.resolveArcMetric({FortyTenLogic.SETTING_ARC_METRIC => FortyTenLogic.ARC_BATTERY_PERCENT}),
        FortyTenLogic.ARC_BATTERY_PERCENT
    );
    Test.assertEqual(
        FortyTenLogic.resolveArcMetric({FortyTenLogic.SETTING_ARC_METRIC => FortyTenLogic.ARC_ACTIVE_MINUTES}),
        FortyTenLogic.ARC_ACTIVE_MINUTES
    );
    Test.assertEqual(
        FortyTenLogic.resolveArcMetric({FortyTenLogic.SETTING_ARC_METRIC => 99}),
        FortyTenLogic.ARC_STEPS
    );
    Test.assertEqual(
        FortyTenLogic.resolveArcMetric({FortyTenLogic.SETTING_ARC_METRIC => -1}),
        FortyTenLogic.ARC_STEPS
    );
    Test.assertEqual(
        FortyTenLogic.resolveArcMetric({FortyTenLogic.SETTING_ARC_METRIC => "bogus"}),
        FortyTenLogic.ARC_STEPS
    );
    return true;
}

(:test)
function testArcProgress(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_BLANK, {:steps => 4000, :goal => 8000}), 0.0);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_STEPS, {:steps => 4000, :goal => 8000}), 0.5);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_STEPS, {:steps => 9000, :goal => 8000}), 1.0);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_STEPS, {}), 0.0);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_BATTERY_PERCENT, {:battery => 50.0}), 0.5);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_BATTERY_PERCENT, {:battery => 0.0}), 0.0);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_BATTERY_PERCENT, {:battery => 100.0}), 1.0);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_BATTERY_PERCENT, {:battery => 120.0}), 1.0);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_BATTERY_PERCENT, {:battery => -5.0}), 0.0);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_BATTERY_PERCENT, {}), 0.0);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_ACTIVE_MINUTES, {
        :activeMinutesWeek => 75,
        :activeMinutesWeekGoal => 150
    }), 0.5);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_ACTIVE_MINUTES, {
        :activeMinutesWeek => 200,
        :activeMinutesWeekGoal => 150
    }), 1.0);
    Test.assertEqual(FortyTenLogic.arcProgress(FortyTenLogic.ARC_ACTIVE_MINUTES, {
        :activeMinutesWeek => 75
    }), 0.0);
    return true;
}

(:test)
function testResolveTheme(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.resolveTheme({}), FortyTenLogic.THEME_NORMAL);
    Test.assertEqual(
        FortyTenLogic.resolveTheme({FortyTenLogic.SETTING_THEME => FortyTenLogic.THEME_NORMAL}),
        FortyTenLogic.THEME_NORMAL
    );
    Test.assertEqual(
        FortyTenLogic.resolveTheme({FortyTenLogic.SETTING_THEME => FortyTenLogic.THEME_INVERTED}),
        FortyTenLogic.THEME_INVERTED
    );
    Test.assertEqual(
        FortyTenLogic.resolveTheme({FortyTenLogic.SETTING_THEME => 99}),
        FortyTenLogic.THEME_NORMAL
    );
    Test.assertEqual(
        FortyTenLogic.resolveTheme({FortyTenLogic.SETTING_THEME => "bogus"}),
        FortyTenLogic.THEME_NORMAL
    );
    return true;
}

(:test)
function testResolveSeconds(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.resolveSeconds({}), false);
    Test.assertEqual(
        FortyTenLogic.resolveSeconds({FortyTenLogic.SETTING_SECONDS => true}),
        true
    );
    Test.assertEqual(
        FortyTenLogic.resolveSeconds({FortyTenLogic.SETTING_SECONDS => false}),
        false
    );
    Test.assertEqual(
        FortyTenLogic.resolveSeconds({FortyTenLogic.SETTING_SECONDS => 1}),
        false
    );
    Test.assertEqual(
        FortyTenLogic.resolveSeconds({FortyTenLogic.SETTING_SECONDS => 0}),
        false
    );
    Test.assertEqual(
        FortyTenLogic.resolveSeconds({FortyTenLogic.SETTING_SECONDS => "bogus"}),
        false
    );
    return true;
}

(:test)
function testFormatSeconds(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.formatSeconds(0), "00");
    Test.assertEqual(FortyTenLogic.formatSeconds(7), "07");
    Test.assertEqual(FortyTenLogic.formatSeconds(59), "59");
    Test.assertEqual(FortyTenLogic.formatSeconds(null), "--");
    Test.assertEqual(FortyTenLogic.formatSeconds(-1), "--");
    Test.assertEqual(FortyTenLogic.formatSeconds(60), "--");
    return true;
}

(:test)
function testDataCache(logger as Test.Logger) as Boolean {
    Test.assertEqual(FortyTenLogic.dataCacheKey(100, false), 200);
    Test.assertEqual(FortyTenLogic.dataCacheKey(100, true), 201);
    Test.assert(
        FortyTenLogic.dataCacheKey(100, false) != FortyTenLogic.dataCacheKey(101, false)
    );
    Test.assertEqual(FortyTenLogic.shouldRefreshCache(null, 200), true);
    Test.assertEqual(FortyTenLogic.shouldRefreshCache(200, 200), false);
    Test.assertEqual(FortyTenLogic.shouldRefreshCache(200, 201), true);
    return true;
}

(:test)
function testSecondsBox(logger as Test.Logger) as Boolean {
    var width = 176;
    var height = 176;
    var cut = 40;
    var subscreens = [
        {:x => 113, :y => 1, :width => 62, :height => 62},
        {:x => 113, :y => 0, :width => 62, :height => 62}
    ];
    for (var s = 0; s < subscreens.size(); s++) {
        var subscreen = subscreens[s];
        var box = FortyTenLogic.secondsBox(width, height, subscreen);
        Test.assert((box.get(:width) as Number) > 0);
        Test.assert((box.get(:height) as Number) > 0);
        Test.assert(_insideOctagon(box, width, height, cut));
        var slots = FortyTenLogic.slotBoxes(width, height, subscreen);
        var time = slots[FortyTenLogic.SLOT_TIME];
        Test.assertEqual(
            (box.get(:x) as Number) + (box.get(:width) as Number) / 2,
            (time.get(:x) as Number) + (time.get(:width) as Number) / 2
        );
        for (var i = 0; i < slots.size(); i++) {
            if (i == FortyTenLogic.SLOT_TIME) {
                continue;
            }
            Test.assert(!_rectanglesOverlap(box, slots[i]));
        }
    }
    return true;
}

(:debug)
function _insideCircle(box as Dictionary, width as Number, height as Number, radius as Number) as Boolean {
    var x = box.get(:x) as Number;
    var y = box.get(:y) as Number;
    var w = box.get(:width) as Number;
    var h = box.get(:height) as Number;
    var cx = width / 2;
    var cy = height / 2;
    var xs = [x, x + w];
    var ys = [y, y + h];
    for (var i = 0; i < 2; i++) {
        for (var j = 0; j < 2; j++) {
            var dx = (xs[i] as Number) - cx;
            var dy = (ys[j] as Number) - cy;
            if (dx * dx + dy * dy > radius * radius) {
                return false;
            }
        }
    }
    return true;
}

(:test)
function testSlotBoxes(logger as Test.Logger) as Boolean {
    var width = 176;
    var height = 176;
    var cut = 40;
    var subscreens = [
        {:x => 113, :y => 1, :width => 62, :height => 62},
        {:x => 113, :y => 0, :width => 62, :height => 62}
    ];
    for (var s = 0; s < subscreens.size(); s++) {
        var subscreen = subscreens[s];
        var boxes = FortyTenLogic.slotBoxes(width, height, subscreen);
        Test.assertEqual(boxes.size(), FortyTenLogic.SLOT_COUNT);

        for (var i = 0; i < boxes.size(); i++) {
            var box = boxes[i];
            var x = box.get(:x) as Number;
            var y = box.get(:y) as Number;
            var w = box.get(:width) as Number;
            var h = box.get(:height) as Number;
            Test.assert(x >= 0 && y >= 0 && x + w <= width && y + h <= height);
            if (i != FortyTenLogic.SLOT_SUB_WINDOW) {
                // The Sub-window box is the circumscribed square of the top-right circle,
                // which extends past the semi-octagon corner and the bezel arc.
                Test.assert(_insideOctagon(box, width, height, cut));
                Test.assert(_insideCircle(box, width, height, width / 2 - 7));
                Test.assert(!_rectanglesOverlap(box, subscreen));
            }
        }

        Test.assert(boxes[FortyTenLogic.SLOT_RIGHT_1].get(:y) as Number < boxes[FortyTenLogic.SLOT_RIGHT_2].get(:y) as Number);
        Test.assert(boxes[FortyTenLogic.SLOT_RIGHT_2].get(:y) as Number < boxes[FortyTenLogic.SLOT_RIGHT_3].get(:y) as Number);

        var subWindow = boxes[FortyTenLogic.SLOT_SUB_WINDOW];
        Test.assertEqual(subWindow.get(:x) as Number, subscreen.get(:x) as Number);
        Test.assertEqual(subWindow.get(:y) as Number, subscreen.get(:y) as Number);
        Test.assertEqual(subWindow.get(:width) as Number, subscreen.get(:width) as Number);
        Test.assertEqual(subWindow.get(:height) as Number, subscreen.get(:height) as Number);

        var time = boxes[FortyTenLogic.SLOT_TIME];
        var timeCentre = (time.get(:x) as Number) + (time.get(:width) as Number) / 2;
        Test.assert(timeCentre <= width / 3);

        var row1 = boxes[FortyTenLogic.SLOT_RIGHT_1];
        var row2 = boxes[FortyTenLogic.SLOT_RIGHT_2];
        var row3 = boxes[FortyTenLogic.SLOT_RIGHT_3];
        Test.assert((row1.get(:width) as Number) >= 50);
        Test.assert(
            (row1.get(:y) as Number) >=
            (subscreen.get(:y) as Number) + (subscreen.get(:height) as Number) + 6
        );
        Test.assert((row2.get(:y) as Number) - (row1.get(:y) as Number) >= 24);
        Test.assertEqual(
            (row2.get(:y) as Number) - (row1.get(:y) as Number),
            (row3.get(:y) as Number) - (row2.get(:y) as Number)
        );

        for (var i = 0; i < boxes.size(); i++) {
            if (i == FortyTenLogic.SLOT_SUB_WINDOW) {
                continue;
            }
            for (var j = i + 1; j < boxes.size(); j++) {
                if (j == FortyTenLogic.SLOT_SUB_WINDOW) {
                    continue;
                }
                Test.assert(!_rectanglesOverlap(boxes[i], boxes[j]));
            }
        }
    }
    return true;
}
