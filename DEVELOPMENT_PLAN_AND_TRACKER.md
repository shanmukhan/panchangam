# Telugu Panchangam – End-to-End Development Plan, Final Review & Issue Tracker

**Last Updated:** 2026-12-25  
**Architecture Baseline:** Revision 2.1 + Full End-to-End Flutter Implementation (`v0.1.0+1`)  
**Branch:** `main`  
**Related Documents:**
- [DEVELOPMENT_ISSUES_LOG.md](DEVELOPMENT_ISSUES_LOG.md) — Chronological log of all 17 technical, packaging, UI, localization & Web/Wasm issues encountered and resolved
- [VALIDATION_REPORT.md](VALIDATION_REPORT.md) — Measured Spike 0 (`G1–G7`), multi-city 2026 benchmark, convention spreads & release APK 16 KB ELF audit
- [ARCHITECTURE_REVIEW.md](ARCHITECTURE_REVIEW.md) — Independent audit of Revision 1 (`954c9d2`) vs. Revision 2
- [docs/DESIGN_REVIEW.md](docs/DESIGN_REVIEW.md) — Revision 2 empirical audit & retractions (`R1–R13`) + [tools/oracle_spike/](tools/oracle_spike/README.md)
- [docs/CALCULATION_ENGINE_EVALUATION.md](docs/CALCULATION_ENGINE_EVALUATION.md) — Engine design, astrometric reductions & Spike 0 gates (`G1–G7`)
- [docs/TECHNICAL_DESIGN.md](docs/TECHNICAL_DESIGN.md) — 5-layer Clean Architecture, Festival *Nirnaya* DSL, Convention Registry & UI spec
- [docs/DATABASE_DESIGN.md](docs/DATABASE_DESIGN.md) — 21-table Drift/SQLite schema, ER diagram, two-level caching & provenance rules
- [docs/IMPLEMENTATION_PLAN.md](docs/IMPLEMENTATION_PLAN.md) — Dependency manifest & phased technical specification

---

## 1. Executive Dashboard & Live Progress Rollup

| Metric | Current Value |
| :--- | :--- |
| **Overall Project Maturity** | **Live on `https://lahari.org/panchangam/` + Pure-Telugu & Wall-Calendar UI + Custom Multi-Platform Icons + Offline Android Release APK (`16 KB ELF PASS`) + 30/30 Tests PASS** |
| **Current Active Stage** | **Deployed to Raspberry Pi (`lahari.org/panchangam/`) · Pre-Play-Store Sign-Off (`DEC-01..06`, primary holiday PDFs)** |
| **Static Analysis & Tests** | **`dart analyze` = 0 issues · `flutter test` = 30/30 PASS · `lib/calculation/` 100% Pure Dart** |
| **Spike 0 Gates (`G1–G7`)** | **7/7 PASS** (`G1 max 0.0022″`, `G2 max 0.016 s`, `G3 max 0.062 s`, `G4 2.6–3.0 µs`, `G5 8/8 .so 16 KB PASS`, `G6 PASS`, `G7 123 pkgs PASS`) |
| **Google Play 16 KB ELF Mandate** | **VERIFIED PASS** — All 8 64-bit `.so` binaries in `app-release.apk` (including `libsqlite3.so` arm64-v8a & x86_64) are 16 KB aligned |
| **Remaining Open Pre-Store Items** | **Human decisions (`DEC-01..06`)**, primary Gazette PDF transcription (`P3-07`), optional Noto Telugu TTF bundling, optional `Ed25519` remote holiday sync (`P5-03`), optional local notifications (`P5-04`) |

### Phase Progress Summary

