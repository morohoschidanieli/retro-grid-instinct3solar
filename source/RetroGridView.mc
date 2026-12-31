import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

class RetroGridView extends WatchUi.WatchFace {
    // Benzile ecranului (176 x 176)
    const LINE1 = 71;
    const LINE2 = 119;
    const COL1 = 65;
    const COL2 = 111;

    // Segmentele aprinse pentru 0-9: biti A B C D E F G
    const SEGS = [0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x6F];

    // Secundele mici
    const SEC_X = 141;
    const SEC_Y = 90;
    const SEC_W = 13;
    const SEC_H = 23;

    var mFontS;
    var mFontM;
    var mFontL;
    var mFontX;
    var mFg = Graphics.COLOR_BLACK;
    var mBg = Graphics.COLOR_WHITE;
    var mAwake = true;
    var mPartialOk = true;
    var mSecShown = false;

    var mTop = [1, 2, 15];
    var mCells = [6, 5, 12];
    var mLayout = 0;
    var mCircle = 22;
    var mRing = 1;
    var mSeconds = 0;
    var mEco = 1;
    var mSaving = false;
    var mH24 = true;
    var mCheckedAt = -1;
    var mMoonKey = -1;
    var mMoonFrom = [];
    var mMoonTo = [];
    var mHours = 0;
    var mZero = false;
    var mSwapCircle = true;
    var mThick = 1;
    var mGhost = true;
    var mLines = true;
    var mDetails = true;
    var mRo = true;
    var mIcons = false;

    function initialize() {
        WatchFace.initialize();
        loadSettings();
    }

    function loadSettings() {
        mTop = [Settings.get("Top1", 1), Settings.get("Top2", 2), Settings.get("Top3", 15)];
        mCells = [Settings.get("Cell1", 6), Settings.get("Cell2", 5), Settings.get("Cell3", 12)];
        mLayout = Settings.get("Layout", 0);
        mCircle = Settings.get("Circle", 22);
        mRing = Settings.get("Ring", 1);
        mSeconds = Settings.get("Seconds", 0);
        mEco = Settings.get("Eco", 1);
        mHours = Settings.get("Hours", 0);
        mZero = Settings.get("Zero", 1) == 1;
        var dark = Settings.get("Theme", 0) == 1;
        mFg = dark ? Graphics.COLOR_WHITE : Graphics.COLOR_BLACK;
        mBg = dark ? Graphics.COLOR_BLACK : Graphics.COLOR_WHITE;
        mSwapCircle = Settings.get("CircleTheme", 0) == 0;
        mThick = Settings.get("Thick", 1);
        mGhost = Settings.get("Ghost", 1) == 1;
        mLines = Settings.get("Lines", 1) == 1;
        mDetails = Settings.get("Details", 1) == 1;
        Fields.mShort = Settings.get("Short", 0) == 1;
        mRo = Settings.isRomanian();
        mIcons = Settings.get("Labels", 0) == 1;
        mPartialOk = true;
        mCheckedAt = -1;
        mMoonKey = -1;
        Fields.clearCache();
    }

    function loadFonts() {
        if (mFontS == null) {
            mFontS = WatchUi.loadResource(Rez.Fonts.FontS);
            mFontM = WatchUi.loadResource(Rez.Fonts.FontM);
            mFontL = WatchUi.loadResource(Rez.Fonts.FontL);
        }
        // Fontul mare e folosit doar de aranjarea cu o singura valoare
        if (mLayout == 4) {
            if (mFontX == null) {
                mFontX = WatchUi.loadResource(Rez.Fonts.FontX);
            }
        } else {
            mFontX = null;
        }
    }

    // Elibereaza memoria cat timp sunt deschise setarile
    function unload() {
        mFontS = null;
        mFontM = null;
        mFontL = null;
        mFontX = null;
        mMoonKey = -1;
        mMoonFrom = [];
        mMoonTo = [];
        Fields.clearCache();
    }

