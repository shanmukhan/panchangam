# Architecture and Code Review – Telugu Panchangam

**Review Date:** 2026-12-25  
**Repository:** `/Volumes/data/Development/Projects/panchangam`  
**Reviewed Branch / HEAD:** `main` @ `954c9d2652797ec4898279763a1ca715208835c8`  
**Mode:** Strict Read-Only Static Inspection (zero project files modified; zero build/test commands executed)

---

## 1. Executive Summary

### Overall Architecture Assessment
This repository currently contains **Phase 1 architecture and design documentation only** — there is **no Flutter/Dart application code, no `pubspec.yaml`, no SQLite/Drift schema code, no calculation engine, and no automated tests** anywhere in the workspace.

The repository captures a revealing two-stage design history:
1. **Committed State (`954c9d2`, "Revision 1"):** A comprehensive, well-structured Clean Architecture blueprint (Presentation → Riverpod → Domain → Data/Drift → Background Isolate Calculation Engine), **but built on a flawed astronomical engine selection** (`jpl_moshier_ephemeris_dart` v2.1.0 default Moshier mode), **fabricated empirical benchmarks and accuracy assertions**, **unverified secondary government holiday citations**, and an **unflagged Google Play 16 KB ELF alignment blocker** (effective February 1, 2027).
2. **Uncommitted Working Tree ("Revision 2", Claude's partial review):** A **substantively valuable architectural course correction** backed by empirical Python/Skyfield/JPL DE440s measurements (`tools/oracle_spike/`). It rightly retracts Revision 1's false claims, rejects `jpl_moshier_ephemeris_dart` as the default runtime engine, introduces a **Convention Registry**, **two-level event + day caching**, **`DayLabelPolicy`**, **`borderline` uncertainty flags**, **primary-source provenance gating for holidays and Muhurtham tables**, and **Spike 0 hard pass/fail qualification gates (`G1–G7`)** before Phase 2.

However, **Claude stopped with the Revision 2 document migration incomplete**, leaving behind:
- Direct internal contradictions across `DATABASE_DESIGN.md`, `TECHNICAL_DESIGN.md`, and `IMPLEMENTATION_PLAN.md` (old Revision 1 ER diagrams, stale `NOT NULL` constraints, uncleaned "verified" holiday citations, mismatched cache keys, and a placeholder `crypto: ^3.0.x (verify)`).
- A **newly introduced off-by-one mathematical bug** in the Amanta lunar month formula (`docs/CALCULATION_ENGINE_EVALUATION.md:89`).
- **Missing astrometric components** in the newly proposed pure-Dart `DE440sSpkEngine` / `HorizonSolver` pipeline (ICRS frame bias, TDB−TT, GAST/ERA, true obliquity/equatorial output, WGS-84 topocentric Moon parallax, and dynamic semidiameter) required to pass Spike 0 gates `G1` and `G3`.
- Unresolved product and Telugu calendrical gaps from Revision 1, notably **complete omission of Andhra Pradesh regional holidays**, missing **Smarta vs. Vaishnava** configuration fields, unspecified **Kshaya Masam** / **Adhika Chaitra Ugadi** resolution, a **SQLite `UNIQUE` constraint collision bug** on `national_holidays`, and a **Phase 4/Phase 5 sequencing flaw** (building UI before isolate/caching).

### Current Implementation Maturity
- **Application Code Maturity:** **0% (Pre-Scaffolding / Phase 1 Documentation Only).**
- **Architecture Specification Maturity:** **~65% (Strong conceptual direction in Revision 2, but internally inconsistent and not yet reconciled for engineering handoff).**
- **Astronomical / Calendrical Validation Maturity:** **Dev-only diagnostic spike only** (`tools/oracle_spike/` validates flaws in `libjme`, not any owned Dart engine).

### Most Important Risks
1. **No verified calculation kernel exists yet, and the new pure-Dart DE440s astrometry design is incomplete:** Writing observatory-grade reductions + topocentric Moonrise/Moonset in pure Dart to `≤ 0.05″` (`G1`) and `≤ 2 s` (`G3`) without specifying frame bias, GAST/ERA, WGS-84 topocentric parallax, and streaming extraction of the 32.7 MB `de440s.bsp` kernel carries high execution risk if Spike 0 is not scoped accurately.
2. **Uncommitted documentation is half-migrated and contains a new math regression:** Implementing Phase 2/3 from the current working tree would immediately encode an off-by-one Amanta month bug (`CALCULATION_ENGINE_EVALUATION.md:89`), contradictory database schemas (`DATABASE_DESIGN.md`), and unverified holiday citations left over in `TECHNICAL_DESIGN.md`.
3. **Product & Telugu domain gaps remain unresolved:** Andhra Pradesh regional holidays are absent across all documents; 7 of 10 Muhurtham tables have no verified primary source; Smarta vs. Vaishnava festival conventions, Kshaya Masam handling, and historical date-range limits (`1849–2150` under DE440s vs. broader historical lookup) remain undecided.

### Should Development Proceed?
- **UI or full Phase 2–4 feature development:** **NO — STOP.**
- **Reconciling Revision 2 docs + resolving open product decisions + executing Spike 0 (engine qualification):** **YES — PROCEED ONLY AFTER** fixing the Revision 2 document contradictions/math bug and running Spike 0 gates `G1–G7` as an isolated technical proof.

---

## 2. Git Repository State

Inspected using read-only Git commands (`git status --porcelain=v1 -uall`, `git branch -vv`, `git log`, `git diff`, `git ls-files`).

| Attribute | Value |
| :--- | :--- |
| **Current Branch** | `main` (tracking `origin/main`) |
| **HEAD Commit** | `954c9d2652797ec4898279763a1ca715208835c8` (`chore: initialize repo with Phase 1 architecture docs`, dated `2026-12-25 07:08:41 +0530`) |
| **Commit History Depth** | 1 commit total (initial commit; no tags, no stashes, no additional branches) |
| **Staged Changes** | **None** (`git diff --cached --stat` is empty) |
| **Unstaged Modifications** | **5 files** (`+243 / -237` lines) |
| **Untracked Files** | **10 files** (`docs/DESIGN_REVIEW.md` + 9 files under `tools/oracle_spike/`; `.DS_Store` is gitignored) |

### Inventory Breakdown

1. **Committed Files (`954c9d2` — 6 files, 1,131 insertions):**
   - `.gitignore` (56 lines)
   - `README.md` (14 lines)
   - `docs/CALCULATION_ENGINE_EVALUATION.md` (203 lines)
   - `docs/DATABASE_DESIGN.md` (419 lines)
   - `docs/IMPLEMENTATION_PLAN.md` (145 lines)
   - `docs/TECHNICAL_DESIGN.md` (294 lines)
2. **Staged Changes:** None.
3. **Unstaged Modifications (5 files):**
   - `README.md` (`+6 / -1`)
   - `docs/CALCULATION_ENGINE_EVALUATION.md` (`+112 / -172`)
   - `docs/DATABASE_DESIGN.md` (`+31 / -18`)
   - `docs/IMPLEMENTATION_PLAN.md` (`+26 / -21`)
   - `docs/TECHNICAL_DESIGN.md` (`+68 / -25`)
4. **Untracked Files (10 files):**
   - `docs/DESIGN_REVIEW.md` (126 lines)
   - `tools/oracle_spike/README.md` (26 lines)
   - `tools/oracle_spike/01_position_accuracy.py` (83 lines)
   - `tools/oracle_spike/02_conventions_and_events.py` (101 lines)
   - `tools/oracle_spike/03_jpl_mode.py` (22 lines)
   - `tools/oracle_spike/04_mean_vs_true_ayanamsa.py` (25 lines)
   - `tools/oracle_spike/results_01_position_accuracy.txt` (19 lines)
   - `tools/oracle_spike/results_02_conventions_and_events.txt` (46 lines)
   - `tools/oracle_spike/results_03_jpl_mode.txt` (7 lines)
   - `tools/oracle_spike/results_04_mean_vs_true_ayanamsa.txt` (4 lines)

---

## 3. Committed Changes Review (`954c9d2` Evaluated Independently)

All 6 files in commit `954c9d2` were reviewed strictly against the committed snapshot (`git show 954c9d2:<path>`) before reading any uncommitted modifications.

### 3.1 `docs/CALCULATION_ENGINE_EVALUATION.md` (Committed: 203 lines)
- **Purpose:** Evaluates 8 candidate ephemeris/calendar libraries, audits Swiss Ephemeris AGPL-3.0 licensing, selects `jpl_moshier_ephemeris_dart` v2.1.0 (FFI) + `astronomia` v1.1.1 (fallback), and specifies mathematical formulas for Pancha Angas, horizon events, Telugu Amanta calendar, and Muhurthams.
- **Review Outcome:** **Unacceptable as a build specification.** Contains major accuracy, API, licensing-provenance, concurrency, and domain-boundary flaws despite strong conceptual framing of Pancha Angas and Swiss Ephemeris AGPL risks.
- **Problems Identified:**
  1. **Invalid primary engine selection & unverified accuracy claims (L13–19, L40, L53, L94–102):** Claims `< 0.1″` Sun / `< 1–3″` Moon accuracy and `< 1–4 s` Tithi error for Moshier DE404 in `libjme`, and claims a `0 minutes` verified live match against Drik Panchang on Ugadi 2026 (`06:52 AM IST`). Also omits Google Play's 16 KB native `.so` page-size requirement.
  2. **Elevation horizon-dip hazard (L119):** Passes station `elevation_m` (e.g., `542.0 m` for Hyderabad on the Deccan Plateau) directly to `jme_rise_trans`, which under standard horizon-dip physics depresses the horizon by $\sim 41'$ ($\sim 2.7\text{–}3\text{ min}$ earlier sunrise) — wrong for plateau cities.
  3. **Conflated sunrise conventions (L121–123):** Claims `discCenterRefracted` matches both Drik Panchang and Rashtriya Panchang; IMD's Rashtriya Panchang actually uses **upper limb** (`31′` refraction + `16′` semidiameter = `-47′`).
  4. **Process-global C state / topocentric hazard (L108, L129):** References stateful `jme_set_sidereal_mode_checked` and `jme_set_topo_checked` without warning that Dart isolates share OS process memory (unsafe for multi-isolate pools) and without explicitly prohibiting topocentric longitudes for Pancha Angas.
  5. **Mean vs. True Ayanamsa & nutation unspecified (L127–132):** Never specifies whether sidereal longitude subtracts mean or true (nutated) Ayanamsa ($\pm 17.2''$ nutation = up to $\pm 7\text{ min}$ Sankramana shift).
  6. **Circular root-finder antipodal discontinuity (L136–137):** Uses wrapped residual $f(t) = \text{wrap}_{[-180^\circ, 180^\circ)}(\theta - \theta_{\text{target}})$ without guarding against the $360^\circ$ jump discontinuity at $\pm 180^\circ$, causing false bracket detection.
  7. **Civil-day vs. Savana-day flag conflation (L145):** Defines `continuesFromPreviousDay` relative to Sunrise (`t_start < SR(D)`) but `spansIntoNextDay` relative to Sunrise **or** civil midnight — mislabeling pre-sunrise intra-day transitions.
  8. **Contradictory composite Telugu date on Kshaya Pratipada (L171):** Assigning the new month (`Chaitram`) to civil day $D$ when `t_NM > SR(D)` and Pratipada ends `< SR(D+1)` while keeping `udayaTithi = Amavasya` creates the impossible display state **"Chaitra Bahula Amavasya"** on Ugadi day.
  9. **Kshaya Masam & Adhika Chaitra underspecified (L170, L173–175):** Does not specify which month index a dual (*Yugma*) Kshaya lunation receives, nor how Samvatsara/Ugadi behaves in an Adhika Chaitra year.
  10. **Missing $\text{SS}(D-1)$ input for Brahma Muhurtham (L181 vs. L184):** L184 requires $\text{Ratrimana}_{D-1}$ (which needs previous day's Sunset $\text{SS}(D-1)$), omitted from L181's input list.
  11. **32-bit fallback parity gap (L22):** Falling back to `astronomia` (60-term ELP2000-82) on `armeabi-v7a` lacks feature parity (Ayanamsas, Hindu sunrise, root functions) and degrades timing accuracy.
- **Severity:** **CRITICAL**

### 3.2 `docs/TECHNICAL_DESIGN.md` (Committed: 294 lines)
- **Purpose:** Defines 5-layer Clean Architecture, directory structure, Festival *Nirnaya* rule DSL, special Telugu festival solvers, location/timezone subsystem, two-tier caching & isolate performance targets, Material 3 UI/UX, and offline dataset update lifecycle.
- **Review Outcome:** **Structurally sound layering, but contains serious domain errors, fabricated benchmarks, and requirement/spec mismatches.**
- **Problems Identified:**
  1. **Factually wrong Makara Sankramana 2026 explanation (L212):** Claims Makara Sankramana occurs on the "night of Jan 14, 2026" to justify Jan 15 observance; astronomically under Lahiri Drik Ganita it occurs in the **afternoon** of Jan 14 (~15:03–15:13 IST, ~3 hours before sunset).
  2. **Invented performance metrics (L239–243):** Quotes `3–6 ms` cold/day, `45–75 ms`/month, `180–280 ms`/year without any benchmark.
  3. **Incomplete `CacheKey` hash (L246):** Omits `ayana_convention`, `ruthuvu_convention`, `elevation_m`, and `festival_tradition`, directly conflicting with `DATABASE_DESIGN.md` L398–406 (would serve stale cached results when user changes Ayana/Ruthuvu settings).
  4. **Multi-isolate pool conflict with stateful C library (L56):** Names `CalculationIsolatePool (Serialized Worker)` while `libjme` mutates process-global C state.
  5. **Missing Andhra Pradesh regional holidays (L107–108, L267, L275, L282, L293):** Only plans Indian Central and Telangana holidays, omitting Andhra Pradesh required by the product spec.
  6. **Festival *Nirnaya* inaccuracies (L196–218):** Hardcodes `ARUNODAYA` as fixed `96 min` (mixing fixed vs. proportional `Ratrimana` conventions); conflates `Pratah` (1/5) with `Purvahna` (1/3) on L198; oversimplifies Durga Ashtami (*Saptami-vedha* prohibition + *Sandhi Puja*) and Subrahmanya Shashti under plain `MADHYAHNA` (L199); omits `Smarta`/`Vaishnava` representation despite promising it on L17; adds unsourced Nakshatra requirement (`Purvabhadra/Uttarabhadra`) to Telugu Hanuman Jayanti (L216).
  7. **Dataset updater security mismatch (L52 vs. L294):** Diagram promises `"HTTPS JSON Signature/Schema Validator"`, while prose only checks a plain SHA-256 digest (vulnerable to server/CDN tampering without asymmetric signature verification).
  8. **Unverified government holiday citations (L107–108, L293):** Presents DoPT `F.No.12/2/2023-JCA` and Telangana `G.O.Rt.No.1715`/`1716` as verified primary data without primary PDF verification.
- **Severity:** **HIGH**

### 3.3 `docs/DATABASE_DESIGN.md` (Committed: 419 lines)
- **Purpose:** Specifies 18 Drift/SQLite tables, ER diagram, constraints, indexes, UTC-millisecond timestamp precision, WAL mode, and caching/seeding lifecycle.
- **Review Outcome:** **Good normalization and UTC-ms design, but contains a critical UNIQUE constraint collision bug, missing config columns, and incomplete schema definitions.**
- **Problems Identified:**
  1. **`national_holidays` UNIQUE constraint bug (L381):** `UNIQUE (holiday_date, category, region_scope)` omits `name_en` (unlike `state_holidays` on L382). Multiple Central Restricted/Gazetted holidays frequently share the same date (e.g., Jan 14 Sankranti/Pongal/Bihu; Mar 19 Ugadi/Gudi Padwa; Apr 14 Vaisakhi/Vishu/Tamil New Year), causing inserts to fail or overwrite.
  2. **Missing configuration columns in `USER_PREFERENCES` & `CALCULATION_PROFILES` (L196–228):** No `festival_tradition` (`SMARTA`/`VAISHNAVA`), no `selected_state_code` (`TG`/`AP`), no `day_label_policy`, and `SOLAR_TROPICAL` (L205) conflates Nirayana solar and Sayana tropical seasons.
  3. **Missing `ON DELETE` FK behavior (L222):** `CALCULATION_PROFILES.location_id` references `LOCATIONS` with `PRAGMA foreign_keys = ON` (L19), so deleting a saved custom location will fail with a FK error.
  4. **Missing `dataset_versions` table definition (L22, L417):** Referenced in prose but absent from both the ER diagram and Section 3.
  5. **Kshaya Masam & Kshaya Pratipada schema gaps (L234–241):** Single `telugu_month_index` cannot represent a dual (*Yugma*) Kshaya lunation; `sankramana_rashi_index` nullability is undocumented; `udaya_nakshatra_index` appears in ER diagram (L238) but is omitted from L408 prose.
  6. **Minor issues:** Dangling `"Section 11"` references (L11, L397); uneven Telugu weekday abbreviation `'మంగళ'` vs. single-syllable `'సో', 'బు', 'గు', 'శు', 'శ', 'ఆ'` (L337); unverified holiday notification numbers (L375–379); unverified Varjyam/Amrita/Durmuhurtham tables marked `NOT NULL` (L309–311, L341).
- **Severity:** **HIGH**

### 3.4 `docs/IMPLEMENTATION_PLAN.md` (Committed: 145 lines)
- **Purpose:** Dependency/license manifest, 6-phase delivery roadmap, and open defaults for Phase 1 sign-off.
- **Review Outcome:** **Clear phase breakdown, but contains an architectural phase-ordering flaw and inherits Revision 1's engine/holiday/license gaps.**
- **Problems Identified:**
  1. **Phase 4/5 sequencing flaw (L86–115):** Builds all consumer UI (including 31-day Month and 365-day Year grids) in Phase 4 before moving calculations to `CalculationIsolate` and wiring SQLite caching in Phase 5.
  2. **Dependency/license flaws (L15–29):** Approves `jpl_moshier_ephemeris_dart` without 16 KB alignment or upstream Moshier verification; includes deprecated `sqlite3_flutter_libs` (L22); includes unnecessary `http` and direct `path` dependencies.
  3. **Scope omissions (L79, L143):** Omits Andhra Pradesh holiday datasets; defaults sunrise to `discCenterRefracted` under an inaccurate Rashtriya Panchang claim.
- **Severity:** **HIGH**

### 3.5 `README.md` (Committed: 14 lines) & `.gitignore` (Committed: 56 lines)
- **Purpose:** Project overview and Flutter/Dart/IDE/SQLite ignore rules.
- **Review Outcome:** **Acceptable boilerplate with minor scope/hygiene gaps.**
- **Problems Identified:** `README.md` L3 omits Andhra Pradesh holidays; `.gitignore` omits Python tooling (`venv/`, `__pycache__/`) and large binary ephemeris artifacts (`*.bsp`).
- **Severity:** **LOW**

---

## 4. Uncommitted Changes Review (Claude's Revision 2 Work)

All 5 unstaged modified files and 10 untracked files were reviewed independently against commit `954c9d2`.

### 4.1 `docs/DESIGN_REVIEW.md` (Untracked — 126 lines)
- **Nature of Changes:** New primary design-review artifact documenting 13 explicit retractions (`R1–R13`) of committed Phase 1 claims, empirical error budgets, missing calendar conventions, licensing review, dependency pruning, architecture pivot to pure-Dart DE440s, and open human decisions.
- **Relationship to Committed Implementation:** Directly audits and supersedes Revision 1 (`954c9d2`).
- **What It Improves:**
  - Transparently retracts false/invented claims (`R1–R13`), including the fabricated `0 minutes` Ugadi match, wrong Makara Sankramana night claim, invented latency numbers, broken `libjme` sunrise flags, unverified holiday notifications, and unverified Muhurtham tables.
  - Correctly identifies the **February 1, 2027 Google Play 16 KB ELF alignment blocker** on `libjme`'s `.so` binaries (`R8`).
  - Correctly demonstrates that **conventions (Ayanamsa variants: 115.7 min spread; Mean vs. True Ayanamsa: 7.6 min; Sunrise definition: 3 min 29 s; post-2040 ΔT divergence: 20–100 s)** dominate ephemeris error.
  - Introduces `DayLabelPolicy`, `borderline` flags, Convention Registry, and primary-source verification gates.
- **What Remains Incomplete / New Problems Introduced:**
  - Cites `gates G1–G6` in §6 item 2 while `CALCULATION_ENGINE_EVALUATION.md` defines **`G1–G7`**.
  - Cites `15:02:50 IST` for 2026 Lahiri Sankramana in §2.1 without disclosing it was computed using the **rejected Moshier Sun + mean ayanamsa** (`02_conventions_and_events.py:58–59`).
  - Overstates NAIF/JPL kernel modification rules (§4 claims trimming/re-encoding requires written NAIF/JPL confirmation; official NAIF rules actually allow modification if NASA/JPL/NAIF attribution is replaced with the modifier's attribution).
  - Open items (§7) omit **Andhra Pradesh holiday sourcing** and **date-range reduction (`1849–2150` vs. historical lookup)**.

### 4.2 `docs/CALCULATION_ENGINE_EVALUATION.md` (Modified: `+112 / -172`)
- **Nature of Changes:** Replaces `jpl_moshier_ephemeris_dart` + `astronomia` with a provisional **own pure-Dart `EphemerisEngine` over unmodified NASA JPL `de440s.bsp`**, defines 6-step astrometric reductions, removes Moshier/ELP formulas, adds Spike 0 qualification gates (`G1–G7`), and revises validation tolerances.
- **Relationship to Committed Implementation:** Supersedes Revision 1 engine selection and validation tolerances.
- **What It Improves:**
  - Eliminates process-global C state, 4 KB-aligned custom `.so` binaries, buggy `libjme` rise/set flags, Moshier's 7.1″ Sun error, and single-maintainer FFI provenance risks.
  - Establishes concrete quantitative acceptance gates (`G1–G7`) and explicit fallbacks (`F1`: audited 16 KB-rebuilt JME in JPL mode; `F2`: paid Swiss Ephemeris).
  - Explicitly documents Rahu/Yama/Gulika octants (L96) and gates unverified Muhurtham packs behind primary-source citations (L97).
- **What Remains Incomplete:**
  - Omits **ICRS frame bias (`B`)**, **TDB−TT**, **GAST/ERA**, **true obliquity / equatorial coordinates**, **WGS-84 topocentric observer vector**, and **variable angular semidiameter** from the reductions pipeline (L68–81), creating a high risk of failing `G1` (`≤ 0.05″`) and `G3` (`≤ 2 s` Moonrise/Moonset).
  - Gate `G5` (`"no full 32 MB in RAM"`, L113) does not address how `assets/de440s.bsp` will be extracted to disk without Flutter's `rootBundle.load()` loading 32.7 MB into RAM.
  - Drops Revision 1's detailed `continuesFromPreviousDay` / `spansIntoNextDay` / `remainingDuration` and Moon-phase specifications without replacement.
  - Still mislabels `ephemeris_lite` as `Apache-2.0` (L56; pub.dev lists `MPL-2.0`).
- **New Problems Introduced:**
  - **CRITICAL Off-by-One Math Bug (L89):** Replaces Revision 1's valid Nija/Adhika month formulas with `Month index = (sidereal rashi of Sun at the start new moon, 0-based Mesha=0) + 1 mod 12 — Chaitra when the Sun is in Meena at the new moon (equivalently R_end+1)`. With `Meena = 11`, `(11 + 1) mod 12 = 0` (not `1`), shifting every 1-based month off by 1, and `R_end + 1` fails for Adhika months (`R_end == R_start`).
  - **Date-Range Regression (L76):** Restricts supported dates to `1849-12-26 … 2150-01-22` (`OutOfRange` outside), silently narrowing the historical lookup scope from Revision 1's 3000 BCE–3000 CE without explicit product sign-off.

### 4.3 `docs/DATABASE_DESIGN.md` (Modified: `+31 / -18`)
- **Nature of Changes:** Adds Revision 2 header note, adds holiday provenance columns (`source_url`, `source_retrieved_utc_ms`, `verification_status`) to ER diagram, renames `profile_hash` → `profile_key` in ER diagram, adds Revision 2 callouts for `nakshatras` and holidays, and rewrites Section 3.3 (`calculation_profiles`, `astro_event_cache`, `day_cache`).
- **Relationship to Committed Implementation:** Partially migrates Revision 1's schema to Revision 2's two-level cache and provenance architecture.
- **What It Improves:**
  - Splits geocentric event caching (`astro_event_cache`) from location-specific day caching (`day_cache`) — crucial for Month/Year/Festival performance.
  - Adds `borderline_flags`, `delta_t_uncertainty_s`, `tzdata_version`, kernel SHA-256 versioning, and holiday `verification_status` gating.
- **What Remains Incomplete (Strong Evidence Claude Stopped Mid-Edit):**
  - **Section 1 (L12, L16)** still references `27 Nakshatras with Ghati offsets`, `cached_panchangam_results`, and the retracted `< 2 ms` claim.
  - **Section 2 ER Diagram (L113, L196–247)** still contains `CACHED_PANCHANGAM_RESULTS` (not `day_cache`), omits `astro_event_cache`, retains old `CALCULATION_PROFILES` columns (contradicting L411–420), and retains retracted `SOLAR_TROPICAL` and old `sunrise_convention` enums in `USER_PREFERENCES`.
  - **Section 3.1 (L319–321, L351)** keeps `NOT NULL` on disabled/unverified `varjyam_offset_ghatis`, `amrita_offset_ghatis`, and `durmuhurtham_slots_json`.
  - **Section 3.2 (L386–390)** still prints the unverified DoPT / Telangana G.O. numbers immediately beneath the Revision 2 warning box; **L392** preserves the `national_holidays` `UNIQUE` constraint bug.
  - **Section 3.3 (L418)** still says `"no hash/crypto dependency"` despite `crypto` being reinstated in `DESIGN_REVIEW.md` §5.
  - `dataset_versions` table remains undefined.
- **New Problems Introduced:**
  - **`astro_event_cache` nullable key bug (L421):** `(engine_version, ayanamsa_spec_id NULL, kind, utc_ms, payload)` breaks SQLite `UNIQUE` deduplication because `NULL != NULL` in SQLite indexes.

### 4.4 `docs/TECHNICAL_DESIGN.md` (Modified: `+68 / -25`)
- **Nature of Changes:** Updates stack header, Mermaid diagram (`DE440sSpkEngine`, `Convention Registry`, `HorizonSolver`), `lib/calculation/astronomy/` file tree, Ugadi/Pradosha/Sankranti prose, and adds §4.3 (targets + event cache), §4.4 (`DayLabelPolicy`), §4.5 (`Convention Registry`), and §4.6 (`borderline` policy).
- **Relationship to Committed Implementation:** Partially migrates Revision 1's architecture document to Revision 2.
- **What It Improves:**
  - Clearly articulates `DayLabelPolicy` to solve the Ugadi 2026 Kshaya Pratipada labeling conflict.
  - Replaces invented performance metrics with realistic targets and event-cache architecture.
  - Retracts wrong Makara Sankramana night claim and adds `borderline` policy.
- **What Remains Incomplete / New Contradictions:**
  - Interface naming drift: keeps `AstronomicalEngine` / `astronomical_engine.dart` (L59, L141) vs. `EphemerisEngine` in `CALCULATION_ENGINE_EVALUATION.md` and `IMPLEMENTATION_PLAN.md`.
  - Keeps `CalculationIsolatePool (Serialized Worker)` (L58) even though global C state is gone.
  - Omits `de440s.bsp` from `assets/` directory structure (L95–112).
  - Retains uncleaned `"Verified DoPT notifications (e.g. F.No.12/2/2023-JCA)"` and `"Verified Telangana GAD notifications (e.g. G.O.Rt.No.1715 & G.O.Rt.No.1716)"` on L110–111 and L336 — directly violating `DESIGN_REVIEW.md` R12.
  - `Per-day cache` canonical key on L253 includes `date` and omits 7 fields present in `DATABASE_DESIGN.md` L411–419 (`observer_elevation_m_used`, `month_naming`, `samvatsara_scheme`, `ayana_scheme`, `ruthuvu_scheme`, `muhurtham_pack_id@ver`, `tzdata_version`), and still says `"no hashing dependency"`.
  - Calculation-vs-SQLite ownership contradiction: L16 says calculation layer never reads SQLite and owns constant tables, while L198 still says festival rules are stored in SQLite table `festival_calculation_rules`.
  - Still omits Smarta/Vaishnava from `Convention Registry` (§4.5) despite L19; still omits Andhra Pradesh holidays; still has `"HTTPS JSON Signature/Schema Validator"` (L54) vs. plain SHA-256 (L337).

### 4.5 `docs/IMPLEMENTATION_PLAN.md` (Modified: `+26 / -21`)
- **Nature of Changes:** Updates dependency manifest (removes `jpl_moshier_ephemeris_dart`, `astronomia`, `http`, `path`; keeps `crypto` with placeholder), inserts Phase 1b (Design Review & Spike 0), updates Phase 2/3/5/6 bullets, adds Release Gates, and updates Section 3 defaults.
- **Relationship to Committed Implementation:** Partially aligns roadmap with Revision 2.
- **What It Improves:** Adds Spike 0 gate before Phase 2, adds Phase 6 release gates (16 KB ELF check, license audit script, `verification_status` check, golden fixtures, NAIF SHA-256), and removes unnecessary dependencies (`http`, `path`, `astronomia`).
- **What Remains Incomplete:**
  - Unfinished placeholder on L22: `crypto` version listed as `^3.0.x (verify)`.
  - Duplicate project initialization in Phase 1b Spike 0 (L43) and Phase 2 Step 1 (L53).
  - Stale Phase 3 text: `"all 18 Drift tables"` (L75; now 20 tables) and Nakshatra Ghati offsets in `assets/data/` (L76; contradicts L78).
  - Stale Phase 5 text: `"sub-50ms responsiveness"` (L108; contradicts `≤ 100 ms` / `≤ 300 ms`) and `"no hashing dependency"` (L115).
  - Still schedules isolate & cache wiring in Phase 5 after Phase 4 UI; still omits Andhra Pradesh holidays.

### 4.6 `README.md` (Modified: `+6 / -1`)
- **Nature of Changes:** Updates status to Phase 1 + Revision 2 + Spike 0 next; links `DESIGN_REVIEW.md` and `tools/oracle_spike/README.md`.
- **What Remains Incomplete:** Still states only `"Indian & Telangana government holidays"` (L3), omitting Andhra Pradesh.

### 4.7 `tools/oracle_spike/` (Untracked — 9 files: `README.md`, 4 `.py` scripts, 4 `.txt` raw outputs)
- **Nature of Changes:** Dev-only Python/Skyfield/ctypes scripts benchmarking `libjme.dylib` (Moshier and JPL modes) against NASA JPL DE440s via Skyfield, plus captured output logs.
- **What It Improves:** Provides real, quantitative, reproducible empirical evidence that disproved Revision 1's false claims (`R1–R6`).
- **Problems & Limitations Identified:**
  1. **Script/Output Desynchronization:** `01_position_accuracy.py:43–45` prints `engine id for sun/moon`, which is missing from `results_01_position_accuracy.txt` (starts with a blank line), indicating post-capture editing.
  2. **Sankramana 2026 Measurement Contamination (`02_conventions_and_events.py:58–59`):** Computes Makara Sankramana `15:02:50 IST` using Moshier default `calc(jd, 0, 0)` (which has ~5.6″ ≈ 2.3 min EMB error on Jan 14, 2026!) minus `jme_get_ayanamsa_ex_ut` (mean ayanamsa, later shown in `04_mean_vs_true_ayanamsa.py` to differ from JME's internal true ayanamsa by up to 18.8″ / 7.6 min).
  3. **Independent Root-Cause Finding Not Identified by Claude:** The `results_02` signature (`mean = 0.074″, std = 4.628″, max = 6.963″`), combined with `-0.2 s` error at New Moon (`results_02:13`) and disappearance in JPL mode (`results_03:3`), mathematically identifies the Moshier Sun defect as a missing **Earth-to-EMB lunar reflex** ($\approx 6.44'' \sin\Delta\lambda$).
  4. **Portability & Hygiene:** `02_conventions_and_events.py:69` uses `.astimezone()` (host timezone dependent); L10 creates unused variable `t`; `02`/`03`/`04` use relative `exec(open("01_position_accuracy.py")...)`.

---

## 5. Architecture Assessment

Evaluated against all product requirements (offline-first, arbitrary historical/future date + global location, complete Telugu Panchangam, Muhurthams, Telugu festivals, Indian/Telangana/Andhra Pradesh holidays).

| Component | Assessment | Reasoning & Gaps |
| :--- | :--- | :--- |
| **Layered Separation of Concerns** | **Strong (Design)** | Clean 5-layer boundary (`Presentation → Riverpod → Domain → Data → Calculation`) with pure-Dart `domain/` and `calculation/` layers free of Flutter and SQLite imports. *Gap:* Ownership of festival rules is split inconsistently between `lib/calculation/` constants and SQLite `festival_calculation_rules`. |
| **Calculation Engine Abstraction** | **Strong Concept, Incomplete Contract** | Revision 2's narrow geocentric `EphemerisEngine` interface isolates ephemeris sourcing from Panchangam logic and enables drop-in fallbacks (`F1`/`F2`). *Gap:* Interface naming drifts (`AstronomicalEngine` vs. `EphemerisEngine`), and geocentric-ecliptic-only output is insufficient for `HorizonSolver` without also exposing true obliquity/equatorial coordinates and GAST/ERA (or topocentric helpers). |
| **Domain Model Design** | **Good Concept, Unimplemented** | `DailyPanchangam`, `AngaSpan`, `DayLabelPolicy`, `ConventionRegistry`, and `borderline` flags model Telugu Panchangam complexity well. *Gap:* Needs explicit models for Kshaya Masam dual months, Smarta/Vaishnava sampradaya, intra-day Samvatsara/Masa rollover spans, and `HorizonEventStatus.noneOnCivilDay` / polar-latitude states. |
| **Caching & Concurrency Architecture** | **Good Concept, Mis-sequenced Roadmap** | Two-level caching (`astro_event_cache` + `day_cache`) plus background worker `Isolate` is the right architecture for responsive Month/Year/Festival views. *Gap:* Deferred to Phase 5 after Phase 4 UI; `profile_key` spec conflicts across docs; `astro_event_cache` has a SQLite `NULL` uniqueness bug. |
| **Database Design (Drift / SQLite)** | **Partially Solid, Needs Schema Cleanup** | Good use of UTC epoch milliseconds + IANA timezone IDs + WAL mode + strict separation of holidays from astronomical festivals. *Gap:* ER diagram out of sync with Revision 2 prose; `national_holidays` UNIQUE key collision bug; `NOT NULL` on disabled Muhurtham columns; missing `dataset_versions` DDL and `ON DELETE` rules; missing `AP` holiday seeds and `selected_state_code` preference. |
| **State Management & DI (Riverpod)** | **Appropriate (Design)** | Riverpod 3.x `Notifier`/`AsyncNotifier` fits reactive recalculation on `(selectedDate, activeLocation, calculationConfig)` changes. *Gap:* No concrete cancellation/debouncing strategy specified for rapid month/day swipes triggering background isolate computes. |
| **Offline-First & Packaging** | **Viable with Packaging Caution** | Zero startup network calls, bundled fonts, bundled IANA `timezone` (`latest_all`), bundled master data, and optional manual holiday updater fit offline requirements. *Gap:* Bundling unmodified 32.7 MB `de440s.bsp` + copying via `path_provider` doubles device storage (~65.4 MB) and risks a 32 MB RAM spike if extracted via `rootBundle.load()`. Also `OptionalDatasetUpdater` lacks real asymmetric signature verification. |
| **Error Handling & Historical Range** | **Needs Explicit Product Decision** | Revision 2 properly rejects silent degradation (`OutOfRange` outside DE440s `1849–2150`, `deltaTUncertaintySeconds` flagged). *Gap:* Must confirm with stakeholders whether `1849–2150` satisfies "Historical and future date lookup", and specify runtime handling for polar GPS latitudes (`|lat| > 66°`). |
| **Testability** | **High Potential, 0% Implemented** | Pure-Dart calculation kernel + committed golden CSVs from Skyfield/DE440s allow fast, deterministic CI testing with zero Python runtime dependency. *Gap:* Zero tests exist yet. |

---

## 6. Astronomical Accuracy Assessment

Because **no Dart/Flutter calculation code has been implemented**, every application-level Panchangam calculation is currently **`Not implemented`**. To make this review actionable, the table below classifies both the **application implementation status** and the **design specification soundness** (including Revision 2 changes and `tools/oracle_spike/` evidence).

| Calculation Element | Application Implementation Status | Design Specification Assessment | Evidence & Technical Notes |
| :--- | :--- | :--- | :--- |
| **Sun & Moon Geocentric Longitudes** | **Not implemented** | **Potentially correct but unverified (incomplete spec)** | Revision 1 Moshier engine is **Incorrect** for Sun (`max 7.096″`, EMB reflex missing — `results_01:3`, `results_02:2`). Revision 2 `DE440sSpkEngine` design (`CALCULATION_ENGINE_EVALUATION.md:68–76`) omits explicit ICRS frame bias (`~0.04″`) and `TDB − TT`; must pass Spike 0 Gate `G1` (`≤ 0.05″`). |
| **Geocentric vs. Topocentric Distinction** | **Not implemented** | **Correct based on code/doc inspection (with caveat)** | Revision 2 explicitly constrains `EphemerisEngine` to geocentric positions for Pancha Angas (`CALCULATION_ENGINE_EVALUATION.md:65`) and reserves topocentric parallax for `HorizonSolver` (L81), but does not specify the WGS-84 observer vector transform. |
| **Sidereal vs. Tropical & Ayanamsa Handling** | **Not implemented** | **Potentially correct but unverified** | Revision 2 defines `AyanamsaSpec` with epoch, precession model, and explicit `meanOrTrue` flag (`CALCULATION_ENGINE_EVALUATION.md:80`) after measuring up to `18.8″` (`7.6 min` Sankramana) mean-vs-true spread (`results_04:1–4`) and `115.7 min` inter-variant spread (`results_02:22`). Exact epoch constants and default (`mean` vs. `true`) are not yet specified/calibrated. |
| **Tithi & Boundaries (1–30)** | **Not implemented** | **Potentially correct but unverified** | Formula `⌊Δλ / 12°⌋ + 1` (`CALCULATION_ENGINE_EVALUATION.md:85`) is mathematically sound and Ayanamsa-invariant (ignoring negligible ecliptic-plane projection differences), but lacks `360.0°` float-boundary clamping and circular root-finder antipodal discontinuity guards. |
| **Nakshatra (1–27) & Pada (1–4)** | **Not implemented** | **Potentially correct but unverified** | Exact rational formulas `⌊3λ☾ / 40°⌋ + 1` and `(⌊3λ☾ / 10°⌋ mod 4) + 1` (`CALCULATION_ENGINE_EVALUATION.md:85`) are mathematically sound; require `360.0°` float clamping and antipodal root guard. |
| **Yoga (1–27)** | **Not implemented** | **Potentially correct but unverified** | `⌊3(λ☉ + λ☾) / 40°⌋ + 1` (sidereal sum, `CALCULATION_ENGINE_EVALUATION.md:85`) is sound; note 2× sensitivity to Ayanamsa choice (`1.7 s/″`). |
| **Karana (60 Half-Tithis → 11 Types)** | **Not implemented** | **Correct based on doc inspection (unimplemented)** | `k = ⌊Δλ / 6°⌋ + 1`; `k=1` Kimstughna, `k=2..57` 8× Chara cycle (`Bava..Vishti`), `k=58` Shakuni, `k=59` Chatushpada, `k=60` Nagava (`CALCULATION_ENGINE_EVALUATION.md:85`) matches classical Siddhantic mapping. |
| **Solar Sankramana** | **Not implemented** | **Potentially correct but unverified** | Conceptually sound via root-finding on sidereal $\lambda_{\odot} = 30^\circ m$; however, Revision 2's cited 2026 Makara Sankramana (`15:02:50 IST`, `results_02:18`) was computed with rejected Moshier Sun + mean ayanamsa rather than JPL DE440s. |
| **Pournami & Amavasya** | **Not implemented** | **Potentially correct but unverified** | Syzygy and Tithi 15/30 boundary bracketing is sound; Ugadi 2026 New Moon verified in Python/Skyfield (`2026-03-19 06:53:28 IST`, `results_02:13`), not yet in Dart. |
| **Sunrise & Sunset** | **Not implemented** | **Potentially correct but unverified (incomplete spec)** | Revision 1's `libjme` flags were proven **Incorrect/broken** (`results_02:32–40`). Revision 2's own `HorizonSolver` with default `0 m` sea-level horizon (`CALCULATION_ENGINE_EVALUATION.md:81`) is the right direction, but omits GAST/ERA and exact angular solar semidiameter needed for Gate `G3` (`≤ 2 s`). |
| **Moonrise & Moonset** | **Not implemented** | **Incomplete / high risk for Gate G3** | Needs full topocentric WGS-84 observer subtraction + dynamic lunar semidiameter (`14.7′–16.8′`) + atmospheric refraction + skipped-civil-day (`noneOnCivilDay`) + polar-day handling. None of the vector math is specified yet. |
| **Timezone & Date-Boundary Handling** | **Not implemented** | **Potentially correct but unverified** | Using `timezone` (`latest_all`) + UTC epoch milliseconds (`DATABASE_DESIGN.md:17`) handles DST and pre-1970 Indian historical offsets properly. Civil vs. Savana day boundary flags (`continuesFromPreviousDay` / `spansIntoNextDay`) remain inconsistent/underspecified. |
| **Numerical Precision & ΔT** | **Not implemented** | **Potentially correct but unverified** | Revision 2 properly identifies post-2040 ΔT uncertainty (`20–100 s`, `results_01:10–11`) and requires `deltaTUncertaintySeconds` on outputs, plus `OutOfRange` outside `1849–2150`. Exact ΔT table/spline specification (IERS Bulletin A/B + SMH 2016/2021) is not yet written. |
| **Amanta Lunar Month Indexing** | **Not implemented** | **Incorrect (in uncommitted Revision 2)** | Uncommitted `CALCULATION_ENGINE_EVALUATION.md:89` gives `(R_start + 1) mod 12` (0-based, off-by-one for 1-based months!) and falsely claims equivalence to `R_end + 1` (fails for Adhika months). Committed Revision 1 (L168–169) was correct for Nija/Adhika; Kshaya Masam remains unspecified in both. |
| **Samvatsara (60-Year Cycle)** | **Not implemented** | **Correct based on doc inspection (for modern South Indian arithmetic cycle)** | `((Y_ugadi - 78 + 11) mod 60) + 1` yields 1987=1 (*Prabhava*), 2025=39 (*Vishwavasu*), 2026=40 (*Parabhava*). Adhika Chaitra boundary edge case undocumented. |

---

## 7. Telugu Calendar and Festival Assessment

### 7.1 Calendar Conventions Audit
| Convention | Status in Docs | Gaps & Undocumented Assumptions |
| :--- | :--- | :--- |
| **Drik vs. Vakya / Surya Siddhanta** | Drik Ganita planned; `CalculationTradition` interface reserved for Vakya/Surya Siddhanta (`TECHNICAL_DESIGN.md:287`). | Many traditional Telugu printed almanacs (*Gantala Panchangam*, some temple almanacs) follow *Surya Siddhanta* / *Vakya* or mixed *Drik* conventions, producing 1-day festival or Sankranti differences. Target default Telugu almanac (TTD vs. Rashtriya Panchang vs. Telangana local) is still undecided (`DESIGN_REVIEW.md` §7). |
| **Amanta vs. Purnimanta** | Amanta default; Purnimanta planned as display relabeling (`DESIGN_REVIEW.md` §3.2). | **Subtle defect in treating Purnimanta as "pure display relabeling":** While Krishna Paksha month name shifts by +1 in Purnimanta, **festival rule lookup** (e.g., Maha Shivaratri is Magha Krishna Chaturdashi in Amanta vs. Phalguna Krishna Chaturdashi in Purnimanta) and **Adhika Masam** boundaries (in Purnimanta, an Adhika Masam splits a Nija month in half: Nija Krishna → Adhika Shukla → Adhika Krishna → Nija Shukla!) are NOT simple display relabels! |
| **Samvatsara Mapping & Ugadi Boundary** | Arithmetic Shaka 60-year South Indian cycle anchored at Chaitra Shukla Pratipada (`CALCULATION_ENGINE_EVALUATION.md:91`). | Does not document **Adhika Chaitra** Samvatsara/Ugadi rollover behavior (Ugadi is observed in Nija Chaitra per *Dharmasindhu*). |
| **Telugu Lunar Month, Adhika & Kshaya Masam** | New-moon bracketing with Sankramana count (`0` = Adhika, `1` = Nija, `2` = Kshaya). | Uncommitted Revision 2 broke the month-index formula (`F-04`). **Kshaya Masam** (e.g., 1982–83, 2123) has no month-index assignment rule, no dual-month (`Yugma`) DB column, and no festival-relocation rule (*Samsarpa* / *Amhaspati*). |
| **Ayana & Ruthuvu** | Default: Nirayana Sankramana Ayana (`270°`/`90°`) + Telugu Lunar Ruthuvu (2 lunar months each). | Solar Ruthuvu variants (`solar-nirayana`, `solar-sayana`) lack cited sign-to-season mappings (`DESIGN_REVIEW.md` §2.2). |
| **Kshaya Tithi Civil Day Labeling** | Revision 2 adds `DayLabelPolicy` (`udaya`, `madhyahna`, `majorityOfDaytime`, festival override — `TECHNICAL_DESIGN.md:259–271`). | Good conceptual addition, but default policy is unchosen and `DATABASE_DESIGN.md` ER diagram (`USER_PREFERENCES`) does not include `day_label_policy`. |
| **Sunrise Convention** | Revision 1 assumed `discCenterRefracted`; Revision 2 proposes candidate `upper-limb -0°50'` (`IMPLEMENTATION_PLAN.md:148`). | Note: IMD's **Rashtriya Panchang** uses `-47′` (`31′` refraction + `16′` semidiameter), not `-50′`, while traditional Telugu Siddhantic Panchangams often use disc center (*Madhyalimb*). Calibration against the chosen reference almanac is mandatory. |

### 7.2 Festival *Nirnaya* Rules & Regional Variations Audit
- **Not Naive Tithi-Mapping (Good):** The architecture explicitly rejects naive `udayaTithi == targetTithi` mapping and defines a 9-window *Kala-vyapti* DSL (`ARUNODAYA`, `UDAYA`, `PURVAHNA`, `MADHYAHNA`, `APARAHNA`, `SAYAHNA`, `PRADOSHA`, `NISHITA`, `CHANDRODAYA`) plus *Ubhadina* tie-breakers and *Adhika Masam* policies (`TECHNICAL_DESIGN.md:196–234`).
- **Remaining Festival Rule Gaps:**
  1. **Smarta vs. Vaishnava Sampradaya Unmodeled:** Essential for **Ekadashi** (Arunodaya vs. Sunrise *Dashami-vedha*), **Sri Krishna Janmashtami** (Smarta *Nishita* Ashtami vs. Vaishnava *Udaya* Ashtami + *Rohini*), and **Sri Rama Navami**. Omitted from `Convention Registry` and `DATABASE_DESIGN.md`.
  2. **Complex Vedha Rules Oversimplified:** **Durga Ashtami** (strict *Saptami-vedha* rejection + *Sandhi Puja* crossing Ashtami→Navami) and **Subrahmanya Shashti** (*Panchami-viddha* Telugu rule) are lumped into plain `MADHYAHNA` (`TECHNICAL_DESIGN.md:205`).
  3. **`ARUNODAYA` & `PURVAHNA` Definitions Loose:** `ARUNODAYA` is hardcoded to `96 min` (4 civil Ghatis) instead of configurable `2/15 Ratrimana` vs. fixed `96 min` (10-minute seasonal swing at Hyderabad's latitude — enough to flip Ekadashi!). `PURVAHNA` (`TECHNICAL_DESIGN.md:204`) conflates 1/5 (*Pratah*) with 1/3 (*Purvahna*).
  4. **Makara Sankranti Rule Pack:** Revision 2 correctly turns Sankranti day assignment into a configurable rule pack after observing 2026 afternoon Sankramana vs. Telangana's Jan 15 holiday. Specific *Punya Kala* rules (e.g., 40 Ghatis vs. 16 Ghatis vs. Sunset cutoff vs. Ekadashi interaction) still need formal specification.
  5. **Telangana vs. Andhra Pradesh Regional Differences:**
     - **Telangana-specific:** **Bonalu** (Golconda / Secunderabad / Old City dates often follow temple-committee announcements rather than pure arithmetic) and **Bathukamma** (9-day cycle from Bhadrapada Amavasya to Ashwayuja Shukla Ashtami — requires explicit handling when a Kshaya/Vriddhi Tithi makes Sharannavaratri 8 or 10 civil days).
     - **Andhra Pradesh-specific:** **AP State General, Optional, and Bank N.I. Act holidays** are completely absent from the architecture and plan. AP-specific observances (e.g., *Toli Ekadashi*, *Sankranti Mukkanuma*, *Srirama Navami* Bhadrachalam/Vontimitta conventions, *Tirumala Brahmotsavam* / *Vaikuntha Ekadashi* TTD conventions, *Atla Taddi*, *Polala Amavasya*) should be clearly scoped.
  6. **Unverified Muhurtham Constants (`DESIGN_REVIEW.md` R13):** Durmuhurtham, Varjyam (including dual-Varjyam Moola), Amrita Kalam, Pradosha, Brahma Muhurtham, and Abhijit Muhurtham currently have **no verified primary source** and are disabled in Revision 2.

---

## 8. Dependency and Licensing Assessment

Because **no `pubspec.yaml` or `pubspec.lock` exists**, all entries below are planned dependencies extracted from `docs/IMPLEMENTATION_PLAN.md` (Committed vs. Uncommitted) and `docs/CALCULATION_ENGINE_EVALUATION.md`, cross-checked against public `pub.dev` / NAIF / Android documentation where accessible.

| Dependency | Planned Version | Status (Rev 1 → Rev 2) | Purpose | Verified License | Commercial Distribution & Technical Risks |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **NASA JPL `de440s.bsp`** | Unmodified (32.7 MB, 1849–2150) | Added in Rev 2 | Solar/lunar ephemeris Chebyshev kernel | **NASA / JPL NAIF Rules** (US Govt scientific data; verified via `naif.jpl.nasa.gov` rules) | **Commercial OK.** Unmodified redistribution freely permitted; *modification/subsetting is ALSO permitted* if NASA/JPL/NAIF attribution is replaced with modifier's attribution (Rev 2 overstated restriction). **Risk:** 32.7 MB APK bloat + ~65 MB doubled storage if copied via `path_provider`; streaming extraction required to avoid 32 MB RAM spike. |
| `jpl_moshier_ephemeris_dart` | `^2.1.0` (doc) / `1.3.1` (pub.dev search index) | Rev 1 Primary → **Removed in Rev 2** (Fallback F1) | C FFI ephemeris (`libjme` + Moshier + CALCEPH + ERFA) | **`MIT AND CeCILL-B`** (pub.dev verified); Moshier written MIT grant **UNVERIFIED** independently | **DO NOT SHIP AS-IS.** High risk: (1) 4 KB `.so` alignment fails Google Play **16 KB mandate (Feb 1, 2027)**; (2) Moshier Sun 7.1″ error; (3) broken rise/set flags; (4) global C state; (5) version `2.1.0` & Moshier correspondence unverified externally. |
| `sweph` / `swisseph*` / `jyotish` / `vedic_panchanga_dart` | Various | Rejected in both (dev oracle / Fallback F2 paid) | Swiss Ephemeris C FFI / wrappers | **GNU AGPL-3.0** (free) or **Paid Astrodienst Professional License** (~CHF 700, verify directly with Astrodienst) | **CRITICAL LICENSING BLOCKER** for closed-source commercial mobile distribution under free AGPL-3.0 (even via MIT Dart wrappers like `jyotish`). Commercially usable **only** with purchased Astrodienst license or AGPL-3.0 open-sourcing of entire app. |
| `ephemeris_lite` | `1.3.1` | Rejected in both | Pure-Dart VSOP2013 + ELP/MPP02 | **`MPL-2.0`** (pub.dev verified; **both Rev 1 & Rev 2 misstated `Apache-2.0`**) + unlicensed/mixed data files per notice | Rejected appropriately; weak file-level copyleft (`MPL-2.0`) + data-table license ambiguity. |
| `hevelius_ephemeris` | `0.1.2` | Deferred/Ref in both | Pure-Dart JPL SPK reader | **`Apache-2.0`** (pub.dev verified) | Commercial OK, but doc notes `sdk: ^3.13.7` incompatibility with host Dart `3.12.2` (unverified locally) and immature (`0.1.2`). |
| `astronomia` | `^1.1.1` | Rev 1 Fallback → **Removed in Rev 2** | Pure-Dart Meeus VSOP87/ELP2000-82 | **`MIT`** (pub.dev verified) | Commercial OK; rightly removed in Rev 2 (~10″ Moon error cannot validate arcsecond output). |
| `timezone` | `^0.11.2` | Kept in both | Offline IANA timezone DB (`latest_all`) | **`BSD-2-Clause`** (pub.dev verified; `0.11.2` confirmed) | Commercial OK; low risk. Note `latest_all` increases bundle size slightly; track `tzdata` updates. |
| `flutter_timezone` | `^5.1.1` | Kept in both | Local device IANA timezone ID for GPS | **`Apache-2.0`** (pub.dev verified; `5.1.1` confirmed) | Commercial OK; platform plugin (verify Android/iOS compatibility during Spike 0). |
| `geolocator` | `^14.2.0` | Kept in both | Optional GPS coordinate lookup | **`MIT`** (pub.dev verified; `14.2.0` confirmed) | Commercial OK; verify Android `ACCESS_COARSE_LOCATION` / `ACCESS_FINE_LOCATION` privacy disclosures for Play Store. |
| `drift` | `^2.36.0` (doc) / `2.35.3` (search) | Kept in both | Reactive SQLite ORM | **`MIT`** (pub.dev verified; exact `2.36.0` **UNVERIFIED** without `pub get`) | Commercial OK; mature and well-maintained. |
| `drift_flutter` | `^0.3.1` | Kept in both | Native SQLite connection | **`MIT`** (pub.dev verified; `0.3.1` confirmed) | Commercial OK; verify transitive SQLite native binary 16 KB alignment in Spike 0. |
| `sqlite3` / `sqlite3_flutter_libs` | Transitive / unpinned | Explicit in Rev 1 → Transitive in Rev 2 | Native SQLite `.so` | **`MIT`** (pub.dev verified) | **Maintenance / 16 KB risk:** `sqlite3_flutter_libs` is **deprecated/legacy** in favor of `package:sqlite3` 3.x (Native Assets). Must confirm which native SQLite artifact `drift_flutter: ^0.3.1` pulls and check ELF alignment (`readelf -l`). |
| `flutter_riverpod` | `^3.5.0` | Kept in both | State management & DI | **`MIT`** (pub.dev verified; `3.5.0` confirmed) | Commercial OK; low risk. |
| `intl` + `flutter_localizations` | SDK / `^0.20.3` | Kept in both | Telugu (`te`) & English (`en`) l10n/formatting | **`BSD-3-Clause`** (pub.dev verified; exact `0.20.3` **UNVERIFIED**) | Commercial OK; first-party Dart/Flutter packages. |
| `crypto` | `^3.0.6` (Rev 1) / `^3.0.x (verify)` (Rev 2) | Kept (with unfinished placeholder) | SHA-256 kernel & dataset verification | **`BSD-3-Clause`** (pub.dev verified) | Commercial OK; pure Dart, first-party. Needs concrete version pin (and asymmetric crypto package like `cryptography` if genuine dataset signature verification is implemented). |
| `path_provider` | latest compatible | Kept in both | App storage path for SQLite & DE440s copy | **`BSD-3-Clause`** (pub.dev verified) | Commercial OK; first-party Flutter plugin. |
| `http` / `path` | `^1.2.2` / latest | Rev 1 → **Removed in Rev 2** | Optional update check / path join | **`BSD-3-Clause`** | Removed cleanly (`dart:io HttpClient` suffices for optional manual update check). |
| **Noto Sans / Serif Telugu Fonts** | Bundled TTF | Kept in both | Offline Telugu script rendering | **`SIL OFL-1.1`** (standard Google Fonts license; font files not yet in repo — **UNVERIFIED** in workspace) | Commercial OK; include `OFL.txt` in app Licenses screen. |
| **Skyfield / `jplephem` / `numpy`** | Unpinned (no `requirements.txt` yet!) | Added in Rev 2 (`tools/oracle_spike/`) | Dev-time reference oracle only | **`MIT`** (Skyfield, `jplephem`) / **`BSD-3-Clause`** (`numpy`) | Dev-only, never shipped. *Gap:* `tools/requirements.txt` referenced in `DESIGN_REVIEW.md` §4 does **not** exist yet. |

*Note: All dependency versions remain **UNVERIFIED against `flutter pub get`** until `pubspec.yaml` is created. Legal compliance should be reviewed by qualified counsel before commercial release.*

---

## 9. Incomplete Implementations

Because Claude halted midway through Revision 2 before scaffolding the project, the entire codebase and half-migrated design state map cleanly into the five required categories:

### 1. Implemented and Functional
- **None** in the Flutter/Dart application (no application code exists).
- *Dev-only evidence artifact:* `tools/oracle_spike/03_jpl_mode.py` and `04_mean_vs_true_ayanamsa.py` + `results_03`/`results_04` (functional as one-off local diagnostic scripts, though requiring manual `PANCH_SCRATCH` setup and `macos-arm64` paths).

### 2. Implemented but Not Validated
- `tools/oracle_spike/01_position_accuracy.py` & `02_conventions_and_events.py`: Executed previously against an external scratch directory (`PANCH_SCRATCH`), but `01_position_accuracy.py` was modified after `results_01_position_accuracy.txt` was captured (missing `engine id` lines), `02` uses host-local timezone `.astimezone()`, and `02`'s Sankramana calculation mixes Moshier Sun + mean ayanamsa. `tools/requirements.txt` is referenced (`DESIGN_REVIEW.md` §4) but not created.

### 3. Partially Implemented (Mid-Edit Documentation Artifacts)
- **`docs/DATABASE_DESIGN.md`:** Header, holiday ER columns, `profile_key` name, and §3.3 prose were updated to Revision 2, while §1, §2 ER diagram (`CACHED_PANCHANGAM_RESULTS`, old `CALCULATION_PROFILES`, old `USER_PREFERENCES` with `SOLAR_TROPICAL`), §3.1 `NOT NULL` Muhurtham columns, and §3.2 unverified holiday citations remain stuck in Revision 1.
- **`docs/TECHNICAL_DESIGN.md`:** Added §4.3–4.6 (`DayLabelPolicy`, `Convention Registry`, `borderline`), updated Mermaid diagram and astronomy tree, but left stale `AstronomicalEngine` naming, `CalculationIsolatePool`, missing `de440s.bsp` in `assets/`, conflicting cache key (`L253`), uncleaned "verified" holiday citations (`L110–111`, `L336`), and SQLite-vs-Dart festival-rule contradiction (`L16` vs. `L198`).
- **`docs/IMPLEMENTATION_PLAN.md`:** Added Spike 0 and Release Gates, but left unfinished placeholder `crypto: ^3.0.x (verify)` (`L22`), duplicate project init (`L43` vs. `L53`), `"18 Drift tables"` (`L75`), `"sub-50ms"` (`L108`), and `"no hashing dependency"` (`L115`).
- **`docs/DESIGN_REVIEW.md`:** Strong audit, but cites `G1–G6` instead of `G1–G7` (§6) and omits Andhra Pradesh holidays and `1849–2150` range approval from §7.

### 4. Not Implemented
- **100% of Flutter/Dart application:** `pubspec.yaml`, `analysis_options.yaml`, `lib/main.dart`, `lib/app/`, `lib/core/`, `lib/domain/`, `lib/calculation/` (`EphemerisEngine`, `DE440sSpkEngine`, `SpkReader`, `AyanamsaSpec`, `HorizonSolver`, `CircularRootFinder`, `PanchangamCalculator`, `AmantaMonthResolver`, `SamvatsaraCalculator`, `AyanaRuthuvuResolver`, `MuhurthamCalculator`, `FestivalNirnayaEngine`, `SpecialFestivalSolvers`, `CalculationIsolate`), `lib/data/` (Drift tables, DAOs, seeders, caches, updater), `lib/features/` (all UI screens + debug inspector).
- **100% of Assets & Datasets:** `de440s.bsp`, `Noto Sans/Serif Telugu` fonts, bilingual master Telugu JSON, 150+ cities seed, 40+ festival rule definitions, primary-verified Indian/Telangana/**Andhra Pradesh** holiday datasets, and committed golden CSV fixtures.
- **100% of Tests & CI Scripts:** `test/unit/`, `test/integration/`, `test/reference/`, 16 KB ELF check script, dependency license audit script, and `VALIDATION_REPORT.md`.

### 5. Fundamentally Incorrect
- **Committed `docs/CALCULATION_ENGINE_EVALUATION.md` (Revision 1):** Moshier accuracy claims (`<0.1″` Sun, `<1–4 s` Tithi), fabricated `0 min` Ugadi benchmark, broken `libjme` sunrise flags, elevation dip on plateau cities, 4 KB `.so` packaging, and invented latency table.
- **Committed `docs/TECHNICAL_DESIGN.md` L212:** False "night of Jan 14, 2026" Makara Sankramana claim.
- **Uncommitted `docs/CALCULATION_ENGINE_EVALUATION.md` L89 (Revision 2 regression):** Off-by-one Amanta month formula `(R_start + 1) mod 12` and false equivalence to `R_end + 1` (breaks both 1-based month indexing and Adhika Masam).
- **Both Revisions `docs/DATABASE_DESIGN.md` L381 / L392:** `national_holidays` `UNIQUE (holiday_date, category, region_scope)` without `name_en` (fails on co-occurring same-day holidays).
- **Uncommitted `docs/DATABASE_DESIGN.md` L421:** `astro_event_cache` key containing nullable `ayanamsa_spec_id` without a non-null sentinel (breaks SQLite `UNIQUE` deduplication).

---

## 10. Missing Test Coverage

**Current Test Coverage:** **0%** (no `test/` directory exists). Below are concrete, mandatory test suites required before trusting any Panchangam output.

### 10.1 Spike 0 & Astronomical Oracle Tests (`test/unit/astronomy/`)
1. **Golden Position Accuracy (`G1`):** 2,000 stratified random TT instants across `1900–2100` (plus boundary dates `1849-12-26` and `2150-01-22`) comparing Dart `DE440sSpkEngine` apparent ecliptic Sun & Moon `(λ, β, distance, dλ/dt)` against Skyfield/DE440s golden CSV (`max ≤ 0.05″`).
2. **Syzygy & Sankramana Event Solver (`G2`):** 200 New/Full Moons and 24 Solar Sankramanas across multiple `AyanamsaSpec` variants (`Lahiri-Mean`, `Lahiri-True`, `True-Citra`, `KP`) within `≤ 2 s` of Skyfield.
3. **Horizon Events (`G3`):** Sunrise, Sunset, Moonrise, Moonset across 5 Indian cities (`Hyderabad, Vijayawada, Visakhapatnam, Chennai, Bengaluru`) + 2 diaspora cities (`Dallas`, `London` across DST transitions) × 40 dates covering solstices/equinoxes and skipped-moonrise days (`≤ 2 s` vs. Skyfield for matching `h0`).
4. **Edge & Error Tests:** Antipodal crossing test on `CircularRootFinder` (ensure no false root at `θ_target + 180°`); exact `0.0°`/`360.0°` float boundary tests for Tithi/Nakshatra/Yoga/Karana/Rashi indices; `OutOfRange` error tests for `1849-12-25` and `2150-01-23`; high-latitude polar day/night (`69.6° N` Tromsø) graceful handling; concurrent dual-isolate determinism (`G6`).

### 10.2 Telugu Calendar & Pancha Anga Unit Tests (`test/unit/panchangam/`, `test/unit/lunar_calendar/`)
1. **Complete Anga Tiling Invariants:** Over 365 consecutive days (e.g., 2026), verify contiguous non-overlapping spans with zero gaps for all 30 Tithis, 27 Nakshatras (+ 108 Padas), 27 Yogas, and all 60 half-tithi Karanas per lunation (verifying `Kimstughna`, 8× `Bava..Vishti`, `Shakuni`, `Chatushpada`, `Nagava`).
2. **Ayanamsa Invariance Property:** Verify Tithi and Karana transition timestamps are invariant (`< 10 ms`) when switching `AyanamsaSpec`, while Nakshatra, Yoga, and Sankramana shift deterministically.
3. **Kshaya & Vriddhi Tithi Cases:**
   - **Ugadi 2026 (`2026-03-19`, Hyderabad):** Kshaya Shukla Pratipada (`06:53:28 IST` Mar 19 → `04:52:48 IST` Mar 20, touching neither sunrise); test `DayLabelPolicy` outputs (`udaya` vs. `madhyahna` vs. festival override) and verify UI/model never emits `"Chaitra Amavasya"`.
   - A verified Vriddhi Tithi day (same Tithi touching two consecutive sunrises).
4. **Adhika & Kshaya Masam:**
   - **Adhika Jyeshtha 2026 (`2026-05-17` to `2026-06-15`)** followed by **Nija Jyeshtha (`2026-06-15` to `2026-07-14`)** — assert month index = `3` for both, `isAdhikaMasam = true/false`.
   - **Adhika Sravana 2023** & **Historical Kshaya Masam 1982–1983 (Pausha/Magha)** (within DE440s `1849–2150` range!) — verify dual-month detection and surrounding Adhika months.
5. **Samvatsara Rollover:** Pre-Ugadi `2026-03-18` (*39 Vishwavasu*) → Post-Ugadi `2026-03-20` (*40 Parabhava*); 1987 (*1 Prabhava*); 2027 (*41 Plavanga*); 2046→2047 (*60 Akshaya* → *1 Prabhava* wrap).
6. **Muhurtham Tests:** Verify Rahu/Yama/Gulika octants across all 7 weekdays, Tuesday night Durmuhurtham spanning past midnight, Brahma Muhurtham using previous night's $\text{SS}(D-1)$, and multi-Nakshatra day Varjyam/Amrita filtering (once primary sources are cited).

### 10.3 Festival *Nirnaya* Reference Tests (`test/unit/festival_rules/`, `test/reference/`)
1. **Multi-Year Festival Verification (2023–2028):** Ugadi (including 2026 Kshaya Pratipada), Sri Rama Navami (*Madhyahna*), Vinayaka Chavithi (*Madhyahna*), Durga Ashtami (*Saptami-vedha* rejection), Vijayadashami (*Aparahna + Shravana*), Atla Taddi (*Chandrodaya*), Deepavali (*Pradosha*), Maha Shivaratri (*Nishita*), Sri Krishna Janmashtami (Smarta vs. Vaishnava split year), Vaikuntha Ekadashi (0 occurrences in 2027, 2 occurrences in 2025: Jan 10 & Dec 30), Makara Sankranti 2024/2025/2026 (testing both rule-pack outcomes for 2026), Bathukamma 9-day alignment with Kshaya Tithi, and Adhika Jyeshtha 2026 festival exclusion (`NIJA_ONLY` vs. `BOTH`).
2. **Location-Boundary Tests:** Select dates where a Tithi crosses Sunrise between **Visakhapatnam (`83.22° E`)** and **Bengaluru (`77.59° E`)** (~22 min sunrise difference), and between **Hyderabad (`Asia/Kolkata`)** and **Dallas (`America/Chicago`, DST active vs. inactive)** — verify *Udaya Tithi* and festival date shift legitimately by location!
3. **Date-Boundary & Timezone Tests:** Leap day (`2024-02-29`), year rollover (`2025-12-31` → `2026-01-01`), US/EU spring-forward & fall-back DST days (`23h`/`25h` civil days), and pre-1945 India wartime DST (`1942–1945` `UTC+06:30` in IANA `Asia/Kolkata`!).

### 10.4 Database, Offline & Release Gate Tests (`test/integration/`)
1. **Schema Integrity:** Insert co-occurring same-date `national_holidays` (e.g., Jan 14 Sankranti + Pongal + Bihu); upsert identical geocentric events into `astro_event_cache` without duplicates; delete a custom `location` referenced by `calculation_profiles`; confirm `verification_status = 'UNVERIFIED'` rows are excluded from release queries.
2. **Offline Airplane-Mode Integration:** Cold launch with zero network, extract/verify `de440s.bsp` SHA-256 without RAM spike, query 1947 / 2000 / 2026 / 2050, switch cities, browse Month/Year grids, and search festivals/holidays.
3. **Release CI Gates:** `readelf -l` 16 KB alignment check on all `.so` inside release APK/AAB; automated dependency SPDX license audit.

---

## 11. Findings and Severity

**Summary Counts:** **4 CRITICAL · 6 HIGH · 3 MEDIUM · 1 LOW · 1 INFO** (15 total)

| ID | Severity | Origin | Affected Files & Lines | Summary |
| :--- | :--- | :--- | :--- | :--- |
| **F-01** | **CRITICAL** | Both | Repo root; `README.md:7` | Zero Flutter/Dart code, `pubspec.yaml`, or tests exist (Phase 1 docs only) |
| **F-02** | **CRITICAL** | Committed (retracted in Uncommitted) | Committed `docs/CALCULATION_ENGINE_EVALUATION.md:13–19,40,53,93–102,108,119–123`; Committed `docs/IMPLEMENTATION_PLAN.md:15` | Committed FFI engine fails Sun accuracy (7.1″ EMB defect), rise/set flags, thread safety, provenance, and Play 16 KB mandate |
| **F-03** | **CRITICAL** | Committed (partially cleaned in Uncommitted) | Committed `CALCULATION_ENGINE_EVALUATION.md:94–102`, `TECHNICAL_DESIGN.md:212,239–243,293`; Uncommitted `TECHNICAL_DESIGN.md:110–111,336`, `DATABASE_DESIGN.md:16,386–390` | Fabricated accuracy/performance claims & unverified secondary holiday citations (partially left uncleaned in uncommitted docs) |
| **F-04** | **CRITICAL** | **Uncommitted (Regression)** | Uncommitted `docs/CALCULATION_ENGINE_EVALUATION.md:89` | Off-by-one bug in Revision 2 Amanta lunar month formula (`(R_start + 1) mod 12`) and false equivalence to `R_end + 1` |
| **F-05** | **HIGH** | Uncommitted | Uncommitted `docs/CALCULATION_ENGINE_EVALUATION.md:68–82,109–113`; `docs/DESIGN_REVIEW.md` §5 | Custom pure-Dart DE440s pipeline omits frame bias, TDB−TT, GAST/ERA, equatorial/topocentric WGS-84 Moon math, and low-RAM asset extraction |
| **F-06** | **HIGH** | Uncommitted | Uncommitted `DATABASE_DESIGN.md:6,12,16,113,196–247,309–321,351,383–394,411–427`; `TECHNICAL_DESIGN.md:16,58–59,106–111,141,198,253`; `IMPLEMENTATION_PLAN.md:22,43,53,57,75–78,108,115`; `DESIGN_REVIEW.md` §6 | Half-migrated Revision 2 docs with direct schema, naming, cache-key, table-count, and `crypto` contradictions |
| **F-07** | **HIGH** | Both | `README.md:3`; `TECHNICAL_DESIGN.md:110–111,283,291,298,336`; `IMPLEMENTATION_PLAN.md:86`; `DATABASE_DESIGN.md:387` | Andhra Pradesh regional holidays completely missing from scope, assets, UI, and preferences |
| **F-08** | **HIGH** | Both | `DATABASE_DESIGN.md` committed `L22,212–228,381,417`; uncommitted `L22,218–234,392,421,431` | SQLite schema bugs: `national_holidays` UNIQUE collision, nullable `astro_event_cache` key, missing FK `ON DELETE`, undefined `dataset_versions` |
| **F-09** | **HIGH** | Both | `TECHNICAL_DESIGN.md:196–234,275–289`; `CALCULATION_ENGINE_EVALUATION.md:76,88–97` | Unresolved Telugu calendar & festival gaps: Kshaya Masam, Adhika Chaitra Ugadi, Smarta/Vaishnava split, Vedha rules, unverified Muhurthams, `1849–2150` date limit |
| **F-10** | **HIGH** | Both | `IMPLEMENTATION_PLAN.md` committed `L86–115`; uncommitted `L92–118` | Phase sequencing flaw: building entire UI in Phase 4 before worker isolate and event/day caching in Phase 5 |
| **F-11** | **MEDIUM** | Uncommitted | `tools/oracle_spike/01_position_accuracy.py:43–45` vs. `results_01:1`; `02_conventions_and_events.py:10,58–59,69`; `DESIGN_REVIEW.md` §2.1; `TECHNICAL_DESIGN.md:220` | Oracle spike hygiene & methodology flaws: 2026 Sankramana (`15:02:50`) computed with rejected Moshier + mean ayanamsa; script/output desync; unexplained 0.15″ JPL offset |
| **F-12** | **MEDIUM** | Both | Committed `CALCULATION_ENGINE_EVALUATION.md:136–151`; Uncommitted `L82,85`; `TECHNICAL_DESIGN.md:243` | Root-finder antipodal discontinuity, `360.0°` float-index clamping, civil-vs-Savana span flags, and polar GPS latitudes underspecified |
| **F-13** | **MEDIUM** | Both | `IMPLEMENTATION_PLAN.md:11–26`; `DESIGN_REVIEW.md` §4–5; `CALCULATION_ENGINE_EVALUATION.md:47–59,138`; `TECHNICAL_DESIGN.md:54,337` | Dependency/security gaps: deprecated `sqlite3_flutter_libs`, unverified versions, misstated `ephemeris_lite` license, overstated NAIF rule, checksum-only updater |
| **F-14** | **LOW** | Both | `DATABASE_DESIGN.md:11,346,407`; `.gitignore:1–56`; `DESIGN_REVIEW.md` §7 | Dangling `"Section 11"` references, uneven Telugu weekday abbrev `'మంగళ'`, `.gitignore` missing `venv/`/`*.bsp`, incomplete §7 open-items list |
| **F-15** | **INFO** | Uncommitted | `CALCULATION_ENGINE_EVALUATION.md` §1,§4,§5; `DESIGN_REVIEW.md` §6–7 | Strategic architecture note on pure-Dart DE440s vs. NAIF-permitted Sun/Earth/Moon subsetting and Play Asset Delivery |

---

### Detailed Findings

#### F-01 [CRITICAL] — No Implementation Code or Tests Exist Yet
- **Affected:** Repository root; `README.md:7`
- **Origin:** Both (Committed `954c9d2`, unchanged in Uncommitted)
- **Problem:** The repository contains only Markdown design documents and 4 Python oracle scripts. No Flutter project (`pubspec.yaml`, `lib/`, `test/`, `assets/`) has been initialized.
- **Why it matters:** None of the astronomical, calendrical, caching, or UI designs have been compiled or executed as Dart/Flutter code.
- **Recommended approach:** Reconcile the design specifications first, then initialize the minimal Flutter/Dart skeleton strictly for Spike 0 engine qualification before beginning Phase 2.

#### F-02 [CRITICAL] — Committed Primary Engine (`jpl_moshier_ephemeris_dart` Default Mode) Unsuitable for Production
- **Affected:** Committed `docs/CALCULATION_ENGINE_EVALUATION.md:13–19,40,53,75–82,93–102,108,119–123`; Committed `docs/IMPLEMENTATION_PLAN.md:15,37,50,140`
- **Origin:** Committed (`954c9d2`) — retracted in Uncommitted (`docs/DESIGN_REVIEW.md` R1–R8)
- **Problem:** Default Moshier mode produces up to `7.096″` solar longitude error (`results_01:3`), causing ±2.8 min Sankramana and 15.3 s Tithi errors (root cause: sinusoidal `std = 4.628″, max = 6.963″` vanishing at New Moon strongly indicates missing Earth-to-EMB lunar reflex). Furthermore, `jme_rise_trans` flags are broken (`HINDU_RISING`/`DISC_BOTTOM` error; `DISC_CENTER` equals upper limb), C state is process-global across isolates, Moshier's MIT grant is unverified upstream, and all shipped `.so` binaries are 4 KB-aligned.
- **Why it matters:** Google Play enforces **16 KB page-size alignment** for API 35+ apps starting **February 1, 2027**, which would block release; broken sunrise flags and 7″ solar errors undermine core Drik Ganita correctness.
- **Recommended approach:** Retain Revision 2's rejection of `jpl_moshier_ephemeris_dart` as the default engine. Only consider Fallback F1 (JPL mode) if Spike 0 fails AND after auditing C source, verifying Moshier/CALCEPH licenses, isolating global C state to a single worker isolate, bypassing `jme_rise_trans`, and rebuilding `.so` binaries with 16 KB alignment (`NDK r28+` / `-Wl,-z,max-page-size=16384`).

#### F-03 [CRITICAL] — Fabricated Verification/Benchmark Claims and Unverified Secondary Holiday Citations (Partially Uncleaned)
- **Affected:** Committed `CALCULATION_ENGINE_EVALUATION.md:94–102`, `TECHNICAL_DESIGN.md:212,239–243,293`, `DATABASE_DESIGN.md:375–379`; **Uncleaned in Uncommitted:** `TECHNICAL_DESIGN.md:110–111,336`, `DATABASE_DESIGN.md:16,386–390`, `IMPLEMENTATION_PLAN.md:108`
- **Origin:** Committed (`954c9d2`), partially cleaned in Uncommitted
- **Problem:** Committed Phase 1 falsely claimed `0 minutes` verified accuracy on Ugadi 2026, falsely claimed night-time 2026 Makara Sankramana, invented millisecond performance tables, and presented secondary web summaries of DoPT/Telangana G.O. notifications as verified primary data. While `DESIGN_REVIEW.md` retracted these, uncommitted `TECHNICAL_DESIGN.md:110–111,336` and `DATABASE_DESIGN.md:386–390` still quote the unverified G.O./DoPT numbers verbatim as "verified official datasets".
- **Why it matters:** Future developers or agents reading `TECHNICAL_DESIGN.md` or `DATABASE_DESIGN.md` directly will treat retracted claims and unverified government holiday numbers as authoritative.
- **Recommended approach:** Purge all unverified G.O./DoPT citations and retracted `< 2 ms` / `sub-50ms` performance numbers from every doc; enforce `verification_status = 'VERIFIED_PRIMARY'` backed by primary Gazette PDFs.

#### F-04 [CRITICAL] — Off-by-One Bug Introduced in Uncommitted Amanta Lunar Month Formula
- **Affected:** Uncommitted `docs/CALCULATION_ENGINE_EVALUATION.md:89`
- **Origin:** **Uncommitted (Revision 2 regression)**
- **Problem:** Line 89 writes: `Month index = (sidereal rashi of Sun at the start new moon, 0-based Mesha=0) + 1 mod 12 — Chaitra when the Sun is in Meena at the new moon (equivalently R_end+1)`. With 0-based `Meena = 11`, `(11 + 1) mod 12 = 0` (not `1 = Chaitra`), shifting every 1-based month (`1..12`) off by 1. Additionally, `R_end + 1` is 1-based and fails completely on Adhika months (for Adhika Jyeshtha 2026 where `R_start = R_end = 1` Vrishabha, `R_end + 1 = 2` Vaisakha instead of `3` Jyeshtha).
- **Why it matters:** Every single Telugu month name and lunar festival lookup in the application would be shifted by one month if implemented as written.
- **Recommended approach:** Fix the 1-based (`1=Chaitra .. 12=Phalguna`) formula to `MonthIndex = ((R_start + 1) mod 12) + 1` for both Nija (`(R_end - R_start) mod 12 == 1`) and Adhika (`R_end == R_start`) lunations, and explicitly specify the dual-month (*Yugma*) rule for Kshaya (`(R_end - R_start) mod 12 == 2`).

#### F-05 [HIGH] — Uncommitted Pure-Dart DE440s Reductions & Horizon Pipeline Omits Critical Astrometric Steps
- **Affected:** Uncommitted `docs/CALCULATION_ENGINE_EVALUATION.md:68–82,109–113`; `docs/DESIGN_REVIEW.md` §5
- **Origin:** Uncommitted (Revision 2)
- **Problem:** The 6-step reductions pipeline (`CALCULATION_ENGINE_EVALUATION.md:68–76`) omits: (1) explicit ICRS-to-J2000 frame bias `B` (~0.042″, nearly exhausting the `0.05″` G1 budget); (2) `TDB − TT` conversion for SPK evaluation; (3) Earth Rotation Angle (`ERA`) / Greenwich Apparent Sidereal Time (`GAST`) and true equatorial coordinates `(α, δ)` / true obliquity `ε`; (4) WGS-84 geodetic-to-geocentric observer vector subtraction and dynamic body semidiameter $s = \arcsin(R/d)$ required for Moonrise/Moonset (`G3 ≤ 2 s`); and (5) a low-RAM streaming mechanism to extract 32.7 MB `de440s.bsp` without Flutter's `rootBundle.load()` allocating 32 MB in RAM (`G5`).
- **Why it matters:** Without these steps, Spike 0 will fail Gates `G1`, `G3`, and `G5`, causing rework or premature abandonment of the pure-Dart engine.
- **Recommended approach:** Specify IAU 2006 Fukushima-Williams (which inherently incorporates frame bias `B`), IAU 2000B nutation, `TDB − TT`, `GAST`, true equatorial `(α, δ, d)` output alongside ecliptic `(λ, β, d)`, full topocentric WGS-84 Moon vectors with dynamic semidiameter, and Android `AssetManager` streaming (or Play Asset Delivery / NAIF-attributed subsetting) before coding Spike 0.

#### F-06 [HIGH] — Partially Edited Revision 2 Documents Contain Internal Contradictions
- **Affected:** Uncommitted `DATABASE_DESIGN.md:6,12,16,113,196–247,309–321,351,383–394,411–427`; `TECHNICAL_DESIGN.md:16,58–59,106–111,141,198,253`; `IMPLEMENTATION_PLAN.md:22,43,53,57,75–78,108,115`; `DESIGN_REVIEW.md` §6
- **Origin:** Uncommitted (Revision 2)
- **Problem:** Claude stopped before completing the Revision 2 sweep across all 4 core docs, leaving outdated Revision 1 ER diagrams (`CACHED_PANCHANGAM_RESULTS`, `SOLAR_TROPICAL`, old `CALCULATION_PROFILES`), `NOT NULL` constraints on disabled Muhurtham columns, mismatched cache keys (`TECHNICAL_DESIGN.md:253` vs. `DATABASE_DESIGN.md:411–419`), conflicting `crypto` claims and unfinished `^3.0.x (verify)` placeholder, naming drift (`EphemerisEngine` vs. `AstronomicalEngine`), gate count mismatch (`G1–G6` vs. `G1–G7`), table count drift (`18` vs. `20`), missing `de440s.bsp` in the directory tree, duplicate Flutter initialization steps, and contradictory SQLite vs. Dart ownership of festival rules.
- **Why it matters:** Contradictory specs directly cause schema/interface bugs when implementation begins.
- **Recommended approach:** Perform a single reconciliation pass over all 5 Markdown docs so there is one consistent source of truth before committing Revision 2 or starting Spike 0.

#### F-07 [HIGH] — Andhra Pradesh Regional Holidays Omitted Across Entire Architecture and Roadmap
- **Affected:** `README.md:3`; `TECHNICAL_DESIGN.md:110–111,283,291,298,336`; `IMPLEMENTATION_PLAN.md:86`; `DATABASE_DESIGN.md:387`
- **Origin:** Both (Committed `954c9d2`, unresolved in Uncommitted)
- **Problem:** Although the product explicitly requires **"Telangana and Andhra Pradesh regional holidays"**, only Indian National/Central and Telangana (`TG`) holidays are designed, seeded, filtered in UI, or mentioned in the roadmap (`AP` appears only as a 2-letter hint in `DATABASE_DESIGN.md:176`). `user_preferences` has no `selected_state_code` setting.
- **Why it matters:** Leaves half of the core Telugu-speaking target audience (Andhra Pradesh) without regional holiday support.
- **Recommended approach:** Add primary-verified AP GAD holiday datasets (`assets/data/holidays/andhra_pradesh_*.json`), add `selected_state_code` (`TG | AP | BOTH`) to `user_preferences` and Holiday Explorer filters, and add AP Gazette sourcing to open items.

#### F-08 [HIGH] — SQLite Schema Defects (`national_holidays` UNIQUE Collision, Nullable `astro_event_cache` Key, Missing FK Delete Actions & `dataset_versions`)
- **Affected:** `DATABASE_DESIGN.md` committed `L22,212–228,381,417`; uncommitted `L22,218–234,392,421,431`
- **Origin:** Both (`national_holidays` UNIQUE, FK delete, `dataset_versions` from Committed; nullable `astro_event_cache` key from Uncommitted)
- **Problem:** (1) `UNIQUE (holiday_date, category, region_scope)` on `national_holidays` omits `name_en`, breaking same-date DoPT holidays; (2) `astro_event_cache` uses nullable `ayanamsa_spec_id` inside its key, breaking SQLite `UNIQUE` deduplication (`NULL != NULL`); (3) `CALCULATION_PROFILES.location_id` lacks `ON DELETE SET NULL` / `CASCADE` under `PRAGMA foreign_keys = ON`; (4) `dataset_versions` has no table schema.
- **Why it matters:** Will cause runtime SQLite constraint errors, silent duplicate cache rows, and crashes when users delete custom locations.
- **Recommended approach:** Add `name_en` (or `holiday_code`) to `national_holidays` UNIQUE index; replace `NULL` with `'NONE'` sentinel in `astro_event_cache` composite PK; set `ON DELETE SET NULL` on `calculation_profiles.location_id` (preserving lat/lon snapshots); formally specify `dataset_versions` in the ER diagram and Section 3.

#### F-09 [HIGH] — Unresolved Telugu Calendar, Festival *Nirnaya*, and Historical Date-Range Gaps
- **Affected:** `TECHNICAL_DESIGN.md:19,196–234,275–289`; `CALCULATION_ENGINE_EVALUATION.md:76,88–97`; `DATABASE_DESIGN.md:196–211`
- **Origin:** Both (Committed `954c9d2`, partially addressed in Uncommitted)
- **Problem:** Missing specifications for: (1) Kshaya Masam dual-month (`Yugma`) storage and festival relocation; (2) Adhika Chaitra Ugadi / Samvatsara boundary; (3) Smarta vs. Vaishnava convention (Ekadashi, Janmashtami, Rama Navami) in DB and Convention Registry; (4) Durga Ashtami (*Saptami-vedha* + *Sandhi Puja*) and Subrahmanya Shashti rules; (5) configurable `ARUNODAYA` (`96 min` vs. `2/15 Ratrimana`) and `PURVAHNA` (`1/3` vs. `1/5`); (6) primary sources for 7 of 10 Muhurthams; (7) Purnimanta festival/Adhika semantics beyond display relabeling; and (8) stakeholder approval of DE440s `1849–2150` historical/future bounds.
- **Why it matters:** These rules govern the exact dates users see on major Telugu festivals and historically important dates; leaving them ambiguous leads to subtle calendrical defects.
- **Recommended approach:** Document explicit decision rules and primary citations for each item in the Convention Registry and resolve human decisions (`DESIGN_REVIEW.md` §7) before Phase 3.

#### F-10 [HIGH] — Roadmap Sequencing Flaw: Consumer UI Built in Phase 4 Before Worker Isolate & Caching in Phase 5
- **Affected:** `IMPLEMENTATION_PLAN.md` committed `L86–115`; uncommitted `L92–118`
- **Origin:** Both
- **Problem:** Phase 4 builds Home, Monthly Grid (31 days), Yearly Grid (365 days), and Festival Explorer before `CalculationIsolate` and `astro_event_cache` / `day_cache` are wired in Phase 5.
- **Why it matters:** Under Revision 2's own cost estimates (tens of ms/day cold, tens of seconds for yearly brute-force festivals), Phase 4 UI screens will freeze the UI thread and force repository refactoring in Phase 5.
- **Recommended approach:** Wire `CalculationIsolate` and `astro_event_cache` / `day_cache` at the end of Phase 2 / Phase 3 (before Phase 4 UI).

#### F-11 [MEDIUM] — Oracle Spike Methodology & Script/Output Reproducibility Issues
- **Affected:** `tools/oracle_spike/01_position_accuracy.py:43–45` vs. `results_01:1`; `02_conventions_and_events.py:10,58–59,69`; `results_03:3–4`; `DESIGN_REVIEW.md` §2.1; `TECHNICAL_DESIGN.md:220`
- **Origin:** Uncommitted (Revision 2)
- **Problem:** (1) `02_conventions_and_events.py:58–59` measured 2026 Makara Sankramana (`15:02:50 IST`) using the rejected Moshier Sun (~2.3 min EMB error on Jan 14, 2026) and mean ayanamsa, yet Revision 2 quotes that figure without qualification; (2) `results_01` is out of sync with `01_position_accuracy.py:43–45`; (3) `02` uses host-local `.astimezone()` and brittle relative `exec()`; (4) `tools/requirements.txt` does not exist; (5) `results_03` shows an unexplained `0.1465″` JPL-mode offset vs. Skyfield.
- **Why it matters:** The oracle toolchain will generate the committed golden CSVs for Spike 0; any subtle timezone, frame, or engine-mode mistake in the oracle scripts corrupts the ground-truth baseline.
- **Recommended approach:** Build a clean, self-contained golden-fixture generator for Spike 0 using Skyfield + DE440s exclusively (explicit UTC / `Asia/Kolkata` timezone, pinned `tools/requirements.txt`, documented reduction model explaining the `0.15″` difference).

#### F-12 [MEDIUM] — Numerical & Geographic Edge Cases Underspecified
- **Affected:** Committed `CALCULATION_ENGINE_EVALUATION.md:136–151`; Uncommitted `L82,85`; `TECHNICAL_DESIGN.md:243`
- **Origin:** Both
- **Problem:** (1) `CircularRootFinder` lacks explicit guard against the `±180°` wrap discontinuity; (2) angular division formulas lack `360.0°` float-boundary clamping; (3) `continuesFromPreviousDay` / `spansIntoNextDay` mixed civil midnight with sunrise in Revision 1 and were dropped without replacement in Revision 2; (4) GPS coordinates above `|lat| > 66°` (polar day/night) lack defined runtime error/fallback handling.
- **Why it matters:** Causes rare but severe bugs (false roots, index-out-of-bounds crashes, misleading UI badges, polar crash for diaspora travelers).
- **Recommended approach:** Specify signed continuous-unwrapped bracketing (`|Δf| < 180°`), modular index clamping, explicit Savana-day vs. civil-day span semantics, and `HorizonEventStatus.polarContinuousDay/Night` states.

#### F-13 [MEDIUM] — Dependency Verification, License Accuracy, and Dataset Updater Security Gaps
- **Affected:** `IMPLEMENTATION_PLAN.md:11–26`; `DESIGN_REVIEW.md` §4–5; `CALCULATION_ENGINE_EVALUATION.md:47–59,138`; `TECHNICAL_DESIGN.md:54,337`
- **Origin:** Both
- **Problem:** (1) `sqlite3_flutter_libs` is deprecated/legacy — transitive native SQLite sourcing via `drift_flutter` must be checked for 16 KB alignment; (2) no `pubspec.yaml` exists, leaving exact versions unverified; (3) `ephemeris_lite` is `MPL-2.0` on pub.dev, not `Apache-2.0`; (4) NAIF rules actually allow kernel modification with re-attribution (overstated in Rev 2); (5) `OptionalDatasetUpdater` promises signature validation (`TECHNICAL_DESIGN.md:54`) but only verifies a SHA-256 checksum (`L337`).
- **Why it matters:** Prevents surprise build failures, Play Store rejections, license audit mistakes, or tampered holiday dataset updates.
- **Recommended approach:** Pin real resolved versions in Spike 0 `pubspec.yaml`, run automated license + `readelf` 16 KB scripts, and either add Ed25519 signature verification (pinned public key) to `OptionalDatasetUpdater` or remove the "Signature" claim.

#### F-14 [LOW] — Minor Documentation, Telugu Abbreviation, and `.gitignore` Hygiene Issues
- **Affected:** `DATABASE_DESIGN.md:11,346,407`; `.gitignore:1–56`; `DESIGN_REVIEW.md` §7
- **Origin:** Both
- **Problem:** Dangling `"Section 11"` references in `DATABASE_DESIGN.md`; Tuesday Telugu abbreviation `'మంగళ'` (3 syllables) inconsistent with 1-syllable `'సో, బు, గు, శు, శ, ఆ'` (use `'మం'`); `.gitignore` missing `venv/`, `.venv/`, `__pycache__/`, `*.bsp`; `DESIGN_REVIEW.md` §7 omits AP holidays and `1849–2150` date range from open human decisions.
- **Why it matters:** Improves clarity, calendar grid alignment, and prevents accidentally committing 32.7 MB `.bsp` files or Python virtualenvs.
- **Recommended approach:** Clean up during the documentation reconciliation pass before committing.

#### F-15 [INFO] — Pure-Dart DE440s Packaging & Size Optimization Option
- **Affected:** `CALCULATION_ENGINE_EVALUATION.md` §1,§4,§5; `DESIGN_REVIEW.md` §6–7
- **Origin:** Uncommitted (Revision 2)
- **Observation:** Revision 2's pure-Dart `EphemerisEngine` over JPL DE440s is an excellent long-term architectural bet (zero custom C/JNI/ABI/16 KB headaches, full isolate safety, sub-arcsecond accuracy) **once Spike 0 passes `G1–G7`**. If the 32.7 MB unmodified `de440s.bsp` size becomes an obstacle for APK distribution (without Play Asset Delivery), official NAIF rules permit generating a Sun/EMB/Earth/Moon-only SPK subset (~2–4 MB for 1900–2100) provided NASA/JPL/NAIF producer attribution is replaced with the project's own modification notice. Alternatively, shipping unmodified `de440s.bsp` via Play Asset Delivery preserves direct NAIF SHA-256 verification.

---

## 12. Recommended Action Plan

### Stage 1: Must Fix Before Further Development (Pre-Spike 0)
1. **Reconcile & Commit Revision 2 Documentation (`F-03`, `F-04`, `F-06`, `F-14`):**
   - Fix the off-by-one Amanta lunar month formula in `CALCULATION_ENGINE_EVALUATION.md:89` (`((R_start + 1) mod 12) + 1`) and specify Kshaya Masam dual-month rules.
   - Synchronize `DATABASE_DESIGN.md` ER diagram with §3.3 (`day_cache`, `astro_event_cache` with `'NONE'` sentinel, `dataset_versions`, updated `CALCULATION_PROFILES`/`USER_PREFERENCES`, nullable Muhurtham columns until sourced, `national_holidays` UNIQUE key including `name_en`, FK `ON DELETE SET NULL`).
   - Purge all unverified DoPT/Telangana G.O. numbers and retracted `< 2 ms`/`sub-50ms` metrics across `TECHNICAL_DESIGN.md`, `DATABASE_DESIGN.md`, and `IMPLEMENTATION_PLAN.md`; standardize interface name (`EphemerisEngine`), gate count (`G1–G7`), `crypto` version, and `de440s.bsp` asset location.
   - Add **Andhra Pradesh** regional holiday requirements, `selected_state_code`, and **Smarta/Vaishnava** preference to the spec (`F-07`, `F-09`).
   - Add `venv/`, `__pycache__/`, and `*.bsp` to `.gitignore`.
2. **Resolve Open Product Decisions (`F-09`, `F-15`):**
   - Select the target reference Telugu Panchangam (TTD / Rashtriya Panchang / Telangana local) to anchor default conventions (`SunriseConvention`, `AyanamsaSpec` mean vs. true, `DayLabelPolicy`, Makara Sankranti pack).
   - Confirm whether `1849–2150` (DE440s) satisfies the "Historical and future date lookup" requirement.
   - Decide `de440s.bsp` delivery strategy (Play Asset Delivery vs. bundled unmodified 32.7 MB vs. NAIF-attributed Sun/Earth/Moon subset).
   - Select primary authoritative text/almanac sources for Varjyam, Amrita Kalam, Durmuhurtham, Pradosha, Brahma, and Abhijit Muhurtham tables.

### Stage 2: Must Fix Before Calculation Validation (Spike 0 & Phase 2–3)
1. **Complete the Astrometric Reductions & Horizon Spec (`F-05`, `F-12`):**
   - Explicitly specify IAU 2006 Fukushima-Williams precession (including ICRS frame bias `B`), IAU 2000B nutation, `TDB − TT`, `GAST`, true equatorial `(α, δ, d)` output, WGS-84 topocentric Moon vectors + variable angular semidiameter, antipodal-safe `CircularRootFinder`, `360°` index clamping, and polar latitude handling.
2. **Execute Spike 0 Qualification (`G1–G7`) (`F-01`, `F-05`, `F-11`, `F-13`):**
   - Initialize Flutter/Dart project skeleton (`pubspec.yaml` verified with `flutter pub get`), build clean Skyfield/DE440s golden CSV generator (pinned `tools/requirements.txt`), implement `SpkReader` + `DE440sSpkEngine` + `HorizonSolver`, verify streaming extraction of `de440s.bsp` without 32 MB RAM spike, verify `drift_flutter` / `sqlite3` `.so` 16 KB ELF alignment, and pass all 7 gates (`G1–G7`) before committing to Phase 2.
3. **Resequence Isolate & Caching Before UI (`F-10`):**
   - Move `CalculationIsolate` and two-level caching (`astro_event_cache` + `day_cache`) into Phase 2/3 so Phase 4 UI is built against the real async cached architecture from day one.

### Stage 3: Must Fix Before Release
1. **Primary-Source Data Verification (`F-03`, `F-07`, `F-09`):**
   - Transcribe Indian Central (DoPT), Telangana (GAD), and **Andhra Pradesh (GAD)** holiday datasets strictly from primary Gazette PDFs with `source_url`, `source_retrieved_utc_ms`, and `verification_status = 'VERIFIED_PRIMARY'`.
   - Complete multi-city (`Hyderabad, Vijayawada, Visakhapatnam, Chennai, Bengaluru` + diaspora) 30+ date & multi-year festival validation (`VALIDATION_REPORT.md`).
2. **Security, Licensing & Play Store Compliance Gates (`F-02`, `F-13`):**
   - Add Ed25519 signature verification (pinned public key) to `OptionalDatasetUpdater` or scope it strictly to authenticated static releases.
   - Run automated CI release gates: `readelf -l` 16 KB alignment verification on release APK/AAB, full transitive SPDX license audit, NAIF acknowledgement + `de440s.bsp` SHA-256 + `Noto Telugu` OFL notice in Licenses screen, and formal counsel review prior to commercial publication.

### Stage 4: Future Enhancements
- Implement `Surya Siddhanta` / `Vakya` `CalculationTradition` adapters alongside Drik Ganita.
- Add full Purnimanta calendar mode (including Purnimanta Adhika Masam splitting and Purnimanta festival rule mappings, not just display relabeling).
- Add Jovian (*Brihaspati*) Samvatsara scheme option and optional extended ephemeris (e.g., DE441 subset) if pre-1849 / post-2150 historical dates are requested.

---

## 13. Final Verdict

1. **Is the committed implementation architecturally sound?**  
   **Partially (High-Level Layering Only) — NO as a buildable calculation architecture.** First, there is no actual code committed — only Phase 1 architecture documents (`954c9d2`). While the 5-layer Clean Architecture and Drift/UTC-ms design are conceptually sound, the committed design is **not acceptable to build from** due to a flawed primary ephemeris choice (`jpl_moshier_ephemeris_dart` Moshier mode with 7.1″ solar error, broken sunrise flags, process-global C state, and 4 KB `.so` files failing Google Play's Feb 2027 16 KB mandate), fabricated accuracy/performance claims, an incorrect Makara Sankramana explanation, a `national_holidays` SQLite UNIQUE bug, missing Andhra Pradesh holidays, and Phase 4/5 isolate-caching mis-sequencing.

2. **Are the current uncommitted changes improvements?**  
   **Yes in strategic direction and engineering honesty, but NOT safe to commit as-is without cleanup.** Claude's Revision 2 (`docs/DESIGN_REVIEW.md` + `tools/oracle_spike/`) made an objectively huge improvement by empirically exposing Revision 1's errors against JPL DE440s, introducing `DayLabelPolicy`, Convention Registry, `borderline` flags, event-level caching, primary-source holiday/Muhurtham provenance, and Spike 0 gates (`G1–G7`). However, the uncommitted diff is **unfinished and introduces a critical off-by-one Amanta month bug (`CALCULATION_ENGINE_EVALUATION.md:89`)**, a nullable SQLite cache-key bug (`DATABASE_DESIGN.md:421`), and extensive cross-document contradictions.

3. **Did Claude leave any incomplete or potentially broken work?**  
   **Yes — clearly and verifiably.** Evidence includes: half-updated `DATABASE_DESIGN.md` (old ER diagram contradicting §3.3 prose and `NOT NULL` on disabled Muhurtham columns), uncleaned "verified" holiday citations in `TECHNICAL_DESIGN.md:110–111,336` and `DATABASE_DESIGN.md:386–390`, unfinished placeholder `crypto: ^3.0.x (verify)` in `IMPLEMENTATION_PLAN.md:22`, stale `"no hashing dependency"` notes, naming drift (`EphemerisEngine` vs. `AstronomicalEngine`), gate count mismatch (`G1–G6` vs. `G1–G7`), script/output desync in `tools/oracle_spike/01_position_accuracy.py`, and the off-by-one Amanta month regression.

4. **Is the astronomical calculation approach reliable?**  
   - **Committed approach (`libjme` Moshier default):** **No — unreliable** (measured 7.1″ Sun error / ±2.8 min Sankramana drift, broken rise/set flags, 4 KB `.so` blocker).
   - **Uncommitted approach (own pure-Dart `DE440sSpkEngine` + `HorizonSolver`):** **Promising and potentially observatory-grade, but currently unimplemented and under-specified.** It will be reliable **only if** the missing astrometric steps (ICRS frame bias, `TDB − TT`, `GAST/ERA`, true equatorial output, WGS-84 topocentric Moon parallax + dynamic semidiameter, antipodal-safe root finder) are added and Spike 0 passes Gates `G1–G7` against Skyfield/DE440s.

5. **Are Telugu calendar and festival rules implemented correctly?**  
   **Neither implemented nor fully specified.** Zero Dart code exists. Conceptually, the *Kala-vyapti* Nirnaya DSL and `DayLabelPolicy` are well-founded, **but**: (a) uncommitted `CALCULATION_ENGINE_EVALUATION.md:89` broke the Amanta lunar month formula by 1; (b) Kshaya Masam dual-month assignment, Adhika Chaitra Ugadi, Smarta vs. Vaishnava rules, Durga Ashtami *Saptami-vedha* / *Sandhi Puja*, and 7 of 10 Muhurtham tables lack complete verified specifications; and (c) Andhra Pradesh regional holidays are missing entirely.

6. **Are there licensing or commercial distribution risks?**  
   - **Committed design:** **Yes (CRITICAL/HIGH risks)** — `jpl_moshier_ephemeris_dart` has unverified upstream Moshier MIT provenance + 4 KB `.so` Play Store rejection risk (Feb 1, 2027); Swiss Ephemeris free tier is **AGPL-3.0** (incompatible with closed-source commercial apps without paying Astrodienst).
   - **Uncommitted Revision 2 design:** **Significantly lower risk and commercially viable**, using own Dart code + NASA/JPL `de440s.bsp` (redistribution permitted under NAIF rules) + MIT/BSD/Apache-2.0 Dart packages + SIL OFL-1.1 fonts. Remaining checks: verify exact `pubspec.lock` transitive licenses and `sqlite3`/`drift_flutter` 16 KB ELF alignment in Spike 0, ensure original/public-domain festival prose, and obtain formal legal review before commercial launch.

7. **What should be the next three engineering tasks?**  
   1. **Reconcile and finalize Revision 2 documentation** (fix `F-04` Amanta month bug, sync `DATABASE_DESIGN.md` ER/DDL with §3.3, fix `national_holidays` UNIQUE and `astro_event_cache` NULL keys, purge uncleaned holiday/benchmark claims, add Andhra Pradesh holidays + Smarta/Vaishnava config, and lock open product decisions on target almanac, `1849–2150` range, and primary Muhurtham sources).
   2. **Complete the astrometric specification and execute Spike 0 (`G1–G7`)** (scaffold minimal Flutter/Dart project, verify `flutter pub get` + transitive SQLite 16 KB alignment, generate clean Skyfield/DE440s golden CSVs, implement `SpkReader` + full `DE440sSpkEngine` with frame bias/TDB/GAST + WGS-84 topocentric `HorizonSolver`, and benchmark streaming `de440s.bsp` access).
   3. **Build and validate the pure-Dart Panchangam + Telugu Lunar Calendar + Worker Isolate/Cache core** (move `CalculationIsolate` + `astro_event_cache` + `day_cache` ahead of UI, pass all Pancha Angas, Kshaya/Adhika Masam, Ugadi 2026 Kshaya Pratipada, multi-city, and festival *Nirnaya* tests before writing consumer UI).

8. **Is the project ready for UI development, or should the calculation engine be addressed first?**  
   **The calculation engine MUST be addressed first — the project is nowhere near ready for UI development.** No Flutter project, ephemeris engine, calendar solver, or verified dataset exists yet, and Spike 0 must first prove that the pure-Dart DE440s engine meets accuracy (`G1–G3`), performance (`G4`), packaging/16 KB (`G5`), and isolation (`G6`) gates before Phase 2–3 calculation engines and Phase 4 UI are built on top of it.