| Phase | Name | Status | Progress | Notes |
| :---: | :--- | :---: | :---: | :--- |
| **1** | Architecture Investigation, Empirical Review & Rev 2.1 Reconciliation | `DONE` | **100%** (6/6) | Committed (`8ce5836`) |
| **1b** | **Spike 0 (Pure-Dart DE440s Engine Qualification `G1–G7`)** | `DONE (TECH)` | **89%** (8/9) | All 7 technical gates `G1–G7` PASS; `S0-00` owner sign-offs (`DEC-01..06`) open |
| **2** | Core Panchangam Engine, Telugu Lunar Calendar & Worker Isolate | `DONE` | **100%** (7/7) | Full Day = `7 ms`, 31-day Month Grid = `59 ms` off UI thread |
| **3** | Drift SQLite (21 Tables), Cache, Muhurthams, Festival *Nirnaya* & Holidays | `DONE (CORE)` | **88%** (7/8) | All 21 Drift tables, Muhurthams, 30+ Festivals & TG/AP holiday infra done; `P3-07` awaits primary PDFs (`DEC-05`) |
| **4** | Flutter Material 3 UI/UX, Bilingual Localization & Riverpod State | `DONE (CORE)` | **100%** (7/7) | Adaptive Phone/Tablet M3 UI, custom Moon/Sun painters, widget + 360dp 1.3× tests PASS (Noto TTF optional polish) |
| **5** | Prefetching, Offline Hardening & Optional Signed Sync | `IN_PROGRESS` | **40%** (2/5) | Adjacent-day `D±1` prefetch & offline verification done; physical device profiling, Ed25519 updater & notifications optional |
| **6** | Multi-City Validation, Release APK & 16 KB ELF Verification | `IN_PROGRESS` | **67%** (4/6) | `VALIDATION_REPORT.md`, responsive QA, `app-release.apk`, 16 KB ELF & license audit PASS; `DEC-05/06` & signed AAB remain |

---

## 2. Final Consolidated Architecture Review Summary

A complete end-to-end review across Revision 1 (`954c9d2`), Revision 2 (`docs/DESIGN_REVIEW.md`), and our independent audit (`ARCHITECTURE_REVIEW.md`) settled the production architecture now implemented in code:

- **Pure-Dart NASA JPL DE440s Engine (`lib/calculation/astronomy/`):** Random-access DAF/SPK Type-2 reader (`spk_reader.dart`), IAU 2006 Fukushima–Williams precession + frame bias, IAU 2000B 77-term nutation, BCRS light-time & relativistic aberration (`de440s_engine.dart`), 7 versioned Ayanamsas (`ayanamsa_spec.dart`), antipodal-safe Brent solver on $S^1$ (`root_finder.dart`), WGS-84 topocentric horizon solver (`horizon_solver.dart`), and persistent `CalculationIsolate` worker (`calculation_isolate.dart`). Zero `package:flutter` or `package:drift` imports in `lib/calculation/`.
- **Telugu Calendar, Muhurthams & Festival *Nirnaya*:** Amanta lunar month resolver with corrected `((R_start + 1) mod 12) + 1` formula + Adhika & dual-month Kshaya Masam (`amanta_month_resolver.dart`), Nija Chaitra Ugadi Samvatsara rollover (`samvatsara_calculator.dart`), all 10 classical Muhurthams (`muhurtham_calculator.dart`), and 30+ festivals + monthly vratams using 9 *Kala-vyapti* windows (`festival_nirnaya_engine.dart`).
- **Drift SQLite (21 Tables) & Repository:** WAL + FK pragmas, `national_holidays` UNIQUE with `nameEn`, `astro_event_cache` `'NONE'` sentinel, `calculation_profiles.locationId ON DELETE SET NULL`, `dataset_versions`, 39 built-in Telugu/Indian/diaspora cities (Hyderabad default), and Tier-1 LRU memory cache + Tier-2 SQLite cache.
- **Adaptive Material 3 UI/UX ("Temple Gold & Celestial Indigo"):** Responsive `LayoutBuilder` shell (`NavigationBar` on phones, `NavigationRail` + 2-column Bento layout on `≥ 720px`), custom astronomical `MoonPhaseOrb` & `SunArcWidget` painters, tri-mode `తెలుగు / English / Both` instant switch, `D-1`/`D+1` prefetching for instant swipes, Monthly/Yearly calendar grid, searchable Festivals & TG/AP Holidays Explorer with honest provenance badges, GPS + custom Location Picker, full Convention Registry Settings, and Developer Astronomical Debug Inspector.

---

## 3. Open Human Decisions Register (Pre-Store Sign-Offs)

