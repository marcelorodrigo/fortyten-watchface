import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Weather;

class FortyTenView extends WatchUi.WatchFace {
    private var _boxes as Array<Dictionary> = [];
    private var _fields as Array<Number> = [];
    private var _secondsBox as Dictionary? = null;
    private var _showSeconds as Boolean = false;
    private var _ink as Number = Graphics.COLOR_WHITE;
    private var _background as Number = Graphics.COLOR_BLACK;
    private var _timeFont as FontResource;
    private var _dataCache as Dictionary? = null;
    private var _cacheKey as Number? = null;

    function initialize() {
        WatchFace.initialize();
        _timeFont = WatchUi.loadResource(Rez.Fonts.TimeDigits) as FontResource;
        _fields = FortyTenLogic.defaultFields();
    }

    function onLayout(dc as Dc) as Void {
        var subscreen = _subscreenBox();
        _boxes = FortyTenLogic.slotBoxes(dc.getWidth(), dc.getHeight(), subscreen);
        _secondsBox = FortyTenLogic.secondsBox(dc.getWidth(), dc.getHeight(), subscreen);
    }

    private function _subscreenBox() as Dictionary? {
        var subscreen = WatchUi.getSubscreen();
        if (subscreen == null) {
            return null;
        }
        var x = subscreen.x;
        var y = subscreen.y;
        if (x == null || y == null) {
            return null;
        }
        return {:x => x, :y => y, :width => subscreen.width, :height => subscreen.height};
    }

    private function _readSnapshot() as Dictionary {
        var now = Time.now();
        var clock = System.getClockTime();
        var date = Gregorian.info(now, Time.FORMAT_SHORT);
        var data = _readCachedData(now.value() / 60, _needsSun());
        var stats = System.getSystemStats();
        var deviceSettings = System.getDeviceSettings();
        return {
            :hour => clock.hour,
            :minute => clock.min,
            :second => clock.sec,
            :dayOfWeek => date.day_of_week as Number,
            :day => date.day,
            :month => date.month as Number,
            :steps => data.get(:steps),
            :goal => data.get(:goal),
            :heartRate => data.get(:heartRate),
            :battery => stats.battery,
            :batteryDays => stats.batteryInDays,
            :calories => data.get(:calories),
            :notifications => deviceSettings.notificationCount,
            :temperature => data.get(:temperature),
            :condition => data.get(:condition),
            :sunriseHour => data.get(:sunriseHour),
            :sunriseMinute => data.get(:sunriseMinute),
            :sunsetHour => data.get(:sunsetHour),
            :sunsetMinute => data.get(:sunsetMinute)
        };
    }

    private function _needsSun() as Boolean {
        for (var i = 0; i < _fields.size(); i++) {
            var field = _fields[i];
            if (field == FortyTenLogic.FIELD_SUNRISE || field == FortyTenLogic.FIELD_SUNSET) {
                return true;
            }
        }
        return false;
    }

    // Cached per minute; cleared on wrist raise and refreshed on minute ticks.
    private function _readCachedData(minute as Number, needsSun as Boolean) as Dictionary {
        var key = FortyTenLogic.dataCacheKey(minute, needsSun);
        if (!FortyTenLogic.shouldRefreshCache(_cacheKey, key)) {
            return _dataCache as Dictionary;
        }
        var info = ActivityMonitor.getInfo();
        var weather = _readWeather();
        var sun = _readSunTimes(needsSun);
        var data = {
            :steps => info.steps,
            :goal => info.stepGoal,
            :heartRate => _readHeartRate(),
            :calories => info.calories,
            :temperature => weather.get(:temperature),
            :condition => weather.get(:condition),
            :sunriseHour => sun.get(:sunriseHour),
            :sunriseMinute => sun.get(:sunriseMinute),
            :sunsetHour => sun.get(:sunsetHour),
            :sunsetMinute => sun.get(:sunsetMinute)
        };
        _cacheKey = key;
        _dataCache = data;
        return data;
    }

