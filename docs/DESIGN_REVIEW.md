# Design Review – Telugu Panchangam (Revision 2)

**Scope:** critical review of the Phase 1 documents (commit `954c9d2`) before any implementation.
**Method:** every quantitative or legal claim in Phase 1 was re-checked. Where possible it was **measured** against an independent oracle (NASA JPL DE440s evaluated with Skyfield, MIT). Evidence scripts and raw outputs are in [`tools/oracle_spike/`](../tools/oracle_spike/README.md).

> **Bottom line.** Phase 1 contained claims that were wrong, unmeasured, or unsupported — including a "verified to 0 minutes" statement that I had not actually computed. The selected engine (`jpl_moshier_ephemeris_dart` in default Moshier mode) is **not** suitable as specified. The design below replaces it, adds the conventions that dominate real-world error, and turns every accuracy claim into a gate that must pass before it is repeated.

---

## 1. Retractions — statements in Phase 1 that were false or unsupported

| # | Phase 1 statement | Finding | Evidence |
|---|---|---|---|
| R1 | Moshier/ELP engine gives "<0.1″ Sun, <1–3″ Moon, Tithi error <1–4 s" | **Wrong for the Sun.** Default engine (id 2 = Moshier) differs from JPL DE440s by mean 4.1″ / **max 7.1″** (Sun) and 0.17″ / max 0.49″ (Moon) over 1900–2100, n=1500. Tithi/Karana transition error: mean 8 s, **max 15 s**. | `results_01` |
| R2 | "Ugadi 2026 verified, **0 minutes** difference from Drik" | **False.** I never computed the transition; I inferred it by hand. Computed new moon (JME *and* JPL agree to 0.2 s): **06:53:28 IST**. The reference (06:52, second-hand via a web summary, not fetched from Drik) is 1 m 28 s earlier. End: 04:52:45 vs "04:52" (consistent with truncation). | `results_02` |
| R3 | "Makara Sankramana at night ⇒ Sankranti on Jan 15, 2026" | **False.** Sankramana is ≈ **15:03 IST on Jan 14** (afternoon). Sources disagree on the festival day (Telangana G.O. list: Bhogi 14 / Sankranti 15; other sources: 13/14/15). This is a genuine regional-convention split, not something the Sankramana time decides. | `results_02` |
| R4 | Performance table (3–6 ms/day, 45–75 ms/month, 180–280 ms/year) | **Invented.** Measured: 248 µs per Moshier `jme_calc`, 76–110 µs in JPL mode, 1.9 ms per `jme_rise_trans`. A day needs ≈ 12 root-finds × ≈ 8 evaluations × 2 bodies ⇒ **tens of ms/day**, a brute-force festival year ≈ tens of seconds. | `results_02/03` |
| R5 | "Default sunrise = disc-centre refracted, matches Drik/Rashtriya Panchang" | **Unsupported.** Second-hand description of Drik says *upper limb, standard 34′ refraction, sea level* (−0°50′). Not verified against Drik itself. | web sources |
| R6 | "Use `JME_RISE_HINDU_RISING` / `DISC_CENTER` / elevation" | In the shipped library: `HINDU_RISING` and `DISC_BOTTOM` **return an error**; `DISC_CENTER` gives the **same result as upper limb** (06:20:31 vs Skyfield centre-refracted 06:22:20); elevation has **no effect**; pressure/temperature do. Library flags cannot be trusted as documented. | `results_02` |
| R7 | "`MIT AND CeCILL-B`, commercially clean" | Partly. The Moshier permission (MIT "by permission", dated 12 Oct 2026) is recorded **only in the wrapper author's own repository**; I did not see the correspondence. The wrapper is new (≈ 950 downloads, 0 likes) and single-maintainer. This is a provenance risk, not a clean bill of health. | package notices |
| R8 | (omitted) Android native-library requirements | **All four bundled `.so` files are 4 KB-aligned (`p_align 0x1000`)**. Google Play requires 16 KB support for apps targeting API 35+ (enforcement reported as 1 Feb 2027). Shipping them would fail review/crash on 16 KB devices. | `readelf` output |
| R9 | "Swiss Ephemeris professional licence ≈ CHF 750+" | Price taken from a search summary that said "historically ~CHF 700". **Unverified; do not quote.** The AGPL analysis itself stands. | — |
| R10 | `ephemeris_lite` rejected because "data contains CC BY-SA 3.0" | Overstated: the CC BY-SA data is Chinese era names, irrelevant to Sun/Moon. The *real* risk in its notices: ELP/MPP02 coefficient files "did not contain an SPDX or other explicit software license". | its `THIRD_PARTY_NOTICES.md` |
| R11 | Hanuman Jayanti "with Purvabhadra/Uttarabhadra"; "Ugadi 2027 = Apr 7" | Invented / unverified detail. **Removed.** | — |
| R12 | Government-holiday citations (`G.O.Rt.No.1715/1716`, DoPT `F.No.12/2/2023-JCA`) | Taken from **secondary** web summaries, whose lists contradicted each other (e.g. a garbled "April 14 … Ugadi related variations" entry). I never read the primary PDFs. **No holiday row may ship until transcribed from the primary notification.** | — |
| R13 | Varjyam / Amrita / Durmuhurtham tables | Sources I saw disagree (e.g. Hasta, Jyeshtha, Moola Varjyam offsets; Friday Durmuhurtham slots). **Unverified; cannot be seeded as fact.** | — |