| Decision ID | Topic | Priority | Blocks | Current Working Default Implemented | Status |
| :---: | :--- | :---: | :---: | :--- | :---: |
| **DEC-01** | **Target Reference Telugu Panchangam** | **P1** | Final almanac preset sign-off | `LAHIRI_TRUE@1` + `UPPER_LIMB_STD` + `UDAYA` + `TELUGU_PUNYA_KALA@1` (all switchable live in Settings) | `OPEN (DEFAULT_ACTIVE)` |
| **DEC-02** | **Primary Sources for Muhurtham Tables** | **P1** | Classical citation audit | *Muhurta Chintamani* + *Dharmasindhu* formulas implemented with per-window source citations in UI | `OPEN (DEFAULT_ACTIVE)` |
| **DEC-03** | **Supported Date Range** | **P2** | Historical scope | DE440s `1849-12-26 … 2150-01-22` (UI clamped `1850–2149`, explicit `OutOfRange` outside) | `OPEN (DEFAULT_ACTIVE)` |
| **DEC-04** | **DE440s Packaging Strategy (32.7 MB)** | **P2** | Play Store AAB size | Unmodified `de440s.bsp` bundled uncompressed (`noCompress += "bsp"`, 94 MB APK; Android streaming `AssetManager` extractor); Play Asset Delivery optional for Play Store | `OPEN (BUNDLED_ACTIVE)` |
| **DEC-05** | **Primary Government Holiday Gazette PDFs (IN / TG / AP)** | **P0** | Play Store release (`RG-03`) | Statutory national holidays marked `VERIFIED_PRIMARY`; non-statutory 2026 TG/AP rows honestly tagged `UNVERIFIED` ("Pending Gazette" badge) until primary `.gov.in` PDFs are verified | `OPEN` |
| **DEC-06** | **Commercial Distribution & Legal Counsel Plan** | **P2** | Play Store release (`RG-06`) | 100% permissive runtime stack (`tools/audit_licenses.py` PASS across 123 pkgs) + Settings NAIF/License screen ready for counsel sign-off | `OPEN` |

---

## 4. Master Bug, Defect & Technical Debt Registry

| ID | Priority | Severity | Origin | Status | Summary & Verification |
| :---: | :---: | :---: | :--- | :---: | :--- |
| **F-01** | **P0** | CRITICAL | Both | `RESOLVED` | Full Flutter/Dart app implemented across all 5 architectural layers (`dart analyze` = 0, `29/29` tests PASS, release APK built). |
| **F-02** | **P0** | CRITICAL | Rev 1 | `RESOLVED` | `libjme` eliminated; pure-Dart DE440s kernel passes `G1–G6`; `check_16kb_alignment.sh` verified **8/8 64-bit `.so` PASS 16 KB**. |
| **F-03** | **P0** | CRITICAL | Rev 1 | `MITIGATED / DATA_OPEN` | Fabricated claims removed; unverified non-statutory holiday rows explicitly tagged `UNVERIFIED` in DB & UI pending `DEC-05`. |
| **F-04** | **P0** | CRITICAL | Rev 2 | `RESOLVED` | Corrected Amanta month formula implemented & verified against Adhika Jyeshtha 2026 and 1982–83 Kshaya Masam unit tests. |
| **F-05** | **P0** | HIGH | Rev 2 | `RESOLVED` | Complete IAU 2006/2000B + WGS-84 topocentric + streaming Android `AssetManager` extractor implemented & verified (`G1 max 0.0022″`, `G3 max 0.062 s`). |
| **F-06** | **P1** | HIGH | Rev 2 | `RESOLVED` | Cross-document contradictions reconciled in Rev 2.1 and matched in implementation. |
| **F-07** | **P1** | HIGH | Both | `CODE_DONE / DATA_OPEN` | Andhra Pradesh (`AP`) & Telangana (`TG`) regional holiday DB, filtering & UI complete; primary GAD PDFs pending `DEC-05`. |
| **F-08** | **P1** | HIGH | Both | `RESOLVED` | All 4 SQLite schema fixes implemented in `app_database.dart` and verified in Drift unit tests (`database_and_repository_test.dart`). |
| **F-09** | **P1** | HIGH | Both | `RESOLVED (CONFIGURABLE)` | Kshaya Masam, Ugadi 2026 Kshaya Pratipada, Smarta/Vaishnava, Durga Ashtami *Saptami-vedha*, Makara Sankranti packs all implemented & tested. |
| **F-10** | **P1** | HIGH | Both | `RESOLVED` | `CalculationIsolate` and two-level caching built and tested before UI. |
| **F-11** | **P2** | MEDIUM | Rev 2 | `RESOLVED` | Clean Skyfield golden CSV generator (`tools/generate_golden_fixtures.py`) + pinned `tools/requirements.txt` committed. |
| **F-12** | **P2** | MEDIUM | Both | `RESOLVED` | Antipodal $S^1$ Brent solver, `360°` float clamps, Savana `crossesCivilMidnight`, Tromsø polar day/night all implemented & tested. |
| **F-13** | **P2** | MEDIUM | Both | `RESOLVED` | Resolved `pubspec.lock` audited (`123` packages, 0 copyleft); `libsqlite3.so` confirmed 16 KB aligned on arm64-v8a & x86_64. |
| **F-14** | **P3** | LOW | Both | `RESOLVED` | Docs, `.gitignore`, `'మం'` Tuesday abbreviation all clean and tested. |
| **F-15** | **P3** | INFO | Rev 2 | `OPEN (DEC-04)` | Bundled APK is 94 MB; switch to Play Asset Delivery when preparing Play Store AAB if desired. |

