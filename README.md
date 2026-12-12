# POEDCO (Poliwangi Education Company)

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13.1-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Offline--First-003B57?logo=sqlite&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Android-2E7D32)
![Release](https://img.shields.io/badge/Release-v1.0.0-1565C0)

**Academic & Lecturer Administration Platform (Offline-First)**

POEDCO (Poliwangi Education Company) is a cross-platform Flutter web and mobile application built for university lecturer and academic workflow administration. It streamlines course and class management, assignment and deadline tracking, weighted student gradebook evaluation, and Berita Acara Perkuliahan (BAP) session documentation using a layered MVVM architecture with offline-first SQLite persistence.

---

## Interface & Brand Showcase

### Desktop Web View
<img src="assets/screenshots/desktop_preview.png" alt="Desktop Preview" width="100%" />

*Widescreen lecturer portal displaying the workload summary header, nearest deadline highlight, sliding filter tabs, elevated course dropdown, and two-column responsive assignment grid.*

### Responsive Mobile View
<img src="assets/screenshots/responsive_preview.png" alt="Responsive Preview" width="360" />

*Adaptive mobile viewport featuring single-column course cards, schedule badges, and a thumb-friendly floating bottom navigation bar.*

### Official Brand Logo
<img src="assets/images/logo_poedco.png" alt="POEDCO Logo" width="160" />

*Official POEDCO emblem representing Poliwangi Education Company across the web favicon, Android launcher icon, and welcome splash screen.*

---

## Key Features

- **Course & Curriculum Management:** Full CRUD for courses (`kodeMk`, `namaMk`, `kelas`, `sks`, `semester`, schedule, room, and RPS summary) with relational foreign-key protection (`CourseHasTasksException`) preventing deletion of courses with active assignments.
- **Assignment & Task Lifecycle Tracking:** Create, edit, filter, search, and swipe-manage tasks (`Tugas Mandiri`, `Tugas Kelompok / PBL`, `Kuis`, `Praktikum`, `UTS`, `UAS`), track `Berjalan`, `Tenggat Lewat`, and `Selesai Dinilai` statuses, and monitor per-course evaluation weight totals.
- **Academic Grading & Evaluation System:** Manage per-course student rosters (single entry or bulk paste), record scores and submission statuses, compute weighted final grades (`Nilai Akhir`) and letter grades (`A` to `E`), view class analytics, and copy formatted gradebook CSV reports.
- **Berita Acara Perkuliahan (BAP) & Attendance:** Log meetings `1-16` (`Luring` / `Daring`), record per-session student attendance (`Hadir`, `Izin`, `Sakit`, `Alpa`) with a one-tap mark-all-present shortcut, track attendance percentages, and flag students below `75%`.
- **UI/UX Motion & Onboarding Experience:** Welcome splash screen (`POEDCO — Poliwangi Education Company`), subtle pointer parallax background, smooth Light/Dark theme transitions persisted via `SharedPreferences`, sliding filter pill tabs, and elevated modal/dropdown surfaces.
- **Offline Persistence & Template Seed Data:** Local SQLite storage across Web, Desktop, and Android with automatic TRPL sample data initialization and one-tap form templates.

---

## Tech Stack & Quick Start

| Layer | Technology / Package (`pubspec.yaml`) |
|---|---|
| Frontend Framework | `flutter`, `cupertino_icons` (`^1.0.8`) |
| State & Architecture | `provider` (`^6.1.5+1`) with layered MVVM |
| Local Relational Database | `sqflite` (`^2.4.6`), `path` (`^1.9.1`) |
| Cross-Platform SQLite | `sqflite_common_ffi` (`^2.4.7`), `sqflite_common_ffi_web` (`^1.3.2`) |
| Key-Value Preferences | `shared_preferences` (`^2.3.2`) |
| Testing & Linting | `flutter_test`, `flutter_lints` (`^6.0.0`) |

### Download Android APK

Pre-built Android installer (`POEDCO.apk`) is available on GitHub Releases:  
[Download POEDCO v1.0.0](https://github.com/heliosparta18/uas_pasepyan/releases/tag/v1.0.0)

### Local Development & Production Build

```bash
# Clone repository
git clone https://github.com/heliosparta18/uas_pasepyan.git
cd uas_pasepyan

# Install dependencies
flutter pub get

# Run automated tests
flutter test

# Run locally (Web / Android)
flutter run -d chrome
flutter run

# Production builds
flutter build web --release
flutter build apk --release
```

---

## Contributors

| Contributor | Primary Engineering Scope |
|---|---|
| **Daffa** (`heliosparta18`) | UI/UX architecture, Liquid Glass components, responsive layout, Dosen portal screens, splash & motion |
| **Ira Agustin** (`ira agustin`) | SQLite schema, `DatabaseHelper` queries & relational integrity, `StudyRepository`, business-rule unit tests |
| **Titah** (`titahwahyudianlestari-star`) | `TaskViewModel` state management, filter/summary logic, and state unit tests |
| **Endra** (`Lemmy`) | Offline `ThemeController` (`SharedPreferences`), `CourseViewModel` & widget tests |
