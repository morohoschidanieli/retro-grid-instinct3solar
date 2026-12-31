import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Ecranul de setari. Nu foloseste Menu2: ceasul are sub 60 kB pentru o fata,
// iar un meniu nativ cu zeci de randuri nu incape. Aici se incarca doar
// textele vizibile si o singura iconita.
//
// Niveluri: 0 = lista de setari, 1 = categorii de campuri, 2 = optiuni
class SettingsView extends WatchUi.View {
    var mLevel = 0;
    var mIndex = 0;
    var mSetting = 0;
    var mCategory = 0;
    var mItems = null; // la nivelul 2: valorile optiunilor afisate
    var mIcon = null;
    var mIconKey = -1;

    function initialize() {
        View.initialize();
    }

    function group() {
        return Settings.groups()[mSetting];
    }

    function count() {
        if (mLevel == 0) {
            return Settings.KEYS.size();
        } else if (mLevel == 1) {
            return Settings.CATEGORIES + 1; // primul rand e "Nimic"
        }
        return mItems.size();
    }

    function label(i) {
        if (mLevel == 0) {
            return WatchUi.loadResource(Settings.titles()[i]);
        } else if (mLevel == 1) {
            return i == 0 ? Settings.optionName(0, 0)
                : WatchUi.loadResource(Settings.categoryNames()[i - 1]);
        }
        return Settings.optionName(group(), mItems[i]);
    }

    function saved() {
        return Settings.get(Settings.KEYS[mSetting], 0);
    }

    // ---- Navigare ----

    function move(step) {
        var n = count();
        mIndex = (mIndex + step + n) % n;
        WatchUi.requestUpdate();
    }

    function select() {
        if (mLevel == 0) {
            mSetting = mIndex;
            if (group() == 0) {
                mLevel = 1;
                mIndex = Settings.categoryOf(saved());
            } else {
                mItems = [];
                var n = Settings.optionCount(group());
                for (var i = 0; i < n; i++) {
                    mItems.add(i);
                }
                openOptions();
            }
        } else if (mLevel == 1) {
            if (mIndex == 0) {
                save(0);
            } else {
                mCategory = mIndex;
                mItems = Settings.categoryFields(mIndex);
                openOptions();
            }
        } else {
            save(mItems[mIndex]);
        }
        WatchUi.requestUpdate();
    }

    function openOptions() {
        mLevel = 2;
        var at = mItems.indexOf(saved());
        mIndex = at < 0 ? 0 : at;
    }

    function save(value) {
        Application.Properties.setValue(Settings.KEYS[mSetting], value);
        Application.getApp().refresh();
        toMain();
    }

    function toMain() {
        mLevel = 0;
        mIndex = mSetting;
        mItems = null;
    }

    // Intoarce false cand suntem deja la primul nivel (se inchid setarile)
    function back() {
        if (mLevel == 0) {
            return false;
        }
        if (mLevel == 2 && group() == 0) {
            mLevel = 1;
            mIndex = mCategory;
            mItems = null;
        } else {
            toMain();
        }
        WatchUi.requestUpdate();
        return true;
    }

    // ---- Desenare ----

    function onUpdate(dc) {
        dc.clearClip();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var n = count();
        var title = WatchUi.loadResource(
            mLevel == 0 ? Rez.Strings.SettingsTitle : Settings.titles()[mSetting]);
        drawTitle(dc, title);
        text(dc, 60, 64, Graphics.FONT_XTINY, (mIndex + 1).toString() + "/" + n.toString(), 90);

        // Randul curent, evidentiat
        dc.fillRectangle(0, 80, 176, 44);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_WHITE);
        var name = label(mIndex);
        if (mLevel == 0) {
            var value = Settings.get(Settings.KEYS[mIndex], 0);
            text(dc, 88, 92, best(dc, name, 164), name, 164);
            text(dc, 88, 112, Graphics.FONT_XTINY,
                Settings.optionName(Settings.groups()[mIndex], value), 164);
        } else {
            text(dc, 88, 102, best(dc, name, 164), name, 164);
            if (isSaved(mIndex)) {
                dc.fillRectangle(66, 117, 44, 3); // optiunea folosita acum
            }
        }

        // Urmatoarele doua
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        if (n > 1) {
            text(dc, 88, 136, Graphics.FONT_XTINY, label((mIndex + 1) % n), 148);
        }
        if (n > 2) {
            text(dc, 88, 156, Graphics.FONT_XTINY, label((mIndex + 2) % n), 112);
        }
        drawIcon(dc);
    }

    function isSaved(i) {
        if (mLevel == 1) {
            return Settings.categoryOf(saved()) == i;
        }
        return mItems[i] == saved();
    }

    function drawTitle(dc, title) {
        var font = Graphics.FONT_XTINY;
        if (dc.getTextWidthInPixels(title, font) <= 78) {
            text(dc, 60, 38, font, title, 78);
            return;
        }
        // Doua randuri, taiate la spatiul cel mai apropiat de mijloc
        var cut = -1;
        for (var i = 1; i < title.length() - 1; i++) {
            if (title.substring(i, i + 1).equals(" ")
                    && (cut < 0 || distance(i, title) < distance(cut, title))) {
                cut = i;
            }
        }
        if (cut < 0) {
            text(dc, 60, 38, font, title, 78);
            return;
        }
        text(dc, 62, 24, font, title.substring(0, cut), 72);
        text(dc, 57, 43, font, title.substring(cut + 1, title.length()), 88);
    }

    function distance(i, s) {
        var d = 2 * i - s.length();
        return d < 0 ? -d : d;
    }

    function best(dc, s, width) {
        return dc.getTextWidthInPixels(s, Graphics.FONT_TINY) <= width
            ? Graphics.FONT_TINY : Graphics.FONT_XTINY;
    }

    function text(dc, x, y, font, s, width) {
        var end = s.length();
        while (end > 1 && dc.getTextWidthInPixels(s, font) > width) {
            end -= 1;
            s = s.substring(0, end);
        }
        dc.drawText(x, y, font, s,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawIcon(dc) {
        var cx = 144;
        var cy = 31;
        if (WatchUi has :getSubscreen) {
            var s = WatchUi.getSubscreen();
            if (s != null) {
                cx = s.x + s.width / 2;
                cy = s.y + s.height / 2;
            }
        }
        var key = mLevel * 10000 + mSetting * 100 + mIndex;
        if (mLevel == 2 && group() == 0) {
            key += mCategory * 100000;
        }
        if (key != mIconKey) {
            mIconKey = key;
            mIcon = null; // eliberam iconita veche inainte de a incarca alta
            var id = null;
            if (mLevel == 0) {
                id = Icons.setting(mIndex);
            } else if (mLevel == 1) {
                id = Icons.category(mIndex);
            } else {
                id = Icons.option(group(), mItems[mIndex], mSetting);
            }
            mIcon = id instanceof Lang.String ? id : WatchUi.loadResource(id);
        }
        if (mIcon instanceof Lang.String) {
            text(dc, cx, cy, Graphics.FONT_TINY, mIcon, 54);
        } else {
            dc.drawBitmap(cx - 20, cy - 20, mIcon);
        }
    }
}

class SettingsDelegate extends WatchUi.BehaviorDelegate {
    var mView;

    function initialize(view) {
        BehaviorDelegate.initialize();
        mView = view;
    }

    function onNextPage() {
        mView.move(1);
        return true;
    }

    function onPreviousPage() {
        mView.move(-1);
        return true;
    }

    function onSelect() {
        mView.select();
        return true;
    }

    function onBack() {
        return mView.back();
    }
}
