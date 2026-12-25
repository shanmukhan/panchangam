# Implementation Plan – Telugu Panchangam (తెలుగు పంచాంగం)

**Project:** Telugu Panchangam – Complete Hindu Calendar  
**Current Status:** Phase 1 & Final Architecture Review (**Revision 2.1**) complete — ready for human decision sign-off & **Spike 0 (engine qualification)** before Phase 2 proper. See [DEVELOPMENT_PLAN_AND_TRACKER.md](../DEVELOPMENT_PLAN_AND_TRACKER.md), [ARCHITECTURE_REVIEW.md](../ARCHITECTURE_REVIEW.md), and [DESIGN_REVIEW.md](DESIGN_REVIEW.md).  
**Target Toolchain:** Flutter 3.44.6 · Dart 3.12.2 · Android SDK 36.1.0 (NDK 27–29)

---

## 1. Approved Dependency & License Audit Manifest

Dependencies were re-audited in Revision 2.1 (see [DESIGN_REVIEW.md](DESIGN_REVIEW.md) §5 and [ARCHITECTURE_REVIEW.md](../ARCHITECTURE_REVIEW.md) §8). Licence column is from pub.dev metadata and must be re-verified by a CI licence-audit script once `pubspec.lock` exists; this is not legal advice. All versions must be locked and verified via `flutter pub get` in Spike 0.

| Package | Version | Layer | Purpose | SPDX License | Commercial Distribution OK? |
| :--- | :---: | :--- | :--- | :--- | :---: |
| *(own code)* `lib/calculation/astronomy` | — | Calculation | DE440s SPK reader + IAU reductions + WGS-84 horizon/root solvers (pure Dart, no custom native code) | own; kernel = NASA/NAIF (shipped **unmodified** by default; subsetting permitted with re-attribution) | **Yes** (NAIF acknowledgement + SHA-256 in Licences screen) |
| `timezone` | `^0.11.2` | Core / Calc | Offline IANA timezone database (`latest_all` for `Asia/Kolkata` historical offsets + global diaspora cities) | `BSD-2-Clause` | **Yes** |
| `flutter_timezone` | `^5.1.1` | Location | Read device local IANA timezone offline when using GPS | `Apache-2.0` | **Yes** |
| `geolocator` | `^14.2.0` | Location | Optional GPS coordinate lookup with user permission | `MIT` | **Yes** |
| `drift` | `^2.36.0` (confirm via `pub get`) | Data (SQLite) | Reactive type-safe SQLite ORM | `MIT` | **Yes** |
| `drift_flutter` | `^0.3.1` | Data (SQLite) | Native SQLite database connection on Android/desktop | `MIT` | **Yes** |
| *(transitive)* `sqlite3` (preferred over deprecated `sqlite3_flutter_libs`) via `drift_flutter` | — | Data | Native SQLite; **only native code in the app**; Spike 0 verifies `sqlite3` 3.x / Native Assets & 16 KB ELF alignment | `MIT` | **Yes** |
| `flutter_riverpod` | `^3.5.0` | Application / State | Reactive state management & dependency injection | `MIT` | **Yes** |
| `intl` + `flutter_localizations` | SDK / `^0.20.3` (confirm via `pub get`) | Core / Localization | Centralized Telugu (`te`) & English (`en`) localization and date/number formatting | `BSD-3-Clause` | **Yes** |
| `crypto` | `^3.0.6` (confirm via `pub get`) | Data | SHA-256 verification of the DE440s kernel copy and downloaded dataset updates (**not** used for cache keys) | `BSD-3-Clause` | **Yes** |
| `cryptography` *(Phase 5 optional sync)* | latest compatible | Data | Ed25519 asymmetric signature verification for `OptionalDatasetUpdater` manifests | `Apache-2.0` | **Yes** |
| `path_provider` | latest compatible | Data | Local SQLite DB & streaming-extracted DE440s file path | `BSD-3-Clause` | **Yes** |
| Bundled `Noto Sans Telugu` & `Noto Serif Telugu` | — | Assets (`fonts/`) | Crisp offline Telugu Unicode rendering across all Android OEM devices | `SIL OFL-1.1` | **Yes** |
| **Dev:** `drift_dev`, `build_runner`, `flutter_test`, `flutter_lints` | latest compatible | Dev / Testing | Drift codegen, static analysis, unit & integration testing | `MIT` / `BSD-3-Clause` | Dev-only |

