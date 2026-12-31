# Retro Grid

A retro digital watch face for the **Garmin Instinct 3 Solar** (45 mm and 50 mm), written in Monkey C.

*[Versiunea în română](README.ro.md)*

![Retro Grid in four configurations](docs/preview.png)

*Rendered previews with sample data.*

## Features

- **LCD-style time** with dotted "unlit" segments, three digit weights, and optional seconds
- **7 data slots:** three lines at the top, the round window, and up to three at the bottom
- **61 data fields** to choose from in every slot
- **5 bottom layouts:** 3 columns, 2 columns, 3 rows, 2 rows, or 1 large value
- **Progress ring** around the round window with 10 possible sources
- **Text or icon labels**, light or dark theme, Romanian or English on the dial
- **Battery saving:** sensor and weather readings are cached, and seconds can be hidden while the watch is idle
- **On-watch settings**, no phone needed

## Data fields

| Group | Fields |
|---|---|
| Date and time | weekday, date, week number, day of year, second time zone, next calendar event |
| Activity | steps, steps to goal, distance, calories, floors up and down, metres climbed, intensity minutes, move bar |
| Health | heart rate, resting heart rate, Body Battery, stress, SpO2, respiration, sleep score |
| Training | training status, recovery time, VO2 max, weekly run and bike distance, 5K / 10K / half / marathon predictions |
| Weather | current temperature with daily low and high, feels like, rain chance, humidity, wind, UV index, clouds, dew point, tomorrow, 3 hours ahead |
| Sun and moon | sunrise, sunset, daylight left, moon phase |
| Watch | battery % and days, solar intensity, notifications, alarms, phone connection, altitude, pressure, watch temperature |

`--` means the watch has no value for that field yet. Weather and sun times need weather data from a paired phone. Training fields appear once the watch has calculated them.

## Build and install

You need [VS Code](https://code.visualstudio.com), Garmin's **Monkey C** extension, a JDK, and the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with the *Instinct 3 Solar* device downloaded.

1. Clone the repository and open its folder in VS Code.
2. Run **Monkey C: Generate a Developer Key** from the command palette. Save the key outside the repository.
3. Press `F5` and choose `instinct3solar45mm` to start the simulator. The same device covers the 50 mm model.
4. For the watch, run **Monkey C: Build for Device** and choose **Release**.
5. Connect the watch over USB and copy the `.prg` file to `GARMIN/Apps`. On macOS, set the watch to **System > USB Mode > MTP** and use an MTP app such as [OpenMTP](https://openmtp.ganeshrvel.com).

## Settings

On the watch, open the watch face list, select Retro Grid, then choose **Customize**. In the simulator, use **Settings > Trigger App Settings**.

The settings menu is currently in Romanian:

| Menu entry | What it sets |
|---|---|
| Sus, randul 1 / 2 / 3 | The three lines at the top |
| Cerc | Content of the round window |
| Inel cerc | Source of the progress ring |
| Aranjare jos | Bottom layout |
| Jos, camp 1 / 2 / 3 | The bottom slots |
| Secunde | Seconds: always, on wrist raise, never |
| Economie baterie | Battery saving: off, below 20%, always |
| Format ora | Hour format: same as watch, 24 h, 12 h |
| Fus pentru Ora 2 | Offset of the second time zone (no automatic daylight saving) |
| Zero la ora | Leading zero on the hour |
| Tema | Theme: light, dark |
| Culoare cerc | Round window: inverted, same as screen |
| Grosime cifre | Digit weight: thin, normal, bold |
| Segmente stinse | Dotted unlit segments |
| Linii despartitoare | Divider lines |
| Detalii sub valori | Units and progress bars |
| Etichete | Labels: text, icons |
| Limba pe ecran | Dial language: Romanian, English |

For the longest battery life, set **Secunde** to *La ridicarea mainii* and **Segmente stinse** to *Nu*.

## Permissions

| Permission | Used for |
|---|---|
| `SensorHistory` | Body Battery, stress, SpO2, altitude, pressure, temperature |
| `UserProfile` | Resting heart rate, VO2 max |
| `ComplicationSubscriber` | Training status, sleep score, race predictions, weekly distance, calendar |

The app does not request internet access. Data is only shown on the watch.

## Project structure

```
source/
  RetroGridApp.mc     app entry point
  RetroGridView.mc    layout and drawing
  Fields.mc           core data fields and caching
  Extra.mc            weather, health and training fields
  Settings.mc         on-watch settings menu
resources/            bitmap fonts, icons, strings, default settings
```

## Credits

The bitmap fonts are based on [Barlow](https://github.com/jpt/barlow), licensed under the SIL Open Font License 1.1. See [FONT-LICENSE.txt](FONT-LICENSE.txt).

This is an independent project, not affiliated with or endorsed by Garmin. Garmin, Instinct, Connect IQ and Body Battery are trademarks of Garmin Ltd. or its subsidiaries.
