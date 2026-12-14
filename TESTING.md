# Testing

## 0.3.11.2

The bridge and QML tests cover event notifications during navigation, reuse of the current week and refresh after external edits. For a manual check, switch between Day, Week and Month with recurring entries and breaks. Edit a recurring entry while Week is hidden and confirm the new time and gaps appear when returning to Week.

## 0.3.11.1

228 Python tests passed for this patch.

The bridge suite covers independent calendar visibility and group collapse, settings persistence and work-week filtering. The offscreen QML suite checks title truncation, five-column geometry, the calendar group editor, sidebar collapse and task filter disclosure. Check both themes at 980 × 680 and desktop width with at least one full week of timed entries.

## 0.3.11

226 Python tests cover the source release, including range parsing and break persistence. The offscreen QML checks exercise custom HEX input, reset, multiple breaks, overlap validation, blank gaps and removal. Live Plasma integration still needs a desktop check.

## 0.3.10

Run the Python suite and the Qt checks in the Tests workflow. The planner bridge tests cover calendar persistence, validation and removal. The QML checks exercise the three-way view switcher with and without motion and verify that editing visible entries preserves hidden ones.

## 0.3.9.5 reminder regressions

`tests/test_native_notifications.py` uses temporary synthetic `notify-send` executables and the real Qt event loop. It checks literal `--help`/Unicode arguments, a responsive 20 ms timer during a 350 ms child, queue ordering, nonzero exit, missing executable, timeout without duplicate completion, cancellation/reuse and shutdown. Bridge tests verify acknowledgement-only delivery records, suppression of pending duplicates, failed-attempt retry and successful-setting-write-only pause cancellation. The full suite contains **218 Python tests**. Existing import, attachments, refresh, linked events and real QML interactions remain required. No desktop notifications or personal database are used by these tests.

## 0.3.9.3 regression checks

182 Python tests include genuine interrupted SQLite copies, repair of empty/corrupt daily snapshots, rename failure/retry, preservation of an existing valid snapshot and concurrent creators. The actual nested-card Qt check covers horizontal, vertical and combined drags, including a 09:37 start. The private D-Bus service records remote Close calls, suppresses late permission grants after cancellation and verifies a successful retry with an alternative handle. All records and services are synthetic.

## Flatpak beta checks

176 Python regressions pass both natively and in the installed Flatpak. The private D-Bus test verifies portal marshalling, asynchronous notification acknowledgment, literal titles and background autostart permission results. The package and native smoke checks use temporary databases. Nested geometry/edit-target checks run with the BaseApp's Python/PySide in the sandbox; AppStream metadata validates. See [Flatpak scope and desktop acceptance limits](flatpak/README.md).

## 0.3.9.2 validation

`python tests/check_nested_events.py` checks real School/Exam card geometry, separate edit targets in both themes and external conflict reporting with an isolated synthetic database. Layout regressions also cover filtered parents, overnight segments and randomized group-conflict comparisons.

176 Python tests, eight JavaScript suites and native QML interactions cover independent content retention, editor drafts, recurring-occurrence cancellation, stale source rejection, linked-card visibility, unlink/Undo, independent rescheduling and deletion cleanup. JSON retains the relationship; ICS keeps separate event records. Shared app/widget group validation and cleanup are checked with synthetic data.

## Development audit after 0.3.9.1

156 Python tests include fresh JSON/ICS export snapshots, preservation of existing exports after read and partial-write failures, failed settings writes and date/export bounds. Eight JavaScript suites include Europe/Berlin daylight-saving cases and Unicode ICS folding/unfolding. Actual Qt checks cover undated-task/month filter isolation, Today/date-jump recovery, unsupported date validation and a failed theme-choice save. Separate independent Qt scripts verify both ICS error buttons without losing prior import text. See [the audit record](docs/BUG_AUDIT_0.3.9.1_FOLLOWUP.md).

## Historical 0.3.9.1 interaction follow-up