---

## 2. Phased Implementation Roadmap

### Phase 1: Technical Investigation & Architecture *(Completed)*
- [x] Inspect workspace and confirm Flutter `3.44.6`, Dart `3.12.2`, and Android SDK `36.1.0` toolchain readiness.
- [x] Audit candidate ephemeris engines (Revision 1 conclusions **retracted/corrected** in Revision 2 after measurement against JPL DE440s; see `tools/oracle_spike/`).
- [x] Document Drik Ganita mathematical formulations, Telugu Amanta calendar rules, *Dharmasindhu* festival *Nirnaya* rules, and official government holiday notification schemas.
- [x] Author `CALCULATION_ENGINE_EVALUATION.md`, `TECHNICAL_DESIGN.md`, `DATABASE_DESIGN.md`, and `IMPLEMENTATION_PLAN.md`.
- **Gate:** User review and approval before starting Phase 2.

### Phase 1b: Design Review, Architecture Reconciliation & Spike 0 *(Revision 2.1)*
- [x] Critical review & empirical oracle spike → [DESIGN_REVIEW.md](DESIGN_REVIEW.md) + `tools/oracle_spike/`.
- [x] Independent architecture audit & Revision 2.1 doc reconciliation → [ARCHITECTURE_REVIEW.md](../ARCHITECTURE_REVIEW.md) + [DEVELOPMENT_PLAN_AND_TRACKER.md](../DEVELOPMENT_PLAN_AND_TRACKER.md).
- [ ] Resolve open human decisions: target reference Telugu almanac, primary Muhurtham sources, Indian/Telangana/Andhra Pradesh primary Gazette PDFs, `1849–2150` DE440s date-range confirmation, and `de440s.bsp` packaging strategy.
- [ ] **Spike 0 — engine qualification** (gates `G1–G7` in `CALCULATION_ENGINE_EVALUATION.md` §5): initialize Flutter project skeleton (`pubspec.yaml`, `analysis_options.yaml`, clean layer folders); build clean Skyfield/DE440s golden CSV generator + pinned `tools/requirements.txt`; implement `SpkReader`, `DE440sSpkEngine` (with frame bias, TDB−TT, GAST), and WGS-84 topocentric `HorizonSolver`; verify streaming `de440s.bsp` extraction (no 32 MB RAM spike); verify benchmark, `readelf` 16 KB check script, and dependency licence audit script.
- **Gate:** `G1–G7` pass → proceed to Phase 2; else activate Fallback `F1`/`F2` (decision recorded in `DEVELOPMENT_PLAN_AND_TRACKER.md`).

---

### Phase 2: Core Panchangam Engine, Telugu Lunar Calendar & Worker Isolate
**Goal:** Build and thoroughly test the standalone calculation engine, background `CalculationIsolate`, and developer/debug inspection screen before building the consumer UI.

1. **Astronomical Kernel & Convention Registry (`lib/calculation/astronomy/`):**
   - Finalize `EphemerisEngine`, `DE440sSpkEngine`, `HorizonSolver`, `AyanamsaSpec` (mean/true), and antipodal-safe `CircularRootFinder` qualified in Spike 0.
   - Implement the full Convention Registry (`TECHNICAL_DESIGN.md` §4.5): `AyanamsaSpec`, `SunriseConvention`, `DayLabelPolicy`, `MonthNaming`, `SamvatsaraScheme`, `AyanaScheme`, `RuthuvuScheme`, `FestivalTradition` (`SMARTA | VAISHNAVA`), `MuhurthamPack`, `FestivalRulePack`.
