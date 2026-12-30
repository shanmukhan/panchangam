# Telugu Panchangam — Development Issues & Root-Cause Log

**Project:** Telugu Panchangam (`తెలుగు పంచాంగం`)  
**Repository:** `/Volumes/data/Development/Projects/panchangam`  
**Live Web Deployment:** `https://lahari.org/panchangam/`  
**Last Updated:** 2026-12-25  

This dedicated log records **every technical, astronomical, packaging, UI, and deployment issue** encountered during the development of Telugu Panchangam, along with its exact symptom, root-cause diagnosis, applied fix, and permanent automated regression guard.

> For architectural review findings (`F-01`–`F-15`) and phase milestones, see [DEVELOPMENT_PLAN_AND_TRACKER.md](DEVELOPMENT_PLAN_AND_TRACKER.md) and [ARCHITECTURE_REVIEW.md](ARCHITECTURE_REVIEW.md).

---

## Summary Table

| ID | Phase / Stage | Area | Severity | Status | Short Summary |
| :---: | :--- | :--- | :---: | :---: | :--- |
| **ISS-01** | Phase 1 Review | Astronomy Engine | CRITICAL | `RESOLVED` | Legacy `jpl_moshier_ephemeris_dart` Moshier solar `7.1″` EMB error & 4 KB `.so` ELF page alignment failure |
| **ISS-02** | Phase 1b Rev 2.1 | Lunar Calendar | CRITICAL | `RESOLVED` | Off-by-one Amanta lunar month index formula (`(R_start + 1) mod 12` returned `0..11` instead of `1..12`) |
| **ISS-03** | Phase 1b Rev 2.1 | SQLite Schema | HIGH | `RESOLVED` | Four SQLite DDL bugs (`NULL != NULL` in `astro_event_cache`, same-day `national_holidays`, FK delete, missing table) |
| **ISS-04** | Spike 0 Setup | Pub Dependency Solver | MEDIUM | `RESOLVED` | `flutter pub get` version conflict between standalone `test: any`, `flutter_test`, and `drift_dev ^2.35.0` |
| **ISS-05** | Spike 0 Oracle | Skyfield Moonrise | HIGH | `RESOLVED` | Passing `horizon_degrees=-34/60` to Skyfield `find_risings` disabled dynamic lunar angular semidiameter |
| **ISS-06** | Spike 0 Tests | DE440s Range Edge | LOW | `RESOLVED` | `OutOfRange` unit test initially used JD `2506350.0` (inside DE440s `2150-01-22` coverage) |
| **ISS-07** | Spike 0 Audit | License Scanner | MEDIUM | `RESOLVED` | False positives on Flutter SDK internal packages and `MPL-2.0` secondary-license boilerplate text |
| **ISS-08** | Phase 3 Data | Drift Codegen Collision | LOW | `RESOLVED` | Name collision on `FestivalOccurrence` between Drift-generated row class and domain entity |
| **ISS-09** | Phase 4 UI | Pure-Dart Layering | MEDIUM | `RESOLVED` | `EphemerisAssetLoader` (`package:flutter/services.dart`) initially placed inside pure-Dart `lib/calculation/` |
| **ISS-10** | Phase 4 Widget QA | Responsive Layout & Startup | HIGH | `RESOLVED` | `RenderFlex` overflows at `360dp @ 1.3×` text scale + eager `IndexedStack` mounting all 4 tabs on cold start |
| **ISS-11** | Phase 6 Android | APK Packaging | MEDIUM | `RESOLVED` | Unconfigured `.bsp` compression and 16 KB JNI packaging flags in `android/app/build.gradle.kts` |
| **ISS-12** | Web Deployment (`lahari.org`) | Drift / SQLite Wasm ABI | **CRITICAL** | **`RESOLVED`** | **`LinkError: import object field 'xFileSize64' is not a Function` on `https://lahari.org/panchangam/`** |
| **ISS-13** | Production UI Polish | Responsive Scroll & Width | MEDIUM | `RESOLVED` | Page-edge mouse-wheel scrolling blocked & wide desktop margins wasted due to `ConstrainedBox` wrapping `ListView` |
| **ISS-14** | Production UI Polish | Pure-Telugu (`తెలుగు`) Mode | HIGH | `RESOLVED` | English leakage (`From`, `AM/PM`, `+1d`, `11h 47m`, `JAN 2 Wed`, `Sunrise (Udaya)`, Settings, Astronomical card) & CJK `文A` icon |
| **ISS-15** | Production UI Polish | Classical Telugu Diction | MEDIUM | `RESOLVED` | Loanword `రోజు` / `ఈ రోజు` replaced throughout codebase with pure Telugu `దినము` / `నేఁడు` |
| **ISS-16** | Production UI Polish | Wall-Calendar Redesign | HIGH | `RESOLVED` | Tiny unreadable calendar cell text & empty box space replaced with authentic printed Telugu Wall-Calendar layout + companion panels |
| **ISS-17** | Production UI Polish | Multi-Platform Branding | MEDIUM | `RESOLVED` | Default Flutter placeholder icons replaced with custom Surya-Chandra celestial emblem across Web, Android (adaptive), iOS & macOS |
| **ISS-18** | Production UI Polish | WebApp Layout & Typography | MEDIUM | `RESOLVED` | Moved Location & Language into left `NavigationRail` on desktop/web, clubbed Calendar toolbar & Samvatsaram banner rows, highlighted weekday header blocks, and increased WebApp calendar/sidebar fonts |
| **ISS-19** | Production Navigation | Browser / Android Back | HIGH | `RESOLVED` | Clicking Back after drilling into a Calendar date exited `/panchangam/` to `lahari.org`; added `MaterialApp.router` URL history (`#/calendar`, `#/day/YYYY-MM-DD`) + in-app Back pill |
| **ISS-20** | Production UI Polish | Sky Arc, Grammar & Copy | MEDIUM | `RESOLVED` | Added Eastern-horizon North↔East↔South annual sunrise migration & 6-month travel direction diagram, corrected Telugu/English Masam compound grammar (`మార్గశిర మాసం`), and enabled global `SelectionArea` copy |
| **ISS-21** | Mobile Gesture QA (Moto g52) | Back-Swipe / Calendar State | **HIGH** | `RESOLVED` | Left/right edge-swipe back from Calendar Date Detail triggered `HomePanchangamScreen` day-swipe (`previousDay`/`nextDay`) and lost Calendar scroll state; fixed via `EdgeSafeSwipeDetector` + real pushed `MaterialPage` route |

