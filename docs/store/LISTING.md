# App Store and Mac App Store listing (draft)

> **Draft — submission is the owner's (D-024).** Nothing here has been entered in App Store Connect or submitted.
> The apps in these repositories are development and test builds; a listing needs a production build, signing with
> the paid Apple Developer membership (CTRL13-02 in [SECURITY.md](../SECURITY.md)) and the owner's approval
> (AL1-SPEC-0028 R08, AL1-SPEC-0026 BRAND-23). Every feature named below exists in the code today; check again
> against [FEATURE-MAP.md](../FEATURE-MAP.md) before submitting, and replace every `todelora.dev` URL with the
> production website.

This is the canonical copy of the Apple store text for both apps (iPhone: [todelora/ios](https://github.com/todelora/ios),
Mac: this repository). To-do is the product (D-001): the iPhone listing names no Notes, Mail, Calendar or Contacts
module; the Mac listing names its desktop extras after the to-do features and labels them as optional.

## Shared fields

| Field | Value | Limit |
| --- | --- | --- |
| Name | Todelora | 30 characters (8) |
| Primary category | Productivity | |
| Secondary category | none, or Utilities (owner) | |
| Price | Free download | |
| Age rating | Answer the questionnaire in App Store Connect; the apps have no user-generated public content, web browsing, gambling or mature themes (shared lists show comments only to the list's own members) | |
| Copyright | Owner to supply (legal entity and year) | |
| Support URL | `https://todelora.dev/contact/` (DEV website; **replace with production**) | |
| Marketing URL | `https://todelora.dev/` (DEV website; **replace with production**) | |
| Privacy Policy URL | `https://todelora.dev/privacy/` (DEV website, the page the apps open from Settings → About; **replace with production**) | |
| Terms (EULA) | Standard Apple EULA, or `https://todelora.dev/terms/` (the apps link it; **replace with production**) | |

## iPhone (App Store)

**Subtitle** (≤ 30): `To-do lists for your day` (24)

**Promotional text** (≤ 170, can change without a new build):

> Plan your day with My Day, see what is coming in Planned, and keep your lists close, even offline. Optional
> Cloud Sync keeps your devices in step.

**Description** (≤ 4000):

> Todelora is a personal to-do app that keeps your tasks on your device first. It works without an account, and
> offline.
>
> MY DAY
> Pick what you want to do today and see it in one place.
>
> PLANNED
> See what is coming up as a list or a month calendar, and move a task to another day from its menu.
>
> LISTS AND TASKS
> - Lists with colors, in groups you can collapse and reorder
> - Steps, notes, due dates and times, start dates and repeats
> - Several reminders per task
> - Important tasks, tags and color tags, and files attached to tasks
> - Quick add that understands dates as you type, such as "tomorrow 3pm" or "every 2 weeks" (English)
> - Search across your tasks and tags
>
> CLOUD SYNC AND SHARED LISTS (OPTIONAL)
> Sign in with your email address to sync your tasks between your devices, and share a list with other people:
> invite them, assign tasks and comment.
>
> YOUR DATA
> No ads and no tracking. Usage statistics are off unless you turn them on, and never include the text of your
> tasks. Export your tasks at any time, and delete your account from the app.

**Keywords** (≤ 100, comma separated, no spaces needed):
`todo,to-do,tasks,task manager,checklist,planner,reminders,my day,lists,shared lists,offline` (91)

**What's New** (first version): `First release of Todelora for iPhone.`

**Screenshots** (6.9" iPhone, 1320 x 2868, prepared and not uploaded):
[todelora/ios docs/store/iphone](https://github.com/todelora/ios/blob/main/docs/store/iphone/INDEX.md). Suggested
order: my-day, planned, lists, task-detail-attachment-tags, calendar (Planned's month view), settings; light theme for
the first set, dark as an alternative.

## Mac (Mac App Store)

**Subtitle** (≤ 30): `To-do lists and day planner` (27)

**Promotional text** (≤ 170):

> Plan your day with My Day, see the weeks ahead in Planned and keep every list in reach, with keyboard shortcuts
> and drag and drop. Optional Cloud Sync.

**Description** (≤ 4000):

> Todelora is a personal to-do app for the Mac that keeps your tasks on your computer first. It works without an
> account, and offline.
>
> MY DAY
> Pick what you want to do today and see it in one place.
>
> PLANNED
> See what is coming up as a list or a month calendar. Drag a task to another day, or add a task on a date.
>
> LISTS AND TASKS
> - Lists with colors, in groups; reorder them by drag and drop, and drop tasks onto a list
> - Steps, notes, due dates and times, start dates and repeats
> - Several reminders per task
> - Important tasks, tags and color tags, and files attached to tasks
> - Quick add that understands dates as you type, such as "tomorrow 3pm" or "every 2 weeks" (English)
> - Search across your tasks and tags
> - Menu commands and keyboard shortcuts for adding, completing and switching views
>
> CLOUD SYNC AND SHARED LISTS (OPTIONAL)
> Sign in with your email address to sync your tasks between your devices, and share a list with other people:
> invite them, assign tasks and comment.
>
> DESKTOP EXTRAS (OPTIONAL)
> A calendar and the contacts on your Mac sit next to your tasks, and you can turn on Notes in Settings → Features.
> Contacts stay in the Contacts app; nothing is uploaded.
>
> YOUR DATA
> No ads and no tracking. Usage statistics are off unless you turn them on, and never include the text of your
> tasks. Export your tasks at any time, and delete your account from the app.

**Keywords** (≤ 100):
`todo,to-do,tasks,task manager,checklist,planner,reminders,my day,lists,shared lists,offline` (91)

**What's New** (first version): `First release of Todelora for Mac.`

**Screenshots** (2560 x 1600, prepared and not uploaded): [macos/INDEX.md](macos/INDEX.md). Order as numbered: My
Day, task detail, Planned, a list, then the desktop extras (Notes editor, Calendar), light theme first:
[1](macos/light/01-my-day.png) · [2](macos/light/02-task-detail.png) · [3](macos/light/03-planned.png) ·
[4](macos/light/04-list.png) · [5](macos/light/05-notes-editor.png) · [6](macos/light/06-calendar.png).

## In-app purchases (not part of the first listing)

The apps contain StoreKit 2 code for four auto-renewable subscriptions (`HeyGendaKit/Sources/HeyGendaKit/Cloud/StoreBilling.swift`):
`com.todelora.subscription.personal.year`, `.personal.month`, `.family.year` and `.family.month`, one subscription
group per plan (`todelora.personal`, `todelora.family`). No purchase is offered today: the server has no App Store
verification endpoint yet, and store billing is limited to DEV and sandbox testing (D-036). Prices, when the owner
creates the products, are those of D-026: Personal €5/month or €30/year, Family & Friends €10/month or €60/year
(five people including the owner); the annual price is shown first (D-033). Real charges and submission need the
owner's separate approval.

## App Privacy ("nutrition label") draft

Derived from the code (client audit: [SECURITY.md](../SECURITY.md)). Answers apply to both apps. The owner confirms
them against the backend's processing and the published privacy policy before submitting.

**Tracking:** No. The apps contain no advertising, no third-party analytics or tracking SDK, and no advertising
identifier. The only third-party package is GRDB (a local SQLite library).

**Data used to track you:** none.

**Data linked to you** (only when the person signs in or turns on the option named):

| Apple category | Data type | When | Purpose | Source in code |
| --- | --- | --- | --- | --- |
| Contact Info | Email Address | Creating an account or signing in (email code) | App Functionality | `Cloud/APIClient.swift` (`/v1/auth/email/start`, `/verify`) |
| Identifiers | User ID | Signed in (the account's id, used by the server for sync and entitlements) | App Functionality | `Cloud/APIClient.swift` |
| User Content | Other User Content | Cloud Sync or shared lists turned on: tasks, lists, steps, notes, tags, shared-list comments | App Functionality | `Cloud/SyncEngine.swift`, `Cloud/SharedLists.swift` |
| User Content | Photos or Videos; Other User Content (files) | A file or picture attached to a synced task, or a picture in a synced note (Mac) | App Functionality | `SyncEngine.uploadTaskFiles`, `/v1/note-assets/` |
| Usage Data | Product Interaction | Only after the person turns on Settings → Privacy & data → Share usage statistics (off by default): counts of actions such as "task created", with fixed values only | Analytics | `Core/Telemetry.swift` |
| Diagnostics | Crash Data | Same opt-in: whether the previous run ended unexpectedly (`app_crashed`, kind only, no crash log) | Analytics | `Core/Telemetry.swift` |
| Identifiers | Device ID | Same opt-in: a random installation id made when statistics are turned on and deleted when they are turned off (declared conservatively; the owner decides whether Apple's definition applies) | Analytics | `Core/Telemetry.swift` |
| Purchases | Purchase History | Only once subscriptions are enabled: App Store transactions sent to the server for verification | App Functionality | `Cloud/StoreBilling.swift` (not active today) |

Usage statistics sent while signed in carry the account's session, so they are declared as linked; as a guest they
carry only the random installation id. They never contain task, list or note text, search words, names, email
addresses or object ids (`TelemetryTests.everyEventUsesRegistryNamesAndValuesOnly`).

**Data not collected:** location, contacts (the Mac Contacts module reads and edits the system Contacts on the device
and uploads nothing), health, financial information, sensitive information, browsing and search history (search runs
on the device), audio, emails or text messages, other diagnostic data ("Copy diagnostics" only copies to the
clipboard when the person presses it). Without an account the apps send no personal data; with usage statistics off they send no usage data.
