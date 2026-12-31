# Retro Grid

A retro digital watch face for the **Garmin Instinct 3 Solar** (45 mm and 50 mm), written in Monkey C.

## Screenshots

| 3 columns | 3 rows, dark, icons | 2 rows with weather |
|:---:|:---:|:---:|
| ![Light theme with steps, heart rate and battery in three columns](docs/screenshots/three-columns.png) | ![Dark theme with steps, heart rate and weekly run distance in three rows](docs/screenshots/dark-rows-icons.png) | ![Weather and remaining daylight in two rows](docs/screenshots/two-rows-weather.png) |
| **1 large value, dark** | **2 columns, bold digits** | **Health fields, 12-hour** |
| ![Dark theme with a large step count and weather in the round window](docs/screenshots/large-value.png) | ![5K prediction and recovery time in two columns](docs/screenshots/two-columns-bold.png) | ![Sleep score, resting heart rate and respiration with icons](docs/screenshots/health-icons.png) |

*Rendered from the watch face code with sample data.*

## Features

- **LCD-style time** with dotted "unlit" segments, three digit weights, and optional seconds
- **7 data slots:** three lines at the top, the round window, and up to three at the bottom
- **61 data fields** to choose from in every slot
- **5 bottom layouts:** 3 columns, 2 columns, 3 rows, 2 rows, or 1 large value
- **Progress ring** around the round window with 10 possible sources
- **Text or icon labels**, light or dark theme
- **Battery saving:** sensor and weather readings are cached, and seconds can be hidden while the watch is idle
- **On-watch settings**, no phone needed, with an icon for each entry in the round window
- **English and Romanian**, following the watch language, with English as the fallback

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

On the watch, open the watch face list, select Retro Grid, then choose **Customize**. In the simulator, use **Settings > Trigger App Settings**. Move with **UP** and **DOWN**, choose with **GPS**, go back with **BACK**. Data fields are grouped by category, and a line marks the option in use.

| Setting | Options |
|---|---|
| Top line 1 / 2 / 3 | Any data field |
| Round window | Any data field |
| Progress ring | None, battery, steps, Body Battery, intensity minutes, floors, stress, solar intensity, chance of rain, sleep score, daylight left |
| Bottom layout | 3 columns, 2 columns, 3 rows, 2 rows, 1 large value |
| Bottom field 1 / 2 / 3 | Any data field |
| Seconds | Always, on wrist raise, never |
| Battery saver | Off, below 20% battery, always |
| Hour format | Same as watch, 24-hour, 12-hour |
| Second time zone | UTC-12 to UTC+14 (no automatic daylight saving) |
| Leading zero | On, off |
| Theme | Light, dark |
| Round window color | Inverted, same as screen |
| Digit weight | Thin, normal, bold |
| Unlit segments | On, off |
| Divider lines | On, off |
| Units and bars | On, off |
| Short numbers | On, off: 12480 becomes 12.4k, rounded down (steps, calories, steps to goal, altitude, ascent) |
| Labels | Text, icons |
| Watch face language | Same as watch, English, Romanian |

For the longest battery life, set **Seconds** to *On wrist raise* and turn **Unlit segments** off.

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
  Settings.mc         setting names, options and field categories
  SettingsView.mc     on-watch settings screen
  MenuIcon.mc         settings icons for the round window
resources/            bitmap fonts, icons, English strings, default settings
resources-ron/        Romanian strings
```

## Credits

The bitmap fonts are based on [Barlow](https://github.com/jpt/barlow), licensed under the SIL Open Font License 1.1. See [FONT-LICENSE.txt](FONT-LICENSE.txt).

This is an independent project, not affiliated with or endorsed by Garmin. Garmin, Instinct, Connect IQ and Body Battery are trademarks of Garmin Ltd. or its subsidiaries.