---

## Detailed Issue Records

### ISS-01 — Legacy Moshier Engine `7.1″` Solar Error & 4 KB ELF Alignment Failure
- **Stage:** Phase 1 Architecture Audit
- **Symptom:** The originally proposed `jpl_moshier_ephemeris_dart` package exhibited up to `7.1″` solar longitude error (~2.8 minutes Solar Sankramana drift), broken `jme_rise_trans` horizon flags, non-isolate-safe C globals, and prebuilt 4 KB-aligned Android `.so` libraries incompatible with Google Play's February 1, 2027 16 KB page-size mandate.
- **Root Cause:** Default Moshier mode omitted the Earth-to-EMB lunar reflex ($\approx 6.44'' \sin\Delta\lambda$) and shipped old NDK binaries.
- **Fix:** Replaced completely with a **100% pure-Dart NASA JPL DE440s DAF/SPK Type-2 engine** (`lib/calculation/astronomy/`).
- **Regression Guard:** `test/unit/astronomy/spike0_qualification_test.dart` (`G1 max 0.0022″`) and `tools/check_16kb_alignment.sh` (`8/8` `.so` 16 KB aligned).

---

### ISS-02 — Off-by-One Amanta Lunar Month Formula
- **Stage:** Phase 1b Specification Reconciliation
- **Symptom:** Draft formula `(R_start + 1) mod 12` produced `0` for Phalguna (`R_start = 11`, Meena) instead of `1..12` (`1 = Chaitra .. 12 = Phalguna`).
- **Root Cause:** Mixed 0-based modulo output with 1-based Telugu month table indices.
- **Fix:** Corrected to `((R_start + 1) % 12) + 1` in `lib/calculation/lunar_calendar/amanta_month_resolver.dart`, plus explicit dual-month (*Yugma*) support for Kshaya Masam.
- **Regression Guard:** Unit tests covering Ugadi 2026, Adhika Jyeshtha 2026, and the 1982–1983 Kshaya Masam (`test/unit/panchangam/panchangam_and_festivals_test.dart`).