Month/Week drag checks hold the left mouse button, move the indicator before release, test bounds and release outside the switch, preserve click/Space activation and cancel when the view is hidden. They run with motion enabled and disabled. Month-card checks physically click Open, Series and completion for a repeating overnight task, verifying the original occurrence date and Undo. JavaScript tests cover overnight carry-in, exact-midnight/all-day exclusions, cancelled sources and distinct daily occurrences. See [the follow-up audit](docs/BUG_AUDIT_0.3.9_FOLLOWUP.md).

## 0.3.9 interface and editing baseline

Adaptive palette checks cover all five accents in light and dark themes, verify hue propagation to calendar/popup glass and check text contrast against panel colors. Opacity-drag regression checks remain enabled.

Opacity regression checks sample 60 real pointer moves: no settings writes or calendar refresh notifications while held, one write on release and one debounced write for a keyboard burst. Appearance notification and duplicate-write suppression have separate unit coverage.

Theme checks exercise all three design choices, persisted selection, live desktop-palette changes in System mode and themed filter/sort menus. Light/dark previews are visually checked at both supported screenshot sizes.

The UI audit adds native keyboard shortcut dispatch, modal guards, appearance controls and persistence/failure handling, frozen week time labels and interrupted popup closure. There are 144 Python tests. Merge regressions cover unsaved form values, edited-date candidate selection, Cancel without writes, invalid drafts, immutable identity, concurrent changes and moved series occurrences (including another date of the same series). The independent Qt review additionally covers opacity limits and keyboard control in both themes, palette propagation and persistence through a fresh Bridge. See [the UI audit](docs/UI_AUDIT_2026-10-29.md).

The actual QML check covers consolidated Calendar navigation, intermediate animation frames, rapid section changes, popup close/reopen, and reduced motion interrupting a running section transition. It also presses and drags both calendar scrollbars before releasing the mouse, checks thumb grab offsets and keyboard endpoints, and verifies initial selection and overflow visibility. It uses an isolated database and synthetic events.

## Historical baseline: 0.3.8.1 maintenance refactor

133 Python tests, all eight JavaScript suites, actual app/widget QML checks and synthetic before/after screenshots cover the extracted controls and occurrence-helper reuse. Two distribution checks verify that stale widget copies are rejected and synchronization preserves widget-specific files. See [the refactor record](docs/REFACTOR_0.3.8.md). The release version is 0.3.8.1, marked as a beta prerelease.

## Historical baseline: 0.3.7-beta.1

The targeted post-release audit adds exact-day search, elapsed-minute planning, atomic booking and date-boundary regressions. Checks use synthetic data only. See [the audit record](docs/BUG_AUDIT_0.3.7.md) for 131 Python tests, eight JavaScript suites, actual Qt checks, isolated widget editing, smoke launches and the two independent review rounds. Hosted checks are associated with the release commit.

## Historical baseline: 0.3.6-beta.1

