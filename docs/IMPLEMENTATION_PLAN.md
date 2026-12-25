# Implementation Plan – Telugu Panchangam (తెలుగు పంచాంగం)

**Project:** Telugu Panchangam – Complete Hindu Calendar  
**Current Status:** Phase 1 Complete (Awaiting Review before Phase 2)  
**Target Toolchain:** Flutter 3.44.6 · Dart 3.12.2 · Android SDK 36.1.0 (NDK 27–29)

---

## 1. Approved Dependency & License Audit Manifest

Every planned dependency has been verified against `Dart 3.12.2` / `Flutter 3.44.6` SDK constraints and audited for commercial distribution compatibility (zero GPL/AGPL copyleft dependencies, zero remote API dependencies):

| Package | Version | Layer | Purpose | SPDX License | Commercial Distribution OK? |
| :--- | :---: | :--- | :--- | :--- | :---: |
| `jpl_moshier_ephemeris_dart` | `^2.1.0` | Calculation (FFI) | Primary astronomical C engine (Moshier DE404, Full ELP2000-82B, VSOP87, ERFA, optional CALCEPH JPL `.bsp`, Lahiri/KP/Raman Ayanamsas, Hindu Sunrise modes) | `MIT AND CeCILL-B` (+ `BSD-3-Clause` ERFA) | **Yes** (Attribution notice in About screen) |
| `astronomia` | `^1.1.1` | Calculation (Dart) | Pure-Dart Jean Meeus VSOP87 + ELP2000-82 secondary verification oracle & non-FFI fallback | `MIT` | **Yes** |
| `timezone` | `^0.11.2` | Core / Calc | Offline IANA timezone database (`Asia/Kolkata` + global diaspora cities) | `BSD-2-Clause` | **Yes** |
| `flutter_timezone` | `^5.1.1` | Location | Read device local IANA timezone offline when using GPS | `Apache-2.0` | **Yes** |
| `geolocator` | `^14.2.0` | Location | Optional GPS coordinate lookup with user permission | `MIT` | **Yes** |
| `drift` | `^2.36.0` | Data (SQLite) | Reactive type-safe SQLite ORM | `MIT` | **Yes** |
| `drift_flutter` | `^0.3.1` | Data (SQLite) | Native SQLite database connection on Android/desktop | `MIT` | **Yes** |
| `sqlite3` / `sqlite3_flutter_libs` | latest compatible | Data (SQLite) | Bundled SQLite3 native library for Android & macOS VM tests | `MIT` | **Yes** |
| `flutter_riverpod` | `^3.5.0` | Application / State | Reactive state management & dependency injection | `MIT` | **Yes** |
| `intl` + `flutter_localizations` | SDK / `^0.20.3` | Core / Localization | Centralized Telugu (`te`) & English (`en`) localization and date/number formatting | `BSD-3-Clause` | **Yes** |
| `crypto` | `^3.0.6` | Data / Cache | Deterministic SHA-256 `calculation_profiles` hash & dataset update integrity verification | `BSD-3-Clause` | **Yes** |
| `path` / `path_provider` | latest compatible | Data | Local SQLite database file paths | `BSD-3-Clause` | **Yes** |
| `http` | `^1.2.2` | Data (Optional Sync) | Used **exclusively** when user manually taps "Check for Holiday Dataset Updates" | `BSD-3-Clause` | **Yes** |
| Bundled `Noto Sans Telugu` & `Noto Serif Telugu` | — | Assets (`fonts/`) | Crisp offline Telugu Unicode rendering across all Android OEM devices | `SIL OFL-1.1` | **Yes** |
| **Dev:** `drift_dev`, `build_runner`, `flutter_test`, `flutter_lints` | latest compatible | Dev / Testing | Drift codegen, static analysis, unit & integration testing | `MIT` / `BSD-3-Clause` | Dev-only |

---

## 2. Phased Implementation Roadmap

### Phase 1: Technical Investigation & Architecture *(Completed)*
- [x] Inspect workspace and confirm Flutter `3.44.6`, Dart `3.12.2`, and Android SDK `36.1.0` toolchain readiness.
- [x] Audit candidate ephemeris engines, test native `libjme` execution live on Ugadi 2026 (`2026-03-19`), and verify Swiss Ephemeris AGPL-3.0 vs `jpl_moshier_ephemeris_dart` (`MIT AND CeCILL-B`) commercial licensing.
- [x] Document Drik Ganita mathematical formulations, Telugu Amanta calendar rules, *Dharmasindhu* festival *Nirnaya* rules, and official government holiday notification schemas.
- [x] Author `CALCULATION_ENGINE_EVALUATION.md`, `TECHNICAL_DESIGN.md`, `DATABASE_DESIGN.md`, and `IMPLEMENTATION_PLAN.md`.
- **Gate:** User review and approval before starting Phase 2.

