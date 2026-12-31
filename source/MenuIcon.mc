import Toybox.Lang;

// Iconitele din cercul ecranului de setari. O iconita e fie un bitmap de
// 40 x 40, fie un text scurt. Se intoarce doar id-ul: bitmapul se incarca
// in SettingsView, cate unul pe rand.
module Icons {

    // Aceeasi ordine ca in Fields.mc / Extra.mc (0-61)
    function field(id) {
        return [
            Rez.Drawables.I90, Rez.Drawables.I107, Rez.Drawables.I107, Rez.Drawables.I107,
            Rez.Drawables.I107, Rez.Drawables.I104, Rez.Drawables.I115, Rez.Drawables.I115,
            Rez.Drawables.I100, Rez.Drawables.I99, Rez.Drawables.I102, Rez.Drawables.I109,
            Rez.Drawables.I98, Rez.Drawables.I98, Rez.Drawables.I119, Rez.Drawables.I110,
            Rez.Drawables.I114, Rez.Drawables.I97, Rez.Drawables.I116, Rez.Drawables.I123,
            Rez.Drawables.I121, Rez.Drawables.I120, Rez.Drawables.I41, Rez.Drawables.I112,
            Rez.Drawables.I113, Rez.Drawables.I116, Rez.Drawables.I116, Rez.Drawables.I105,
            Rez.Drawables.I118, Rez.Drawables.I117, "UV", Rez.Drawables.I103,
            Rez.Drawables.I118, Rez.Drawables.I113, Rez.Drawables.I113, Rez.Drawables.I123,
            Rez.Drawables.I125, Rez.Drawables.I119, Rez.Drawables.I126, "O2",
            Rez.Drawables.I101, Rez.Drawables.I35, "VO2", "VO2",
            Rez.Drawables.I38, Rez.Drawables.I36, Rez.Drawables.I62, Rez.Drawables.I61,
            "5K", "10K", "21K", "42K",
            Rez.Drawables.I122, Rez.Drawables.I107, Rez.Drawables.I115, Rez.Drawables.I97,
            Rez.Drawables.I95, Rez.Drawables.I109, Rez.Drawables.I121, Rez.Drawables.I64,
            Rez.Drawables.I107, Rez.Drawables.I116
        ][id];
    }

    // Aceeasi ordine ca Settings.KEYS
    function setting(i) {
        return [
            Rez.Drawables.I65, Rez.Drawables.I66, Rez.Drawables.I67, Rez.Drawables.I68,
            Rez.Drawables.I69, Rez.Drawables.I48, Rez.Drawables.I71, Rez.Drawables.I72,
            Rez.Drawables.I73, Rez.Drawables.I74, Rez.Drawables.I75, Rez.Drawables.I109,
            Rez.Drawables.I64, "09", Rez.Drawables.I77, Rez.Drawables.I78,
            Rez.Drawables.I79, Rez.Drawables.I80, Rez.Drawables.I81, Rez.Drawables.I82,
            "1.2k", Rez.Drawables.I83, Rez.Drawables.I84
        ][i];
    }

    function category(i) {
        return [Rez.Drawables.I90, Rez.Drawables.I107, Rez.Drawables.I115, Rez.Drawables.I104,
                Rez.Drawables.I62, Rez.Drawables.I113, Rez.Drawables.I119, Rez.Drawables.I98][i];
    }

    // Iconita unei optiuni; daca nu are una proprie, ramane cea a setarii
    function option(group, value, settingIndex) {
        if (group == 0) {
            return field(value);
        } else if (group == 1) {
            return field(Settings.RING_FIELDS[value]);
        } else if (group == 3) {
            return [Rez.Drawables.I109, "24", "12"][value];
        } else if (group == 4) {
            return value == 1 ? Rez.Drawables.I89 : Rez.Drawables.I90;
        } else if (group == 5) {
            return [Rez.Drawables.I87, Rez.Drawables.I88][value];
        } else if (group == 7) {
            return [Rez.Drawables.I85, Rez.Drawables.I79, Rez.Drawables.I86][value];
        } else if (group == 8) {
            return [Rez.Drawables.I84, "EN", "RO"][value];
        } else if (group == 9) {
            return [Rez.Drawables.I48, Rez.Drawables.I49, Rez.Drawables.I50,
                    Rez.Drawables.I51, Rez.Drawables.I52][value];
        } else if (group == 11) {
            var offset = value - 12;
            return offset == 0 ? "UTC" : (offset > 0 ? "+" : "") + offset.toString();
        } else if (group == 12) {
            return ["ABC", Rez.Drawables.I104][value];
        } else if ((group == 2 && value == 2) || (group == 10 && value == 0)) {
            return Rez.Drawables.I90;
        }
        return setting(settingIndex);
    }
}