    private function _readWeather() as Dictionary {
        var conditions = Weather.getCurrentConditions();
        if (conditions == null) {
            return {:temperature => null, :condition => null};
        }
        return {:temperature => conditions.temperature, :condition => conditions.condition};
    }

    private function _readSunTimes(needed as Boolean) as Dictionary {
        var result = {
            :sunriseHour => null,
            :sunriseMinute => null,
            :sunsetHour => null,
            :sunsetMinute => null
        };
        if (!needed) {
            return result;
        }
        var positionInfo = Position.getInfo();
        if (positionInfo == null) {
            return result;
        }
        var location = positionInfo.position;
        if (location == null) {
            return result;
        }
        var now = Time.now();
        var sunrise = _sunTime(Weather.getSunrise(location, now));
        result.put(:sunriseHour, sunrise[0]);
        result.put(:sunriseMinute, sunrise[1]);
        var sunset = _sunTime(Weather.getSunset(location, now));
        result.put(:sunsetHour, sunset[0]);
        result.put(:sunsetMinute, sunset[1]);
        return result;
    }

    private function _sunTime(moment as Time.Moment?) as Array<Number?> {
        if (moment == null) {
            return [null, null];
        }
        var info = Gregorian.info(moment, Time.FORMAT_SHORT);
        return [info.hour, info.min];
    }

    private function _readHeartRate() as Number? {
        var iterator = ActivityMonitor.getHeartRateHistory(1, true);
        var sample = iterator.next();
        while (sample != null) {
            var heartRate = sample.heartRate;
            if (heartRate != null && heartRate > 0 && heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
                return heartRate;
            }
            sample = iterator.next();
        }
        return null;
    }

    private function _readSettings() as Dictionary {
        var keys = [
            FortyTenLogic.SETTING_TOP_LEFT_1,
            FortyTenLogic.SETTING_TOP_LEFT_2,
            FortyTenLogic.SETTING_BOTTOM_LEFT,
            FortyTenLogic.SETTING_BOTTOM_RIGHT,
            FortyTenLogic.SETTING_SUB_WINDOW,
            FortyTenLogic.SETTING_THEME,
            FortyTenLogic.SETTING_SECONDS
        ];
        var settings = {};
        for (var i = 0; i < keys.size(); i++) {
            var key = keys[i] as String;
            settings.put(key, Application.Properties.getValue(key));
        }
        return settings;
    }

    function onUpdate(dc as Dc) as Void {
        var settings = _readSettings();
        _fields = FortyTenLogic.resolveFields(settings);
        _showSeconds = FortyTenLogic.resolveSeconds(settings);
        _applyTheme(FortyTenLogic.resolveTheme(settings));
        var snapshot = _readSnapshot();
        dc.clearClip();
        dc.setColor(_ink, _background);
        dc.clear();
        dc.setPenWidth(1);
        for (var i = 0; i < _boxes.size() && i < _fields.size(); i++) {
            _drawSlot(dc, i, _boxes[i], _fields[i], snapshot);
        }
        if (_showSeconds) {
            _drawSeconds(dc, snapshot.get(:second) as Number?);
        }
    }

    function onPartialUpdate(dc as Dc) as Void {
        if (!_showSeconds) {
            return;
        }
        var box = _secondsBox;
        if (box == null) {
            return;
        }
        var x = box.get(:x) as Number;
        var y = box.get(:y) as Number;
        var width = box.get(:width) as Number;
        var height = box.get(:height) as Number;
        dc.setClip(x, y, width, height);
        dc.setColor(_background, _background);
        dc.fillRectangle(x, y, width, height);
        dc.setColor(_ink, _background);
        _drawSeconds(dc, System.getClockTime().sec);
    }

