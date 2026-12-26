import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class FortyTenView extends WatchUi.WatchFace {
    private var _boxes as Array<Dictionary> = [];
    private var _fields as Array<Number> = [];
    private var _ink as Number = Graphics.COLOR_WHITE;
    private var _background as Number = Graphics.COLOR_BLACK;
    private var _timeFont as FontResource;

    function initialize() {
        WatchFace.initialize();
        _timeFont = WatchUi.loadResource(Rez.Fonts.TimeDigits) as FontResource;
        _fields = FortyTenLogic.defaultFields();
    }

    function onLayout(dc as Dc) as Void {
        _boxes = FortyTenLogic.slotBoxes(dc.getWidth(), dc.getHeight(), _subscreenBox());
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
        var clock = System.getClockTime();
        var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var info = ActivityMonitor.getInfo();
        var stats = System.getSystemStats();
        var deviceSettings = System.getDeviceSettings();
        return {
            :hour => clock.hour,
            :minute => clock.min,
            :second => clock.sec,
            :dayOfWeek => date.day_of_week as Number,
            :day => date.day,
            :month => date.month as Number,
            :steps => info.steps,
            :goal => info.stepGoal,
            :heartRate => _readHeartRate(),
            :battery => stats.battery,
            :batteryDays => stats.batteryInDays,
            :calories => info.calories,
            :notifications => deviceSettings.notificationCount
        };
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
        var settings = {};
        settings.put(
            FortyTenLogic.SETTING_TOP_LEFT_1,
            Application.Properties.getValue(FortyTenLogic.SETTING_TOP_LEFT_1)
        );
        settings.put(
            FortyTenLogic.SETTING_TOP_LEFT_2,
            Application.Properties.getValue(FortyTenLogic.SETTING_TOP_LEFT_2)
        );
        settings.put(
            FortyTenLogic.SETTING_BOTTOM_LEFT,
            Application.Properties.getValue(FortyTenLogic.SETTING_BOTTOM_LEFT)
        );
        settings.put(
            FortyTenLogic.SETTING_BOTTOM_RIGHT,
            Application.Properties.getValue(FortyTenLogic.SETTING_BOTTOM_RIGHT)
        );
        settings.put(
            FortyTenLogic.SETTING_SUB_WINDOW,
            Application.Properties.getValue(FortyTenLogic.SETTING_SUB_WINDOW)
        );
        return settings;
    }

    function onUpdate(dc as Dc) as Void {
        _fields = FortyTenLogic.resolveFields(_readSettings());
        var snapshot = _readSnapshot();
        dc.setColor(_ink, _background);
        dc.clear();
        dc.setPenWidth(1);
        for (var i = 0; i < _boxes.size() && i < _fields.size(); i++) {
            _drawSlot(dc, i, _boxes[i], _fields[i], snapshot);
        }
    }

    private function _drawSlot(dc as Dc, slot as Number, box as Dictionary, field as Number, snapshot as Dictionary) as Void {
        var x = box.get(:x) as Number;
        var y = box.get(:y) as Number;
        var width = box.get(:width) as Number;
        var height = box.get(:height) as Number;

        if (slot == FortyTenLogic.SLOT_CENTRE) {
            var timeText = FortyTenLogic.formatField(field, snapshot);
            if (field == FortyTenLogic.FIELD_TIME && timeText != FortyTenLogic.PLACEHOLDER_TIME) {
                dc.drawText(
                    x + width / 2,
                    y + height / 2,
                    _timeFont,
                    timeText,
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
                );
            } else {
                dc.drawText(
                    x + width / 2,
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
            _drawWeatherIcon(dc, x, y + (height - iconSize) / 2, iconSize);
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

    private function _drawWeatherIcon(dc as Dc, x as Number, y as Number, size as Number) as Void {
        var cx = x + size / 2;
        var cy = y + size / 2;
        var r = size / 5;
        if (r < 1) {
            r = 1;
        }
        dc.drawCircle(cx, cy, r);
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
    }

    function onExitSleep() as Void {
    }
}
