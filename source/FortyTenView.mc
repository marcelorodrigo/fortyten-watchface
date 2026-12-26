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
            FortyTenLogic.SETTING_BOTTOM_CENTRE,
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
        _drawBezelArc(dc, snapshot);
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

    private function _drawBezelArc(dc as Dc, snapshot as Dictionary) as Void {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var cx = width / 2;
        var cy = height / 2;
        var minSide = width < height ? width : height;
        var r = minSide / 2 - 7;
        if (r < 1) {
            return;
        }
        // Symmetric bezel gauge: starts and ends at the same height, clear of the Sub-window.
        var start = 18;
        var sweep = 216;
        dc.setPenWidth(1);
        dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, start, start - sweep);
        var step = sweep / 12;
        for (var i = 0; i <= 12; i++) {
            var deg = start - step * i;
            var rad = deg * Math.PI / 180.0;
            var inner = r - 3;
            if (i % 3 == 0) {
                inner = r - 6;
            }
            var outer = r - 1;
            var x1 = Math.round(cx + inner * Math.cos(rad)).toNumber();
            var y1 = Math.round(cy - inner * Math.sin(rad)).toNumber();
            var x2 = Math.round(cx + outer * Math.cos(rad)).toNumber();
            var y2 = Math.round(cy - outer * Math.sin(rad)).toNumber();
            dc.drawLine(x1, y1, x2, y2);
        }
        var progress = FortyTenLogic.goalProgress(
            snapshot.get(:steps) as Number?,
            snapshot.get(:goal) as Number?
        );
        if (progress > 0.0) {
            dc.setPenWidth(3);
            dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, start, start - sweep * progress);
            dc.setPenWidth(1);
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
                timeX -= 7; // leave room for seconds beside the minutes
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
            _drawSubWindow(dc, box, field, snapshot);
            return;
        }

        if (slot == FortyTenLogic.SLOT_TOP_LEFT_1) {
            var text = FortyTenLogic.formatField(field, snapshot);
            if (text.length() == 0) {
                return;
            }
            var font = Graphics.FONT_SMALL;
            if (dc.getTextWidthInPixels(text, font) > width) {
                font = Graphics.FONT_TINY;
            }
            dc.drawText(
                x + width / 2,
                y + height / 2,
                font,
                text,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
            );
            dc.setPenWidth(1);
            dc.drawLine(x, y + height, x + width, y + height);
            return;
        }

        if (slot == FortyTenLogic.SLOT_TOP_LEFT_2) {
            _drawStat(
                dc,
                field,
                snapshot,
                x + 2,
                y + height / 2,
                0,
                Graphics.FONT_SMALL,
                16,
                width - 2
            );
            return;
        }

        if (slot == FortyTenLogic.SLOT_BOTTOM_LEFT) {
            _drawStat(dc, field, snapshot, x, y + height / 2, 0, Graphics.FONT_TINY, 13, 0);
            return;
        }

        if (slot == FortyTenLogic.SLOT_BOTTOM_RIGHT) {
            _drawStat(dc, field, snapshot, x + width, y + height / 2, 1, Graphics.FONT_TINY, 13, 0);
            return;
        }

        if (slot == FortyTenLogic.SLOT_BOTTOM_CENTRE) {
            _drawStat(dc, field, snapshot, x + width / 2, y + height / 2, 2, Graphics.FONT_TINY, 13, 0);
        }
    }

    // Draw an icon + value row. align: 0 = left, 1 = right, 2 = centre.
    private function _drawStat(
        dc as Dc,
        field as Number,
        snapshot as Dictionary,
        anchorX as Number,
        centerY as Number,
        align as Number,
        font as Graphics.FontType,
        iconSize as Number,
        maxWidth as Number
    ) as Void {
        if (field == FortyTenLogic.FIELD_BLANK) {
            return;
        }
        var text = FortyTenLogic.formatField(field, snapshot);
        if (text.length() == 0) {
            return;
        }
        var gap = 4;
        var textWidth = dc.getTextWidthInPixels(text, font);
        if (maxWidth > 0 && iconSize + gap + textWidth > maxWidth) {
            var tinyWidth = dc.getTextWidthInPixels(text, Graphics.FONT_TINY);
            if (tinyWidth < textWidth) {
                font = Graphics.FONT_TINY;
                textWidth = tinyWidth;
            }
        }
        var groupWidth = iconSize + gap + textWidth;
        var left = anchorX;
        if (align == 1) {
            left = anchorX - groupWidth;
        } else if (align == 2) {
            left = anchorX - groupWidth / 2;
        }
        _drawFieldIcon(dc, field, snapshot, left, centerY - iconSize / 2, iconSize);
        dc.setPenWidth(1);
        dc.drawText(
            left + iconSize + gap,
            centerY,
            font,
            text,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    private function _drawFieldIcon(
        dc as Dc,
        field as Number,
        snapshot as Dictionary,
        x as Number,
        y as Number,
        size as Number
    ) as Void {
        if (field == FortyTenLogic.FIELD_TEMPERATURE) {
            _drawWeatherIcon(
                dc,
                x,
                y,
                size,
                FortyTenLogic.weatherIcon(snapshot.get(:condition) as Number?)
            );
            return;
        }
        var cx = x + size / 2;
        var cy = y + size / 2;
        var h = size / 2;
        if (h < 1) {
            h = 1;
        }
        dc.setPenWidth(1);

        if (field == FortyTenLogic.FIELD_STEPS) {
            dc.fillEllipse(cx - h * 2 / 5, cy + h / 5, h / 4, h * 2 / 5);
            dc.fillEllipse(cx + h / 3, cy - h / 5, h / 5, h / 3);
            return;
        }
        if (field == FortyTenLogic.FIELD_HEART_RATE) {
            dc.fillCircle(cx - h / 3, cy - h / 6, h / 3);
            dc.fillCircle(cx + h / 3, cy - h / 6, h / 3);
            dc.setPenWidth(2);
            dc.drawLine(cx - h * 3 / 5, cy, cx, cy + h * 2 / 3);
            dc.drawLine(cx + h * 3 / 5, cy, cx, cy + h * 2 / 3);
            dc.setPenWidth(1);
            return;
        }
        if (field == FortyTenLogic.FIELD_BATTERY_PERCENT || field == FortyTenLogic.FIELD_BATTERY_DAYS) {
            var bw = size * 3 / 4;
            var bh = size / 2;
            var bx = x + (size - bw) / 2;
            var by = cy - bh / 2;
            dc.drawRectangle(bx, by, bw - 2, bh);
            dc.fillRectangle(bx + bw - 2, cy - bh / 4, 2, bh / 2);
            var innerW = bw - 5;
            if (innerW < 1) {
                innerW = 1;
            }
            dc.fillRectangle(bx + 2, by + 2, innerW, bh - 4);
            return;
        }
        if (field == FortyTenLogic.FIELD_DATE) {
            var cw = size - 2;
            var ch = size - 4;
            var left = x + 1;
            var top = cy - ch / 2;
            dc.drawRectangle(left, top, cw, ch);
            dc.fillRectangle(left, top, cw, 2);
            dc.drawLine(left + 2, top - 2, left + 2, top + 1);
            dc.drawLine(left + cw - 2, top - 2, left + cw - 2, top + 1);
            return;
        }
        if (field == FortyTenLogic.FIELD_SUNRISE || field == FortyTenLogic.FIELD_SUNSET) {
            dc.drawLine(cx - h, cy + h / 4, cx + h, cy + h / 4);
            dc.drawArc(cx, cy + h / 4, h * 2 / 3, Graphics.ARC_CLOCKWISE, 180, 0);
            if (field == FortyTenLogic.FIELD_SUNRISE) {
                dc.drawLine(cx, cy - h, cx - h / 3, cy - h * 2 / 3);
                dc.drawLine(cx, cy - h, cx + h / 3, cy - h * 2 / 3);
            } else {
                dc.drawLine(cx, cy + h, cx - h / 3, cy + h * 2 / 3);
                dc.drawLine(cx, cy + h, cx + h / 3, cy + h * 2 / 3);
            }
            return;
        }
        if (field == FortyTenLogic.FIELD_CALORIES) {
            dc.fillEllipse(cx, cy + h / 5, h * 2 / 5, h * 3 / 5);
            dc.setPenWidth(2);
            dc.drawLine(cx, cy + h / 3, cx + h / 3, cy - h * 4 / 5);
            dc.setPenWidth(1);
            return;
        }
        if (field == FortyTenLogic.FIELD_NOTIFICATIONS) {
            dc.drawArc(cx, cy - h / 4, h / 2, Graphics.ARC_CLOCKWISE, 180, 0);
            dc.drawLine(cx - h / 2, cy - h / 4, cx - h / 2, cy + h / 4);
            dc.drawLine(cx + h / 2, cy - h / 4, cx + h / 2, cy + h / 4);
            dc.drawLine(cx - h / 2, cy + h / 4, cx + h / 2, cy + h / 4);
            dc.fillCircle(cx, cy + h / 2, h / 5);
            return;
        }
        dc.drawCircle(cx, cy, h / 2);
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

    private function _drawSubWindow(
        dc as Dc,
        box as Dictionary,
        field as Number,
        snapshot as Dictionary
    ) as Void {
        var x = box.get(:x) as Number;
        var y = box.get(:y) as Number;
        var width = box.get(:width) as Number;
        var height = box.get(:height) as Number;
        var cx = x + width / 2;
        var cy = y + height / 2;
        var side = width < height ? width : height;
        var r = side / 2 - 5;
        if (r < 1) {
            r = 1;
        }
        dc.setPenWidth(1);
        dc.drawCircle(cx, cy, r);
        if (field == FortyTenLogic.FIELD_BLANK) {
            return;
        }
        if (field == FortyTenLogic.FIELD_GOAL_RING) {
            _drawGoalRing(dc, cx, cy, r, snapshot);
            return;
        }
        var text = FortyTenLogic.formatField(field, snapshot);
        if (text.length() == 0) {
            return;
        }
        if (field == FortyTenLogic.FIELD_DATE || field == FortyTenLogic.FIELD_TIME) {
            dc.drawText(
                cx,
                cy,
                Graphics.FONT_TINY,
                text,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
            );
            return;
        }
        var iconSize = 14;
        if (iconSize > r) {
            iconSize = r;
        }
        _drawFieldIcon(dc, field, snapshot, cx - iconSize / 2, cy - 11, iconSize);
        dc.setPenWidth(1);
        dc.drawText(
            cx,
            cy + 6,
            Graphics.FONT_TINY,
            text,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    private function _drawGoalRing(
        dc as Dc,
        cx as Number,
        cy as Number,
        outerRadius as Number,
        snapshot as Dictionary
    ) as Void {
        var steps = snapshot.get(:steps) as Number?;
        var goal = snapshot.get(:goal) as Number?;
        var ring = outerRadius - 4;
        if (ring < 1) {
            ring = 1;
        }
        dc.setPenWidth(1);
        dc.drawCircle(cx, cy, ring);
        var progress = FortyTenLogic.goalProgress(steps, goal);
        if (progress > 0.0) {
            dc.setPenWidth(3);
            dc.drawArc(cx, cy, ring, Graphics.ARC_CLOCKWISE, 90, 90.0 - 360.0 * progress);
            dc.setPenWidth(1);
        }
        dc.drawText(
            cx,
            cy - 8,
            Graphics.FONT_XTINY,
            "GOAL",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
        dc.drawText(
            cx,
            cy + 4,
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