---

### ISS-03 — SQLite Schema Uniqueness & Foreign-Key Defects
- **Stage:** Phase 1b / Phase 3 Database Design
- **Symptom:**
  1. `astro_event_cache` nullable `ayanamsa_spec_id` allowed duplicate rows because `NULL != NULL` in SQLite `UNIQUE` indexes.
  2. `national_holidays` `UNIQUE(holiday_date, category, region_scope)` rejected two distinct central holidays falling on the same date.
  3. Deleting a custom user location failed if referenced by `calculation_profiles.location_id`.
- **Fix:** Used non-null `'NONE'` sentinel in `AstroEventCache`, included `nameEn` in `NationalHolidays` unique key, and set `onDelete: KeyAction.setNull` on `CalculationProfiles.locationId` in `lib/data/database/app_database.dart`.
- **Regression Guard:** `test/unit/data/database_and_repository_test.dart` (explicitly tests all 3 cases).

---

### ISS-04 — Dart Pub Dependency Conflict (`test` vs `drift_dev`)
- **Stage:** Spike 0 Project Initialization
- **Symptom:** `flutter pub get` failed when `test: any` was listed alongside `flutter_test` and `drift_dev: ^2.35.0` (`analyzer >=13.0.0` vs Flutter SDK pinned `test_api 0.7.11`).
- **Root Cause:** Standalone `package:test` pulled a newer `test_api` incompatible with Flutter `3.44.6`'s `flutter_test` SDK pin.
- **Fix:** Removed redundant standalone `test: any` from `pubspec.yaml` (`flutter_test` re-exports `test`, `group`, `expect`).
- **Regression Guard:** Clean `flutter pub get` and locked `pubspec.lock`.

---

### ISS-05 — Skyfield Oracle Moonrise Dynamic Semidiameter Trap
- **Stage:** Spike 0 Golden Fixture Generation
- **Symptom:** Initial golden Moonrise/Moonset oracle diverged by ~60 seconds from topocentric upper-limb lunar rise/set.
- **Root Cause:** Passing `horizon_degrees = -34.0 / 60.0` to `skyfield.almanac.find_risings` overrode Skyfield's built-in dynamic lunar angular radius (`arcsin(R_moon / distance)`), computing lunar center instead of upper limb.
- **Fix:** Passed `horizon_degrees=None` for the Moon in `tools/generate_golden_fixtures.py` so Skyfield uses exact topocentric upper limb + `34′` refraction + dynamic lunar radius, matching `lib/calculation/astronomy/horizon_solver.dart` to within **`0.062 s` max** across 544 events.
- **Regression Guard:** `Spike 0 Gate G3` in `test/unit/astronomy/spike0_qualification_test.dart`.

---

### ISS-06 — Spike 0 `OutOfRange` Test Boundary JD Typo
- **Stage:** Spike 0 Qualification Testing
- **Symptom:** `EphemerisOutOfRangeException` test did not throw for `JD 2506350.0`.
- **Root Cause:** `de440s.bsp` extends to `2150-01-22` (`JD 2506398.5`), so `2506350.0` was legitimately in range.
- **Fix:** Updated out-of-range test instant to `JD 2506410.0` (`2150-02-02`).
- **Regression Guard:** `spike0_qualification_test.dart` upper/lower bound tests.

---

### ISS-07 — SPDX License Audit False Positives on SDK & MPL-2.0 Boilerplate
- **Stage:** Spike 0 Gate `G7`
- **Symptom:** `tools/audit_licenses.py` flagged `flutter_localizations`/`sky_engine` (no per-subfolder `LICENSE` file) and Linux transitive `MPL-2.0` packages (`dbus`, `geoclue`, `gsettings`) whose Exhibit B text mentions the words "GPL/AGPL" under Secondary Licenses incompatibilities.
- **Fix:** Added Flutter SDK root `LICENSE` resolution and checked primary license header titles (first 25 lines) while strictly rejecting actual GPL/AGPL/LGPL licenses.
- **Regression Guard:** `python3 tools/audit_licenses.py` (123/123 packages audited, 0 copyleft).

---