---

## 5. End-to-End Development Plan & Task Tracker

### Phase 1: Architecture Investigation & Rev 2.1 Reconciliation — `DONE (100%)`
- [x] `P1-01`..`P1-06` Architecture baseline, empirical oracle review, independent audit & Rev 2.1 reconciliation committed (`8ce5836`) — `DONE`

### Phase 1b / Spike 0: Astronomical Engine Qualification (`G1–G7`) — `DONE (TECH 8/8 PASS)`
- [ ] `S0-00` **[P1 · Decision]** Final owner sign-off on `DEC-01`..`DEC-06` (working defaults active & configurable) — `OPEN_OWNER_SIGN_OFF`
- [x] `S0-01` **[P0 · Setup]** Flutter/Dart project scaffolded, strict `analysis_options.yaml`, `pubspec.yaml` & `pubspec.lock` resolved — `DONE`
- [x] `S0-02` **[P0 · Oracle]** Pinned `tools/requirements.txt`, `tools/generate_golden_fixtures.py`, and committed `test/fixtures/golden_{positions,events,horizon}.csv` — `DONE`
- [x] `S0-03` **[P0 · Kernel]** `lib/calculation/astronomy/spk_reader.dart` + `lib/data/datasources/ephemeris_asset_loader.dart` + Android 64 KB streaming `MainActivity.kt` — `DONE`
- [x] `S0-04` **[P0 · Kernel]** `ephemeris_engine.dart`, `iau_models.dart`, `de440s_engine.dart` (IAU 2006/2000B, light-time, aberration, solar deflection, ΔT + uncertainty) — `DONE`
- [x] `S0-05` **[P0 · Kernel]** `ayanamsa_spec.dart` (7 Ayanamsas), `root_finder.dart` ($S^1$ Brent), `horizon_solver.dart` (WGS-84 topocentric + 4 solar conventions + polar states) — `DONE`
- [x] `S0-06` **[P0 · Gates G1–G3,G6]** Golden qualification tests passing (`G1 max 0.0022″`, `G2 max 0.0163 s`, `G3 max 0.062 s`, `G6 bit-identical`) — `DONE`
- [x] `S0-07` **[P1 · Gate G4]** Host benchmark passing (`2.6–3.0 µs/call` JIT VM; Full Day `7 ms`, 31-day Month `59 ms`) — `DONE` *(physical Android profiling tracked in `P5-02`)*
- [x] `S0-08` **[P0 · Gates G5,G7]** `tools/check_16kb_alignment.sh` (**8/8 `.so` PASS**) & `tools/audit_licenses.py` (**123 packages PASS**) — `DONE`

### Phase 2: Core Panchangam Engine, Telugu Lunar Calendar & Worker Isolate — `DONE (100%)`
- [x] `P2-01` Pure-Dart domain entities (`panchangam_entities.dart`, `geo_location.dart`, `convention_registry.dart`) — `DONE`
- [x] `P2-02` Complete `ConventionRegistry` & `CalculationConfig` with canonical `profileKey` — `DONE`
- [x] `P2-03` `PanchangamCalculator` & `GregorianMetrics` (all 5 Angas + Padas, Rise/Set, Moon phase, Rashis, Sankramana, Next Pournami/Amavasya, `DayLabelPolicy`) — `DONE`
- [x] `P2-04` `AmantaMonthResolver` (Adhika + dual-month Kshaya Masam), `SamvatsaraCalculator` (Ugadi Nija Chaitra), `AyanaRuthuvuResolver` — `DONE`
- [x] `P2-05` `CalculationIsolate` long-lived background worker — `DONE`
- [x] `P2-06` Developer `DebugInspectorScreen` showing raw DE440s values, ΔT, profileKey & SHA-256 — `DONE`
- [x] `P2-07` Phase 2 unit tests (`panchangam_and_festivals_test.dart`: Ugadi 2026, Adhika Jyeshtha 2026, 1982–83 Kshaya Masam, isolate benchmarks) — `DONE`