2. **Pancha Angas & Horizon Events (`lib/calculation/panchangam/`):**
   - Implement `PanchangamCalculator` computing all 30 Tithis (boundary-clamped, Savana-anchored `continuesFromPreviousDay`/`spansIntoNextDay` + `crossesCivilMidnight`, Kshaya/Vriddhi detection), all 27 Nakshatras + Padas (1–4), all 27 Yogas, all 11 Karanas (60 half-tithi sequence), Vaaram, Sunrise/Sunset, Moonrise/Moonset (`noneOnCivilDay` & polar-latitude handling), Moon phase/illumination, Sun/Moon Rashis & sidereal longitudes, Solar Sankramana timestamps, and Current/Next Pournami & Amavasya.
   - Implement `GregorianMetrics` (ISO week number, day-of-year, leap-year status).
3. **Telugu Amanta Lunar Calendar (`lib/calculation/lunar_calendar/`):**
   - Implement `AmantaMonthResolver` using corrected 1-based formula `((R_start + 1) mod 12) + 1` for Nija/Adhika and dual (*Yugma*) month metadata for Kshaya Masam (`1982–1983` test case), plus `DayLabelPolicy` civil day assignment (Ugadi 2026 Kshaya Pratipada test case).
   - Implement `SamvatsaraCalculator` (Nija Chaitra Ugadi-anchored 60-year cycle) and configurable `AyanaRuthuvuResolver`.
4. **Background Worker Isolate (`lib/calculation/astronomy/calculation_isolate.dart`):** *(Moved ahead of Phase 4 UI in Revision 2.1)*
   - Implement `CalculationIsolate` for single-day, monthly event-table, and yearly festival computations so all subsequent phases operate asynchronously off the UI thread.
5. **Phase 2 Debug Inspector & Automated Unit Tests:**
   - Build a lightweight **Calculation Debug Inspector Screen** allowing selection of any date, location, and Ayanamsa/convention to inspect every raw and formatted astronomical output.
   - Write comprehensive unit tests covering all 30 Tithis, 27 Nakshatras, 27 Yogas, 11 Karanas, antipodal root checks, `360°` float clamps, midnight/DST transitions, Pournami, Amavasya, Sankramana, Sunrise/Sunset, Moonrise/Moonset, Ugadi 2026 Samvatsara/Kshaya Pratipada, Adhika Jyeshtha 2026 (`2026-05-17` to `2026-06-15`), and Kshaya Masam 1982–1983.
   - **Exit Gate:** `flutter analyze` zero issues + `flutter test` 100% green.

---

### Phase 3: Drift Persistence, Two-Level Caching, Muhurthams, Festival *Nirnaya* & Official Holidays
**Goal:** Complete all 20 Drift SQLite tables, wire two-level event+day caching BEFORE UI, implement Muhurthams, traditional festival *Nirnaya* solver, and primary-verified Indian/Telangana/Andhra Pradesh holiday datasets.

1. **Drift SQLite Database, Caching & Master Bilingual Datasets (`lib/data/database/`, `assets/data/`):**
   - Implement all **20 Drift tables** (including `astro_event_cache` with `'NONE'` sentinel, `day_cache`, `dataset_versions`, `national_holidays` UNIQUE with `name_en`, `ON DELETE SET NULL` on `calculation_profiles.location_id`), DAOs, indexes, and `BundledAssetSeeder`.
   - Wire `PanchangamCacheDataSource` (`astro_event_cache` + `day_cache` with LRU pruning and canonical-string `profile_key`) ahead of Phase 4 UI.
   - Author complete, verified bilingual Telugu Unicode & English display master datasets (60 Samvatsaralu, 12 Telugu Masalu, 30 Tithis, 27 Nakshatras, 27 Yogas, 11 Karanas, 7 Vaarams with uniform 1-syllable `abbrev_te`, 6 Ruthuvulu, 2 Ayanas, 12 Rashis, and 150+ cities with Hyderabad default).