---

### Phase 2: Astronomical & Core Panchangam Calculation Engine
**Goal:** Build and thoroughly test the standalone calculation engine and provide a developer/debug inspection screen before building the consumer UI.

1. **Project Initialization & Clean Layer Scaffolding:**
   - Initialize Flutter Android/multi-platform project in `/Volumes/data/Development/Projects/panchangam` with strict lint rules (`analysis_options.yaml`) and modular folder structure (`lib/calculation`, `lib/domain`, `lib/data`, `lib/core`, `lib/features`).
2. **Astronomical Kernel (`lib/calculation/astronomy/`):**
   - Implement `AstronomicalEngine` interface, `JmeFfiAstronomicalEngine` (wrapping `jme_calc_ut`, `jme_rise_trans`, `jme_set_sidereal_mode_checked`, `jme_solcross_ut`, `jme_mooncross_ut`, `jme_pheno_ut`), and `MeeusAstronomiaEngine` verification adapter.
   - Implement `CircularRootFinder` (safeguarded Newton–Raphson + bisection bracket solver on $[0^\circ, 360^\circ)$ converging to `< 10 ms`).
   - Implement configurable `AyanamsaMode` (Lahiri default, True Citra, Lahiri ICRC, KP, Raman, Surya Siddhanta) and `SunriseConvention` (Disc Center Refracted default, Hindu True Center, Upper Limb).
3. **Pancha Angas & Horizon Events (`lib/calculation/panchangam/`):**
   - Implement `PanchangamCalculator` computing all 30 Tithis (with `continuesFromPreviousDay`, `spansIntoNextDay`, `remainingDuration`, Kshaya/Vriddhi detection), all 27 Nakshatras + Padas (1–4), all 27 Yogas, all 11 Karanas (60 half-tithi sequence), Vaaram, Sunrise/Sunset, Moonrise/Moonset (handling skipped-day lunar events cleanly), Moon phase/illumination, Sun/Moon Rashis & sidereal longitudes, Solar Sankramana timestamps, and Current/Next Pournami & Amavasya.
   - Implement `GregorianMetrics` (ISO week number, day-of-year, leap-year status).
4. **Telugu Amanta Lunar Calendar (`lib/calculation/lunar_calendar/`):**
   - Implement `AmantaMonthResolver` (New Moon bracketing, Solar Sankramana count per lunation for **Nija**, **Adhika Masam**, and **Kshaya Masam** detection, plus *Kshaya Shukla Pratipada* civil day assignment).
   - Implement `SamvatsaraCalculator` (Ugadi-anchored 60-year cycle) and configurable `AyanaRuthuvuResolver`.
5. **Phase 2 Debug Inspector & Automated Unit Tests:**
   - Build a lightweight **Calculation Debug Inspector Screen** allowing selection of any date, location, and Ayanamsa to inspect every raw and formatted astronomical output.
   - Write comprehensive unit tests covering all 30 Tithis, 27 Nakshatras, 27 Yogas, 11 Karanas, midnight transitions, Pournami, Amavasya, Sankramana, Sunrise/Sunset, Moonrise/Moonset, Ugadi Samvatsara rollover, and Adhika Jyeshtha 2026 (`2026-05-17` to `2026-06-15`).
   - **Exit Gate:** `flutter analyze` zero issues + `flutter test` 100% green.

---

### Phase 3: Calendar Master Data, Muhurtham, Festival *Nirnaya* Engine & Official Holidays
**Goal:** Complete all Telugu calendar datasets, Drift SQLite persistence, daily Muhurtham periods, traditional festival *Nirnaya* solver, and verified Indian/Telangana holiday datasets.

1. **Drift SQLite Database & Master Bilingual Datasets (`lib/data/database/`, `assets/data/`):**
   - Implement all 18 Drift tables, DAOs, indexes, and `BundledAssetSeeder`.
   - Author complete, verified bilingual Telugu Unicode & English master datasets: all 60 Samvatsaralu, 12 Telugu Masalu, 30 Tithis, 27 Nakshatras (with classical Varjyam & Amrita Kalam Ghati offsets), 27 Yogas, 11 Karanas, 7 Vaarams, 6 Ruthuvulu, 2 Ayanas, 12 Rashis, and 150+ cities (Hyderabad default).