### ISS-08 — Drift Generated Row Class Name Collision (`FestivalOccurrence`)
- **Stage:** Phase 3 Repository Wiring
- **Symptom:** `ambiguous_import` analyzer error in `panchangam_repository.dart` because Drift table `FestivalOccurrences` generated data class `FestivalOccurrence`, colliding with domain entity `FestivalOccurrence`.
- **Fix:** Used `import '../database/app_database.dart' hide FestivalOccurrence;` in `lib/data/repositories/panchangam_repository.dart`.
- **Regression Guard:** `dart analyze` (`0` issues).

---

### ISS-09 — Pure-Dart Layer Purity (`EphemerisAssetLoader` Location)
- **Stage:** Phase 4 Architecture Hygiene
- **Symptom:** `ephemeris_asset_loader.dart` imported `package:flutter/services.dart` while residing in `lib/calculation/astronomy/`.
- **Fix:** Moved asset loading to `lib/data/datasources/ephemeris_asset_loader.dart` (with `ephemeris_loader_io.dart` and `ephemeris_loader_web.dart`), keeping `lib/calculation/` **100% pure Dart** with zero Flutter or Drift imports.
- **Regression Guard:** Verified `grep -rn "package:flutter\|package:drift" lib/calculation/` returns empty.

---

### ISS-10 — Responsive `360dp @ 1.3×` Overflows & Eager `IndexedStack` Cold-Start Load
- **Stage:** Phase 4 Widget & Accessibility QA
- **Symptom:**
  1. `test/widget_test.dart` at `360×800` with `1.3×` text scale caught horizontal `RenderFlex` overflows in `_MuhurthamRow`, `SunArcWidget`, `CalendarScreen` month/year controls, and `SettingsScreen` `_DropdownTile`.
  2. `IndexedStack` mounted all 4 tabs on frame 1, computing the full 31-day Month Grid and 365-day Festival scan simultaneously on app launch and keeping background `CircularProgressIndicator` animations alive.
- **Fix:**
  1. Replaced rigid `Row` layouts with `Expanded`/`Flexible` and `Wrap` across `home_panchangam_screen.dart`, `celestial_widgets.dart`, `calendar_screen.dart`, and `settings_screen.dart`.
  2. Switched `PanchangamAdaptiveShell` (`lib/app/app.dart`) from eager `IndexedStack` to lazy `switch (activeTab)` rendering so Calendar and Festivals compute on demand.
- **Regression Guard:** `test/widget_test.dart` runs on `360×800 @ 1.3×`, `412×915`, and `960×1024` viewports asserting `tester.takeException() == null`.

---

### ISS-11 — Android Release APK `.bsp` Double Compression & 16 KB Packaging Config
- **Stage:** Phase 6 Android Release Build
- **Symptom:** Default Gradle settings attempted to deflate binary IEEE-754 `de440s.bsp` and lacked explicit `useLegacyPackaging = false` for 16 KB page alignment.
- **Fix:** Added `androidResources { noCompress += "bsp" }` and `packaging { jniLibs { useLegacyPackaging = false } }` in `android/app/build.gradle.kts`.
- **Regression Guard:** `./tools/check_16kb_alignment.sh build/app/outputs/flutter-apk/app-release.apk` (`8/8` 64-bit `.so` binaries PASS 16 KB alignment).

---

### ISS-12 — Web `LinkError: import object field 'xFileSize64' is not a Function` (`lahari.org/panchangam/`)
- **Stage:** Production Web Deployment (`https://lahari.org/panchangam/`, 2026-12-25)
- **Symptom:** Opening `https://lahari.org/panchangam/` rendered the adaptive app shell, header (`హైదరాబాద్ · Hyderabad`, `Fri, 25 Dec 2026`, `తె+En`), and NavigationRail, but failed when opening the Drift Wasm SQLite database with:
  ```text
  Unable to compute Panchangam for this date.
  LinkError: import object field 'xFileSize64' is not a Function
  ```
