import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Weather;

// Un camp = [eticheta, valoare, detaliu, pictograma, progres 0..1 sau null]
// Pictogramele sunt literele mici din fontul "FontM".
module Fields {
    const NA = "--";
    const MOON = 22;
    const WEATHER = 24;

    const DAYS_RO = ["DUM", "LUN", "MAR", "MIE", "JOI", "VIN", "SAM"];
    const DAYS_EN = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
    const MONTHS_RO = ["IAN", "FEB", "MAR", "APR", "MAI", "IUN",
                       "IUL", "AUG", "SEP", "OCT", "NOI", "DEC"];
    const MONTHS_EN = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
                       "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];

    // Valorile citite se pastreaza un timp, ca senzorii si vremea sa nu fie
    // interogate la fiecare redesenare. mCache: id -> [camp, momentul expirarii]
    var mCache = {};
    var mSaving = false;
    var mShort = false;

    function clearCache() {
        mCache = {};
    }

    // Cat timp ramane valabila o valoare, in secunde
    function lifetime(id) {
        if (id == 5) {
            return 5;
        }
        if ((id >= 6 && id <= 9) || id == 54) {
            return mSaving ? 60 : 10;
        }
        if (id == 17 || id == 18 || id == 20 || id == 21 || (id >= 24 && id <= 36)
                || (id >= 38 && id <= 52) || id == 55 || id == 61) {
            return mSaving ? 900 : 300;
        }
        return 60;
    }

    function get(id, ro) {
        var now = Time.now().value();
        var hit = mCache[id];
        if (hit != null && now < hit[1]) {
            return hit[0];
        }
        var f = null;
        try {
            f = id >= 26 ? Extra.read(id, ro) : read(id, ro);
        } catch (e) {
            f = ["", NA, "", "", null];
        }
        var life = lifetime(id);
        if (life > 60 && f[1].equals(NA)) {
            life = 60; // fara date: mai incercam la minutul urmator
        }
        mCache[id] = [f, (now / life + 1) * life];
        return f;
    }

    function read(id, ro) {
        if (id == 0) {
            return ["", "", "", "", null];
        }
        if (id <= 4) {
            return calendar(id, ro);
        }
        if (id == 5) {
            return [ro ? "PULS" : "HR", text(heartRate()), "BPM", "h", null];
        }
        if (id <= 11) {
            return activity(id, ro);
        }
        if (id <= 14) {
            return power(id, ro);
        }
        if (id == 15) {
            return [ro ? "MESAJ" : "MSG",
                    text(System.getDeviceSettings().notificationCount), "", "n", null];
        }
        if (id == 16) {
            return [ro ? "ALARM" : "ALARM",
                    text(System.getDeviceSettings().alarmCount), "", "r", null];
        }
        if (id == 17) {
            return altitude();
        }
        if (id == 18) {
            return temperature();
        }
        if (id == 19) {
            return sun(ro);
        }
        if (id == 20) {
            var bb = bodyBattery();
            return ["BODY", text(bb), "", "y", bb == null ? null : bb / 100.0];
        }
        if (id == 21) {
            var st = stress();
            return ["STRES" + (ro ? "" : "S"), text(st), "", "x",
                    st == null ? null : st / 100.0];
        }
        if (id == MOON) {
            var p = moonPhase();
            var lit = p < 0.5 ? p * 2 : (1 - p) * 2;
            // procent iluminat, aproximat cu o parabola neteda
            lit = lit * lit * (3 - 2 * lit);
            return [ro ? "LUNA" : "MOON", (lit * 100).toNumber().toString() + "%", "", ")", null];
        }
        if (id >= WEATHER) {
            return weather(id);
        }
        var on = System.getDeviceSettings().phoneConnected;
        return ["TEL", on ? "ON" : "OFF", "", "p", null];
    }

    function text(v) {
        return v == null ? NA : v.toNumber().toString();
    }

    // Numere mari: 12480 sau, daca e ales asa, 12.4k (mereu rotunjit in jos).
    // In fonturile noastre, semnul | arata ca un k mic.
    function amount(v) {
        if (v == null || !mShort || v < 1000) {
            return text(v);
        }
        var n = v.toNumber();
        if (n >= 100000) {
            return (n / 1000).toString() + "|";
        }
        return (n / 1000).toString() + "." + ((n / 100) % 10).toString() + "|";
    }

