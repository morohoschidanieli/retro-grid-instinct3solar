import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.UserProfile;
import Toybox.Weather;

// Campurile 26-61. Acelasi format ca in Fields.mc:
// [eticheta, valoare, detaliu, pictograma, progres 0..1 sau null]
module Extra {
    const NA = "--";
    const DIRS_RO = ["N", "NE", "E", "SE", "S", "SV", "V", "NV"];
    const DIRS_EN = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"];
    const ACCENTS = "ĂÂÎȘȚŞŢ";
    const PLAIN = "AAISTST";
    const ALLOWED = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 :-.%/";

    function read(id, ro) {
        if (id <= 34) {
            return weather(id, ro);
        }
        if (id <= 37) {
            return daylight(id, ro);
        }
        if (id <= 44) {
            return health(id, ro);
        }
        if (id <= 53) {
            return training(id, ro);
        }
        if (id <= 58) {
            return activity(id, ro);
        }
        if (id == 59) {
            return secondTime();
        }
        if (id == 60) {
            var now = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);
            var leap = Fields.isLeap(now.year);
            var doy = Fields.dayOfYear(now);
            return [ro ? "ZIUA" : "DAY", doy.toString(), leap ? "/366" : "/365", "",
                    null];
        }
        var t = Fields.last(SensorHistory.getTemperatureHistory({:period => 1}));
        return [ro ? "CEAS" : "WATCH", Fields.degrees(t), "", "t", null];
    }

    function percent(label, v, icon) {
        return [label, v == null ? NA : Fields.text(v) + "%", "", icon,
                v == null ? null : v / 100.0];
    }

    // ---- Vreme ----

    function weather(id, ro) {
        if (id == 33) {
            return tomorrow(ro);
        }
        if (id == 34) {
            return laterToday();
        }
        var c = Weather.getCurrentConditions();
        if (id == 26) {
            return [ro ? "SIMTIT" : "FEELS",
                    Fields.degrees(c == null ? null : c.feelsLikeTemperature), "", "t", null];
        } else if (id == 27) {
            return percent(ro ? "PLOAIE" : "RAIN", c == null ? null : c.precipitationChance, "i");
        } else if (id == 28) {
            return percent(ro ? "UMID" : "HUMID", c == null ? null : c.relativeHumidity, "v");
        } else if (id == 29) {
            return wind(c, ro);
        } else if (id == 30) {
            var uv = null;
            if (c != null && (c has :uvIndex)) {
                uv = c.uvIndex;
            }
            return ["UV", Fields.text(uv), "", "w", Fields.ratio(uv, 11)];
        } else if (id == 31) {
            var cover = null;
            if (c != null && (c has :cloudCover)) {
                cover = c.cloudCover;
            }
            return percent(ro ? "NORI" : "CLOUD", cover, "g");
        }
        var dew = null;
        if (c != null && (c has :dewPoint)) {
            dew = c.dewPoint;
        }
        return [ro ? "ROUA" : "DEW", Fields.degrees(dew), "", "", null];
    }

    function wind(c, ro) {
        var speed = c == null ? null : c.windSpeed;
        var unit = "KMH";
        if (speed != null) {
            speed = speed * 3.6;
            if (System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE) {
                speed = speed * 0.621371;
                unit = "MPH";
            }
            speed = speed + 0.5;
        }
        var bearing = c == null ? null : c.windBearing;
        var detail = unit;
        if (bearing != null) {
            var dirs = ro ? DIRS_RO : DIRS_EN;
            detail = unit + " " + dirs[((bearing.toNumber() + 22) / 45) % 8];
        }
        return [ro ? "VANT" : "WIND", Fields.text(speed), detail, "u", null];
    }

    function tomorrow(ro) {
        var list = Weather.getDailyForecast();
        var target = Time.Gregorian.info(Time.now().add(new Time.Duration(86400)),
            Time.FORMAT_SHORT).day;
        if (list != null) {
            for (var i = 0; i < list.size(); i++) {
                var f = list[i];
                if (f.forecastTime != null && f.highTemperature != null
                        && f.lowTemperature != null
                        && Time.Gregorian.info(f.forecastTime, Time.FORMAT_SHORT).day == target) {
                    var icon = Fields.weatherIcon(f.condition);
                    return [icon, Fields.temp(f.lowTemperature) + "/"
                            + Fields.temp(f.highTemperature), ro ? "MAINE" : "TMRW", icon, null];
                }
            }
        }
        return [ro ? "MAINE" : "TMRW", NA, "", "g", null];
    }

    // Prima ora din prognoza care e peste cel putin 2 ore si jumatate
    function laterToday() {
        var list = Weather.getHourlyForecast();
        var from = Time.now().value() + 9000;
        if (list != null) {
            for (var i = 0; i < list.size(); i++) {
                var f = list[i];
                if (f.forecastTime != null && f.forecastTime.value() >= from) {
                    var g = Time.Gregorian.info(f.forecastTime, Time.FORMAT_SHORT);
                    var icon = Fields.weatherIcon(f.condition);
                    return [icon, Fields.degrees(f.temperature), g.hour.format("%d") + ":00",
                            icon, null];
                }
            }
        }
        return ["+3H", NA, "", "g", null];
    }

    // ---- Soare ----

    function daylight(id, ro) {
        var label = ro ? "LUMINA" : "LIGHT";
        if (id == 35) {
            label = ro ? "RASAR" : "RISE";
        } else if (id == 36) {
            label = ro ? "APUS" : "SET";
        }
        var c = Weather.getCurrentConditions();
        var pos = c == null ? null : c.observationLocationPosition;
        if (pos == null) {
            return [label, NA, "", "w", null];
        }
        var now = Time.now();
        var rise = Weather.getSunrise(pos, now);
        var set = Weather.getSunset(pos, now);
        if (rise == null || set == null) {
            return [label, NA, "", "w", null];
        }
        if (id == 37) {
            var from = now.value() > rise.value() ? now.value() : rise.value();
            var left = set.value() - from;
            if (left < 0) {
                left = 0;
            }
            return [label, duration(left / 60), "", "w",
                    Fields.ratio(left, set.value() - rise.value())];
        }
        var g = Time.Gregorian.info(id == 35 ? rise : set, Time.FORMAT_SHORT);
        return [label, duration(g.hour * 60 + g.min), "",
            id == 35 ? "{" : "}", null];
    }

    // 95 -> "1:35"
    function duration(n) {
        return (n / 60).format("%d") + ":" + (n % 60).format("%02d");
    }

    // ---- Sanatate ----

    function health(id, ro) {
        if (id == 38) {
            var p = Fields.last(SensorHistory.getPressureHistory({:period => 1}));
            return [ro ? "PRES" : "BARO", p == null ? NA : Fields.text(p / 100.0), "HPA", "~",
                    null];
        } else if (id == 39) {
            var ox = Fields.last(SensorHistory.getOxygenSaturationHistory({:period => 1}));
            return ["SPO2", ox == null ? NA : Fields.text(ox) + "%", "", "", null];
        } else if (id == 40) {
            return ["RESP", Fields.text(ActivityMonitor.getInfo().respirationRate),
                    "/MIN", "e", null];
        } else if (id == 44) {
            var h = ActivityMonitor.getInfo().timeToRecovery;
            return [ro ? "RECUP" : "RECOV", Fields.text(h), ro ? "ORE" : "HRS", "&", null];
        }
        var user = UserProfile.getProfile();
        if (id == 41) {
            var rest = user.averageRestingHeartRate;
            if (rest == null) {
                rest = user.restingHeartRate;
            }
            return [ro ? "REPAUS" : "REST", Fields.text(rest), "BPM", "#", null];
        }
        var vo2 = id == 42 ? user.vo2maxRunning : user.vo2maxCycling;
        return ["VO2", Fields.text(vo2), id == 42 ? (ro ? "ALERG" : "RUN") : (ro ? "BICI" : "BIKE"),
                "", null];
    }

    // ---- Antrenament: date publicate de ceas prin Complications ----

    function complication(type) {
        try {
            var c = Complications.getComplication(new Complications.Id(type));
            return c == null ? null : c.value;
        } catch (e) {
            return null;
        }
    }

    function training(id, ro) {
        if (id == 45) {
            return [ro ? "ANTREN" : "TRAIN",
                    clean(complication(Complications.COMPLICATION_TYPE_TRAINING_STATUS)),
                    "", "$", null];
        } else if (id == 46) {
            return weekly(ro ? "ALERG" : "RUN", ">",
                complication(Complications.COMPLICATION_TYPE_WEEKLY_RUN_DISTANCE));
        } else if (id == 47) {
            return weekly(ro ? "BICI" : "BIKE", "=",
                complication(Complications.COMPLICATION_TYPE_WEEKLY_BIKE_DISTANCE));
        } else if (id == 48) {
            return race("5K", complication(Complications.COMPLICATION_TYPE_RACE_PREDICTOR_5K));
        } else if (id == 49) {
            return race("10K", complication(Complications.COMPLICATION_TYPE_RACE_PREDICTOR_10K));
        } else if (id == 50) {
            return race("21K", complication(
                Complications.COMPLICATION_TYPE_RACE_PREDICTOR_HALF_MARATHON));
        } else if (id == 51) {
            return race("42K", complication(
                Complications.COMPLICATION_TYPE_RACE_PREDICTOR_MARATHON));
        } else if (id == 52) {
            var s = null;
            if (Complications has :COMPLICATION_TYPE_SLEEP_SCORE) {
                s = complication(Complications.COMPLICATION_TYPE_SLEEP_SCORE);
            }
            return [ro ? "SOMN" : "SLEEP", Fields.text(s), "", "z", Fields.ratio(s, 100)];
        }
        return ["CAL", clean(complication(Complications.COMPLICATION_TYPE_CALENDAR_EVENTS)),
                "", "k", null];
    }

    function weekly(label, icon, meters) {
        var miles = System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE;
        var d = meters == null ? null : meters / (miles ? 1609.34 : 1000.0);
        return [label, d == null ? NA : d.format("%.1f"), miles ? "MI" : "KM", icon, null];
    }

    function race(label, secs) {
        if (secs == null || secs <= 0) {
            return [label, NA, "", "", null];
        }
        var n = secs.toNumber();
        var text = n < 3600 ? duration(n)
            : (n / 3600).format("%d") + ":" + ((n / 60) % 60).format("%02d") + ":"
                + (n % 60).format("%02d");
        return [label, text, "", "", null];
    }

    // Fontul are doar litere mari, cifre si cateva semne
    function clean(v) {
        if (v == null) {
            return NA;
        }
        var s = v.toString().toUpper();
        var out = "";
        for (var i = 0; i < s.length() && i < 14; i++) {
            var ch = s.substring(i, i + 1);
            var at = ACCENTS.find(ch);
            if (at != null) {
                ch = PLAIN.substring(at, at + 1);
            }
            if (ALLOWED.find(ch) != null) {
                out = out + ch;
            }
        }
        return out.length() == 0 ? NA : out;
    }

    // ---- Activitate ----

    function activity(id, ro) {
        var a = ActivityMonitor.getInfo();
        if (id == 54) {
            var left = null;
            if (a.steps != null && a.stepGoal != null) {
                left = a.stepGoal > a.steps ? a.stepGoal - a.steps : 0;
            }
            return [ro ? "RAMAS" : "TO GO", Fields.amount(left), "", "s",
                    Fields.ratio(a.steps, a.stepGoal)];
        } else if (id == 55) {
            var up = a.metersClimbed;
            var feet = System.getDeviceSettings().elevationUnits == System.UNIT_STATUTE;
            if (up != null && feet) {
                up = up * 3.28084;
            }
            return [ro ? "URCAT" : "CLIMB", Fields.amount(up), feet ? "FT" : "M", "a", null];
        } else if (id == 56) {
            return [ro ? "COBOR" : "DOWN", Fields.text(a.floorsDescended), "", "_", null];
        } else if (id == 57) {
            var d = a.activeMinutesDay;
            return [ro ? "MIN AZI" : "TODAY", Fields.text(d == null ? null : d.total), "", "m",
                    null];
        }
        return [ro ? "PAUZA" : "MOVE", Fields.text(a.moveBarLevel), "", "",
                Fields.ratio(a.moveBarLevel, 5)];
    }

    // ---- Al doilea fus orar: setarea Zone, 0 = UTC-12 ... 26 = UTC+14 ----

    function secondTime() {
        var offset = Settings.get("Zone", 12) - 12;
        var minutes = Time.now().value() / 60 + offset * 60;
        var label = offset == 0 ? "UTC" : (offset > 0 ? "UTC+" : "UTC") + offset.toString();
        return [label, duration(minutes % 1440), "", "@", null];
    }
}