- **Root Cause:** `web/sqlite3.wasm` had been copied from `drift-2.36.0/extension/devtools/build/sqlite3.wasm`, which was compiled against a newer `sqlite3` (`3.9.x`, where the WASM VFS bridge renamed `dart.xFileSize` → `dart.xFileSize64`). However, `pubspec.lock` resolved `sqlite3 3.5.2`, whose `DartBridgeCallbacks` (`sqlite3-3.5.2/lib/src/wasm/injected_values.dart:228`) exports `dart.xFileSize` — causing V8 `WebAssembly.instantiate` inside `drift_worker.js` to fail linking.
- **Fix:**
  1. Replaced `web/sqlite3.wasm` with the official release artifact matching the exact lockfile version (`https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-3.5.2/sqlite3.wasm`, `731 KB`, importing `dart.xFileSize`).
  2. Added versioned query parameters in `AppDatabase` (`sqlite3.wasm?v=3.5.2` and `drift_worker.js?v=2.36.0-r2`) in `lib/data/database/app_database.dart` so existing browser `SharedWorker` instances and HTTP/ServiceWorker caches immediately load the fixed worker & Wasm binary on refresh without requiring manual site-data clearing.
  3. Created `tools/verify_sqlite3_wasm.mjs` and wired it into `deploy/deploy-web.sh` to parse `.dart_tool/package_config.json`, verify all `@JSExport` symbols in `package:sqlite3`, and execute `new WebAssembly.Instance(...)` in Node V8 before every web build/deploy.
- **Regression Guard:** `node tools/verify_sqlite3_wasm.mjs` (enforced automatically in `deploy/deploy-web.sh`).

---

### ISS-13 — Page-Edge Mouse-Wheel Scrolling Blocked & Excess Desktop Blank Margins
- **Stage:** Post-Deployment UX Feedback (`https://lahari.org/panchangam/`, 2026-12-25)
- **Symptom:** Mouse-wheel scrolling worked only when the cursor hovered inside the central content box (not near the left/right browser edges), the scrollbar floated away from the window edge, and wide desktop displays left large unused horizontal margins (`maxWidth: 1120px`).
- **Root Cause:** `ListView` was nested inside `Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 1120)))`, restricting pointer-scroll hit-testing and scrollbar placement to the inner constrained box.
- **Fix:** Promoted `ListView` to full viewport width across Home, Calendar, Festivals, and Settings screens, applying dynamic responsive `EdgeInsets` padding (`basePad + max(0, (viewportWidth - maxContent) / 2)` with `maxContent = 1680–1720px`) and adding a 3-column Bento dashboard on wide desktop viewports (`>= 1260px`).
- **Regression Guard:** Far-right page-edge pointer wheel scroll test (`Offset(1585, 450)`) in `test/widget_test.dart`.

---

### ISS-14 — English Text Leakage & CJK `文A` Glyph in Pure Telugu (`తెలుగు`) Mode
- **Stage:** Post-Deployment Localization Audit (2026-12-25)
- **Symptom:** Selecting pure `తెలుగు` mode still showed English strings in several places:
  1. `'From 01:30 PM'` (`From`), `'AM'`/`'PM'`, `'(+1d)'`, `'15 Oct'`, and `'11h 47m'` in Anga, Muhurtham, and Sun/Moon cards.
  2. Bilingual `'అమావాస్య · Amavasya'` pill in the Celestial Hero and English labels/values in the `ఖగోళ & గ్రెగోరియన్ వివరాలు` card.
  3. `'JAN 2 Wed'` date badges and `'Sunrise (Udaya): 06:46 AM – 06:46 AM'` puja windows in the `పండుగలు` (Festivals) tab.
  4. Bilingual/English headings and dropdown options in the `సెట్టింగ్స్` (Settings) tab.
  5. Material `Icons.translate` displayed a Chinese/CJK character (`文A`) inside the language button.
- **Fix:**
  1. Upgraded `PanchangamFormatters` (`lib/core/utils/panchangam_formatters.dart`) to format pure-Telugu 5-kala time prefixes (`తె.`, `ఉ.`, `మ.`, `సా.`, `రా.`), day offsets (`+1ది` / `-1ది`), durations (`11 గం. 47 ని.`), and Telugu dates/months/weekdays.
  2. Localized `'From ...'` → `'$startLabel నుండి'`, Hero pills, Astronomical Overview & Debug Inspector, Festivals date badges (`జన 2 బుధ`), *Kala-vyapti* labels & Telugu *Nirnaya* explanations (`nirnayaExplanationTe`), and 100% of Settings & Location Picker strings.
  3. Created `TeluguLanguageGlyph` (`lib/core/widgets/telugu_language_glyph.dart`) rendering a bold Telugu **`అ`** badge in place of `Icons.translate`.
