# Lyven Calendar · Beta

**Lyven Calendar is a local-first calendar and task planner for Linux.** Organize events across multiple calendars, schedule tasks and set reminders offline. Your data stays on your device. The interface is in English and no account is required.

[Linux installation guide](docs/LINUX.md) · [Flatpak](flatpak/README.md) · [Tested environments](TESTING.md#linux-installation-checks)

**Current beta: 0.3.11.2** · Released **2026-12-14** · **GPL-3.0-or-later**

[Download 0.3.11.2](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.11.2) · [Release notes](RELEASE_NOTES.md) · [Known issues](KNOWN_ISSUES.md) · [Roadmap](ROADMAP.md)

![Today view with synthetic example data](docs/screenshots/today.png)

## New in 0.3.11.2

Move between days, weeks and months faster. Lyven skips hidden views and reuses the current week when you switch back to it. [Release notes](RELEASE_NOTES.md)

## Calendar groups and view options

- In **My calendars**, choose **+ Group** beside an existing calendar. Type a group name or choose one from the list. Click the group heading in the sidebar to collapse it. This keeps events visible. Choose **Ungroup** to move a calendar back to the main list.
- In Week, open **••• → Hide weekends** to show Monday through Friday. Use **Show weekends** to restore the full week. This affects Week only. The app remembers both sidebar and week preferences locally.
- Day cards give the title the available width. In Tasks, expand **Filters** for category, project, priority or schedule. The count shows how many are active.

## Timed entries

Enter **From** and **To** times, add breaks and choose custom colors for calendars or individual entries. Use Quick add for ranges such as `tomorrow 07:45-11:00 Workshop`. The [Lyven UI guide](docs/LYVEN_UI.md) explains how to reuse the controls in other Qt Quick apps.

[Event editor](docs/screenshots/event-editor.png) · [Color picker](docs/screenshots/colors.png) · [Week view](docs/screenshots/week.png)

### Breaks inside timed entries

Choose **+ Break** to add one or more start and end times inside a scheduled event or task. Use × to remove a break. Breaks appear as blank gaps in Week. The full block remains reserved for availability checks and reminders. Dragging a block moves its breaks with it. For recurring entries, edit the series to apply a break to every occurrence. JSON backups retain breaks. ICS exports retain the overall time block only.

## Multiple local calendars

Open **My calendars** in the sidebar to add a calendar, pick a color or remove an empty custom calendar. Use the checkmarks to show or hide entries. Existing entries belong to **Personal**. With multiple calendars, use the **Calendar** field in the event or task editor to move an entry. New entries start in the first visible calendar.

Visibility applies to the desktop app, including search and tasks. Hidden entries still reserve time, send reminders and appear in exports and the Plasma widget. JSON backups keep each entry’s calendar name. Calendar default colors, visibility and empty calendars are local settings included in the SQLite backup.

## Features

- Today overview, 24-hour weekly timeline, month and 7/14/30-day agenda views.
- Undated tasks with optional scheduling, categories, filters and sorting. Complete individual occurrences of repeating tasks while keeping future repetitions open.
- Task priorities, editable checklists and projects, with combined filters and sorting.
- Search across years using titles, projects, checklist steps, locations, notes, dates and partial month/day names.
- Quick event drafts, calendar/time pickers and a reusable event-template library.
- Repeats with selectable weekly weekdays, individual occurrences, reminders and available-time suggestions.
- Conflict-aware local storage, undo, daily backups and optional Plasma widget.
- JSON backup/import and ICS event export.

![Task organization with synthetic example data](docs/screenshots/tasks.png)

Saved events and individual repeat occurrences can be linked through **Actions ▾ → Link with another event…**, with a two-card preview and Undo. For School 07:00–14:00 and Exam 09:00–10:00, the exam appears as an independent card inside School. Both remain editable, movable and removable; **Unlink group** keeps both. Unrelated overlapping bookings still receive separate lanes and conflict indicators. See [event linking](docs/EVENT_LINKS.md).

The release contains native source archives and a separate Flatpak bundle. The Flatpak keeps its own data by default; import a JSON backup to bring in existing events/tasks.

See the [changelog](CHANGELOG.md) for earlier releases.

## Roadmap

The [roadmap](ROADMAP.md#local-planning-from-040-to-050) covers flexible tasks, daily scheduling, rescheduling, focus mode and weekly planning. These features are planned for 0.4.0 through 0.5.0.

## Linux compatibility

The desktop app runs independently of KDE Plasma. Only the optional widget requires **KDE Plasma 6**.

Native installation and startup checks on x86_64 passed on Ubuntu 24.04 (X11 and Wayland), Fedora 43 and Arch Linux (X11), and Debian 13 (offscreen). These checks used virtual displays or offscreen rendering. A user also confirmed Bazzite. See the [test matrix](TESTING.md#linux-installation-checks) for details and limits.

## Flatpak beta

A separate Flatpak bundle is included in the release; build sources are also provided. It uses sandbox-local data and desktop portals for reminders/autostart; existing calendars can be imported through JSON. See [Flatpak installation and build instructions](flatpak/README.md). This does not replace the native installer or publish a Flathub listing.

## Install

Native installs require **Python 3.10–3.14**, venv/pip, access to PyPI and the system Qt platform libraries. See the [Linux installation guide](docs/LINUX.md) for Ubuntu, Debian, Fedora and Arch packages. Native notifications use `notify-send`.

Download a source archive from the [0.3.11.2 release](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.11.2), extract it and open a terminal in its folder:

```bash
python3 installieren.py
```

To also install the optional Plasma widget:

```bash
python3 installieren.py --with-widget
```

No sudo is needed. The installer creates a per-user virtual environment with pinned Qt dependencies and an application-menu entry **Lyven Calendar Beta**. It backs up existing program files and never opens or modifies the event database. The download contains source code, not bundled third-party runtime binaries.

After an update, quit the old app using **Ctrl+Q** and reopen it. Add **Lyven Calendar (Beta)** through Plasma's widget picker if installed. An active widget must support sharing protocol 3 for selected-weekday repeats. If an old widget is active, use **Connect** when prompted; this briefly reloads the desktop and panels.

Tray support and reminder delivery depend on your desktop session. If your desktop has no system tray, keep the app open for reminders. See [known limitations](KNOWN_ISSUES.md).

## Use

Create **+ Event** or **+ Task**. Tasks are undated by default. **Schedule in calendar** or **Find time** assigns a date explicitly; suggestions cover 09:00–18:00. Details reveals categories, repeats, reminders, locations and notes. Dragging a repeating event moves only that occurrence; use **Series** to edit the whole series.

In **+ Task**, choose No priority, Low, Medium or High, enter an optional project and add checklist steps. Tasks remain undated unless explicitly scheduled. The Tasks view combines project, priority, category, status, schedule and text filters; **Reset** clears them. Use **Sort** for priority or project ordering. The checklist counter expands inline steps. Completing all steps does not automatically complete the task.

Projects are created by assigning a name to a task. Project menus show completed/total task records, including detached occurrences. Select a project and use **Edit project** to rename it, merge it with an existing name, or clear its assignments without deleting tasks. App-wide Undo covers these edits. Project names are case-sensitive and limited to 80 characters; `*` is reserved. Each task supports up to 100 checklist steps.

For repeating tasks, inline checklist clicks affect only that occurrence; future repetitions keep their original checklist. **Series** edits the checklist template for the whole series.

**••• → Quick add** (Ctrl+Shift+N) turns `tomorrow 15:00 Dentist for 45m` or `Morgen 15 Uhr Zahnarzt für 45 Minuten` into a preview. **Review event** opens the editor; only **Save** inserts the event. Recognized input includes English/German full weekday names, today/tomorrow/day after tomorrow, ISO dates, `15.03.2027`, `15.03.`, 24-hour `HH:MM`, `15 Uhr`, `3 pm`, `3:45 pm`, `all day`/`ganztägig`, and `for 45m`/`for 2h` durations. Weekdays include today when matching. Relative dates use the actual current day, regardless of the selected month. Missing dates use the selected day, missing times use 09:00, and missing duration is 60 minutes. Ambiguous multiple dates/times and invalid dates are rejected. This is a limited parser; always review the draft.

Use the date picker to browse months and years or the clock buttons to adjust start and end times. Repeat end dates also have a picker. Manual ISO date/time input remains available. The companion widget gets these pickers too.

**Actions ▾ → Save template…** in the event editor stores title, time, duration, breaks, category, reminder, location and notes. **••• → Event templates → Use** creates a fresh draft on the selected day. Dates, repeats, completion states, task details and series identities are never copied. Templates currently support events only. The library supports up to 50 templates with names of 1–80 characters; manage a template to rename or delete it. Existing events are unaffected by template deletion. Template changes are separate from event Undo.

![Quick event preview with synthetic data](docs/screenshots/quick-add.png)

For **Repeat → Weekly**, select one or more days under **Repeats on** (e.g. Mon/Wed/Fri). The start date is the earliest allowed date; only selected weekdays occur. At least one day stays selected. Existing weekly series without an explicit day selection retain their original weekday until edited. JSON backups and ICS `BYDAY` exports preserve the selection. Editing, moving or completing one occurrence does not change the other days.

Search `today`, `tomorrow`, `day after tomorrow`, `wed`, `nov`, `2027-03-15` or `15.03.2027`. Dates use English names and 24-hour time. German query aliases remain supported, but there is no language selector. Slash-based US dates are not supported.

When completing a repeating task, only the selected occurrence is completed. You can reopen that occurrence without creating a duplicate. If an older beta marked a whole series completed, explicitly reopen that legacy series to make future occurrences available again. Updating does not automatically rewrite stored completion states.

Reminders require the app to be open or running in the tray. Closing the window may keep it running. **Ctrl+Q** fully quits. Optional login startup is disabled by default.

- **Ctrl+Shift+N:** quick event entry
- **Ctrl+N:** new event
- **Ctrl+F:** search
- **Ctrl+Z:** undo last change
- **Ctrl+Q:** quit app and reminders

## Local-first security direction

Local-first design and user data ownership are core goals. The current beta uses **plaintext SQLite**, and its local backup/export files are **not database-encrypted**. Encryption should not be assumed. A future design aims for **encrypted storage and backups with convenient OS-backed unlocking**, plus an optional additional app lock. Implementation requires testing key recovery, safe migration and Plasma widget/reminder access. See the [security roadmap](docs/SECURITY_ROADMAP.md) and the [Calendar milestones](ROADMAP.md). These are **plans, not current security features**.

## Data and privacy

No cloud synchronization, account sign-in or analytics are implemented. Data stays local. The app shares the companion widget's SQLite database at:

```text
~/.local/share/plasmashell/QML/OfflineStorage/Databases/dd9450f249be1bf7e7f3854d39b8b74b.sqlite
```

Program files are installed under `~/.local/share/liquid-glass-planner/`. Daily data backups are kept in its `backups/` directory (latest 14 daily files). Program-update backups are stored separately within that directory. Back up important data before beta use. JSON preserves events, tasks and their metadata; it does **not** include the separate template library. Automatic SQLite backups include templates. ICS exports calendar events only. Import adds new IDs without replacing existing IDs.

## Develop

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
./launch.sh --smoke-test
.venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
```

Use `--smoke-test` or `--database /path/to/a/test.sqlite` for development. Do not run against a personal database. See [TESTING.md](TESTING.md), [CONTRIBUTING.md](CONTRIBUTING.md) and [THIRD_PARTY.md](THIRD_PARTY.md).

## License

Copyright © 2026 Jonas. Project source and assets are licensed under **GNU GPL version 3 or later**, without warranty. See [LICENSE](LICENSE) and [NOTICE](NOTICE). External dependencies retain their own licenses; see [THIRD_PARTY.md](THIRD_PARTY.md).
