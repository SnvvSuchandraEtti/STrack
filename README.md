<p align="center">
  <img src="screenshots/hero-banner.svg" alt="STrack — Student &amp; Faculty Academic Suite" width="100%" />
</p>

# STrack — Student & Faculty Academic Suite (`STrack`)

**Type:** Flutter app — dual-portal student attendance, study vault, timetable & faculty roll-call suite

A clean, offline-first academic companion prototype built in Flutter Web & Mobile. Replaces the original fragmented prototype (which mixed e-commerce files and a `"Coming Soon"` staff screen) with a unified Student + Faculty suite featuring a 75% safe-skip attendance predictor, interactive calendar, **all 12 real NPTEL IoT study PDFs**, assignments tracker, weekly timetable, and daily roll-call publishing.

## Screenshots

![STrack Student Dashboard in light mode at 1440px](screenshots/after-dashboard-1440.png)
![STrack interactive Attendance Calendar at 1440px](screenshots/after-attendance-1440.png)
![STrack NPTEL IoT Study Vault (12 Weeks) at 1440px](screenshots/after-vault-1440.png)
![STrack Faculty & Staff Roll-Call Console at 1440px](screenshots/after-staff-1440.png)
![STrack responsive mobile layout at 375px](screenshots/after-mobile-375.png)

## What it does

- Unifies student and faculty workflows behind a single responsive Material 3 shell (`NavigationRail` on desktop, `NavigationBar` on mobile) with a quick **Student View / Staff View** toggle.
- Tracks overall & per-subject attendance against a **75% requirement**, calculating exact safe-skip classes or consecutive classes needed to recover.
- Preserves all **12 real NPTEL IoT Week 01–12 Google Drive PDF links** from the original `lib/pdf.dart` alongside bookmarks, review progress, and an interactive Assignments Checklist.
- Replaces the legacy `"Staff Portal is Coming Soon!"` placeholder with a working **Faculty & Staff Console** supporting daily `P / H / A` roll-call marking and live announcements posted straight into the Student Portal feed.

## Features

- **Dashboard**: Custom-painted radial attendance gauge, Est. CGPA & credit tally, below-75% warning alert, 4 KPI cards, per-subject progress bars with safe-skip margin, and latest notice preview.
- **Attendance Calendar**: Interactive Mon–Sun calendar grid with monthly navigation and Present / Absent / Half-day / Holiday counts; tap any day cell to update status (`shared_preferences` persisted).
- **Study Vault**: Assignments checklist (toggle completed, add new task, delete) + searchable 12-week NPTEL IoT PDF vault with bookmarking, review completion tracking, and external Drive opening via `url_launcher`.
- **Timetable & Notices**: Mon–Sat class schedule with Lecture/Lab/Seminar badges + filterable Campus Notices (`All`, `Exams`, `Circulars`, `Events`) with read/unread tracking.
- **Faculty & Staff Portal**: Anonymized cohort overview (`DEMO-001`–`DEMO-010`), average attendance & `< 75%` watchlist count, bulk **Mark All Present**, individual `P / H / A` toggles, and **Post Announcement** form syncing immediately with Student Notices.
- **Theming & Offline Persistence**: Full light/dark mode toggle and `shared_preferences` storage.

## Tech used

```mermaid
flowchart LR
    Shell["Dual-Portal Shell\n(Student View ↔ Staff View)"] --> Store["STrackStore (Provider)\nAttendance · Vault · Timetable · Notices"]
    Store --> Prefs[("shared_preferences\n(local persistence)")]
    Vault["12 NPTEL IoT PDFs"] --> Launcher["url_launcher\n(Google Drive)"]
    Staff["Staff Roll-Call & Notice Form"] --> Store
```

- Flutter 3.44+ / Dart 3.12+ (Material 3)
- `provider` (state management), `shared_preferences` (local storage), `url_launcher` (external Drive links), `intl` (calendar formatting), `cupertino_icons`
- Custom `CustomPainter` radial attendance gauge

## Security & disclaimer

- **Student project prototype** — not an official university portal. Attendance, grades, notices, and cohort names are fictional demo values.
- Earlier git commits contained Firebase configuration keys in `lib/firebase_options.dart`. Those keys were **removed from `HEAD`** (history was not rewritten) and replaced with an offline-safe stub plus `lib/firebase_options.dart.example`. Rotate old keys on Firebase if that project is still active.

## Project structure

```text
STrack/
├── assets/strack/                     # Clean academic visual assets
├── lib/
│   ├── main.dart                      # App bootstrap & theme wiring
│   ├── firebase_options.dart          # Offline-safe stub (legacy keys removed)
│   ├── firebase_options.dart.example  # Optional local Firebase template
│   └── src/
│       ├── theme/app_theme.dart       # University navy/emerald/paper light & dark themes
│       ├── models/strack_models.dart  # Subject, resource, task, notice, cohort models
│       ├── data/seed_academic.dart    # Demo subjects, timetable & 12 real NPTEL IoT links
│       ├── state/strack_store.dart    # ChangeNotifier + shared_preferences persistence
│       └── screens/                   # Shell, Dashboard, Attendance, Study Vault, Timetable, Staff
├── test/widget_test.dart              # Basic widget smoke test
├── screenshots/                       # Verified desktop & mobile QA captures
├── web/index.html                     # Title, meta description & SVG favicon
└── pubspec.yaml                       # Clean cross-platform dependencies
```

## How to run it

From a fresh clone:

```bash
git clone https://github.com/SnvvSuchandraEtti/STrack.git
cd STrack
flutter pub get
flutter run -d chrome
```

To verify static analysis and build for web:

```bash
flutter analyze
flutter build web --debug --no-wasm-dry-run
```

## Verification notes

- Verified via `flutter analyze` (`0` issues), `flutter build web --debug --no-wasm-dry-run`, and live browser QA at `1440px` & `375px` (`0` console errors, `0` failed requests).
- *Environment note:* Release web shader compilation (`impellerc.exe`) and `flutter test` (`flutter_tester.exe`) are blocked locally by Windows Application Control; see `test/widget_test.dart` for running tests on unrestricted hosts.

## What was improved

| Before | Now |
|---|---|
| Unrelated e-commerce & VeggieMart files mixed in `lib/` | Focused dual-portal academic suite |
| Broken `Image.network('assets/logo/vm1.png')` Staff "Coming Soon" screen | Working Faculty Roll-Call Console & live Notice publisher |
| Android-only PDF downloader plugins breaking Flutter Web | Cross-platform `url_launcher` + bookmarks & review tracker |
| Hardcoded `firebase_options.dart` keys | Safe offline stub + `.example` template + `shared_preferences` |
| Static attendance map with no calculator | Interactive calendar + live 75% safe-skip / recovery calculator |

## Known limitations

- All role switches, roll-call edits, notices, and assignments are stored locally via `shared_preferences` (no live university backend or authentication).
- Original pre-upgrade source files remain recoverable under the `original-before-upgrade` git tag.