- **Regression Guard:** Pure-Telugu zero-leakage suite across Home, Calendar, Festivals, and Settings in `test/widget_test.dart`.

---

### ISS-15 — Classical Telugu Vocabulary (`దినము` & `నేఁడు` Replacing `రోజు` & `ఈ రోజు`)
- **Stage:** Post-Deployment Localization Refinement (2026-12-25)
- **Symptom:** UI labels and festival descriptions used the colloquial loanword `రోజు` (`ఈ రోజు`, `మొదటి రోజు`, `ఈ రోజు లేదు`).
- **Fix:** Replaced `ఈ రోజు` with classical Telugu **`నేఁడు`** in navigation and the header Today jump button, replaced all occurrences of `రోజు`/`రోజుల` with **`దినము`**/**`దినముల`** across formatters, tooltips, and festival descriptions (`0` occurrences of `రోజు` remaining in `lib/`), and used **`+1ది`** for next-day spans.
- **Regression Guard:** `expect(find.text('నేఁడు'), findsWidgets)` and `expect(find.textContaining('రోజు'), findsNothing)` in `test/widget_test.dart`.

---

### ISS-16 — Calendar Grid Tiny Fonts & Redesign to Authentic Printed Telugu Wall Calendar
- **Stage:** Post-Deployment Calendar UX Redesign (2026-12-25)
- **Symptom:** Desktop calendar cells rendered tiny `9.5px` abbreviated Tithi labels floating in mostly empty white boxes.
- **Fix:** Enriched `MonthlyDaySummary` in `panchangam_worker_core.dart` (full Udaya Tithi + end time, Udaya Nakshatram + end time, daily Varjyam window, Sunrise/Sunset, Masam transition tags, all daily festivals) and redesigned `CalendarScreen` (`lib/features/calendar/presentation/calendar_screen.dart`) after traditional printed Telugu Panchangam wall calendars:
  - Maroon-gold monthly header banner with Samvatsaram and Telugu Masam span (`... నుండి ... వరకు`).
  - Rich wall-calendar day cells with bold `25px` red (Sunday/festival/holiday) and navy weekday numbers, Telugu Masam start badges (`భాద్ర`, `ఆశ్వ`, `కార్తీక`), Pournami/Amavasya discs, crisp Tithi + end time, Nakshatram + end time, and festival highlight pill or Varjyam window (`వ. ...` / `వర్జ్యము లేదు`).
  - Companion panels beside/below the grid: Monthly Festivals & Notable Days (`ఈ నెల పండుగలు & విశేషాలు`), 1st/11th/21st/End Sunrise–Sunset Reference Table (`సూర్యోదయ – సూర్యాస్తమయ పట్టిక`), and Weekly Rahu Kalam Guide (`వారపు రాహుకాలం సూచిక`).
- **Regression Guard:** Responsive desktop (`1600×960`), mobile (`412×915`), and `360×800 @ 1.3×` widget tests in `test/widget_test.dart`.

---

### ISS-17 — Custom Multi-Platform App Icon (Web, Android Adaptive, iOS, macOS & In-App)
- **Stage:** Post-Deployment Branding & Packaging (2026-12-25)
- **Symptom:** Web (`favicon.png`, PWA icons) and mobile/desktop targets still carried default Flutter placeholder icons and a plain `'పం'` text circle in `NavigationRail` / boot splash.
- **Fix:** Designed a custom royal-indigo, kumkuma-crimson, and antique-gold Surya-Chandra + 8-star ecliptic medallion master artwork and added reproducible generator `tools/generate_app_icons.py` producing:
  - In-app emblem `assets/icon/app_icon.png` (`512×512`, wired into `NavigationRail`).
  - Web `web/favicon.png` (`64×64`), `Icon-192/512.png`, `Icon-maskable-192/512.png`, and `web/index.html` boot-splash medallion (`?v=2` cache-busted).
  - Android legacy + round mipmaps (`mdpi`..`xxxhdpi`) **and** Android 8+ API 26 Adaptive Icons (`mipmap-anydpi-v26/ic_launcher.xml` + `drawable-*/ic_launcher_foreground.png` + `#151B2F` `@color/ic_launcher_background`).
  - All 15 iOS `AppIcon.appiconset` opaque RGB PNGs and all 7 macOS Big Sur+ squircle `AppIcon.appiconset` PNGs.