2. **Daily Muhurtham Engine (`lib/calculation/muhurtham/`):**
   - Implement location-specific `MuhurthamCalculator` for Rahu Kalam, Yamagandam, Gulika Kalam, Durmuhurtham (including Tuesday night slot & configurable regional Friday option), Abhijit Muhurtham (with Wednesday rule), Brahma Muhurtham, Nakshatra-proportional Varjyam & Amrita Kalam (handling multiple active Nakshatras per day), Pradosham (daily + Trayodashi Pradosha Vratam), and Nishita Kalam.
3. **Festival *Nirnaya* Engine (`lib/calculation/festival_rules/`):**
   - Implement `FestivalNirnayaEngine` supporting `UDAYA`, `ARUNODAYA`, `PURVAHNA`, `MADHYAHNA`, `APARAHNA`, `SAYAHNA`, `PRADOSHA`, `NISHITA`, and `CHANDRODAYA` *Kala-vyapti* rules, *Purvaviddha/Paraviddha* tie-breakers, and *Adhika Masam* policies.
   - Implement `SpecialFestivalSolvers` for Makara Sankranti / Bhogi / Kanuma, Varalakshmi Vratam, Telangana Bonalu cycle, 9-day Telangana Bathukamma cycle, Vaikuntha (Mukkoti) Ekadashi, Atla Taddi, Nagula Chavithi, and dual Hanuman Jayanti (Chaitra Pournami & Telugu Vaisakha Bahula Dashami).
   - Seed 40+ complete festival definitions with authentic Telugu & English descriptions, Puja windows, categories, and regional applicability.
4. **Official Government Holiday Datasets (`assets/data/holidays/`):**
   - Bundle verified official Indian National & Central Government Holidays (DoPT `F.No.12/2/2023-JCA` for 2026 + 2025 dataset) and Telangana State General, Optional, and Bank N.I. Act Holidays (`G.O.Rt.No.1715` and `G.O.Rt.No.1716` dated `06-12-2025` for 2026 + 2025 dataset) with exact official notification citations and timestamps.
5. **Phase 3 Automated Tests:**
   - Unit tests for all 60 Samvatsaralu, all 12 Masalu, Adhika/Kshaya Masam, Ayana/Ruthuvu transitions, all 10 Muhurtham types, and multi-year Festival *Nirnaya* tests (Ugadi, Sri Rama Navami, Vinayaka Chavithi, Bathukamma, Dasara, Atla Taddi, Deepavali, Karthika Pournami, Subrahmanya Shashti, Vaikuntha Ekadashi, Bhogi/Makara Sankranti/Kanuma, Ratha Saptami, Maha Shivaratri, Holi).
   - **Exit Gate:** `flutter analyze` zero issues + `flutter test` 100% green.

---

### Phase 4: Flutter Material 3 UI/UX & Bilingual Localization
**Goal:** Deliver a modern, responsive, clutter-free Telugu Panchangam experience across light and dark themes.

1. **Theme, Typography & Localization (`lib/core/`):**
   - Bundle `Noto Sans Telugu` & `Noto Serif Telugu` fonts; configure Material 3 Light & Dark color schemes, semantic badges, and centralized Telugu/English/Bilingual (`Both`) localization system.
2. **Riverpod State Architecture:**
   - Implement `SelectedDateNotifier`, `ActiveLocationNotifier`, `UserPreferencesNotifier`, `DailyPanchangamProvider`, `MonthlyCalendarSummaryProvider`, and `FestivalExplorerProvider`.
3. **Core Screens (`lib/features/`):**
   - **Home & Daily Panchangam Screen:** Header `తెలుగు పంచాంగం`, sticky selected date bar (`Prev`, `Date Picker`, `Next`, `Today`, swipe navigation), location switcher pill, Telugu Calendar hero card, and the 8 structured expandable cards (Calendar Overview, Pancha Angas with prominent ending times & spanning badges, Sunrise/Sunset, Moon Details with visual phase renderer, Muhurtham timeline, Festivals, Government Holidays, Additional Astronomical Details).
   - **Monthly Calendar View:** Gregorian month grid with optional Telugu Tithi abbreviations and distinct visual indicators for Festivals, National Holidays, State Holidays, Pournami, Amavasya, and Sankramanam; tap any date to open Daily Panchangam.
   - **Yearly Calendar View:** 12-month responsive overview with direct navigation to any month or date, plus Search by Date jump sheet.
   - **Festival & Holiday Explorer:** Upcoming festivals, Month-wise list, Year selector, Government Holidays filterable tab, and instant Telugu/English search by festival name.
   - **Location Manager & Settings Screen:** City search, GPS location lookup (`geolocator`), manual lat/lon/timezone form, saved favorite locations, Language (`Telugu` / `English` / `Both`), Ayanamsa, Calculation/Sunrise/Calendar conventions, Theme, and Notification preferences.