2. **Daily Muhurtham Engine (`lib/calculation/muhurtham/`):**
   - Implement `MuhurthamCalculator` as **convention packs**. Rahu/Yama/Gulika octants are standard; Durmuhurtham, Abhijit, Brahma (with `SS(D−1)`), Varjyam, Amrita, Pradosha, Nishita are enabled **only when a primary source is recorded** (`DESIGN_REVIEW.md` R13). Constant tables live in `lib/calculation/**/data/` with citations (never read from SQLite).
3. **Festival *Nirnaya* Engine (`lib/calculation/festival_rules/`):**
   - Implement `FestivalNirnayaEngine` supporting `UDAYA`, `ARUNODAYA` (convention pack), `PURVAHNA` (`1/3` Tridha), `MADHYAHNA`, `APARAHNA`, `SAYAHNA`, `PRADOSHA` (convention pack), `NISHITA`, and `CHANDRODAYA` *Kala-vyapti* rules, `FestivalTradition` (`SMARTA | VAISHNAVA`), *Purvaviddha/Paraviddha* tie-breakers, Durga Ashtami *Saptami-vedha* + *Sandhi Puja*, Subrahmanya Shashti rules, and *Adhika Masam* policies.
   - Implement `SpecialFestivalSolvers` for Makara Sankranti / Bhogi / Kanuma (**configurable day-assignment rule pack**; both 14 Jan and 15 Jan outcomes of 2026 are test cases), Varalakshmi Vratam, Bonalu, Bathukamma (including Kshaya Tithi 8/9-day alignment), Vaikuntha (Mukkoti) Ekadashi (0/1/2 occurrences per Gregorian year), Atla Taddi, Nagula Chavithi, and Hanuman Jayanti (Chaitra Pournami & Telugu Vaisakha Bahula Dashami). Outputs carry a `borderline` flag.
   - Author 40+ original/public-domain bilingual festival definitions with Telugu & English descriptions, Puja windows, categories, and regional applicability.
4. **Official Government Holiday Datasets (`assets/data/holidays/`):**
   - Bundle **Indian National/Central (DoPT)**, **Telangana (GAD — General, Optional, N.I. Act Bank)**, and **Andhra Pradesh (GAD — General, Optional, N.I. Act Bank)** holidays **only after transcription from primary Gazette/G.O. PDFs** (`source_url` + `source_retrieved_utc_ms` + page citation + `verification_status = 'VERIFIED_PRIMARY'`). Unverified rows are excluded from release builds.
5. **Phase 3 Automated Tests:**
   - Unit & integration tests for all 20 Drift tables (same-day `national_holidays`, `astro_event_cache` upsert deduplication, location deletion FK safety), all 60 Samvatsaralu, all 12 Masalu, Adhika/Kshaya Masam, Ayana/Ruthuvu transitions, Muhurthams, and multi-year Festival *Nirnaya* tests (including Smarta vs. Vaishnava split & multi-city Visakhapatnam vs. Bengaluru boundary tests).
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

### Phase 5: Prefetching, Offline Hardening & Optional Signed Dataset Sync
**Goal:** Meet measured latency targets (`≤ 100 ms` cold / `≤ 5 ms` cached daily; `≤ 300 ms` monthly grid; `≤ 3 s` progressive yearly index) and verify 100% offline reliability.

1. **Adjacent-Day/Month Prefetching & Swipe Cancellation:**
   - Add background prefetch queues and request cancellation/debouncing in `CalculationIsolate` for smooth rapid day/month swiping.
2. **Cache Pruning & Storage Profiling:**
   - Tune `astro_event_cache` and `day_cache` LRU row caps from measured device row sizes (canonical-string `profile_key`; `crypto` used only for kernel/dataset SHA-256).
3. **Optional Signed Online Dataset Updater:**
   - Implement manual versioned JSON update service over `dart:io HttpClient` with **Ed25519 signature verification (pinned public key)** + SHA-256 + schema validation for new government holiday notifications (India/TG/AP) and festival packs, with strict offline fallback.
