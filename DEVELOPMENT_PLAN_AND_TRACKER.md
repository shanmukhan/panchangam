# Telugu Panchangam – End-to-End Development Plan, Final Review & Issue Tracker

**Last Updated:** 2026-12-25  
**Architecture Baseline:** Revision 2.1 (Reconciled & Committed)  
**Branch:** `main`  
**Related Documents:**
- [ARCHITECTURE_REVIEW.md](ARCHITECTURE_REVIEW.md) — Independent audit of Revision 1 (`954c9d2`) vs. uncommitted Revision 2
- [docs/DESIGN_REVIEW.md](docs/DESIGN_REVIEW.md) — Revision 2 empirical audit & retractions (`R1–R13`) + [tools/oracle_spike/](tools/oracle_spike/README.md)
- [docs/CALCULATION_ENGINE_EVALUATION.md](docs/CALCULATION_ENGINE_EVALUATION.md) — Engine design, astrometric reductions & Spike 0 gates (`G1–G7`)
- [docs/TECHNICAL_DESIGN.md](docs/TECHNICAL_DESIGN.md) — 5-layer Clean Architecture, Festival *Nirnaya* DSL, Convention Registry & UI spec
- [docs/DATABASE_DESIGN.md](docs/DATABASE_DESIGN.md) — 20-table Drift/SQLite schema, ER diagram, two-level caching & provenance rules
- [docs/IMPLEMENTATION_PLAN.md](docs/IMPLEMENTATION_PLAN.md) — Dependency manifest & phased technical specification

---

## 1. Executive Dashboard & Live Progress Rollup

| Metric | Current Value |
| :--- | :--- |
| **Overall Project Maturity** | **Phase 1 Architecture Complete (100%) · Application Code: 0%** |
| **Current Active Stage** | **Phase 1b — Human Decision Sign-Off (`DEC-01`..`DEC-06`) & Spike 0 Engine Qualification (`G1–G7`)** |
| **UI Development Ready?** | **NO** — Calculation engine (`Spike 0` + `Phase 2` + `Phase 3` caching/isolate) must pass before Phase 4 UI |
| **Critical / High Open Blockers** | **1 P0 Open (`F-01` no app code yet)** · **4 P0/P1 Open Implementation/Decision Items (`F-05`, `F-07`, `F-09`, `DEC-01`..`DEC-06`)** |
| **Spec Defects Resolved in Rev 2.1** | **10 of 15 review findings fully or spec-level resolved** (all doc contradictions, Amanta off-by-one bug, SQLite schema bugs, AP scope, isolate/cache phase order, `.gitignore`) |
| **Next Hard Deadline Risk** | **Google Play 16 KB ELF Page-Size Mandate — February 1, 2027** (Android API 35+; requires `readelf` verification on transitive `sqlite3` `.so`) |

### Phase Progress Summary

| Phase | Name | Status | Progress | Blocking Gate |
| :---: | :--- | :---: | :---: | :--- |
| **1** | Architecture Investigation, Empirical Review & Rev 2.1 Reconciliation | `DONE` | **100%** (6/6) | Completed & committed |
| **1b** | Human Decisions (`DEC-01..06`) & **Spike 0 (Engine Qualification)** | `NEXT / BLOCKED` | **0%** (0/9) | **Decisions `DEC-01..06` + Gates `G1–G7`** |
| **2** | Core Panchangam Engine, Telugu Lunar Calendar & Worker Isolate | `NOT_STARTED` | **0%** (0/7) | Requires Spike 0 `G1–G7` PASS |
| **3** | Drift SQLite (20 Tables), Two-Level Cache, Muhurthams, Festivals & Holidays | `NOT_STARTED` | **0%** (0/8) | Requires Phase 2 green + Primary PDFs |
| **4** | Flutter Material 3 UI/UX, Telugu/English Localization & Riverpod State | `NOT_STARTED` | **0%** (0/7) | Requires Phase 3 async cached repos green |
| **5** | Prefetching, Offline Hardening & Ed25519-Signed Dataset Sync | `NOT_STARTED` | **0%** (0/5) | Requires Phase 4 green |
| **6** | Multi-City Reference Validation, Accessibility QA & Release Gates | `NOT_STARTED` | **0%** (0/6) | Requires Phase 5 + Legal/Play 16 KB gates |

---

## 2. Final Consolidated Architecture Review Summary

A complete end-to-end review across Revision 1 (`954c9d2`), Claude's Revision 2 (`docs/DESIGN_REVIEW.md` + `tools/oracle_spike/`), and our independent audit (`ARCHITECTURE_REVIEW.md`) produced the following settled conclusions now reconciled into **Revision 2.1**:

### What Was Rejected from Revision 1 (`954c9d2`)
1. **`jpl_moshier_ephemeris_dart` (default Moshier mode) rejected for production:** Measured up to `7.1″` solar error (consistent with omitted Earth-to-EMB lunar reflex $\approx 6.44'' \sin\Delta\lambda$), causing ±2.8 min Sankramana and up to 15.3 s Tithi drift; broken `jme_rise_trans` flags (`HINDU_RISING`/`DISC_BOTTOM` errors, `DISC_CENTER` identical to upper limb); process-global C state unsafe across isolates; unverified upstream Moshier MIT correspondence; and **4 KB-aligned `.so` binaries that fail Google Play's February 1, 2027 16 KB mandate**.
2. **Fabricated accuracy/performance numbers & unverified citations purged:** Removed the false `0 min` Ugadi 2026 match, false "night of Jan 14" 2026 Makara Sankramana explanation, invented `3–6 ms` / `< 2 ms` / `sub-50ms` benchmarks, and unverified secondary DoPT/Telangana G.O. holiday numbers.
3. **`astronomia`, `http`, `path`, explicit `sqlite3_flutter_libs` removed:** Replaced by dev-only Skyfield/JPL DE440s oracle, `dart:io HttpClient`, and transitive `sqlite3` (verifying `sqlite3` 3.x / Native Assets 16 KB alignment).

