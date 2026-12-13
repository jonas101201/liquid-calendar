# Lyven Calendar 0.3.11 · Beta

## Plan a block with breaks

Enter a start and end time in the compact editor. For a workshop from 07:45 to 11:00, choose **+ Break** and enter 09:15 to 09:30. Week view leaves those 15 minutes blank. Add more breaks as needed. Moving the event moves its breaks too. Edit the series to change every occurrence.

The whole block remains reserved when finding free time. JSON backups and event templates retain breaks. ICS exports contain the overall time range only.

## Other changes

- Quick add accepts ranges such as `tomorrow 15:00-16:30 Design review`. An earlier end time means the following day.
- Pick a calendar color or override it for one entry with a custom `#RRGGBB` value. Reset the override to follow the calendar again.
- The sidebar and editor group common actions together. The native app and Plasma widget share the time and color controls.

## Install or update

Back up your calendar first. Quit the old app with **Ctrl+Q** and use the same installation type to keep your data location. Existing app IDs and storage paths are unchanged.

- **Native Fedora / KDE Plasma 6** — Extract a source archive and run `python3 installieren.py`. Use `python3 installieren.py --with-widget` to update the optional Plasma widget too.
- **Flatpak x86_64** — From the download directory run `flatpak install --user ./lyven-calendar-0.3.11-x86_64.flatpak`. The sandbox has a separate database. See the [Flatpak guide](https://github.com/jonas101201/Lyven-calendar/blob/v0.3.11/flatpak/README.md).

This local-first beta has no cloud sync. JSON import skips existing IDs. Older versions may not understand templates with breaks. See [known issues](https://github.com/jonas101201/Lyven-calendar/blob/v0.3.11/KNOWN_ISSUES.md) before downgrading.
