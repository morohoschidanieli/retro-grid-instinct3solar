import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Iconita afisata in cercul din colt pentru randul selectat din meniu.
// Un singur caracter = pictograma din FontI; mai multe = text scurt cu FontX.
class MenuIcon extends WatchUi.Drawable {
    var mSpec;

    function initialize(spec) {
        Drawable.initialize({:width => 62, :height => 62});
        mSpec = spec;
    }

    function draw(dc) {
        // Randul din meniu are si el o zona mica pentru iconita; acolo nu desenam
        if (dc.getHeight() < 40) {
            return;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.drawText(dc.getWidth() / 2, dc.getHeight() / 2, Icons.font(mSpec.length() > 1), mSpec,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

module Icons {
    var mIconFont = null;
    var mTextFont = null;

    // Fonturile se incarca abia cand se deschide meniul
    function font(isText) {
        if (isText) {
            if (mTextFont == null) {
                mTextFont = WatchUi.loadResource(Rez.Fonts.FontX);
            }
            return mTextFont;
        }
        if (mIconFont == null) {
            mIconFont = WatchUi.loadResource(Rez.Fonts.FontI);
        }
        return mIconFont;
    }

    // Aceeasi ordine ca in Fields.mc / Extra.mc (0-61)
    const FIELDS = [
        "Z", "k", "k", "k", "k", "h", "s", "s", "d", "c",
        "f", "m", "b", "b", "w", "n", "r", "a", "t", "{",
        "y", "x", ")", "p", "q", "t", "t", "i", "v", "u",
        "UV", "g", "v", "q", "q", "{", "}", "w", "~", "O2",
        "e", "#", "VO2", "VO2", "&", "$", ">", "=", "5K", "10K",
        "21K", "42K", "z", "k", "s", "a", "_", "m", "y", "@",
        "k", "t"
    ];

    // Iconita unei optiuni; own = iconita setarii, pentru optiunile fara una proprie
    function option(group, value, own) {
        if (group == 0) {
            return FIELDS[value];
        } else if (group == 1) {
            return FIELDS[Settings.RING_FIELDS[value]];
        } else if (group == 2) {
            return value == 2 ? "Z" : own;
        } else if (group == 3) {
            return ["m", "24", "12"][value];
        } else if (group == 4) {
            return value == 1 ? "Y" : "Z";
        } else if (group == 5) {
            return ["W", "X"][value];
        } else if (group == 7) {
            return ["U", "O", "V"][value];
        } else if (group == 8) {
            return ["T", "EN", "RO"][value];
        } else if (group == 9) {
            return value.toString();
        } else if (group == 10) {
            return value == 0 ? "Z" : own;
        } else if (group == 11) {
            var offset = value - 12;
            return offset == 0 ? "UTC" : (offset > 0 ? "+" : "") + offset.toString();
        } else if (group == 12) {
            return ["ABC", "h"][value];
        }
        return own;
    }
}
