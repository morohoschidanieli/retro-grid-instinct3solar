import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Toate setarile intr-un singur loc.
// Ordinea optiunilor = valoarea salvata (0, 1, 2...), aceeasi ca in settings.xml.
module Settings {

    function get(key, fallback) {
        var v = null;
        try {
            v = Application.Properties.getValue(key);
        } catch (e) {
            v = null;
        }
        return v == null ? fallback : v.toNumber();
    }

    // Limba textelor de pe cadran: 0 = ca pe ceas, 1 = engleza, 2 = romana.
    // DialLang vine din resurse, deci urmeaza aceeasi limba ca meniul.
    function isRomanian() {
        var choice = get("Lang", 0);
        if (choice == 0) {
            return WatchUi.loadResource(Rez.Strings.DialLang).equals("ro");
        }
        return choice == 2;
    }

    // Campurile din spatele surselor pentru inel (vezi Fields.mc)
    const RING_FIELDS = [0, 12, 6, 20, 11, 10, 21, 14, 27, 52, 37];

    // [cheie, titlu, grup de optiuni, iconita]
    function all() {
        return [
            ["Top1", Rez.Strings.Top1, 0, "A"],
            ["Top2", Rez.Strings.Top2, 0, "B"],
            ["Top3", Rez.Strings.Top3, 0, "C"],
            ["Circle", Rez.Strings.Circle, 0, "D"],
            ["Ring", Rez.Strings.Ring, 1, "E"],
            ["Layout", Rez.Strings.Layout, 9, "0"],
            ["Cell1", Rez.Strings.Cell1, 0, "G"],
            ["Cell2", Rez.Strings.Cell2, 0, "H"],
            ["Cell3", Rez.Strings.Cell3, 0, "I"],
            ["Seconds", Rez.Strings.Seconds, 2, "J"],
            ["Eco", Rez.Strings.Eco, 10, "K"],
            ["Hours", Rez.Strings.Hours, 3, "m"],
            ["Zone", Rez.Strings.Zone, 11, "@"],
            ["Zero", Rez.Strings.Zero, 4, "09"],
            ["Theme", Rez.Strings.Theme, 5, "M"],
            ["CircleTheme", Rez.Strings.CircleTheme, 6, "N"],
            ["Thick", Rez.Strings.Thick, 7, "O"],
            ["Ghost", Rez.Strings.Ghost, 4, "P"],
            ["Lines", Rez.Strings.Lines, 4, "Q"],
            ["Details", Rez.Strings.Details, 4, "R"],
            ["Labels", Rez.Strings.Labels, 12, "S"],
            ["Lang", Rez.Strings.Lang, 8, "T"]
        ];
    }