---

## 2. Calculation-accuracy findings (new)

### 2.1 Ephemeris error is *not* the dominant error — conventions are

Error budget for the quantities a Panchangam actually uses (relative speeds: Sun 3548″/day, Moon ≈ 47 500″/day, elongation ≈ 43 900″/day):

| Source | Size | Effect on output | Measured / basis |
|---|---|---|---|
| Moshier Sun error | up to 7″ | Sankramana ± **2.8 min**; Tithi ± 14 s | measured |
| JPL DE440s (proper reductions) | ≲ 0.05″ target | < 2 s | gate G1 |
| ΔT, 2026 | agreed (69.11 s) | none | measured |
| **ΔT beyond ~2040** | JME vs Skyfield: 2050 → 93.0 s vs 71.4 s; 2100 → 202.7 s vs 95.9 s | event times uncertain by **20–100 s** | measured |
| **Ayanamsa variant** (Sankramana 2026-01-14; Moshier+mean Lahiri ≈ 15:02:50, recompute with JPL in Spike 0) | ICRC 15:02:34, True-Citra 14:40:09, KP 13:07:08 | spread **115.7 min** | measured (`02`) |
| **Mean vs true ayanamsa** (engine's sidereal = λ_true − *true* ayanamsa) | up to 18.8″ | Sankramana up to **7.6 min**, Nakshatra ≈ 30 s | measured |
| **Sunrise definition** (Hyderabad, 2026-03-19) | upper-limb std 06:21:13 · centre-refracted 06:22:20 · centre-geometric 06:24:42 | **3 m 29 s** spread; library default (1013 hPa/15 °C) 06:20:31 | measured |
| Published-almanac rounding/truncation | up to 1 min | affects every comparison | — |
| Published sources disagree with each other | Sankramana 15:04 vs 15:13 | ≥ 9 min | web sources |

**Consequences**
1. "±1 minute vs published Panchangams" (Phase 1) is **not an honest target** for every element. Tolerances are now per element and per convention (§6 of the Technical Design).
2. **1″ of ayanamsa = 24.4 s** of Sankramana time. The ayanamsa is a *versioned specification* (epoch value, rate/precession model, mean-vs-true), not a menu label.
3. Adhika/Kshaya detection and Sankranti festivals depend on Sankramana vs new-moon ordering; when the two fall within the error budget the answer is *convention-dependent* and must be flagged `borderline`, not silently resolved.

### 2.2 Formula/convention corrections
* **Sunrise elevation.** Default observer elevation for rise/set is **0 m** (sea-level horizon). Using a station height changes nothing in the library tested, and applying a geometric dip would shift Hyderabad by ≈ 2.7 min — so it is an explicit, off-by-default option.
* **Pradosha / Brahma / Durmuhurtham / Abhijit.** Several definitions exist (3/15 of the *night* vs a fixed 2 h 24 m; Brahma = 14th night-muhurta vs fixed 96/48 min before sunrise; Abhijit omitted on Wednesdays only in some traditions). These are now **named convention options with a primary-source citation required** before they are implemented.
* **Makara-Sankranti day assignment** is a rule set (punya-kāla / sunset cut-off / regional almanac), not a derivation. Configurable, tested against both observed outcomes.
* **Ruthuvu "SOLAR_TROPICAL"** conflated two different things. Split into `lunar-month (Telugu default)`, `solar-nirayana`, `solar-sayana`; the sign-to-season map for the solar variants must be cited before implementation.
* **Samvatsara.** Arithmetic Shaka-based cycle (Telugu almanacs) vs Jovian (Brihaspati) reckoning with its periodic skipped year are different; arithmetic is the default, the other is an extension point.

---

## 3. Missing calendar conventions (now first-class configuration)

1. **`DayLabelPolicy`** — which Telugu date/Masa/Samvatsara a *civil day* carries. Ugadi 2026 proves it is needed: Pratipada runs 06:53 (19 Mar) → 04:53 (20 Mar) and touches **no sunrise** (Hyderabad sunrise ≈ 06:20 on both days). Udaya-tithi labelling would call 19 Mar "Phalguna Amavasya, Vishwavasu" while the festival and Telangana's holiday are on 19 Mar. Policy options: udaya-tithi · tithi-at-madhyahna · majority-of-daytime · festival-observance override. Default fixed only after reference calibration.
2. **Month-naming scheme:** Amanta (default) with Purnimanta as a pure display/relabel mapping (affects Krishna-paksha month name and festival listing).
3. **Mean vs true ayanamsa**; ayanamsa *specification objects* (§2.1).
4. **Sunrise convention** (upper-limb standard / centre-refracted / centre-geometric) and **observer elevation** option.
5. **Tithi-day assignment** for festivals: *udaya*, *kala-vyapti* windows, *vriddhi/kshaya* handling, *adhika-masa* policy (already present) + **borderline flag**.
6. **Calculation tradition** beyond Drik (Surya-Siddhanta/Vākya almanacs exist in the Telugu region): only Drik implemented; `CalculationTradition` is an interface so others can be added without schema change.
7. **Savana vs civil Vaaram** and 28th-star **Abhijit** (used for Muhurtham only).
8. **Supported date range**: DE440s covers 1849–2150; ΔT confidence ≈ 1900–2040. Outside: refuse or flag (never silently degrade).
9. **Historic time zones** (pre-1947/1906 Indian local times) come from IANA data — dates before 1970 are labelled with the offset actually used.

---

## 4. Licensing review

| Item | Status | Action |
|---|---|---|
| Swiss Ephemeris (`sweph`, `swisseph*`, `jyotish`, `vedic_panchanga_dart`) | AGPL-3.0 unless a paid Astrodienst licence is bought — **still rejected for the shipped app**. May be used **offline as a dev-time test oracle** (nothing distributed). | Skyfield + JPL used instead as oracle (MIT / public domain). |
| `jpl_moshier_ephemeris_dart` | Moshier-permission provenance only in wrapper repo; unaudited prebuilt binaries; CALCEPH (CeCILL-B) bundled even if unused; **4 KB-aligned**; global C state. | **Removed from the runtime design.** Kept only as a documented fallback (§5 of the engine evaluation) *after* a source audit and a 16 KB rebuild. |
| JPL DE440s kernel | NAIF rules permit redistribution of **unmodified** kernels freely; modification/subsetting is also permitted if NASA/JPL/NAIF producer attribution is replaced with the modifier's attribution. Default: ship the unmodified 32.7 MB file for direct SHA-256 auditability (subsetting remains a documented APK-size option). | Ship unmodified by default; record SHA-256 and NAIF acknowledgement text in the app's Licences screen. |
| Own Dart code (reductions, solvers) | Written from published formulas (IAU/SOFA-style models, Meeus, NAIF SPK spec). No copied code. | Cite sources in code comments; validate against Skyfield (dev-time). |
| Skyfield / `jplephem` / numpy | MIT/BSD; **dev tooling only, not shipped**. | Pin in `tools/requirements.txt`. Golden CSVs are committed so day-to-day dev and CI need no Python. |
| Noto Sans/Serif Telugu | SIL OFL 1.1 — bundling allowed. | Ship licence text. |
| Festival descriptions, Telugu terminology | **Must be original or from public-domain/primary texts.** Do not copy Drik/TTD prose. | Authoring + review checklist. |
| Reference almanacs (TTD, Rashtriya Panchang, Drik) | Used for **comparison facts only**; names/logos not used; no bulk copying. | Store only the compared values + citation/date accessed. |
| Government holiday data | Public notifications, but must be transcribed from the primary PDF with URL + retrieval date. | `verification_status` column; unverified rows excluded from release builds. |

*This is an engineering review, not legal advice; a licence review by counsel is recommended before a commercial release.*

---

## 5. Unnecessary / risky dependencies removed

| Dependency | Verdict | Reason |
|---|---|---|
| `jpl_moshier_ephemeris_dart` | **Removed** (R1, R6–R8) | inaccurate default engine, buggy flags, 4 KB `.so`, provenance risk, global state |
| `astronomia` | **Removed** | Meeus-grade (~10″ Moon) cannot validate seconds-level results; replaced by JPL-based oracle |
| `crypto` | **Kept (corrected)** | Initially marked for removal because cache keys no longer need hashing, but SHA-256 is still required to verify the DE440s kernel copy (gate G5) and downloaded dataset updates. `dart:io` has no hash API. First-party `dart-lang` package, BSD-3-Clause. |
| `http` | **Removed** | optional update check uses `dart:io HttpClient` |
| `path` | **Removed** (transitive) | not used directly |
| `sqlite3_flutter_libs` (explicit) | **Removed** (verify transitive) | `drift_flutter` brings it; confirm 16 KB alignment of its `.so` in Spike 0 |
| `flutter_timezone` | **Kept, justified** | only way to get the device IANA id for GPS locations |
| `path_provider` | **Kept, justified** | copy the DE440s asset to a file for random access |
| `timezone` | **Kept** (`latest_all`) | historic Indian offsets needed for pre-1970 dates |
| `geolocator`, `drift`, `drift_flutter`, `flutter_riverpod`, `intl`, `flutter_localizations` | **Kept** | each maps to an explicit requirement |

Net native-code surface in the app: **sqlite only** (no custom `.so`).

---

## 6. Architecture changes (summary — details in the revised documents)

1. **Engine:** own pure-Dart `EphemerisEngine` = SPK (DAF type-2) reader over the **unmodified DE440s**, plus light-time, aberration, IAU 2006 precession, IAU 2000B nutation, ΔT with uncertainty flag. The interface exposes **geocentric positions only**; rise/set, root finding, ayanamsa and all Panchangam logic live in our code, so nothing depends on library flags or global state.
2. **Spike 0 (gate before Phase 2):** engine qualification with hard pass/fail criteria (G1–G7 in the engine evaluation). Fallbacks if it fails: (F1) audited + 16 KB-rebuilt JME in JPL mode; (F2) Swiss Ephemeris under a paid licence.
3. **Event-based computation:** lunation/sankramana tables computed once per year and cached; per-day Angas derived from bracketed roots; low-cost bracketing, precise refinement. Performance targets are *targets* until measured in Spike 0.
4. **Convention registry** with versioned `AyanamsaSpec`, `SunriseConvention`, `DayLabelPolicy`, `FestivalRulePack`, each carrying provenance; results store the exact registry versions.
5. **Calculation layer owns its constant tables** (Nakshatra offsets etc.) in Dart with citations — it no longer reads SQLite. DB copies are for display/search only.
6. **Tolerance policy and `borderline` flag** replace blanket "±1 min".
7. **Release gates added:** ELF 16 KB alignment check, dependency-licence audit, holiday-data verification status, reproducible golden fixtures.

## 7. Open items that still need a human decision
* Primary sources for Varjyam/Amrita/Durmuhurtham/Pradosha/Brahma/Abhijit tables (named texts or the specific printed Panchangam to follow).
* Which published Telugu almanac is the **target** for the default conventions (TTD, Rashtriya Panchang, a Telangana/AP regional Panchangam). Defaults are fixed *by documented definition*, then calibrated and reported — never tuned silently to match.
* Primary Gazette PDF sources for **Indian Central (DoPT)**, **Telangana (GAD)**, and **Andhra Pradesh (GAD)** regional government holidays.
* Whether the DE440s date range (**1849-12-26 … 2150-01-22**, with ΔT confidence `1900–2040`) satisfies the historical & future date lookup requirement.
* Delivery strategy for the 32.7 MB `de440s.bsp` kernel (Play Asset Delivery install-time pack vs. standard bundled asset vs. NAIF-attributed Sun/Earth/Moon subset).

> **Revision 2.1 reconciliation note:** An independent audit ([ARCHITECTURE_REVIEW.md](../ARCHITECTURE_REVIEW.md)) identified remaining doc contradictions, an off-by-one Amanta month formula regression, missing astrometric steps for Spike 0, and missing Andhra Pradesh holiday scope. All specification-level fixes are applied in Revision 2.1 and tracked end-to-end in [DEVELOPMENT_PLAN_AND_TRACKER.md](../DEVELOPMENT_PLAN_AND_TRACKER.md).