### What Was Fixed During Final Reconciliation (Revision 2 → Revision 2.1)
1. **Fixed CRITICAL Amanta Lunar Month Off-by-One Regression (`F-04`):** Corrected `docs/CALCULATION_ENGINE_EVALUATION.md` from broken `(R_start + 1) mod 12` to `((R_start + 1) mod 12) + 1` (1-based `1=Chaitra..12=Phalguna`) for Nija & Adhika months, and added explicit dual-month (*Yugma*) `primaryMonthIndex` / `secondaryMonthIndex` handling for Kshaya Masam.
2. **Completed Astrometric & Horizon Specification for Spike 0 (`F-05`, `F-12`):** Added explicit `TDB − TT`, IAU 2006 Fukushima–Williams precession (including ICRS-to-J2000 frame bias `B`), IAU 2000B nutation, `GAST/ERA`, true equatorial `(α, δ, d)` output, WGS-84 topocentric Moon vectors + dynamic semidiameter $s = \arcsin(R/d)$, antipodal-safe `CircularRootFinder` (`|Δf| < 180°`), `360°` float-boundary index clamps, Savana-anchored span flags + `crossesCivilMidnight`, polar-latitude graceful states, `SS(D-1)` for Brahma Muhurtham, and streaming `de440s.bsp` extraction (avoiding `rootBundle.load()`'s 32 MB RAM spike).
3. **Synchronized All 20 Drift Tables & Fixed SQLite Schema Bugs (`F-06`, `F-08`):** Rebuilt `DATABASE_DESIGN.md` ER diagram to match §3.3 (`DAY_CACHE`, `ASTRO_EVENT_CACHE` with non-null `'NONE'` sentinel avoiding SQLite `NULL != NULL`, `DATASET_VERSIONS`, updated `CALCULATION_PROFILES` & `USER_PREFERENCES`, `ON DELETE SET NULL` on `location_id`, `UNIQUE(..., name_en)` on `national_holidays`, nullable disabled Muhurtham display columns, uniform `'మం'` Tuesday abbreviation).
4. **Added Andhra Pradesh Regional Holidays & Smarta/Vaishnava Support (`F-07`, `F-09`):** Added `AP` primary holiday datasets, `selected_state_code` (`TG | AP | BOTH`), `FestivalTradition` (`SMARTA | VAISHNAVA`), Durga Ashtami *Saptami-vedha*/*Sandhi Puja* & Subrahmanya Shashti separation, and configurable `ARUNODAYA` / `PURVAHNA` rules.
5. **Fixed Phase Ordering & Security Spec (`F-10`, `F-13`, `F-14`):** Moved `CalculationIsolate` (Phase 2) and two-level caching (Phase 3) **ahead of Phase 4 UI**; aligned `OptionalDatasetUpdater` on Ed25519 signature + SHA-256 verification; corrected `ephemeris_lite` (`MPL-2.0`) and NAIF modification rules; standardized `EphemerisEngine` naming, `G1–G7` gate count, `crypto ^3.0.6`, and `.gitignore` (`venv/`, `*.bsp`).

---

## 3. Open Human Decisions Register (Action Required)

These 6 product/engineering decisions must be signed off by the project owner. None should be guessed silently by an agent.

| Decision ID | Topic | Priority | Blocks | Options & Trade-Offs | Current Recommended Default | Status |
| :---: | :--- | :---: | :---: | :--- | :--- | :---: |
| **DEC-01** | **Target Reference Telugu Panchangam** | **P0** | Phase 1b / 2 / 6 | **(A)** TTD Telugu Panchangam · **(B)** Rashtriya Panchang (IMD) · **(C)** Specific Telangana/AP printed Panchangam (e.g., Gantala / Pidikiti). Governs default `AyanamsaSpec` (mean vs. true), `SunriseConvention` (`-0°50′` vs. `-0°47′` vs. disc center), `DayLabelPolicy`, and Makara Sankranti rule pack. | **TTD Telugu Panchangam (Drik)** for Telugu conventions + **Rashtriya Panchang** as secondary reference; calibrate & report spreads without curve-fitting. | `OPEN` |
| **DEC-02** | **Primary Sources for Muhurtham Tables** | **P0** | Phase 3 | Must name authoritative primary text/almanac for: **Varjyam** (27 Nakshatra offsets incl. Moola dual), **Amrita Kalam**, **Durmuhurtham** (incl. Friday slots), **Pradosha** (`3/15 night` vs. `fixed 2h24m`), **Brahma** (`14th night muhurta` vs. `96–48 min`), **Abhijit** (Wednesday omission). Unsourced packs remain disabled (`R13`). | Classical *Muhurta Chintamani* + *Dharmasindhu* cross-verified against chosen target almanac (`DEC-01`). | `OPEN` |
| **DEC-03** | **Supported Historical / Future Date Range** | **P1** | Spike 0 / Phase 2 | **(A)** DE440s **`1849-12-26 … 2150-01-22`** (300 yrs; ΔT high-confidence `1900–2040`, `OutOfRange` outside) · **(B)** Wider historical range (requires DE441 subset or secondary engine). | **Option A (`1849–2150`)** for v1.0; document clearly in UI & revisit DE441 only if pre-1849 dates are required. | `OPEN` |
| **DEC-04** | **DE440s Kernel Packaging Strategy (32.7 MB)** | **P1** | Spike 0 (`G5`) | **(A)** Unmodified `de440s.bsp` via **Play Asset Delivery** install-time pack · **(B)** Unmodified bundled in APK (larger APK, works for sideloading) · **(C)** NAIF-permitted Sun/EMB/Earth/Moon-only SPK subset (~2–4 MB for 1900–2100, with modifier attribution replacing NASA/JPL producer tag). | **Option A (Play Asset Delivery)** for Play Store release (or **Option C** if compact standalone sideloadable APK is required). | `OPEN` |
| **DEC-05** | **Primary Government Holiday Gazette PDFs (IN / TG / AP)** | **P1** | Phase 3 / 6 | Must acquire official primary PDFs (URL + retrieval date + page) for **DoPT (Central)**, **Telangana GAD** (General/Optional/N.I. Act), and **Andhra Pradesh GAD** (General/Optional/N.I. Act) for 2025/2026/2027. Zero unverified rows may ship. | Collect official `.gov.in` PDFs for 2026 & 2027 (and 2025 if historical comparison desired) before Phase 3 seeding. | `OPEN` |
| **DEC-06** | **Commercial Distribution & Legal Counsel Plan** | **P2** | Phase 6 Release | Confirm whether app will be distributed closed-source commercially on Google Play / App Store; schedule final counsel audit of `pubspec.lock` + NAIF acknowledgement + `OFL-1.1` notices before launch. | Closed-source commercial Google Play release with permissive-only stack + pre-release legal sign-off. | `OPEN` |

---

## 4. Master Bug, Defect & Technical Debt Registry

Tracks every finding from [ARCHITECTURE_REVIEW.md](ARCHITECTURE_REVIEW.md) (`F-01`–`F-15`) and [docs/DESIGN_REVIEW.md](docs/DESIGN_REVIEW.md) (`R1`–`R13`) with explicit Priority (`P0` = Release/Phase Blocker, `P1` = High, `P2` = Medium, `P3` = Low).

| ID | Priority | Severity | Origin | Status | Target Phase | Summary & Resolution / Next Action |
| :---: | :---: | :---: | :--- | :---: | :---: | :--- |
| **F-01** | **P0** | CRITICAL | Both | `OPEN` | Spike 0 → Ph 6 | **No Flutter/Dart code, `pubspec.yaml`, or tests exist yet.** Initialize skeleton in Spike 0 (`S0-01`). |
| **F-02** | **P0** | CRITICAL | Rev 1 (`R1,R6–R8`) | `RESOLVED_IN_DOCS` | Spike 0 (`G5`) | **Committed `libjme` Moshier engine rejected** (7.1″ Sun EMB defect, broken rise/set flags, global C state, 4 KB `.so` failing Feb 1 2027 Play 16 KB mandate). Replaced by pure-Dart DE440s; verify zero non-16 KB `.so` in `S0-08`. |
| **F-03** | **P0** | CRITICAL | Rev 1 (`R2–R4,R11–R13`) | `RESOLVED_IN_DOCS` | Phase 3 (`P3-07`) | **Fabricated benchmarks/accuracy claims & unverified G.O./DoPT citations purged across all docs.** Enforce `verification_status = 'VERIFIED_PRIMARY'` in Phase 3 & CI gate `P6-04`. |
| **F-04** | **P0** | CRITICAL | Rev 2 (Regression) | `RESOLVED_IN_DOCS` | Phase 2 (`P2-04`) | **Off-by-one Amanta month formula fixed in `CALCULATION_ENGINE_EVALUATION.md` §4.2** (`((R_start + 1) mod 12) + 1` for Nija/Adhika + `Yugma` dual-month for Kshaya). Verify with unit tests in `P2-07`. |
| **F-05** | **P0** | HIGH | Rev 2 | `SPEC_FIXED / CODE_OPEN` | Spike 0 (`G1,G3,G5`) | **Astrometric pipeline & streaming extraction spec completed in Rev 2.1** (frame bias `B`, `TDB−TT`, `GAST`, true equatorial output, WGS-84 Moon parallax, dynamic semidiameter, streaming `AssetManager` copy). Must pass Spike 0 `G1`, `G3`, `G5`. |
| **F-06** | **P1** | HIGH | Rev 2 | `RESOLVED_IN_DOCS` | Completed (Rev 2.1) | **Cross-document contradictions reconciled across all 5 Markdown docs** (ER diagram synced to 20 tables, `EphemerisEngine` unified, `G1–G7` aligned, `crypto ^3.0.6` pinned, cache keys unified, festival rule ownership clarified). |
| **F-07** | **P1** | HIGH | Both | `SPEC_FIXED / DATA_OPEN` | Phase 3 (`P3-07`) | **Andhra Pradesh (`AP`) regional holidays added across architecture, DB, UI & roadmap.** Blocked on `DEC-05` (primary AP GAD PDFs). |
| **F-08** | **P1** | HIGH | Both | `SPEC_FIXED / CODE_OPEN` | Phase 3 (`P3-01`) | **SQLite schema bugs fixed in `DATABASE_DESIGN.md`:** `national_holidays` UNIQUE includes `name_en`; `astro_event_cache` uses `'NONE'` sentinel; `location_id` uses `ON DELETE SET NULL`; `dataset_versions` DDL added. Verify in Drift tests `P3-08`. |
| **F-09** | **P1** | HIGH | Both (`R13`) | `BLOCKED_ON_DECISION` | Phase 2–3 | **Telugu calendar & Muhurtham decisions:** Spec updated for Kshaya Masam, Adhika Chaitra Ugadi, Smarta/Vaishnava, Durga Ashtami *Saptami-vedha*/*Sandhi Puja*, `ARUNODAYA`/`PURVAHNA`. Implementation blocked on `DEC-01`, `DEC-02`, `DEC-03`. |
| **F-10** | **P1** | HIGH | Both | `RESOLVED_IN_DOCS` | Phase 2–3 | **Roadmap resequenced:** `CalculationIsolate` moved to Phase 2 (`P2-05`) and two-level caching moved to Phase 3 (`P3-02`), both **before** Phase 4 consumer UI. |
| **F-11** | **P2** | MEDIUM | Rev 2 | `MITIGATED / CODE_OPEN` | Spike 0 (`S0-02`) | **Oracle spike caveats documented in `tools/oracle_spike/README.md` & `DESIGN_REVIEW.md`.** Replace ad-hoc spike scripts with clean, timezone-explicit Skyfield/DE440s golden CSV generator + pinned `tools/requirements.txt` in `S0-02` (and explain `0.15″` JPL offset). |
| **F-12** | **P2** | MEDIUM | Both | `SPEC_FIXED / CODE_OPEN` | Phase 2 (`P2-02,P2-03`) | **Numerical/geographic edge cases specified:** antipodal guard (`|Δf| < 180°`), `360°` float clamps, Savana-anchored span flags + `crossesCivilMidnight`, polar-latitude states. Must be unit-tested in `P2-07`. |
| **F-13** | **P2** | MEDIUM | Both | `SPEC_FIXED / CODE_OPEN` | Spike 0 & Phase 5 | **Dependency/security fixes:** `ephemeris_lite` (`MPL-2.0`) & NAIF rules corrected; Ed25519 signature added to `OptionalDatasetUpdater` (`P5-03`); verify exact `pubspec.lock` versions & `sqlite3` 16 KB alignment (replacing deprecated `sqlite3_flutter_libs`) in `S0-01`/`S0-08`. |
| **F-14** | **P3** | LOW | Both | `RESOLVED_IN_DOCS` | Completed (Rev 2.1) | **Hygiene cleaned up:** removed `"Section 11"`, standardized Tuesday abbrev to `'మం'`, added `venv/` & `*.bsp` to `.gitignore`, expanded `DESIGN_REVIEW.md` §7 open items. |
| **F-15** | **P3** | INFO | Rev 2 | `OPEN` | Spike 0 (`DEC-04`) | **Packaging trade-off recorded:** Pure-Dart DE440s via Play Asset Delivery vs. bundled 32.7 MB vs. NAIF-attributed Sun/Earth/Moon subset (~2–4 MB). Decide via `DEC-04`. |

---

## 5. End-to-End Development Plan & Task Tracker

### Phase 1: Architecture Investigation, Empirical Review & Reconciliation — `DONE (100%)`
- [x] `P1-01` Initial Phase 1 architecture docs committed (`954c9d2`) — `DONE`
- [x] `P1-02` Empirical oracle spike vs. Skyfield/JPL DE440s (`tools/oracle_spike/`) — `DONE`
- [x] `P1-03` Revision 2 critical design review & retractions (`docs/DESIGN_REVIEW.md`) — `DONE`
- [x] `P1-04` Independent read-only architecture & code audit (`ARCHITECTURE_REVIEW.md`) — `DONE`
- [x] `P1-05` Reconcile all 5 docs + `.gitignore` to **Revision 2.1** (fixing `F-03`, `F-04`, `F-05` spec, `F-06`, `F-07` spec, `F-08` spec, `F-10`, `F-12` spec, `F-13` spec, `F-14`) — `DONE`
- [x] `P1-06` Create living end-to-end tracker (`DEVELOPMENT_PLAN_AND_TRACKER.md`) & commit Revision 2.1 baseline — `DONE`

---

### Phase 1b / Spike 0: Decisions & Astronomical Engine Qualification (`G1–G7`) — `NEXT / BLOCKED ON DECISIONS (0%)`
**Goal:** Lock human decisions (`DEC-01..05`) and prove the pure-Dart DE440s engine + SQLite 16 KB packaging before writing any Panchangam or UI feature code.

- [ ] `S0-00` **[P0 · Decision]** Sign off `DEC-01` (target almanac), `DEC-03` (`1849–2150` range), `DEC-04` (DE440s packaging), and initiate `DEC-02` / `DEC-05` sourcing — `BLOCKED_ON_USER`
- [ ] `S0-01` **[P0 · Setup]** Initialize Flutter/Dart project (`pubspec.yaml`, `analysis_options.yaml`, modular folders `lib/{app,core,domain,calculation,data,features}`, `test/`); run `flutter pub get` and lock exact versions for `drift`, `drift_flutter`, `flutter_riverpod`, `timezone`, `flutter_timezone`, `geolocator`, `intl`, `crypto`, `path_provider` — `NOT_STARTED` *(deps: `S0-00`)*
- [ ] `S0-02` **[P0 · Oracle]** Create pinned `tools/requirements.txt` and clean Skyfield + DE440s golden CSV generator (`test/fixtures/golden_*.csv`: 2,000 random instants `1900–2100` + boundary dates; 200 syzygies; 24 Sankramanas across Ayanamsa specs; 5 cities × 40 dates Sun & Moon rise/set with explicit UTC/IST) — `NOT_STARTED` *(deps: `S0-01`)*
- [ ] `S0-03` **[P0 · Kernel]** Implement `lib/calculation/astronomy/spk_reader.dart` (DAF/SPK type-2 random-access reader + streaming Android `AssetManager`/Play Asset Delivery extraction + SHA-256 verification without 32 MB RAM spike) — `NOT_STARTED` *(deps: `S0-01`, `DEC-04`)*
- [ ] `S0-04` **[P0 · Kernel]** Implement `ephemeris_engine.dart` & `de440s_engine.dart` (`TDB−TT`, BCRS light-time iteration, relativistic aberration, IAU 2006 Fukushima–Williams precession + frame bias `B`, IAU 2000B nutation, `GAST/ERA`, IERS+SMH ΔT with `deltaTUncertaintySeconds`, `OutOfRange` guard) — `NOT_STARTED` *(deps: `S0-02`, `S0-03`)*
- [ ] `S0-05` **[P0 · Kernel]** Implement `ayanamsa_spec.dart` (mean/true Lahiri, Lahiri-ICRC, True-Citra, KP, Raman, Surya-Siddhanta), antipodal-safe `root_finder.dart`, and WGS-84 topocentric `horizon_solver.dart` (dynamic semidiameter, named `h0` conventions, `noneOnCivilDay`, polar-latitude states) — `NOT_STARTED` *(deps: `S0-04`)*
- [ ] `S0-06` **[P0 · Gates G1–G3,G6]** Execute Spike 0 golden tests (`G1 ≤ 0.05″`, `G2 ≤ 2 s`, `G3 ≤ 2 s`, `G6` dual-isolate determinism) and document resolution of `0.15″` JPL-mode offset — `NOT_STARTED` *(deps: `S0-05`)*
- [ ] `S0-07` **[P1 · Gate G4]** Benchmark AOT host position latency (`≤ 50 µs`) & mid-range Android cold day solve (`≤ 100 ms`) — `NOT_STARTED` *(deps: `S0-06`)*
- [ ] `S0-08` **[P0 · Gates G5,G7]** Build CI scripts: `readelf -l` 16 KB ELF alignment check on release APK (verifying transitive `sqlite3` `.so`), `de440s.bsp` SHA-256 check, and automated SPDX dependency license audit script — `NOT_STARTED` *(deps: `S0-01`, `S0-03`)*

**Phase 1b Exit Gate:** All 7 gates **`G1–G7` PASS**. If `G1–G3` fail after debugging, formally activate Fallback `F1` or `F2` (see §6).

---

### Phase 2: Core Panchangam Engine, Telugu Lunar Calendar & Worker Isolate — `NOT_STARTED (0%)`
**Goal:** Complete pure-Dart Panchangam & Telugu lunar math running inside `CalculationIsolate`, validated via unit tests and a Debug Inspector screen.

- [ ] `P2-01` **[P0]** Define immutable pure-Dart Domain Entities (`lib/domain/entities/`: `DailyPanchangam`, `AngaSpan`, `TeluguCalendarInfo`, `EnglishCalendarInfo`, `AstronomyDetails`, `GeoLocation`, `CalculationConfig`, `ConventionRegistry`, `BorderlineFlags`) and Repository interfaces — `NOT_STARTED` *(deps: Spike 0)*
- [ ] `P2-02` **[P0]** Implement `ConventionRegistry` (`AyanamsaSpec`, `SunriseConvention`, `DayLabelPolicy`, `MonthNaming`, `SamvatsaraScheme`, `AyanaScheme`, `RuthuvuScheme`, `FestivalTradition`, `MuhurthamPack`, `FestivalRulePack`) — `NOT_STARTED` *(deps: `P2-01`)*
- [ ] `P2-03` **[P0]** Implement `PanchangamCalculator` & `GregorianMetrics` (30 Tithis, 27 Nakshatras + 4 Padas, 27 Yogas, 60 half-tithi/11 Karanas, Vaaram, Rise/Set, Moon phase/illumination, Sun/Moon Rashis, Sankramana, Current/Next Pournami & Amavasya, boundary clamping, Savana span flags + `crossesCivilMidnight`) — `NOT_STARTED` *(deps: `P2-02`)*
- [ ] `P2-04` **[P0]** Implement `AmantaMonthResolver` (corrected `((R_start + 1) mod 12) + 1`, Adhika & dual-month Kshaya Masam, `borderline` Sankramana-vs-new-moon flag), `SamvatsaraCalculator` (Nija Chaitra Ugadi boundary + Adhika Chaitra policy), `AyanaRuthuvuResolver`, and `DayLabelPolicy` — `NOT_STARTED` *(deps: `P2-03`)*
- [ ] `P2-05` **[P0]** Implement `CalculationIsolate` background worker (single-day, yearly event-table generation, batch monthly compute, request cancellation) — `NOT_STARTED` *(deps: `P2-04`)*
- [ ] `P2-06` **[P1]** Build minimal **Phase 2 Debug Inspector Screen** (date/city/convention selector inspecting raw astronomical values, spans, `borderline` flags, ΔT uncertainty) — `NOT_STARTED` *(deps: `P2-05`)*
- [ ] `P2-07` **[P0]** Write Phase 2 unit test suite (365-day contiguous Anga tiling, Ayanamsa invariance, antipodal root tests, `360°` float clamps, Ugadi 2026 Kshaya Pratipada, Adhika Jyeshtha 2026, Kshaya Masam 1982–83, Samvatsara rollovers, DST/leap/polar edges) — `NOT_STARTED` *(deps: `P2-05`)*

**Phase 2 Exit Gate:** `flutter analyze` = 0 issues + `flutter test` = 100% green on all Phase 2 tests.

---

### Phase 3: Drift SQLite (20 Tables), Two-Level Cache, Muhurthams, Festival *Nirnaya* & Holidays — `NOT_STARTED (0%)`
**Goal:** Implement full persistence, two-level caching (before UI), verified Muhurtham packs, Festival *Nirnaya* engine, and primary-PDF Indian/Telangana/Andhra Pradesh holidays.

- [ ] `P3-01` **[P0]** Implement all **20 Drift SQLite tables**, DAOs, WAL/FK pragmas, indexes (`national_holidays` UNIQUE w/ `name_en`, `astro_event_cache` w/ `'NONE'` sentinel, `calculation_profiles.location_id ON DELETE SET NULL`, `dataset_versions`), and `BundledAssetSeeder` — `NOT_STARTED` *(deps: `P2-01`)*
- [ ] `P3-02` **[P0]** Wire `PanchangamCacheDataSource` (`astro_event_cache` + `day_cache` with canonical `profile_key` & LRU pruning) and concrete Domain Repositories (`PanchangamRepository`, `LocationRepository`, `HolidayRepository`, `PreferencesRepository`, `MasterDataRepository`) — `NOT_STARTED` *(deps: `P2-05`, `P3-01`)*
- [ ] `P3-03` **[P1]** Author original/verified bilingual Telugu & English master display datasets (`master_panchangam_te_en.json`, `cities_seed.json` with 150+ Telangana, AP, India & diaspora cities, Hyderabad default) — `NOT_STARTED` *(deps: `P3-01`)*
- [ ] `P3-04` **[P0]** Implement `MuhurthamCalculator` (`lib/calculation/muhurtham/`): standard Rahu/Yama/Gulika octants + primary-source-cited packs for Durmuhurtham, Abhijit, Brahma (using `SS(D−1)`), Varjyam (incl. Moola dual), Amrita Kalam, Pradosha, Nishita — `NOT_STARTED` *(deps: `P2-03`, `DEC-02`)*
- [ ] `P3-05` **[P0]** Implement `FestivalNirnayaEngine` (`ARUNODAYA` pack, `UDAYA`, `PURVAHNA`, `MADHYAHNA`, `APARAHNA`, `SAYAHNA`, `PRADOSHA` pack, `NISHITA`, `CHANDRODAYA`, `FestivalTradition` Smarta/Vaishnava, Durga Ashtami *Saptami-vedha*/*Sandhi Puja*, Subrahmanya Shashti, *Adhika Masam* policies, `borderline` flag) — `NOT_STARTED` *(deps: `P2-04`, `DEC-01`)*
- [ ] `P3-06` **[P0]** Implement `SpecialFestivalSolvers` (Makara Sankranti/Bhogi/Kanuma rule pack, Varalakshmi Vratam, Bonalu, 9-day Bathukamma w/ Kshaya handling, Vaikuntha Ekadashi 0/1/2 per year, Atla Taddi, Nagula Chavithi, dual Hanuman Jayanti) + 40+ original bilingual festival definitions — `NOT_STARTED` *(deps: `P3-05`)*
- [ ] `P3-07` **[P0]** Transcribe & bundle primary-verified holiday datasets (`india_central_verified.json`, `telangana_verified.json`, `andhra_pradesh_verified.json`) from official DoPT / TG GAD / AP GAD PDFs with `source_url`, `source_retrieved_utc_ms`, page refs, and `verification_status = 'VERIFIED_PRIMARY'` — `NOT_STARTED` *(deps: `P3-01`, `DEC-05`)*
- [ ] `P3-08` **[P0]** Write Phase 3 unit & DB integration tests (same-day `national_holidays`, `astro_event_cache` deduplication, custom location delete FK safety, Muhurtham packs, 2023–2028 multi-year & multi-city Festival *Nirnaya* tests incl. Smarta vs. Vaishnava & Visakhapatnam vs. Bengaluru boundary flips) — `NOT_STARTED` *(deps: `P3-02`..`P3-07`)*

**Phase 3 Exit Gate:** `flutter analyze` = 0 issues + `flutter test` = 100% green + zero `UNVERIFIED` release holiday rows.

---

### Phase 4: Flutter Material 3 UI/UX, Bilingual Localization & State Management — `NOT_STARTED (0%)`
**Goal:** Deliver a responsive, accessible, bilingual Telugu/English Material 3 app powered by the async cached Phase 2–3 engine.

- [ ] `P4-01` **[P1]** Bundle `Noto Sans Telugu` & `Noto Serif Telugu` (SIL OFL 1.1) with `height: 1.45` metrics; configure Material 3 Light/Dark themes & Tri-Mode Localization (`Telugu` / `English` / `Both`) — `NOT_STARTED` *(deps: `P3-08`)*
- [ ] `P4-02` **[P1]** Implement Riverpod 3.x state layer (`SelectedDateNotifier`, `ActiveLocationNotifier`, `UserPreferencesNotifier`, `DailyPanchangamProvider`, `MonthSummaryProvider`, `FestivalExplorerProvider`, `HolidayProvider`) with swipe debouncing — `NOT_STARTED` *(deps: `P3-02`, `P4-01`)*
- [ ] `P4-03` **[P1]** Build **Home / Daily Panchangam Screen** (sticky date/city bar, swipe navigation, Hero Telugu banner, 8 expandable cards incl. visual Moon phase widget, color-coded Muhurtham timeline, Festivals, India/TG/AP Holidays, `borderline` & ΔT uncertainty badges) — `NOT_STARTED` *(deps: `P4-02`)*
- [ ] `P4-04` **[P1]** Build **Monthly & Yearly Calendar Views** (Tithi abbreviations, festival/national/TG/AP holiday/Sankramana markers, Go-to-Date sheet) — `NOT_STARTED` *(deps: `P4-02`)*
- [ ] `P4-05` **[P1]** Build **Festivals & Holidays Explorer** (Upcoming, Month-wise, Government Holidays filterable by National / Central / Telangana / Andhra Pradesh — General, Optional, Bank; instant Telugu/English search; Year switcher) — `NOT_STARTED` *(deps: `P4-02`)*
- [ ] `P4-06` **[P1]** Build **Location Manager & Settings Screen** (offline city search, GPS lookup via `geolocator` + `flutter_timezone`, manual coordinate form w/ polar notice, favorites, state holiday region `TG/AP/BOTH`, Ayanamsa/Sunrise/DayLabelPolicy/Smarta-Vaishnava conventions, Licenses screen w/ NAIF SHA-256 & OFL text, Debug Inspector link) — `NOT_STARTED` *(deps: `P4-02`)*
- [ ] `P4-07` **[P1]** Write Flutter widget & UI flow tests (Telugu rendering, date swipe refresh, tri-mode language switch, month tap navigation, holiday/festival search & state filtering) — `NOT_STARTED` *(deps: `P4-03`..`P4-06`)*

**Phase 4 Exit Gate:** `flutter analyze` = 0 issues + `flutter test` = 100% green.

---

### Phase 5: Prefetching, Offline Hardening & Signed Dataset Sync — `NOT_STARTED (0%)`
**Goal:** Verify performance targets on target hardware, harden offline airplane-mode operation, and add secure optional holiday dataset updates.

- [ ] `P5-01` **[P1]** Add adjacent-day/month prefetching and in-flight cancellation in `CalculationIsolate` — `NOT_STARTED` *(deps: `P4-07`)*
- [ ] `P5-02` **[P1]** Profile cold/warm latency and SQLite storage footprint on mid-range Android hardware (`≤ 100 ms` cold day, `≤ 5 ms` cached day, `≤ 300 ms` month grid, `≤ 3 s` yearly index); tune LRU row caps — `NOT_STARTED` *(deps: `P5-01`)*
- [ ] `P5-03` **[P1]** Implement `OptionalDatasetUpdater` over `dart:io HttpClient` with JSON schema check + **Ed25519 signature verification (pinned public key)** + SHA-256 digest + atomic SQLite transaction & offline fallback — `NOT_STARTED` *(deps: `P3-01`, `P4-06`)*
- [ ] `P5-04` **[P1]** Implement optional local notifications (daily Panchangam / upcoming festival reminders) — `NOT_STARTED` *(deps: `P4-06`)*
- [ ] `P5-05` **[P0]** Write offline airplane-mode integration tests (cold start, streaming DE440s extraction RAM test, historical/future dates `1947/1982/2000/2026/2050` + `OutOfRange`, city switching, zero network calls) — `NOT_STARTED` *(deps: `P5-01`..`P5-03`)*

---

### Phase 6: Multi-City Reference Validation, QA & Production Release — `NOT_STARTED (0%)`
**Goal:** Scientifically validate against published Telugu Panchangams, pass all Play Store / legal / accessibility release gates, and produce production release artifacts.

- [ ] `P6-01` **[P0]** Execute multi-city (`Hyderabad, Vijayawada, Visakhapatnam, Chennai, Bengaluru` + diaspora) 30+ date & multi-year festival benchmark against target published Panchangams (`DEC-01`); generate **`VALIDATION_REPORT.md`** classifying every mismatch (*bug / convention / borderline / source error*) — `NOT_STARTED` *(deps: `P5-05`)*
- [ ] `P6-02` **[P1]** Responsive & accessibility QA across `360×800`, `412×915`, `800×1280` viewports and `1.3×` font scale in Light & Dark modes (zero `RenderFlex` overflows or clipped Telugu *vattulu*) — `NOT_STARTED` *(deps: `P5-05`)*
- [ ] `P6-03` **[P0]** Pass all automated Release Gates: `readelf -l` 16 KB ELF alignment on release APK/AAB, full `pubspec.lock` SPDX license audit, zero `UNVERIFIED` holiday rows, golden-fixture reproducibility, NAIF kernel SHA-256 & Licenses screen audit — `NOT_STARTED` *(deps: `P6-01`, `P6-02`)*
- [ ] `P6-04` **[P1]** Formal legal/counsel review of commercial licensing (`DEC-06`) & original Telugu content check — `NOT_STARTED` *(deps: `P6-03`)*
- [ ] `P6-05` **[P1]** Author `BUILD_AND_RELEASE.md` & finalize production `README.md` — `NOT_STARTED` *(deps: `P6-03`)*
- [ ] `P6-06` **[P0]** Execute final `flutter analyze`, full `flutter test`, and signed `flutter build apk --release` / `flutter build appbundle --release` — `NOT_STARTED` *(deps: `P6-04`, `P6-05`)*

---

## 6. Spike 0 Qualification Gate Scorecard (`G1–G7`)

| Gate | Target Criterion | Method | Status | Measured Result |
| :---: | :--- | :--- | :---: | :--- |
| **G1 Accuracy** | Apparent ecliptic-of-date Sun & Moon `λ`: **max ≤ 0.05″** vs. Skyfield/DE440s (2,000 random instants, 1900–2100) | Golden CSV test | `NOT_RUN` | — |
| **G2 Events** | 200 New/Full Moons + 24 Sankramanas (per `AyanamsaSpec`) within **≤ 2 s** of Skyfield | Golden CSV test | `NOT_RUN` | — |
| **G3 Horizon** | Sun & Moon rise/set (5 cities × 40 dates, incl. skipped lunar days) within **≤ 2 s** of Skyfield for identical `h0` | Golden CSV test | `NOT_RUN` | — |
| **G4 Speed** | `≤ 50 µs`/position (AOT host) & `≤ 100 ms` cold day solve on mid-range Android reference device | Benchmark | `NOT_RUN` | — |
| **G5 Packaging** | `de440s.bsp` SHA-256 verified; streaming extraction (no 32 MB RAM spike); `readelf -l` shows **100% 16 KB ELF alignment** on release APK | CI script | `NOT_RUN` | — |
| **G6 Isolation** | Two concurrent Dart isolates compute identical outputs with zero shared mutable state | Concurrency test | `NOT_RUN` | — |
| **G7 Licence** | NAIF acknowledgement + kernel SHA-256 + `OFL-1.1` in Licenses screen; dependency SPDX audit script green | CI script | `NOT_RUN` | — |

**Fallback Decision Tree (only if `G1–G3` fail after debugging):**
- **Fallback F1:** `jpl_moshier_ephemeris_dart` in **JPL mode only** — requires full C source audit, verified Moshier/CALCEPH license clearance (or stripping Moshier paths), bypassing `jme_rise_trans`, strict single-isolate serialization, and rebuilding `.so` binaries with `NDK r28+` / `-Wl,-z,max-page-size=16384`.
- **Fallback F2:** **Swiss Ephemeris** under a **purchased Astrodienst Professional License** (verify current fee directly with Astrodienst AG) + 16 KB `.so` build.

---

## 7. Dependency & License Watchlist

*All versions remain `UNVERIFIED_IN_LOCKFILE` until `flutter pub get` runs in `S0-01`.*

| Package / Asset | Planned Version | License | Commercial OK | Watch Item / Action |
| :--- | :--- | :--- | :---: | :--- |
| NASA JPL `de440s.bsp` | Unmodified (32.7 MB) | NASA/JPL NAIF Rules | Yes | Confirm `DEC-04` packaging; pin SHA-256; verify streaming extraction (`G5`) |
| `drift` / `drift_flutter` | `^2.36.0` / `^0.3.1` | `MIT` | Yes | Confirm exact `drift` version on `pub get`; inspect transitive SQLite native binary |
| `sqlite3` (transitive) | 3.x (preferred) | `MIT` | Yes | Confirm `drift_flutter` avoids legacy deprecated `sqlite3_flutter_libs` and passes `readelf` 16 KB check (`G5`) |
| `flutter_riverpod` | `^3.5.0` | `MIT` | Yes | Verify SDK compatibility on `pub get` |
| `timezone` | `^0.11.2` | `BSD-2-Clause` | Yes | Use `latest_all` for pre-1970 Indian historical offsets (`Asia/Kolkata`) |
| `flutter_timezone` | `^5.1.1` | `Apache-2.0` | Yes | Verify Android API 35/36 & iOS plugin builds |
| `geolocator` | `^14.2.0` | `MIT` | Yes | Verify Play Store location-permission declarations (optional user-triggered only) |
| `intl` / `flutter_localizations` | `^0.20.3` / SDK | `BSD-3-Clause` | Yes | Confirm exact version matching Flutter 3.44.6 SDK |
| `crypto` | `^3.0.6` | `BSD-3-Clause` | Yes | Used for `de440s.bsp` & dataset SHA-256 verification only (not cache keys) |
| `cryptography` (Phase 5) | latest compatible | `Apache-2.0` | Yes | Ed25519 signature verification for `OptionalDatasetUpdater` |
| `path_provider` | latest compatible | `BSD-3-Clause` | Yes | Used for SQLite DB & extracted `de440s.bsp` storage path |
| `Noto Sans` & `Noto Serif Telugu` | Google Fonts TTF | `SIL OFL-1.1` | Yes | Bundle `OFL.txt` in assets & Licenses screen |
| Skyfield / `jplephem` / `numpy` | Pin in `tools/requirements.txt` | `MIT` / `BSD-3-Clause` | Dev-only | Never shipped; golden CSVs committed in `test/fixtures/` |

---

## 8. Release Gates & Compliance Checklist

- [ ] **RG-01 (Google Play 16 KB Alignment — Deadline Feb 1, 2027):** Every `.so` inside release `.apk`/`.aab` passes `readelf -l` (`LOAD` alignment `>= 0x4000`).
- [ ] **RG-02 (Zero Copyleft Leakage):** Automated license audit confirms zero `GPL` / `AGPL` / `LGPL` packages in `pubspec.lock` and native libs.
- [ ] **RG-03 (Primary Holiday Provenance):** Automated check confirms `0` rows with `verification_status != 'VERIFIED_PRIMARY'` across India, Telangana, and Andhra Pradesh holiday bundles.
- [ ] **RG-04 (Astronomical Validation):** `VALIDATION_REPORT.md` passes multi-city 30+ date & multi-year festival checks with zero unexplained engine bugs.
- [ ] **RG-05 (Offline Zero-Network Proof):** Airplane-mode integration tests pass end-to-end (cold start, historical/future dates, city switch, Month/Year/Festival views).
- [ ] **RG-06 (Attribution & Legal Sign-Off):** NAIF acknowledgement, `de440s.bsp` SHA-256, `OFL-1.1` font license, and open-source notices visible in Settings → Licenses; counsel review complete (`DEC-06`).

---

## 9. Tracker Maintenance Conventions

1. **Single Source of Truth:** Update task checkboxes (`[x]`), phase progress percentages, `DEC-*` statuses, and `F-*` bug statuses in this file as part of every PR/commit.
2. **Bug Triage Rules:**
   - **P0 (Blocker):** Must be fixed before moving to the next phase or release; never silently worked around.
   - **P1 (High):** Must be fixed within the current phase before phase exit gate.
   - **P2 (Medium):** Scheduled in target phase; cannot slip past Phase 5/6 hardening.
   - **P3 (Low / Info):** Tracked backlog; fix opportunistically or defer to post-v1.0.
3. **Never Silently Tune Formulas:** Any discrepancy discovered during Phase 6 validation must be filed as a new Bug ID (`B-01`, `B-02`, …) in Section 4, classified as *engine bug / convention / borderline / source error*, and resolved transparently.