    function onExitSleep() {
        mAwake = true;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() {
        mAwake = false;
        WatchUi.requestUpdate();
    }

    function stopPartial() {
        mPartialOk = false;
        WatchUi.requestUpdate();
    }

    // ---- Desenare completa ----

    function onUpdate(dc) {
        loadFonts();
        checkSystem();
        dc.clearClip();
        dc.setColor(mFg, mBg);
        dc.clear();

        if (mLines) {
            dc.fillRectangle(0, LINE1, 176, 1);
            dc.fillRectangle(0, LINE2, 176, 1);
        }

        drawTop(dc);
        drawTime(dc);
        drawBottom(dc);
        drawCircle(dc); // ultimul, ca sa acopere tot ce intra in cerc
    }

    // O data pe minut: formatul orei si daca trebuie economisita bateria
    function checkSystem() {
        var minute = System.getClockTime().min;
        if (minute == mCheckedAt) {
            return;
        }
        mCheckedAt = minute;
        mH24 = mHours == 0 ? System.getDeviceSettings().is24Hour : mHours == 1;
        mSaving = mEco == 2 || (mEco == 1 && System.getSystemStats().battery < 20);
        Fields.mSaving = mSaving;
    }

    function drawTop(dc) {
        var fonts = [mFontM, mFontL, mFontM];
        var ys = [13, 34, 56];
        var widths = [58, 76, 78];
        for (var i = 0; i < 3; i++) {
            var f = Fields.get(mTop[i], mRo);
            var icon = f[3];
            var value = f[1];
            if (value.length() == 0) {
                continue;
            }
            if (mTop[i] == Fields.WEATHER && f[2].length() > 0) {
                // Minima si maxima apar doar daca incap pe rand
                var full = value + " " + f[2];
                if (dc.getTextWidthInPixels(full, mFontS) <= widths[i] - 16) {
                    value = full;
                }
            }
            if (icon.length() == 0 && mTop[i] > 4) {
                value = f[0] + " " + value; // fara pictograma: punem eticheta
            }
            var room = widths[i] - (icon.length() > 0 ? 16 : 0);
            var font = fit(dc, value, fonts[i], room);
            value = trim(dc, value, font, room);
            var w = dc.getTextWidthInPixels(value, font);
            var x = 62 - w / 2;
            if (icon.length() > 0) {
                x += 8;
                drawText(dc, x - 9, ys[i], mFontM, icon);
            }
            drawText(dc, x + w / 2, ys[i], font, value);
        }
    }

    // Aranjare jos: 0 = 3 coloane, 1 = 2 coloane, 2 = 3 randuri, 3 = 2 randuri, 4 = 1 rand
    function drawBottom(dc) {
        if (mLayout == 1) {
            if (mLines) {
                dc.fillRectangle(88, LINE2, 1, 176 - LINE2);
            }
            drawCell(dc, mCells[0], 47, 52, 74);
            drawCell(dc, mCells[1], 130, 125, 74);
        } else if (mLayout == 2) {
            if (mLines) {
                dc.fillRectangle(0, 138, 176, 1);
                dc.fillRectangle(0, 156, 176, 1);
            }
            drawRow(dc, mCells[0], 129, 22, mFontM);
            drawRow(dc, mCells[1], 147, 22, mFontM);
            drawRow(dc, mCells[2], 165, 36, mFontM);
        } else if (mLayout == 3) {
            if (mLines) {
                dc.fillRectangle(0, 147, 176, 1);
            }
            drawRow(dc, mCells[0], 134, 22, mFontL);
            drawRow(dc, mCells[1], 160, 32, mFontL);
        } else if (mLayout == 4) {
            drawBig(dc, mCells[0]);
        } else {
            if (mLines) {
                dc.fillRectangle(COL1, LINE2, 1, 176 - LINE2);
                dc.fillRectangle(COL2, LINE2, 1, 176 - LINE2);
            }
            drawCell(dc, mCells[0], 38, 45, 50);
            drawCell(dc, mCells[1], 88, 88, 43);
            drawCell(dc, mCells[2], 137, 131, 50);
        }
    }

    // Un rand: eticheta in stanga, valoarea si unitatea in dreapta
    function drawRow(dc, id, cy, left, font) {
        var f = Fields.get(id, mRo);
        if (f[1].length() == 0) {
            return;
        }
        var right = 176 - left;
        var name = label(id, f);
        dc.drawText(left, cy, labelFont(name), name,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        if (mDetails && f[2].length() > 0) {
            dc.drawText(right, cy, mFontS, f[2],
                Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
            right -= dc.getTextWidthInPixels(f[2], mFontS) + 4;
        }
        var used = fit(dc, f[1], font, 80);
        dc.drawText(right, cy, used, f[1],
            Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        if (mDetails && f[2].length() == 0 && f[4] != null) {
            // Bara apare doar daca are loc intre eticheta si valoare
            var from = left + dc.getTextWidthInPixels(name, labelFont(name)) + 4;
            var to = right - dc.getTextWidthInPixels(f[1], used) - 4;
            if (to - from >= 29) {
                drawBar(dc, (from + to) / 2, cy, f[4]);
            }
        }
    }

    // Un singur camp, cu cifre mari
    function drawBig(dc, id) {
        var f = Fields.get(id, mRo);
        if (f[1].length() == 0) {
            return;
        }
        var bar = mDetails && f[2].length() == 0 && f[4] != null;
        var low = mDetails && (bar || f[2].length() > 0);
        var name = label(id, f);
        drawText(dc, 88, low ? 127 : 129, labelFont(name), name);
        drawText(dc, 88, low ? 146 : 151, fit(dc, f[1], mFontX, 120), f[1]);
        if (bar) {
            drawBar(dc, 88, 167, f[4]);
        } else if (low) {
            drawText(dc, 88, 167, mFontS, f[2]);
        }
    }

    function drawCell(dc, id, cx, cxLow, width) {
        var f = Fields.get(id, mRo);
        if (f[1].length() == 0) {
            return;
        }
        var bar = mDetails && f[2].length() == 0 && f[4] != null;
        var low = mDetails && (bar || f[2].length() > 0);
        var name = label(id, f);
        drawText(dc, cx, low ? 128 : 130, labelFont(name), name);
        var font = fit(dc, f[1], mFontL, width);
        drawText(dc, cx, low ? 145 : 147, font, trim(dc, f[1], font, width));
        if (bar) {
            drawBar(dc, cxLow, 163, f[4]);
        } else if (low) {
            drawText(dc, cxLow, 163, mFontS, f[2]);
        }
    }

    // Cinci patratele, ca in design
    function drawBar(dc, cx, cy, value) {
        var x = cx - 14;
        var full = (value * 5 + 0.001).toNumber();
        for (var i = 0; i < 5; i++) {
            if (i < full) {
                dc.fillRectangle(x + i * 6, cy - 4, 5, 8);
            } else {
                dc.drawRectangle(x + i * 6, cy - 4, 5, 8);
            }
        }
    }

    function drawText(dc, cx, cy, font, s) {
        dc.drawText(cx, cy, font, s,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Eticheta unui camp: textul sau, daca e ales asa, pictograma lui.
    // Campurile de mai jos raman text, altfel ar arata la fel ca altele
    // (de ex. pasi si pasi ramasi).
    const TEXT_ONLY = [7, 25, 26, 30, 37, 54, 55, 57, 61];

    function label(id, f) {
        if (!mIcons || TEXT_ONLY.indexOf(id) >= 0) {
            return f[0];
        }
        if ((id >= 1 && id <= 4) || id == 60) {
            return "k";
        }
        return f[3].length() > 0 ? f[3] : f[0];
    }

    // Pictogramele sunt litere mici si exista doar in fontul mediu
    function labelFont(s) {
        return s.length() == 1 && s.equals(s.toLower()) ? mFontM : mFontS;
    }

    // Taie textele prea lungi (de ex. statusul de antrenament)
    function trim(dc, s, font, width) {
        while (s.length() > 1 && dc.getTextWidthInPixels(s, font) > width) {
            s = s.substring(0, s.length() - 1);
        }
        return s;
    }

    // Cel mai mare font care incape
    function fit(dc, s, font, width) {
        if (dc.getTextWidthInPixels(s, font) <= width) {
            return font;
        }
        if (font == mFontX && dc.getTextWidthInPixels(s, mFontL) <= width) {
            return mFontL;
        }
        if (font != mFontM && dc.getTextWidthInPixels(s, mFontM) <= width) {
            return mFontM;
        }
        return mFontS;
    }

    // ---- Ora ----

    function drawTime(dc) {
        var clock = System.getClockTime();
        var h24 = mH24;
        var h = clock.hour;
        if (!h24) {
            h = h % 12;
            if (h == 0) {
                h = 12;
            }
        }
        mSecShown = mSeconds != 2 && (mAwake || (mSeconds == 0 && mPartialOk && !mSaving));

        var side = mSecShown || !h24;
        // Inelul cercului coboara pana la y = 77, deci cifrele incep sub el
        var w = side ? 25 : 32;
        var gap = side ? 4 : 6;
        var x = side ? 6 : 9;
        var y = 78;
        var hh = 35;
        var t = 3 + mThick * 2;

        var tens = h / 10;
        drawDigit(dc, x, y, w, hh, t, (tens == 0 && !mZero) ? -1 : tens);
        x += w + gap;
        drawDigit(dc, x, y, w, hh, t, h % 10);
        x += w + gap;
        dc.fillRectangle(x, y + 9, 5, 5);
        dc.fillRectangle(x, y + 21, 5, 5);
        x += 5 + gap;
        drawDigit(dc, x, y, w, hh, t, clock.min / 10);
        x += w + gap;
        drawDigit(dc, x, y, w, hh, t, clock.min % 10);

        if (!h24) {
            drawText(dc, 157, 82, mFontS, clock.hour < 12 ? "AM" : "PM");
        }
        if (mSecShown) {
            dc.fillRectangle(135, SEC_Y + 6, 2, 3);
            dc.fillRectangle(135, SEC_Y + 14, 2, 3);
            drawSeconds(dc, clock.sec);
        }
    }

    function drawSeconds(dc, sec) {
        drawDigit(dc, SEC_X, SEC_Y, SEC_W, SEC_H, 3, sec / 10);
        drawDigit(dc, SEC_X + SEC_W + 3, SEC_Y, SEC_W, SEC_H, 3, sec % 10);
    }

    // Se cheama in fiecare secunda cand ceasul e in repaus: doar secundele
    function onPartialUpdate(dc) {
        if (!mSecShown || mSeconds != 0) {
            return;
        }
        var sec = System.getClockTime().sec;
        var both = sec % 10 == 0;
        var x = both ? SEC_X : SEC_X + SEC_W + 3;
        dc.setClip(x, SEC_Y, SEC_X + 2 * SEC_W + 4 - x, SEC_H + 1);
        dc.setColor(mFg, mBg);
        dc.clear();
        if (both) {
            drawDigit(dc, SEC_X, SEC_Y, SEC_W, SEC_H, 3, sec / 10);
        }
        drawDigit(dc, SEC_X + SEC_W + 3, SEC_Y, SEC_W, SEC_H, 3, sec % 10);
        dc.clearClip();
    }

    // O cifra cu 7 segmente, imbinate in unghi ca la un LCD; n = -1 inseamna goala
    function drawDigit(dc, x, y, w, h, t, n) {
        var bits = n < 0 ? 0 : SEGS[n];
        var r = t / 2;
        var mid = y + h / 2;
        var right = x + w - 1;
        var bot = y + h - 1;
        var dot = DOT;
        var off = (dot - 1) / 2;

        if ((bits & 0x01) != 0) {
            for (var i = 0; i < t; i++) {
                dc.fillRectangle(x + i + 1, y + i, w - 2 * i - 2, 1);
            }
        } else {
            ghostH(dc, x, w, y + r - off, r, dot);
        }
        if ((bits & 0x08) != 0) {
            for (var i = 0; i < t; i++) {
                dc.fillRectangle(x + i + 1, bot - i, w - 2 * i - 2, 1);
            }
        } else {
            ghostH(dc, x, w, bot - r + off - dot + 1, r, dot);
        }
        if ((bits & 0x40) != 0) {
            for (var k = -r; k <= r; k++) {
                var a = r + 1 + (k < 0 ? -k : k);
                dc.fillRectangle(x + a, mid + k, w - 2 * a, 1);
            }
        } else {
            ghostH(dc, x, w, mid - dot / 2, r, dot);
        }
        segV(dc, x, 1, y, mid, t, dot, bits & 0x20);
        segV(dc, right, -1, y, mid, t, dot, bits & 0x02);
        segV(dc, x, 1, bot, mid, t, dot, bits & 0x10);
        segV(dc, right, -1, bot, mid, t, dot, bits & 0x04);
    }

    // Segment vertical: dir = 1 creste spre dreapta (stanga cifrei), -1 spre stanga
    function segV(dc, x, dir, edge, mid, t, dot, on) {
        var r = t / 2;
        var up = edge < mid;
        if (on == 0) {
            ghostV(dc, x + dir * r, dir, edge, mid, r, dot);
            return;
        }
        for (var i = 0; i < t; i++) {
            var cut = i > r ? i - r : 0;
            var y1 = up ? edge + i + 1 : mid + 1 + cut;
            var y2 = up ? mid - 1 - cut : edge - i - 1;
            if (y2 >= y1) {
                dc.fillRectangle(x + dir * i, y1, 1, y2 - y1 + 1);
            }
        }
    }

    // Marimea punctelor din segmentele stinse, in pixeli (1, 2 sau 3)
    const DOT = 1;

    function ghostH(dc, x, w, y, r, dot) {
        var from = r + dot / 2 + 2;
        ghost(dc, x + from, y, w - 2 * from, true, dot);
    }

    function ghostV(dc, x, dir, edge, mid, r, dot) {
        var off = (dot - 1) / 2;
        var from = r + dot / 2 + 2;
        var end = dot / 2 + 2;
        var y1 = edge < mid ? edge + from : mid + end;
        var y2 = edge < mid ? mid - end : edge - from;
        ghost(dc, dir > 0 ? x - off : x + off - dot + 1, y1, y2 - y1 + 1, false, dot);
    }

    // Un sir de puncte, centrat pe lungimea segmentului
    function ghost(dc, x, y, len, horizontal, dot) {
        if (!mGhost) {
            return;
        }
        var gap = dot > 2 ? 3 : 2;
        var step = dot + gap;
        var n = (len + gap) / step;
        var start = (len - (n * step - gap)) / 2;
        for (var i = 0; i < n; i++) {
            var d = start + i * step;
            dc.fillRectangle(horizontal ? x + d : x, horizontal ? y : y + d, dot, dot);
        }
    }

    // ---- Cercul din colt ----

    function drawCircle(dc) {
        var bx = 113;
        var by = 0;
        var size = 62;
        if (WatchUi has :getSubscreen) {
            var s = WatchUi.getSubscreen();
            if (s != null) {
                bx = s.x;
                by = s.y;
                size = s.width;
            }
        }
        var fg = mSwapCircle ? mBg : mFg;
        var bg = mSwapCircle ? mFg : mBg;
        var cx = bx + size / 2;
        var cy = by + size / 2;

        dc.setClip(bx, by, size, size);
        dc.setColor(fg, bg);
        dc.clear();

        var ring = ringValue();
        if (mRing != 0) {
            drawRing(dc, cx, cy, size / 2 - 5, ring == null ? 0 : ring);
        }
        if (mCircle == Fields.MOON) {
            drawMoon(dc, cx, cy, mRing != 0 ? 16 : 23);
        } else if (mCircle != 0) {
            var f = Fields.get(mCircle, mRo);
            if (mCircle == Fields.WEATHER && f[2].length() > 0) {
                drawText(dc, cx, cy - 13, mFontM, f[0]);
                drawText(dc, cx, cy + 1, mFontM, f[1]);
                drawText(dc, cx, cy + 14, mFontS, f[2]);
                dc.clearClip();
                dc.setColor(mFg, mBg);
                return;
            }
            var font = fit(dc, f[1], mFontL, 38);
            var name = label(mCircle, f);
            drawText(dc, cx, cy - 10, labelFont(name), trim(dc, name, labelFont(name), 30));
            drawText(dc, cx, cy + 6, font, trim(dc, f[1], font, 38));
        }
        dc.clearClip();
        dc.setColor(mFg, mBg);
    }

    function ringValue() {
        var ids = Settings.RING_FIELDS;
        if (mRing <= 0 || mRing >= ids.size()) {
            return null;
        }
        return Fields.get(ids[mRing], mRo)[4];
    }

    // 12 segmente, de la ora 12 in sensul acelor
    function drawRing(dc, cx, cy, r, value) {
        var full = (value * 12 + 0.5).toNumber();
        for (var i = 0; i < 12; i++) {
            var from = 90 - i * 30 - 4;
            dc.setPenWidth(i < full ? 5 : 1);
            dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, from, from - 22);
        }
        dc.setPenWidth(1);
    }

    function drawMoon(dc, cx, cy, r) {
        // Conturul lunii se calculeaza o data pe ora, apoi doar se deseneaza
        var key = Time.now().value() / 3600;
        if (key != mMoonKey) {
            mMoonKey = key;
            computeMoon(r);
        }
        for (var i = 0; i < mMoonFrom.size(); i++) {
            var x1 = mMoonFrom[i];
            var x2 = mMoonTo[i];
            if (x2 > x1) {
                dc.fillRectangle(cx + x1, cy + i - r, x2 - x1 + 1, 1);
            }
        }
        dc.drawCircle(cx, cy, r);
    }

    function computeMoon(r) {
        var p = Fields.moonPhase();
        // Pe fundal negru desenam partea luminata, pe fundal alb partea umbrita
        if ((mSwapCircle ? mFg : mBg) == Graphics.COLOR_WHITE) {
            p = p < 0.5 ? p + 0.5 : p - 0.5;
        }
        var c = Math.cos(2 * Math.PI * p);
        mMoonFrom = [];
        mMoonTo = [];
        for (var y = -r; y <= r; y++) {
            var half = Math.sqrt(r * r - y * y);
            mMoonFrom.add(Math.round(p < 0.5 ? half * c : -half).toNumber());
            mMoonTo.add(Math.round(p < 0.5 ? half : -half * c).toNumber());
        }
    }
}

class RetroGridDelegate extends WatchUi.WatchFaceDelegate {
    var mView;

    function initialize(view) {
        WatchFaceDelegate.initialize();
        mView = view;
    }

    // Daca ceasul spune ca secundele consuma prea mult, le ascundem in repaus
    function onPowerBudgetExceeded(info) {
        mView.stopPartial();
    }
}