The [historical source tests](https://github.com/jonas101201/Lyven-calendar/actions/runs/40774771194) passed on Python **3.10, 3.12 and 3.14**, including 122 Python tests, actual Qt checks, smoke launch and eight JavaScript suites. [Security analysis](https://github.com/jonas101201/Lyven-calendar/actions/runs/40774765474) also passed. These results cover source snapshot [`ff0988d`](https://github.com/jonas101201/Lyven-calendar/commit/ff0988d6478d9f260b5df96a2f1b85065ab7e908); final checks are associated with the release tag commit. Automated results do not certify every desktop environment.

0.3.x cumulative coverage:

- **122 Python tests:** all 127 weekly-day subsets, legacy defaults, bounds, exclusions, search, reminders, per-occurrence changes and matching ICS DTSTART/BYDAY export, plus quick-entry defaults, English/German dates and explicit times, am/pm, ambiguity and invalid input, template field allowlists, fresh identity, persistence, caps and concurrent stale changes, plus task priorities, projects, checklist validation, project rename/merge/clear, atomic conflict and membership rejection, project Undo filter context, single-pass project aggregation, Unicode code-point limits, JSON round trips, occurrence-specific checklist progress and scheduling preservation, plus storage conflicts and undo, repeats/exceptions, undated tasks, English date search, free-slot checks, per-occurrence task completion, legacy series reopening, stale/concurrent completion rejection, reminder text, deterministic SQLite closure and rollback, and randomized interval comparisons.
- **Eight JavaScript suites:** weekly-day validation, next/last occurrence, export and backup preservation, plus task-detail validation and backup/search preservation in app and widget, plus calendar calculations, date/search behavior, undated tasks, shared-store merging, English aliases and task-occurrence completion.
- **14 offscreen QML views:** seven views at 980×680 in light and dark themes, plus four additional task renders at 980×680 and 1280×860, editor Save/reopen/invalid-step rejection, real keyboard input into new steps, draft retention after adding/removing steps, editor checkbox persistence, preserved expansion after edits/detachment, long emoji-field round trips and checklist Undo, actual dropdown mouse click and focus, quick-preview-to-editor flow, calendar/time picker signals, template Save/Use/Rename/Delete without accidental event writes, actual task-slot dispatch, Unicode save checks, grouped deletion and both native app Undo and the hidden calendar fallback.
- Independent review additionally compared overlap results against a simple pairwise reference and checked concurrent completion, midnight occurrence dates, connection lifetime and undo alongside unrelated edits.

The 840-occurrence agenda benchmark improved from about 1.55 seconds before the fix to about 0.02 seconds on the development machine. Timings depend on hardware; randomized correctness and operation-count regression checks complement the benchmark.

## 0.3.9.4 calendar polish checks

`python tests/check_polish_details.py` exercises long title geometry, stable visible-record offsets after external insert/update, preserved selection and expanded checklists, popup/dialog reversal, immediate reduced motion, a genuinely slow import's delayed progress UI and cancellation, and absence of loader flashes on fast imports. It uses both themes and synthetic data. `tests/test_async_import.py` checks success/Undo, pre-commit rollback of events and attachment blobs, cancellation while reading or waiting for a backup lock, the commit cancellation boundary, shared-client changes, invalid files/FIFOs and duplicate-job/edit guards. The 0.3.9.4 suite contains **210 Python tests**. See [the implementation record](docs/UX_POLISH.md).

## 0.3.9.4 attachment checks

`tests/test_attachments.py` covers copied files, deduplication, limits, path validation, source deletion, restart, failed-save retry, Cancel without database writes, conflict/transaction rollback, remove/delete/Undo, database backups, portable JSON import/export integrity, legacy database migration, filename search, series copies and external-open dispatch. `python tests/check_attachment_ui.py` exercises both themes and the real task editor's Qt fallback file-selection/acceptance, add/remove/Cancel/save/reopen/Undo flow. `node tests/test-attachments.cjs` checks app/widget metadata compatibility, filename search, completion preservation and incomplete-backup rejection. Tests use synthetic files only; the interactive native file chooser and external viewer acceptance are not automated.

## 0.3.9.4 interaction checks

`python tests/check_interaction_polish.py` uses a temporary database and real Qt key events. It covers multi-word command search, keyboard wrapping, empty results, Escape/focus restoration, modal draft protection, Dark/Light themes, successful-write-only Undo feedback, failed/no-op saves, toast expiry without losing Undo, text-field Undo, a preselected date across initialization, failed-save retry, duplicate Save rejection, and retargeted/reduced-motion section transitions. The workflow runs it alongside the existing calendar/editor and widget checks.

## Run the checks

From the repository root with requirements installed in a virtual environment:

```bash
python -m unittest discover -s tests -p 'test_*.py' -v
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software python tests/check_qml.py
python scripts/sync_widget_sources.py --check
python tests/check_widget_editor.py
python tests/check_polish_details.py
python tests/check_interaction_polish.py
python tests/check_attachment_ui.py
python tests/check_nested_events.py
LIQUID_PORTAL_TEST_BUS=1 dbus-run-session -- python tests/check_desktop_portals.py
python app.py --smoke-test
```

The smoke test automatically uses a temporary database. The QML check also creates an isolated database. Never point test commands at your personal calendar.

For widget logic, install Node.js and run:

```bash
node tests/test-attachments.cjs
node tests/test-calendar.cjs
node tests/test-search.cjs
node tests/test-undated.cjs
node tests/test-widget-sharing.cjs
node tests/test-english.cjs
node tests/test-task-completion.cjs
node tests/test-task-organization.cjs
node tests/test-weekdays.cjs
```

## Linux installation checks

Local x86_64 checks on 2026-12-14 used the working tree after 0.3.11.1, the native installer and PySide6 Essentials 6.10.2. Each check used a fresh home directory, installed as an unprivileged user, checked the XDG desktop entry and launcher version and saved a nonempty screenshot with software rendering.

| System | Python | Display tested | Result |
| --- | --- | --- | --- |
| Debian 13 | 3.12.14 | Qt offscreen | Passed |
| Ubuntu 24.04 LTS container | 3.12.3 | X11 via Xvfb and Wayland via headless Weston | Passed |
| Fedora 43 container | 3.14.10 | X11 via Xvfb | Passed |
| Arch Linux container | 3.14.10 | X11 via Xvfb | Passed |

Bazzite is user-reported. These checks cover installation and startup. They do not establish full desktop integration, hardware acceleration, notification delivery, real login autostart, live Plasma widget behavior or Flatpak compatibility on each distribution. A separate private D-Bus test simulates Plasma service responses.

Install the [native dependencies](docs/LINUX.md), then run one of these commands from the source directory. Use a disposable environment. The script installs dependencies into a temporary virtual environment and cleans it up after the run.

```bash
bash tests/check_linux_install.sh
QT_QPA_PLATFORM=xcb xvfb-run -a bash tests/check_linux_install.sh
# Inside an existing Wayland session
QT_QPA_PLATFORM=wayland bash tests/check_linux_install.sh
```

## Graphics dependencies and screenshots

Hosted Ubuntu CI installs Qt system libraries including libegl1 and libopengl0, even for offscreen checks. This is automated test-environment setup.

To render public screenshots from synthetic data:

```bash
python scripts/screenshots.py
```

Screenshots show the VERSION of the checked-out source. They do not use a personal calendar.

## Validation limits and audit clarification

Installation in a fresh user account has not been validated. Offscreen checks and CI do not replace live desktop testing across supported systems.

The initial audit overstated the reachability of the calendar fallback Undo issue. The native app already hid that action when persistence was attached; its visible global Undo already restored full groups. The internal fallback is now corrected and explicitly tested too.

## Historical baseline: 0.1.0-beta.1

The first public beta had 48 Python tests and five JavaScript suites. Its hosted CI result is preserved [here](https://github.com/jonas101201/Lyven-calendar/actions/runs/40687586088). Those historical counts do not describe the current beta.

## 0.2.0 follow-up audit

An independent review reproduced Unicode validation differences, inline checklist collapse and concurrent project membership changes, then reviewed the corrections. Additional reproductions covered project Undo filtering and quadratic project summaries. See [the audit record](docs/BUG_AUDIT_0.2.0.md) for scope and limits.

Selected-weekday checks also exercise the actual day buttons, the last-day guard and save/reopen behavior. `check_widget_editor.py` loads the real widget editor against a temporary offline database with only the unavailable Kirigami theme lookup stubbed; it verifies weekday editing and preservation of existing priority/project/checklist values. This does not constitute live Plasma testing. Sharing protocol tests reject old version 2 and accept version 3.

## Additional 0.3 pre-release scan

122 Python tests include merge content/limits, stale edits before and after reload, atomic writes and Undo, ten simultaneous entries, short neighboring entries, midnight carry-in and 80 deterministic randomized layout scenarios checked against an overlap oracle. Actual Qt tests exercise the merge dialog preview/confirmation/Undo and synchronized horizontal week scrolling. Eight JavaScript suites, the isolated widget editor and temporary-database smoke launch remain required. These checks use synthetic data and do not establish that all bugs are absent. Final publication checks apply to the release commit.

Selected-occurrence merge tests cover two series, mixed event/occurrence source order, matching-day candidates, self/cancelled exclusion, forged snapshots, concurrent series edits, future-repeat preservation and Undo. Actual Qt tests reproduce the occurrence editor menu and assert that hidden actions occupy zero height with no leading blank row.