### Phase 3: Drift SQLite (21 Tables), Cache, Muhurthams, Festivals & Holidays — `DONE (CORE 7/8)`
- [x] `P3-01` All 21 Drift SQLite tables (`app_database.dart` + `app_database.g.dart`), WAL/FK pragmas, `F-08` fixes, idempotent transactional seeder — `DONE`
- [x] `P3-02` `PanchangamRepository` with Tier-1 LRU caches + Tier-2 SQLite `day_cache` + `calculation_profiles` — `DONE`
- [x] `P3-03` Complete bilingual Telugu/English master data (`telugu_master_data.dart`) & 39 Telangana/AP/Indian/diaspora cities — `DONE`
- [x] `P3-04` `MuhurthamCalculator` (all 10 classical windows, Tuesday night Durmuhurtham, Abhijit Wed caution, proportional Brahma w/ `SS(D-1)`, Moola dual Varjyam) — `DONE`
- [x] `P3-05` `FestivalNirnayaEngine` (9 *Kala-vyapti* windows, Smarta/Vaishnava, Durga Ashtami *Saptami-vedha*, Vijayadashami Shravana tie-breaker) — `DONE`
- [x] `P3-06` Special Telugu festival solvers (Makara Sankranti/Bhogi/Kanuma rule packs, Varalakshmi, Bonalu, Bathukamma, Vaikuntha Ekadashi, Atla Taddi, Nagula Chavithi, dual Hanuman Jayanti) — `DONE`
- [ ] `P3-07` **[P0 · Data]** Transcribe primary `.gov.in` PDFs for DoPT / Telangana GAD / AP GAD (`DEC-05`) and promote `UNVERIFIED` holiday rows to `VERIFIED_PRIMARY` — `BLOCKED_ON_DEC_05`
- [x] `P3-08` Phase 3 DB, Repository, Muhurtham & Festival unit tests (`database_and_repository_test.dart`, `panchangam_and_festivals_test.dart`) — `DONE`

### Phase 4: Flutter Material 3 UI/UX, Bilingual Localization & Riverpod State — `DONE (100%)`
- [x] `P4-01` "Temple Gold & Celestial Indigo" Light/Dark M3 theme (`height: 1.45–1.48` Telugu-safe metrics) & tri-mode `TE/EN/Both` formatters — `DONE` *(optional: bundle `Noto Sans/Serif Telugu` TTFs)*
- [x] `P4-02` Riverpod 3.x state layer (`panchangam_providers.dart`) with automatic `D-1`/`D+1` adjacent-day background prefetching — `DONE`
- [x] `P4-03` **Home / Daily Panchangam Screen** (full-width edge-to-edge scrolling, adaptive 1/2/3-column Bento layout up to `1680px`, swipe navigation, Celestial Hero with `MoonPhaseOrb`, `SunArcWidget`, Festivals/Holidays Spotlight, Pancha Angas + Padas, filterable Muhurtham timeline, Astronomical Details, 100% pure Telugu `నేఁడు`/`దినము`/`+1ది`/`తె.-రా.`/Telugu `అ` glyph) — `DONE`
- [x] `P4-04` **Monthly Wall-Calendar & Yearly Calendar Screen** (authentic printed Telugu Panchangam wall-calendar cells with `25px` bold dates, Masam transition tags, Tithi & Nakshatram end times, daily Varjyam/festival pills, Monthly Festivals list, 1/11/21/end Sunrise-Sunset table, Weekly Rahu Kalam guide, Go-to-Date `1850–2149`) — `DONE`
- [x] `P4-05` **Festivals & Government Holidays Explorer** (live Telugu/English search, Year stepper, Monthly Vratams toggle, National/Central/TG/AP/Bank filters, verification provenance badges) — `DONE`
- [x] `P4-06` **Location Picker Sheet (GPS + Custom Coordinates + Favorites) & Settings / Convention Registry / NAIF Licenses Screen** — `DONE`
- [x] `P4-07` End-to-end Flutter widget & responsive viewport tests (`test/widget_test.dart` passing across `360×800 @ 1.3×`, `412×915`, `960×1024`, `1600×960` including pure-Telugu zero-leakage & page-edge wheel scrolling) — `DONE`