- **Regression Guard:** `python3 tools/generate_app_icons.py` + `flutter build web` & `flutter build apk --release`.

---

### ISS-18 — Sidebar Location/Language Dock, Compact Calendar Headers, Highlighted Weekdays & Larger WebApp Fonts
- **Stage:** Post-Deployment WebApp Density & Legibility Polish (2026-12-25)
- **Symptom:**
  1. Location & Language occupied a dedicated top row on `HomePanchangamScreen` even on wide desktop screens that already have a left `NavigationRail`.
  2. Calendar screen spent 4 stacked header bands above the grid (title + Go-to-Date, Month/Year + stepper, two-line maroon Samvatsaram banner, low-contrast beige weekday strip) and desktop WebApp cell/sidebar fonts still had room to be larger.
- **Fix:**
  1. Placed compact Location (`location_picker_button`) & Language (`language_cycle_chip`) quick-switchers in `NavigationRail.trailing` (`>= 720px`) while keeping them in the mobile top header (`< 720px`) in `lib/app/app.dart` and `lib/features/home/presentation/home_panchangam_screen.dart`.
  2. Merged the Calendar top toolbar (`పంచాంగ క్యాలెండర్` · `నెల|సంవత్సరం` · `< డిసెంబర్ 2026 >` · `తేదీకి వెళ్ళండి`) and the maroon Samvatsaram banner into compact single rows on `>= 760px` screens in `lib/features/calendar/presentation/calendar_screen.dart`.
  3. Highlighted weekday headers with deep Kumkuma red (`ఆది`) and Celestial Indigo (`సోమ–శని`) background blocks (`15px` bold text on wide web) and enlarged WebApp calendar cell (`30px` dates, `14px` Tithi, `13.5px` Nakshatra, `12.5px` Varjyam/festivals) and companion sidebar typography (`15.5px` titles, `13.5px` rows).
- **Regression Guard:** Wide desktop (`1600×960`) and `360×800 @ 1.3×` responsive checks in `test/widget_test.dart`.

---

### ISS-19 — Browser & Android Back Button Exiting `/panchangam/` After Calendar Date Drill-Down
- **Stage:** Post-Deployment Navigation QA (`https://lahari.org/panchangam/`, 2026-12-25)
- **Symptom:** Opening a specific date from `క్యాలెండర్` (Calendar) mutated `activeTabProvider` without pushing a route/history entry, so pressing the browser Back button (`←`) left `/panchangam/` entirely and returned to `https://lahari.org/` instead of returning inside the app.
- **Fix:**
  1. Added `CalendarViewMonthNotifier`, `DetailReturnTabNotifier`, and `AppNavigationController` in `lib/features/panchangam/application/panchangam_providers.dart`.
  2. Upgraded `TeluguPanchangamApp` (`lib/app/app.dart`) to `MaterialApp.router` with lightweight built-in `RouterDelegate` & `RouteInformationParser` pushing bookmarkable URL fragments (`#/`, `#/calendar`, `#/day/YYYY-MM-DD?from=calendar`, `#/festivals`, `#/settings`).
  3. Added an in-app `← క్యాలెండర్` / `← పండుగలు` Back button (`Key('detail_back_button')`) on date drill-downs so both in-app Back and browser/Android Back return cleanly to Calendar (preserving the exact viewed month) and then to `నేఁడు` (Today).
- **Regression Guard:** Calendar → Date Detail → Back-to-Calendar navigation assertion in `test/widget_test.dart`.

---

### ISS-20 — Eastern-Horizon Annual Solar Migration (`ఉత్తరం ↔ తూర్పు ↔ దక్షిణం`), Masam Compound Grammar & Text Copy
- **Stage:** Post-Deployment Astronomy Visualization & Polish QA (2026-12-26)
- **Symptom:**
  1. The `సూర్య & చంద్ర గమనం` visual previously plotted a daily Sunrise→Sunset clock-time curve rather than the Sun's **6-month annual North ↔ East ↔ South sunrise position and travel direction along the Eastern horizon**.
  2. Combining month names with `మాసం`/`Masam` displayed `మార్గశిరం మాసం` / `Margasiram Masam` instead of grammatically proper Samasa `మార్గశిర మాసం` / `Margasira Masam`.
  3. Text on Web/Desktop could not be selected or copied with mouse drag.