    private function _drawSeconds(dc as Dc, second as Number?) as Void {
        var box = _secondsBox;
        if (box == null) {
            return;
        }
        var x = box.get(:x) as Number;
        var y = box.get(:y) as Number;
        var width = box.get(:width) as Number;
        var height = box.get(:height) as Number;
        dc.drawText(
            x + width / 2,
            y + height / 2,
            Graphics.FONT_TINY,
            FortyTenLogic.formatSeconds(second),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    private function _applyTheme(theme as Number) as Void {
        if (theme == FortyTenLogic.THEME_INVERTED) {
            _ink = Graphics.COLOR_BLACK;
            _background = Graphics.COLOR_WHITE;
        } else {
            _ink = Graphics.COLOR_WHITE;
            _background = Graphics.COLOR_BLACK;
        }
    }

    private function _drawSlot(dc as Dc, slot as Number, box as Dictionary, field as Number, snapshot as Dictionary) as Void {
        var x = box.get(:x) as Number;
        var y = box.get(:y) as Number;
        var width = box.get(:width) as Number;
        var height = box.get(:height) as Number;

        if (slot == FortyTenLogic.SLOT_CENTRE) {
            var timeText = FortyTenLogic.formatField(field, snapshot);
            var timeX = x + width / 2;
            if (_showSeconds && field == FortyTenLogic.FIELD_TIME) {
                timeX -= width / 32; // leave room for seconds beside the minutes
            }
            if (field == FortyTenLogic.FIELD_TIME && timeText != FortyTenLogic.PLACEHOLDER_TIME) {
                dc.drawText(
                    timeX,
                    y + height / 2,
                    _timeFont,
                    timeText,
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
                );
            } else {
                dc.drawText(
                    timeX,
                    y + height / 2,
                    Graphics.FONT_NUMBER_HOT,
                    timeText,
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
                );
            }
            return;
        }

        if (slot == FortyTenLogic.SLOT_SUB_WINDOW) {
            if (field == FortyTenLogic.FIELD_GOAL_RING) {
                _drawGoalRing(dc, x, y, width, height, snapshot);
            } else {
                dc.drawText(
                    x + width / 2,
                    y + height / 2,
                    Graphics.FONT_SMALL,
                    FortyTenLogic.formatField(field, snapshot),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
                );
            }
            return;
        }

        if (field == FortyTenLogic.FIELD_TEMPERATURE) {
            var iconSize = height - 4;
            if (iconSize < 8) {
                iconSize = 8;
            }
            _drawWeatherIcon(
                dc,
                x,
                y + (height - iconSize) / 2,
                iconSize,
                FortyTenLogic.weatherIcon(snapshot.get(:condition) as Number?)
            );
            dc.drawText(
                x + iconSize + 3,
                y + height / 2,
                Graphics.FONT_SMALL,
                FortyTenLogic.formatField(field, snapshot),
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
            );
            return;
        }

        var text = FortyTenLogic.formatField(field, snapshot);
        if (text.length() == 0) {
            return;
        }
        if (slot == FortyTenLogic.SLOT_BOTTOM_RIGHT) {
            dc.drawText(
                x + width,
                y + height / 2,
                Graphics.FONT_SMALL,
                text,
                Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER
            );
        } else {
            dc.drawText(
                x,
                y + height / 2,
                Graphics.FONT_SMALL,
                text,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
            );
        }
    }

    private function _drawWeatherIcon(
        dc as Dc,
        x as Number,
        y as Number,
        size as Number,
        kind as Number
    ) as Void {
        var cx = x + size / 2;
        var cy = y + size / 2;
        var r = size / 5;
        if (r < 1) {
            r = 1;
        }
        if (kind == FortyTenLogic.WEATHER_ICON_SUN) {
            dc.drawCircle(cx, cy, r);
            _drawSunRays(dc, cx, cy, size);
            return;
        }
        if (kind == FortyTenLogic.WEATHER_ICON_PARTLY_CLOUDY) {
            dc.drawCircle(cx - r, cy - r, r);
            _drawCloud(dc, cx + r / 2, cy + r / 2, r);
            return;
        }
        if (kind == FortyTenLogic.WEATHER_ICON_CLOUDY) {
            _drawCloud(dc, cx, cy, r);
            return;
        }
        if (kind == FortyTenLogic.WEATHER_ICON_RAIN) {
            _drawCloud(dc, cx, cy - r / 2, r);
            dc.drawLine(cx - r, cy + r, cx - r - 1, cy + r * 2);
            dc.drawLine(cx + r, cy + r, cx + r - 1, cy + r * 2);
            return;
        }
        if (kind == FortyTenLogic.WEATHER_ICON_SNOW) {
            _drawCloud(dc, cx, cy - r / 2, r);
            var flakeY = cy + r;
            dc.drawLine(cx - r - 1, flakeY, cx - r + 1, flakeY);
            dc.drawLine(cx - r, flakeY - 1, cx - r, flakeY + 1);
            dc.drawLine(cx + r - 1, flakeY, cx + r + 1, flakeY);
            dc.drawLine(cx + r, flakeY - 1, cx + r, flakeY + 1);
            return;
        }
        if (kind == FortyTenLogic.WEATHER_ICON_STORM) {
            _drawCloud(dc, cx, cy - r / 2, r);
            dc.drawLine(cx + 1, cy + r, cx - 1, cy + r + r / 2);
            dc.drawLine(cx - 1, cy + r + r / 2, cx + 1, cy + r + r / 2);
            dc.drawLine(cx + 1, cy + r + r / 2, cx - 1, cy + r * 2);
            return;
        }
        if (kind == FortyTenLogic.WEATHER_ICON_WIND) {
            var half = size / 2 - 1;
            dc.drawLine(cx - half, cy - r, cx + half / 2, cy - r);
            dc.drawLine(cx - half / 2, cy, cx + half, cy);
            dc.drawLine(cx - half, cy + r, cx + half / 2, cy + r);
            return;
        }
        if (kind == FortyTenLogic.WEATHER_ICON_FOG) {
            var half = size / 2 - 1;
            dc.drawLine(cx - half, cy - r, cx + half, cy - r);
            dc.drawLine(cx - half, cy, cx + half / 2, cy);
            dc.drawLine(cx - half / 2, cy + r, cx + half, cy + r);
            return;
        }
        dc.drawCircle(cx, cy, r);
    }

    private function _drawSunRays(
        dc as Dc,
        cx as Number,
        cy as Number,
        size as Number
    ) as Void {
        var inner = size / 2 - 1;
        var ray = size / 6;
        if (ray < 1) {
            ray = 1;
        }
        if (inner > ray) {
            dc.drawLine(cx, cy - inner, cx, cy - inner + ray);
            dc.drawLine(cx, cy + inner, cx, cy + inner - ray);
            dc.drawLine(cx - inner, cy, cx - inner + ray, cy);
            dc.drawLine(cx + inner, cy, cx + inner - ray, cy);
        }
    }

    private function _drawCloud(dc as Dc, cx as Number, cy as Number, r as Number) as Void {
        dc.drawCircle(cx - r, cy, r);
        dc.drawCircle(cx + r, cy, r);
        dc.drawCircle(cx, cy - r / 2, r);
    }

    private function _drawGoalRing(
        dc as Dc,
        x as Number,
        y as Number,
        width as Number,
        height as Number,
        snapshot as Dictionary
    ) as Void {
        var steps = snapshot.get(:steps) as Number?;
        var goal = snapshot.get(:goal) as Number?;
        var cx = x + width / 2;
        var cy = y + height / 2;
        var side = width < height ? width : height;
        var r = side / 2 - 2;
        if (r < 1) {
            r = 1;
        }
        dc.setPenWidth(3);
        var progress = FortyTenLogic.goalProgress(steps, goal);
        if (progress > 0.0) {
            dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, 90, 90.0 - 360.0 * progress);
        }
        dc.setPenWidth(1);
        dc.drawText(
            cx,
            cy,
            Graphics.FONT_TINY,
            FortyTenLogic.formatGoalPercent(steps, goal),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    function onEnterSleep() as Void {
        // No timers or animations are started; Low Power redraws arrive once per minute.
    }

    function onExitSleep() as Void {
        _cacheKey = null;
        _readCachedData(Time.now().value() / 60, _needsSun());
        WatchUi.requestUpdate();
    }
}