    function options(group) {
        if (group == 0) {
            return [
                Rez.Strings.F0, Rez.Strings.F1, Rez.Strings.F2, Rez.Strings.F3,
                Rez.Strings.F4, Rez.Strings.F5, Rez.Strings.F6, Rez.Strings.F7,
                Rez.Strings.F8, Rez.Strings.F9, Rez.Strings.F10, Rez.Strings.F11,
                Rez.Strings.F12, Rez.Strings.F13, Rez.Strings.F14, Rez.Strings.F15,
                Rez.Strings.F16, Rez.Strings.F17, Rez.Strings.F18, Rez.Strings.F19,
                Rez.Strings.F20, Rez.Strings.F21, Rez.Strings.F22, Rez.Strings.F23,
                Rez.Strings.F24, Rez.Strings.F25, Rez.Strings.F26, Rez.Strings.F27,
                Rez.Strings.F28, Rez.Strings.F29, Rez.Strings.F30, Rez.Strings.F31,
                Rez.Strings.F32, Rez.Strings.F33, Rez.Strings.F34, Rez.Strings.F35,
                Rez.Strings.F36, Rez.Strings.F37, Rez.Strings.F38, Rez.Strings.F39,
                Rez.Strings.F40, Rez.Strings.F41, Rez.Strings.F42, Rez.Strings.F43,
                Rez.Strings.F44, Rez.Strings.F45, Rez.Strings.F46, Rez.Strings.F47,
                Rez.Strings.F48, Rez.Strings.F49, Rez.Strings.F50, Rez.Strings.F51,
                Rez.Strings.F52, Rez.Strings.F53, Rez.Strings.F54, Rez.Strings.F55,
                Rez.Strings.F56, Rez.Strings.F57, Rez.Strings.F58, Rez.Strings.F59,
                Rez.Strings.F60, Rez.Strings.F61
            ];
        } else if (group == 1) {
            return [Rez.Strings.R0, Rez.Strings.R1, Rez.Strings.R2, Rez.Strings.R3,
                    Rez.Strings.R4, Rez.Strings.R5, Rez.Strings.R6, Rez.Strings.R7,
                    Rez.Strings.R8, Rez.Strings.R9, Rez.Strings.R10];
        } else if (group == 2) {
            return [Rez.Strings.S0, Rez.Strings.S1, Rez.Strings.S2];
        } else if (group == 3) {
            return [Rez.Strings.H0, Rez.Strings.H1, Rez.Strings.H2];
        } else if (group == 4) {
            return [Rez.Strings.No, Rez.Strings.Yes];
        } else if (group == 5) {
            return [Rez.Strings.T0, Rez.Strings.T1];
        } else if (group == 6) {
            return [Rez.Strings.C0, Rez.Strings.C1];
        } else if (group == 7) {
            return [Rez.Strings.K0, Rez.Strings.K1, Rez.Strings.K2];
        } else if (group == 9) {
            return [Rez.Strings.A0, Rez.Strings.A1, Rez.Strings.A2, Rez.Strings.A3,
                    Rez.Strings.A4];
        } else if (group == 10) {
            return [Rez.Strings.E0, Rez.Strings.E1, Rez.Strings.E2];
        } else if (group == 12) {
            return [Rez.Strings.I0, Rez.Strings.I1];
        } else if (group == 11) {
            return [
                Rez.Strings.Z0, Rez.Strings.Z1, Rez.Strings.Z2, Rez.Strings.Z3,
                Rez.Strings.Z4, Rez.Strings.Z5, Rez.Strings.Z6, Rez.Strings.Z7,
                Rez.Strings.Z8, Rez.Strings.Z9, Rez.Strings.Z10, Rez.Strings.Z11,
                Rez.Strings.Z12, Rez.Strings.Z13, Rez.Strings.Z14, Rez.Strings.Z15,
                Rez.Strings.Z16, Rez.Strings.Z17, Rez.Strings.Z18, Rez.Strings.Z19,
                Rez.Strings.Z20, Rez.Strings.Z21, Rez.Strings.Z22, Rez.Strings.Z23,
                Rez.Strings.Z24, Rez.Strings.Z25, Rez.Strings.Z26
            ];
        }
        return [Rez.Strings.L0, Rez.Strings.L1, Rez.Strings.L2];
    }

    function optionName(group, value) {
        var opts = options(group);
        if (value < 0 || value >= opts.size()) {
            value = 0;
        }
        return WatchUi.loadResource(opts[value]);
    }

    function buildMain() {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.AppName});
        var list = all();
        for (var i = 0; i < list.size(); i++) {
            var s = list[i];
            menu.addItem(new WatchUi.MenuItem(
                WatchUi.loadResource(s[1]), optionName(s[2], get(s[0], 0)), i,
                {:icon => new MenuIcon(s[3])}));
        }
        return menu;
    }
}

class SettingsMainDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var s = Settings.all()[item.getId()];
        var current = Settings.get(s[0], 0);
        var opts = Settings.options(s[2]);
        var menu = new WatchUi.Menu2({:title => s[1], :focus => current});
        for (var i = 0; i < opts.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(opts[i]), null, i,
                {:icon => new MenuIcon(Icons.option(s[2], i, s[3]))}));
        }
        WatchUi.pushView(menu, new SettingsOptionDelegate(s, item), WatchUi.SLIDE_LEFT);
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class SettingsOptionDelegate extends WatchUi.Menu2InputDelegate {
    var mSetting;
    var mParent;

    function initialize(setting, parent) {
        Menu2InputDelegate.initialize();
        mSetting = setting;
        mParent = parent;
    }

    function onSelect(item) {
        var value = item.getId();
        Application.Properties.setValue(mSetting[0], value);
        mParent.setSubLabel(Settings.optionName(mSetting[2], value));
        Application.getApp().refresh();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
