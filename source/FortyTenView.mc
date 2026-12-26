import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class FortyTenView extends WatchUi.WatchFace {
    private var _subscreen as Graphics.BoundingBox?;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        _subscreen = WatchUi.getSubscreen();
    }

    function onUpdate(dc as Dc) as Void {
        var clock = System.getClockTime();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, dc.getHeight() / 2, Graphics.FONT_NUMBER_HOT,
            Lang.format("$1$:$2$", [clock.hour, clock.min.format("%02d")]),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function onEnterSleep() as Void {
    }

    function onExitSleep() as Void {
    }
}
