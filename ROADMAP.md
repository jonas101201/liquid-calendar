# Lyven Calendar Roadmap

**Current beta** [0.3.11.1](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.11.1) · **Updated** 2026-12-14

Lyven’s next goal is to turn a list of tasks into a realistic day or week. Planning will run locally, without an account, cloud service or generative AI. The milestones below describe intended behavior. Dates and priorities may change with testing and feedback.

## Local planning from 0.4.0 to 0.5.0

Today, **Find time** suggests a free slot for one task. Multiple calendars shipped in 0.3.10, breaks in 0.3.11 and collapsible calendar groups in 0.3.11.1. The next releases build on those features.

| Target | Feature | What you will be able to do |
| --- | --- | --- |
| **0.4.0** | Flexible tasks and planning settings | Give a task a deadline, preferred time window and permission to split it. Set working hours, preferred focus times, maximum session length, minimum breaks, buffers after appointments and eligible weekdays. |
| **0.4.1** | Plan my day | Preview a schedule based on available time, deadlines and priorities. Adjust it, apply it or discard it. See which tasks could not fit and why. |
| **0.4.2** | Rescheduling | Replan unfinished work when a session is missed or a new appointment conflicts. Choose Off, Suggest changes or Automatic. Automatic changes require explicit opt-in. |
| **0.4.3** | Focus mode | Start a timed session from a task block, pause or finish it and carry any remaining work into the next planning proposal. |
| **0.5.0** | Plan my week | Spread flexible work across eligible days before its deadlines. Review the week as a whole and flag days with insufficient capacity. |

### How a plan should behave

- **Protect fixed appointments.** Never move them automatically. Hidden calendars and breaks inside appointments still reserve time. Weekend planning is a separate choice from hiding weekends in Week.
- **Keep proposals reversible.** Previewing or dismissing a plan leaves the calendar unchanged. Recheck availability before applying changes and let users undo the plan as one action.
- **Keep one task across sessions.** Split only when allowed. Show remaining work once, even when the task spans several days. Leave excess work unscheduled and explain the constraint.
- **Make flexibility visible.** Use solid lines for fixed appointments and dashed lines for flexible blocks. Preserve calendar colors and leave breaks blank.

**Example.** A class ends at 14:30. With a one-hour buffer, 45-minute focus sessions and a 15-minute break, Lyven can suggest 15:30–16:15 and 16:30–17:15 for a 90-minute study task. If the second slot is taken, the preview should account for the remaining 45 minutes.

## Beta milestones

| Version | Focus | Planned features | Status |
| --- | --- | --- | --- |
| **0.1.0** | First public beta | Calendar, tasks, agenda and local storage | Released; last bug-fix beta: [`0.1.1-beta.1`](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.1.1-beta.1) |
| **0.2.0** | Task organization | Priorities, checklists and projects | Released 2026-10-28: [`0.2.0-beta.1`](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.2.0-beta.1) |
| **0.3.0** | Faster event creation | Quick entry, improved date and time selection, and event templates | Released 2026-10-28 as [`0.3.6-beta.1`](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.6-beta.1) |
| **0.4.0** | Flexible daily planning | Deadlines, task splitting and planning preferences, followed by daily scheduling, rescheduling and focus mode in 0.4.1–0.4.3 | Next |
| **0.5.0** | Weekly planning | Schedule flexible tasks across the week and identify capacity problems | Planned |
| **0.6.0** | Import and sharing | ICS import with a preview and duplicate detection | Planned |
| **0.7.0** | Better reminders | Snooze and multiple reminders per event | Planned |
| **0.8.0** | Synchronization | CalDAV integration and clear handling of synchronization conflicts | Planned |
| **0.9.0** | Accessibility and languages | Full keyboard navigation, contrast options and a foundation for translations | Planned |
| **0.10.0** | Preparing for 1.0 | Updates, backup restoration, performance improvements and broader system testing | Planned |

English remains the primary interface language. The language milestone introduces the infrastructure for additional translations.

## Version naming

The ten beta milestones run from **0.1.0** through **0.10.0**. Smaller releases within a milestone can deliver features or fixes. For example, 0.4.1–0.4.3 are part of the fourth milestone. Git tags use the version from `VERSION` with a leading `v`, such as `v0.3.11.1`. The app retains the Beta label until the stable release.

## Local-first security and encryption workstream (proposed)

