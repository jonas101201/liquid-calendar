# Lyven Calendar 0.3.11.2 · Beta

## Faster calendar navigation

Switching days, weeks and months takes less work, especially in calendars with many past events. Lyven now skips hidden views and limits recurring event calculations to the dates needed on screen.

When you open Day or Month and return to the same week, Lyven reuses its layout. Changes to events, calendar visibility or filters refresh the week, including edits from the Plasma widget.

## Install or update

Back up your calendar first. Quit the old app with **Ctrl+Q** and use the same installation type to keep your data location. Existing app IDs and storage paths are unchanged.

- **Native Linux** — Extract a source archive and run `python3 installieren.py`. Use `python3 installieren.py --with-widget` to update the optional KDE Plasma 6 widget too.
- **Flatpak x86_64** — From the download directory run `flatpak install --user --or-update ./lyven-calendar-0.3.11.2-x86_64.flatpak`. The sandbox has a separate database. See the [Flatpak guide](https://github.com/jonas101201/Lyven-calendar/blob/v0.3.11.2/flatpak/README.md).

This local-first beta has no cloud sync. JSON import skips existing IDs. Older versions may not understand templates with breaks. See [known issues](https://github.com/jonas101201/Lyven-calendar/blob/v0.3.11.2/KNOWN_ISSUES.md) before downgrading.