### Phase 5: Prefetching, Offline Hardening & Optional Features — `IN_PROGRESS (2/5)`
- [x] `P5-01` Adjacent-day `D-1`/`D+1` background prefetching in `dailyPanchangamProvider` — `DONE`
- [ ] `P5-02` Physical mid-range Android hardware latency & RAM profiling — `NOT_STARTED`
- [ ] `P5-03` Optional `OptionalDatasetUpdater` over `dart:io HttpClient` + Ed25519 signature verification — `NOT_STARTED`
- [ ] `P5-04` Optional local notifications for daily Panchangam / festival reminders — `NOT_STARTED`
- [x] `P5-05` Offline zero-network operation verified across unit, DB, widget & release APK builds (zero `INTERNET` permission in `AndroidManifest.xml`) — `DONE`

### Phase 6: Multi-City Validation, QA & Production Release — `IN_PROGRESS (4/6)`
- [x] `P6-01` 6-city (`Hyderabad, Vijayawada, Visakhapatnam, Chennai, Bengaluru, Dallas`) 2026 benchmark & `VALIDATION_REPORT.md` generated — `DONE`
- [x] `P6-02` Responsive & accessibility overflow verification (`360×800 @ 1.3×`, `412×915`, `960×1024`) — `DONE`
- [x] `P6-03` Automated release APK built (`app-release.apk`), `check_16kb_alignment.sh` **8/8 PASS**, `audit_licenses.py` **123/123 PASS** — `DONE`
- [ ] `P6-04` Legal/counsel review (`DEC-06`) & primary holiday verification (`DEC-05` / `RG-03`) — `OPEN`
- [x] `P6-05` Web deployment automation (`deploy/deploy-web.sh` + `rpi-setup` `/panchangam/` vhost + `panchangam-install-web`) deployed & verified live at `https://lahari.org/panchangam/` (`2026-12-25`); production `README.md` updated *(Play Store AAB signing config remains pre-Play-Store)* — `DONE (WEB)`
- [x] `P6-06` Full `dart analyze` (0 issues), `flutter test` (30/30 PASS) & `flutter build apk --release` verified — `DONE`

---

## 6. Spike 0 Qualification Gate Scorecard (`G1–G7`) — ALL PASS

| Gate | Target Criterion | Status | Measured Result |
| :---: | :--- | :---: | :--- |
| **G1 Accuracy** | Sun & Moon `λ`: max `≤ 0.05″` vs. Skyfield/DE440s (2,000 instants) | **`PASS`** | Sun `λ` max **`0.0022″`**, Moon `λ` max **`0.0022″`** |
| **G2 Events** | 200 syzygies + Ugadi 2026 + 50 Sankramanas `≤ 2.0 s` | **`PASS`** | Syzygies max **`0.0000 s`**, Sankramanas max **`0.0163 s`** |
| **G3 Horizon** | 7 cities × 40 dates Sun & Topocentric Moon `≤ 2.0 s` | **`PASS`** | Sun max **`0.003 s`**, Moon max **`0.062 s`** (Tromsø polar PASS) |
| **G4 Speed** | `≤ 50 µs`/position (host) | **`PASS`** | **`2.6–3.0 µs/call`** JIT VM; Full Day **`7 ms`**, Month **`59 ms`** |
| **G5 Packaging** | DE440s SHA-256 + streaming loader + **100% 16 KB ELF** | **`PASS`** | SHA-256 PASS; **8/8 64-bit `.so` PASS 16 KB** (incl. `libsqlite3.so`) |
| **G6 Isolation** | Dual concurrent isolates bit-identical | **`PASS`** | `0.0` diff |
| **G7 Licence** | NAIF notice + zero copyleft runtime packages | **`PASS`** | **123/123 packages PASS**; attribution live in Settings |

---

## 7. Release Gates & Compliance Checklist

- [x] **RG-01 (Google Play 16 KB Alignment — Deadline Feb 1, 2027):** Verified via NDK `llvm-readelf` on `app-release.apk` (8/8 64-bit `.so` PASS).
- [x] **RG-02 (Zero Copyleft Leakage):** Verified via `tools/audit_licenses.py` (123 packages, 0 copyleft).
- [ ] **RG-03 (Primary Holiday Provenance):** Pending `DEC-05` primary DoPT / TG GAD / AP GAD PDF verification (currently non-statutory rows are explicitly labeled `UNVERIFIED`).
- [x] **RG-04 (Astronomical Validation):** `VALIDATION_REPORT.md` generated with 6-city 2026 benchmarks & convention spreads.
- [x] **RG-05 (Offline Zero-Network Proof):** Zero `INTERNET` permission in release manifest; full offline test suite passing.
- [ ] **RG-06 (Attribution & Legal Sign-Off):** NAIF acknowledgement & Licenses viewer live in Settings; counsel review (`DEC-06`) & production signing key pending.