The project prioritizes **local-first operation, privacy by default, and secure-by-design storage**. In the current beta, SQLite databases and local backup/export files are **not encrypted at rest**. A planned workstream will assess SQLCipher-backed data encryption, secure key storage with a convenient KDE Wallet / Secret Service unlock, optional additional app lock, encryption of sensitive attachments and backups, and safe migration for existing users. The optional Plasma widget and background reminders must keep functioning without embedding keys in QML.

Begin threat modeling, dependency validation, data-path audits and migration prototyping during the remaining beta releases. Resolve the feasible encryption and recovery scope as part of **0.10.0 / 1.0.0 readiness**; add a specific release milestone only after implementation and testing justify it. Do **not** claim encryption is shipped or commit to mandatory password prompts. See [Security Roadmap](docs/SECURITY_ROADMAP.md).

## After the beta milestones

After **0.10.0 Beta**, release candidates can be published as `1.0.0-rc.1`, `1.0.0-rc.2`, and so on, followed by **1.0.0** when the release is ready.

## Feedback and contributions

Share feature suggestions and reproducible bug reports through [GitHub Issues](https://github.com/jonas101201/Lyven-calendar/issues). See [CONTRIBUTING.md](CONTRIBUTING.md) for contribution guidelines.

## Development patch tracking

Each functional patch after the initial 0.3.0 development baseline received the next patch number, retaining `-beta.1`. Documentation-only commits were not numbered separately. **0.3.6-beta.1** publishes the cumulative result; 0.3.0–0.3.5 remain unpublished historical snapshots. Existing published tags are never moved. See the [per-patch changelog](CHANGELOG.md). Future bug fixes increment the patch number, for example 0.3.8-beta.1; the next feature milestone is 0.4.0-beta.1.

The **0.3.7-beta.1** bug-fix patch was released on 28 October 2026. It corrects exact-date search, atomic scheduling and supported date endpoints; the next feature milestone remains 0.4.0. See the [audit record](docs/BUG_AUDIT_0.3.7.md).

The maintenance refactor was published on 28 October 2026 as **0.3.8.1**. The 0.3.8-beta.1 development label was not published separately. This is maintenance of the third milestone; the next feature milestone remains 0.4.0. See the [release record](docs/RELEASE_0.3.8.1.md).

## 0.3.9 interface and editing update

Released on **29 October 2026** as [0.3.9](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.9). This update improves the existing 0.3.x interface and editing workflow; it does not complete the planned 0.4.0 flexible-planning milestone.

## 0.3.9.1 interaction fixes

Released on **29 October 2026** as [0.3.9.1](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.9.1). This patch adds held-pointer dragging to the Month/Week selector and fixes month-view occurrence editing and overnight continuations. The next feature milestone remains 0.4.0.

## 0.3.9.2 merge and display corrections

Source updated on **30 October 2026**. Reworks previously incorrect merging and overlap handling: related events retain independent records, contained events render inside their longer background card, mutual conflict warnings are suppressed and card typography/spacing are simplified. Additional export, navigation and preference fixes are included. See [the source update record](docs/RELEASE_0.3.9.2.md). This maintenance update does not complete the 0.4.0 milestone.

## 0.3.9.2 Beta 2

Released on **30 October 2026** as [0.3.9.2 Beta 2](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.9.2-beta.2). Publishes the corrected event-linking source and first separate Flatpak beta, including sandbox storage and desktop portals. This remains maintenance of the third milestone; the next feature milestone is 0.4.0.

## 0.3.9.3 reliability fixes

Released on **31 October 2026** as [0.3.9.3](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.9.3). Fixes interrupted daily backups, nested-event horizontal drag time drift and Flatpak autostart request lifetime. The next feature milestone remains 0.4.0. See [the release record](docs/RELEASE_0.3.9.3.md).

## 0.3.9.4 task files and calendar polish

Released on **2 November 2026** as [0.3.9.4](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.9.4). Adds local task attachments with portable JSON backups, command search, shortcut help, Undo feedback, balanced titles, continuous contours, stable refresh positions, cancellable background JSON imports and retargetable dialog motion. It does not complete the configurable-planning features scheduled for 0.4.0. See [the release record](docs/RELEASE_0.3.9.4.md).

## 0.3.9.5 reminder maintenance

Released on **9 November 2026** as [0.3.9.5](https://github.com/jonas101201/Lyven-calendar/releases/tag/v0.3.9.5). Fixes literal title handling and UI blocking during native reminder delivery, with asynchronous completion, timeout/retry tracking and real-process regressions. The next feature milestone remains 0.4.0. See [the audit](docs/BUG_AUDIT_0.3.9.5.md).