4. **Widget & Integration Tests:**
   - Widget tests verifying Telugu script rendering, date navigation refreshing all Panchangam fields, language switching (`Telugu` / `English` / `Both`), monthly calendar cell tap navigation, and festival search.
   - **Exit Gate:** `flutter analyze` zero issues + `flutter test` 100% green.

---

### Phase 5: Offline-First Optimization, Worker Isolate & Dataset Sync
**Goal:** Guarantee sub-50ms responsiveness and 100% offline reliability.

1. **Background Calculation Isolate & Batch Prefetching:**
   - Move single-day, 31-day monthly summary, and yearly festival computations into `CalculationIsolate` with batch messaging and adjacent-day/month prefetching.
2. **Two-Tier Cache Wiring & Pruning:**
   - Connect `PanchangamCacheDataSource` (`calculation_profiles` + `cached_panchangam_results`) with automatic LRU pruning and deterministic profile hash invalidation.
3. **Optional Online Dataset Updater:**
   - Implement manual/opportunistic versioned JSON update service for new government holiday notifications and festival definitions with strict offline fallback.
4. **Offline Airplane-Mode Verification Tests:**
   - Integration tests confirming cold start, arbitrary historical/future date lookup (e.g., 1947, 2000, 2026, 2050), city switching, month/year navigation, and festival search execute with zero network access.

---

### Phase 6: Reference Accuracy Validation, Multi-Screen QA & Release Build
**Goal:** Scientifically validate calculation accuracy against published Telugu Panchangams, document every convention difference transparently, and produce a production Android APK.

1. **Multi-City & Reference Validation Suite (`test/reference/`):**
   - Automated benchmark comparing Hyderabad, Vijayawada, Visakhapatnam, Chennai, and Bengaluru.
   - Reference validation across 30+ dates (ordinary days, Pournami, Amavasya, Sankramanas, Adhika Jyeshtha Masam 2026, Kshaya Tithi Ugadi 2026, Tithi-change days, and all major Telugu festivals) against published Telugu Panchangams (TTD / Rashtriya Panchang / Drik Panchang).
   - Generate **`VALIDATION_REPORT.md`** tabulating: *Date & Location · Element · Reference Value · Calculated Value · Difference · Tolerance · Pass/Fail · Convention Explanation*.
2. **Responsive Screen Size & Accessibility Audit:**
   - Test across compact (`360×800`), standard (`412×915`), large font-scale (`1.3×` Telugu text), and tablet (`800×1280`) viewports in Light and Dark themes to ensure zero `RenderFlex` overflows or clipped Telugu *vattulu*.
3. **Documentation & Release Artifact:**
   - Author complete `README.md` and `BUILD_AND_RELEASE.md` (architecture, calculation conventions, database documentation, license notices, and build steps).
   - Execute `flutter analyze`, full `flutter test`, and `flutter build apk --release` to verify the standalone production Android APK.

---

## 3. Open Design Defaults Prepared for Review

The following sensible defaults have been chosen for initial configuration (all user-configurable in Settings); please let us know during Phase 1 review if you prefer different defaults:

1. **Default Display Language Mode:** **Bilingual (`Both` – Telugu primary + English transliteration/labels)**, switchable in one tap to pure **Telugu (`తెలుగు`)** or **English**.
2. **Default Astronomical Conventions:**
   - **Calculation System:** Drik Ganita (`jpl_moshier_ephemeris_dart` v2.1.0).
   - **Calendar System:** Telugu Amanta Lunar Calendar (extensible to Purnimanta / Solar).
   - **Default Ayanamsa:** Lahiri / Chitrapaksha (configurable to True Chitrapaksha, Lahiri ICRC, KP, Raman, Surya Siddhanta).
   - **Default Sunrise Convention:** Apparent Center of Solar Disc with Standard Refraction (`discCenterRefracted`, matching Drik Panchang & Rashtriya Panchang; configurable to Unrefracted Hindu Rising or Civil Upper Limb).
   - **Default Ayana & Ruthuvu:** Traditional Nirayana Sankalpa Ayana (Makara/Karkataka Sankramana) & Telugu Lunar Ruthuvu (configurable to Tropical Solstice Ayana & Solar Ruthuvu).
   - **Default Location:** Hyderabad, Telangana, India (`17.3850° N, 78.4867° E`, `Asia/Kolkata`).
