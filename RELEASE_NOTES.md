# Lyven Calendar 0.3.11.1 · Beta

## A clearer day and week

Day cards now use the available width for titles and take up less space. Week has larger time labels and stronger contrast in light and dark themes. Choose **••• → Hide weekends** for a Monday–Friday view. Weekend entries remain in your calendar.

## Organize calendars and tasks

- Open **My calendars** and choose **+ Group** next to a calendar. Collapse the group to shorten the sidebar while keeping its events visible.
- In Tasks, expand **Filters** to refine the list by category, project, priority or schedule. A count shows how many filters are active.
- In the editor, **Details** reveals optional fields and **Actions** contains commands. The aligned date and calendar fields, quieter break controls and highlighted Save button make editing easier.

Group assignments, collapsed groups and the weekend preference stay on this device. Hover transitions follow the motion setting.

## Install or update

Back up your calendar first. Quit the old app with **Ctrl+Q** and use the same installation type to keep your data location. Existing app IDs and storage paths are unchanged.

- **Native Fedora / KDE Plasma 6** — Extract a source archive and run `python3 installieren.py`. Use `python3 installieren.py --with-widget` to update the optional Plasma widget too.
- **Flatpak x86_64** — From the download directory run `flatpak install --user ./lyven-calendar-0.3.11.1-x86_64.flatpak`. The sandbox has a separate database. See the [Flatpak guide](https://github.com/jonas101201/Lyven-calendar/blob/v0.3.11.1/flatpak/README.md).

This local-first beta has no cloud sync. JSON import skips existing IDs. Older versions may not understand templates with breaks. See [known issues](https://github.com/jonas101201/Lyven-calendar/blob/v0.3.11.1/KNOWN_ISSUES.md) before downgrading.