- **Fix:**
  1. Implemented `EasternHorizonSolarMigration` and `_EasternHorizonMigrationPainter` in `lib/features/panchangam/presentation/widgets/celestial_widgets.dart` driven by DE440s `sunTropicalLonDeg` and observer `latitudeDeg`: plots the Facing-East horizon (`← ఉత్తరం` ~Jun 21 `+23.4°` on left, `సరిగ్గా తూర్పు 90°` in center, `దక్షిణం →` ~Dec 21 `−23.4°` on right), places the 8-rayed Sun emblem with a bold directional lead arrow, displays the 6-month direction pill (`← ఉత్తరం వైపు (దక్షిణం → ఉత్తరం)` or `దక్షిణం వైపు → (ఉత్తరం → దక్షిణం)`), and reports exact degrees North/South of East, Sunrise Compass Azimuth, and Solar Declination (`క్రాంతి δ`).
  2. Added `fullMasaWithLabelTe` / `fullMasaWithLabelEn` on `TeluguCalendarInfo` (`lib/domain/entities/panchangam_entities.dart`) dropping trailing `ం`/`m` before `మాసం`/`Masam` (all 12 months + Adhika/Kshaya) and updated Hero + Calendar banner stems.
  3. Wrapped active pages (`lib/app/app.dart`) and `DebugInspectorScreen` in `SelectionArea` and restricted `HomePanchangamScreen` horizontal day-swipe `GestureDetector` to `PointerDeviceKind.touch` so mouse dragging cleanly selects and copies text.
- **Regression Guard:** `SelectionArea`, `భాద్రపద మాసం` compound grammar, and Eastern-horizon North↔East↔South position & direction assertions in `test/widget_test.dart`.

---

### ISS-21 — Calendar Back-Navigation Edge-Swipe Mutated Selected Date & Lost Scroll Position
- **Stage:** Real-Device Android QA on Moto g52 (`2026-12-30`)
- **Symptom:** Opening a date from the monthly Calendar and performing an Android left-edge (or right-edge) horizontal back swipe returned to Calendar with a different/adjacent date automatically selected and reset the Calendar scroll position.
- **Root Cause:**
  1. `HomePanchangamScreen` wrapped its entire tree in an unbounded `GestureDetector(onHorizontalDragEnd: ...)` with no screen-edge exclusion zone and no route-transition guard; horizontal edge-back swipes triggered `previousDay()`/`nextDay()`, mutating shared `selectedDateProvider` and competing with iOS `CupertinoBackGestureDetector` in Flutter's Gesture Arena.
  2. `_PanchangamRouterDelegate` only rendered a single `MaterialPage('panchangam_shell')`, swapping `activeTabProvider` in-place instead of pushing a genuine detail `MaterialPage`—unmounting `CalendarScreen`, discarding scroll offset, and disabling native `Navigator.pop()` / iOS edge-swipe back.
- **Fix:**
  1. Added `EdgeSafeHorizontalDragGestureRecognizer` & `EdgeSafeSwipeDetector` (`lib/core/widgets/edge_safe_swipe_detector.dart`) rejecting touches inside left/right platform system-gesture edge zones (`max(44dp, systemGestureInsets + 16dp)`) or during route transitions inside `isPointerAllowed` before entering Flutter's Gesture Arena.
  2. Upgraded `_PanchangamRouterDelegate` (`lib/app/app.dart`) and `AppNavigationController` (`lib/features/panchangam/application/panchangam_providers.dart`) to keep `CalendarScreen` mounted on `activeTabProvider = 1` and push a dedicated `MaterialPage` (`PanchangamDateDetailPage`) synced via `onDidRemovePage` → `onDetailPagePopped()`.
  3. Disabled horizontal day-swipe on pushed Detail routes (`HomePanchangamScreen(isPushedDetail: true)`), added edge-safe horizontal month swiping + `PageStorageKey` + active-route tap guards in `CalendarScreen`.
- **Regression Guard:** `test/calendar_back_navigation_test.dart` (5 comprehensive widget/gesture tests covering Android edge-swipe, Android back button, `Navigator.pop()`, iOS interactive left-edge swipe, Calendar month swiping, repeated navigation, scroll preservation, and mid-transition stray taps).