4. **Offline Airplane-Mode Verification Tests:**
   - Integration tests confirming cold start, streaming DE440s extraction without RAM spike, historical/future date lookup (e.g., 1947, 1982 Kshaya Masam, 2000, 2026, 2050, plus `OutOfRange` outside `1849–2150`), city switching, month/year navigation, and festival/holiday search execute with zero network access.

---

### Phase 6: Reference Accuracy Validation, Multi-Screen QA & Release Build
**Goal:** Scientifically validate calculation accuracy against published Telugu Panchangams, document every convention difference transparently, and produce a production Android APK.

1. **Multi-City & Reference Validation Suite (`test/reference/`):**
   - Automated benchmark comparing Hyderabad, Vijayawada, Visakhapatnam, Chennai, and Bengaluru.
   - Reference validation across 30+ dates (ordinary days, Pournami, Amavasya, Sankramanas, Adhika Jyeshtha Masam 2026, Kshaya Tithi Ugadi 2026, Tithi-change days, and all major Telugu festivals) against published Telugu Panchangams (TTD / Rashtriya Panchang / Drik Panchang).
   - Generate **`VALIDATION_REPORT.md`** tabulating: *Date & Location · Element · Reference Value · Calculated Value · Difference · Tolerance · Pass/Fail · Convention Explanation*.
2. **Responsive Screen Size & Accessibility Audit:**
   - Test across compact (`360×800`), standard (`412×915`), large font-scale (`1.3×` Telugu text), and tablet (`800×1280`) viewports in Light and Dark themes to ensure zero `RenderFlex` overflows or clipped Telugu *vattulu*.
3. **Release gates (new):** ELF 16 KB-alignment check on the release APK; dependency licence audit script; holiday `verification_status` check; golden-fixture reproducibility; NAIF kernel SHA-256.
4. **Documentation & Release Artifact:**
   - Author complete `README.md` and `BUILD_AND_RELEASE.md` (architecture, calculation conventions, database documentation, license notices, and build steps).
   - Execute `flutter analyze`, full `flutter test`, and `flutter build apk --release` to verify the standalone production Android APK.

---

## 3. Open Design Defaults Prepared for Review

The following sensible defaults have been chosen for initial configuration (all user-configurable in Settings); please let us know during Phase 1 review if you prefer different defaults:

1. **Default Display Language Mode:** **Bilingual (`Both` – Telugu primary + English transliteration/labels)**, switchable in one tap to pure **Telugu (`తెలుగు`)** or **English**.
2. **Default Astronomical Conventions:**
   - **Calculation System:** Drik Ganita on JPL DE440s (own engine; interface allows other traditions).
   - **Calendar System:** Telugu Amanta Lunar Calendar (extensible to Purnimanta / Solar).
   - **Default Ayanamsa:** Lahiri / Chitrapaksha **specification** (mean vs true to be fixed by calibration; options: True Chitrapaksha, Lahiri ICRC, KP, Raman, Surya Siddhanta).
   - **Default Sunrise Convention:** *candidate* upper-limb standard (−0°50′, sea level) — the convention reported for Drik Panchang (second-hand). Centre-refracted and centre-geometric are options. Final default is chosen by definition + calibration report, not curve-fitting.
   - **Default Ayana & Ruthuvu:** Nirayana-Sankramana Ayana; lunar-month Ruthuvu (alternatives: sayana-solstice Ayana; solar-nirayana / solar-sayana Ruthuvu).
   - **Default Location:** Hyderabad, Telangana, India (`17.3850° N, 78.4867° E`, `Asia/Kolkata`).
   - **Default State Holiday Region:** Telangana & Andhra Pradesh (`BOTH`, switchable to `TG` or `AP` in Settings).
   - **Default Festival Tradition:** Smarta (configurable to Vaishnava for Ekadashi / Janmashtami / Rama Navami).
   - **Supported Date Range:** DE440s (`1849-12-26 … 2150-01-22`, ΔT high-confidence `1900–2040`) — confirm stakeholder acceptance before Spike 0.