    function ratio(a, b) {
        if (a == null || b == null || b <= 0) {
            return null;
        }
        var r = a.toFloat() / b;
        return r > 1 ? 1.0 : r;
    }

    // ---- Calendar ----

    function calendar(id, ro) {
        var now = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var day = (ro ? DAYS_RO : DAYS_EN)[now.day_of_week - 1];
        var month = (ro ? MONTHS_RO : MONTHS_EN)[now.month - 1];
        if (id == 1) {
            return [ro ? "ZI" : "DAY", day, "", "", null];
        } else if (id == 2) {
            return [month, now.day.toString() + " " + month, "", "", null];
        } else if (id == 3) {
            return [month, day + " " + now.day.toString(), "", "", null];
        }
        return [ro ? "SAPT" : "WEEK", weekNumber(now).toString(), "", "k", null];
    }

    // Numarul saptamanii ISO 8601
    function weekNumber(now) {
        var y = now.year;
        var doy = dayOfYear(now);
        var wd = (now.day_of_week + 5) % 7 + 1; // luni = 1
        var w = (doy - wd + 10) / 7;
        if (w < 1) {
            return weeksIn(y - 1);
        }
        if (w > weeksIn(y)) {
            return 1;
        }
        return w;
    }

    function dayOfYear(now) {
        var before = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
        var doy = before[now.month - 1] + now.day;
        return now.month > 2 && isLeap(now.year) ? doy + 1 : doy;
    }

    function isLeap(y) {
        return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;
    }

    function weeksIn(y) {
        var p = (y + y / 4 - y / 100 + y / 400) % 7;
        var q = y - 1;
        q = (q + q / 4 - q / 100 + q / 400) % 7;
        return (p == 4 || q == 3) ? 53 : 52;
    }

    // ---- Activitate ----

    function heartRate() {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) {
            return info.currentHeartRate;
        }
        var it = ActivityMonitor.getHeartRateHistory(1, true);
        var s = it == null ? null : it.next();
        if (s != null && s.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
            return s.heartRate;
        }
        return null;
    }

    function activity(id, ro) {
        var a = ActivityMonitor.getInfo();
        if (id == 6) {
            return [ro ? "PASI" : "STEPS", amount(a.steps), "", "s", ratio(a.steps, a.stepGoal)];
        } else if (id == 7) {
            var pct = null;
            if (a.steps != null && a.stepGoal != null && a.stepGoal > 0) {
                pct = a.steps * 100 / a.stepGoal;
            }
            return [ro ? "TINTA" : "GOAL", pct == null ? NA : pct.toString() + "%", "", "s",
                    ratio(a.steps, a.stepGoal)];
        } else if (id == 8) {
            var miles = System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE;
            var d = a.distance == null ? null : a.distance / (miles ? 160934.0 : 100000.0);
            return ["DIST", d == null ? NA : d.format("%.1f"), miles ? "MI" : "KM", "d", null];
        } else if (id == 9) {
            return ["KCAL", amount(a.calories), "", "c", null];
        } else if (id == 10) {
            return [ro ? "ETAJE" : "FLOOR", text(a.floorsClimbed), "", "f",
                    ratio(a.floorsClimbed, a.floorsClimbedGoal)];
        }
        var w = a.activeMinutesWeek;
        var m = w == null ? null : w.total;
        return [ro ? "MIN" : "MINS", text(m), "", "m", ratio(m, a.activeMinutesWeekGoal)];
    }

    // ---- Energie ----

    function power(id, ro) {
        var s = System.getSystemStats();
        var days = null;
        if (s has :batteryInDays) {
            days = s.batteryInDays;
        }
        var daysText = days == null ? "" : text(days) + (ro ? "Z" : "D");
        if (id == 12) {
            return ["BAT", text(s.battery) + "%", daysText, "b", s.battery / 100.0];
        } else if (id == 13) {
            return ["BAT", days == null ? NA : daysText, text(s.battery) + "%", "b",
                    s.battery / 100.0];
        }
        var sol = null;
        if (s has :solarIntensity) {
            sol = s.solarIntensity;
        }
        if (sol != null && sol < 0) {
            sol = 0;
        }
        return ["SOLAR", sol == null ? NA : text(sol) + "%", "", "w",
                sol == null ? null : sol / 100.0];
    }

    // ---- Senzori si vreme ----

    function last(it) {
        var s = it == null ? null : it.next();
        return s == null ? null : s.data;
    }

    function bodyBattery() {
        if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
            return last(SensorHistory.getBodyBatteryHistory({:period => 1}));
        }
        return null;
    }

    function stress() {
        if ((Toybox has :SensorHistory) && (SensorHistory has :getStressHistory)) {
            return last(SensorHistory.getStressHistory({:period => 1}));
        }
        return null;
    }

    function altitude() {
        var alt = null;
        var info = Activity.getActivityInfo();
        if (info != null) {
            alt = info.altitude;
        }
        if (alt == null && (Toybox has :SensorHistory)
                && (SensorHistory has :getElevationHistory)) {
            alt = last(SensorHistory.getElevationHistory({:period => 1}));
        }
        var feet = System.getDeviceSettings().elevationUnits == System.UNIT_STATUTE;
        if (alt != null && feet) {
            alt = alt * 3.28084;
        }
        return ["ALT", amount(alt), feet ? "FT" : "M", "a", null];
    }

    function temperature() {
        var c = Weather.getCurrentConditions();
        return ["TEMP", degrees(c == null ? null : c.temperature), "", "t", null];
    }

    // Temperatura fara semnul de grad, in unitatea aleasa pe ceas
    function temp(t) {
        if (t != null && System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE) {
            t = t * 9 / 5 + 32;
        }
        return text(t);
    }

    function degrees(t) {
        return t == null ? NA : temp(t) + "°";
    }

    // Vremea: temperatura acum si minima/maxima zilei. Eticheta e o pictograma.
    function weather(id) {
        var c = Weather.getCurrentConditions();
        var range = "";
        if (c != null && c.lowTemperature != null && c.highTemperature != null) {
            range = temp(c.lowTemperature) + "/" + temp(c.highTemperature);
        }
        if (id == WEATHER) {
            var icon = c == null ? "g" : weatherIcon(c.condition);
            return [icon, degrees(c == null ? null : c.temperature), range, icon, null];
        }
        return ["MIN/MAX", range.length() == 0 ? NA : range, "", "t", null];
    }

    // Starile 0-53 din Toybox.Weather: w soare, q partial noros, g nori,
    // i ploaie, j ninsoare, l furtuna, o ceata, u vant
    function weatherIcon(condition) {
        var map = ["w", "q", "g", "i", "j", "u", "l", "j", "o", "o", "i", "i", "l", "i",
                   "i", "i", "j", "j", "j", "j", "g", "j", "q", "w", "i", "i", "i", "i",
                   "l", "o", "o", "i", "u", "o", "j", "o", "u", "o", "o", "o", "w", "u",
                   "u", "j", "j", "i", "j", "j", "j", "i", "j", "j", "q", "g"];
        if (condition == null || condition < 0 || condition >= map.size()) {
            return "g";
        }
        return map[condition];
    }

    // Urmatorul rasarit sau apus
    function sun(ro) {
        var c = Weather.getCurrentConditions();
        var pos = c == null ? null : c.observationLocationPosition;
        if (pos == null) {
            return [ro ? "SOARE" : "SUN", NA, "", "w", null];
        }
        var now = Time.now();
        var rise = Weather.getSunrise(pos, now);
        var set = Weather.getSunset(pos, now);
        var up = true;
        var at = rise;
        if (rise != null && now.value() > rise.value()) {
            if (set != null && now.value() < set.value()) {
                at = set;
                up = false;
            } else {
                at = Weather.getSunrise(pos, now.add(new Time.Duration(86400)));
            }
        }
        if (at == null) {
            return [ro ? "SOARE" : "SUN", NA, "", "w", null];
        }
        var g = Time.Gregorian.info(at, Time.FORMAT_SHORT);
        var label = up ? (ro ? "RASAR" : "RISE") : (ro ? "APUS" : "SET");
        return [label, g.hour.format("%d") + ":" + g.min.format("%02d"), "", up ? "{" : "}", null];
    }

    // 0 = luna noua, 0.5 = luna plina
    function moonPhase() {
        var secs = Time.now().value() - 947182440; // luna noua din 6 ian 2000
        return (secs % 2551443) / 2551443.0;
    }
}
