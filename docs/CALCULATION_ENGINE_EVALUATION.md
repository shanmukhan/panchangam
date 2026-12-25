# Calculation Engine Evaluation (Revision 2.1)

**Status:** supersedes Revision 1 & reconciles Revision 2 errata from [ARCHITECTURE_REVIEW.md](../ARCHITECTURE_REVIEW.md). Selection is **provisional until Spike 0 passes** (gates G1–G7 below). See [DESIGN_REVIEW.md](DESIGN_REVIEW.md) for what was wrong in Revision 1 (`tools/oracle_spike/`) and [DEVELOPMENT_PLAN_AND_TRACKER.md](../DEVELOPMENT_PLAN_AND_TRACKER.md) for gate/bug tracking.

---

## 1. Decision

| | Revision 1 | **Revision 2** |
|---|---|---|
| Production engine | `jpl_moshier_ephemeris_dart` (FFI, Moshier default) | **Own pure-Dart `EphemerisEngine` over the unmodified NASA JPL DE440s kernel** |
| Secondary engine | `astronomia` (Meeus) shipped as fallback | **None shipped.** Oracle is dev-time only (Skyfield + DE440s, golden CSV committed) |
| Rise/set, ayanamsa, roots | delegated to library flags/state | **Own code** (library exposes positions only) |
| Native code in app | `libjme`, `libcalceph` (4 KB-aligned) | **none of ours** (sqlite via drift only; `crypto` is pure Dart) |

### Why not just keep the FFI package
Measured / inspected facts (not opinions):
1. Default engine is **Moshier**, not JPL: Sun error up to **7.1″** ⇒ Sankramana ±2.8 min, Tithi ≤ 15 s (Phase 1 claimed < 4 s).
2. In **JPL mode** it is accurate (≤ 0.31″, a common ≈ 0.15″ offset to be explained) but needs the 32.7 MB kernel anyway — i.e. the Moshier/ELP code and CALCEPH binary would be dead weight.
3. Rise/set flags are unreliable: `HINDU_RISING`/`DISC_BOTTOM` error, `DISC_CENTER` == upper limb, elevation ignored.
4. All shipped `.so` are 4 KB-aligned (Play 16 KB requirement).
5. Sidereal/topocentric state is **process-global** in C: unsafe across isolates.
6. Provenance: new single-maintainer wrapper; Moshier permission documented only in that wrapper's repo.

None of these is fatal alone; together they make "own thin engine on public-domain data" lower risk than "audit + rebuild + wrap someone else's binary", provided Spike 0 proves our reductions are correct.

---

## 2. What accuracy is actually required

Rates: Sun 3548″/day, Moon ≈ 47 500″/day, elongation ≈ 43 900″/day.

| Quantity | Error per 1″ in… | Requirement |
|---|---|---|
| Tithi / Karana (elongation) | 2.0 s per 1″ (elongation) | position error ≲ 0.1″ ⇒ < 0.2 s — far below published rounding |
| Nakshatra / Moon rashi | 1.8 s per 1″ (Moon) | |
| Yoga (λ☉+λ☾−2·ayanamsa) | 1.7 s per 1″ | |
| **Solar Sankramana** | **24.4 s per 1″ (Sun *or* ayanamsa)** | Sun ≲ 0.1″, ayanamsa spec exact |
| Sunrise (h0 error) | ≈ 4 s per arc-minute of horizon altitude | convention explicit |

Conclusion: ephemeris quality must be "arc-second-clean for the Sun"; after that the **ayanamsa definition, horizon definition and ΔT** dominate.

---

## 3. Candidates (corrected)

| Candidate | Licence | Accuracy | Mobile fit | Verdict |
|---|---|---|---|---|
| **Own Dart + DE440s** | own code; JPL kernel = NASA/NAIF (unmodified redistribution permitted) | ≤ 0.05″ target (gate G1) | pure Dart, any ABI, any isolate | **Selected (provisional)** |
| JME (`jpl_moshier_ephemeris_dart`) JPL mode | MIT + CeCILL-B + Moshier-by-permission | ≤ 0.31″ measured | prebuilt `.so`, 4 KB-aligned | **Fallback F1** (needs source audit + 16 KB rebuild) |
| JME default (Moshier) | same | Sun ≤ 7.1″ measured | same | **Rejected** |
| Swiss Ephemeris (`sweph`/`swisseph*`) | AGPL-3.0 or paid licence (price unverified) | excellent | FFI | **Fallback F2** only with paid licence; allowed as *offline test oracle* |
| `hevelius_ephemeris` 0.1.2 | Apache-2.0 | JPL-based | pure Dart but needs Dart ≥ 3.13.7 (host 3.12.2) and is 3 releases old | Reference to compare against, not a dependency |
| `ephemeris_lite` 1.3.1 | `MPL-2.0` code (verified on pub.dev); ELP/MPP02 coefficient files have **no explicit licence** (per its own notice) | ≈ arcsec | pure Dart | Rejected (licence ambiguity, accuracy not guaranteed by author) |
| `astronomia` 1.1.1 | MIT | Meeus ≈ 10″ Moon | pure Dart | Rejected (cannot validate second-level output) |
| `tithi_engine` 6.0.0 | Apache-2.0 | lookup tables | — | Rejected (Tithi only) |
| Astronomy Engine (C) | MIT | ±1′ | custom FFI | Rejected (≈ 2 min Tithi error) |

---

## 4. Engine design

```text
EphemerisEngine (interface, geocentric ephemeris & Earth rotation only)
 ├─ DE440sSpkEngine        // DAF/SPK type-2 reader + full IAU astrometric reductions
 └─ (test double / oracle adapters)

Reductions (apparent geocentric, true ecliptic & true equator of date)
  1. Time scales: UTC → UT1 (via IERS/extrapolated ΔT) → TT → TDB (Fairhead–Bretagnon / USNO Circ. 179 periodic ΔT_B ≈ ±1.66 ms);
     every result carries `deltaTUncertaintySeconds`.
  2. SPK Chebyshev (in TDB) → barycentric position & velocity states: Sun(10), EMB(3), Earth(399 wrt 3), Moon(301 wrt 3);
     compute geocentric Earth = EMB + Earth_wrt_EMB and Moon = Moon_wrt_EMB − Earth_wrt_EMB.
  3. Light-time iteration (retarded position of Sun and Moon in BCRS; relativistic gravitational deflection noted/checked vs Skyfield).
  4. Relativistic annual aberration using Earth barycentric velocity (v_E / c, Lorentz γ).
  5. Frame & Precession: ICRS → mean equator/equinox of date via IAU 2006 Fukushima–Williams angles
     (inherently includes ICRS-to-J2000 frame bias B ≈ 0.042″) + IAU 2006 mean obliquity ε_A.
  6. Nutation: IAU 2000B (77 terms: Δψ, Δε) → true equator & equinox of date + true obliquity ε = ε_A + Δε.
  7. Earth Rotation: Earth Rotation Angle (ERA from UT1) + equation of the origins / Greenwich Apparent Sidereal Time (GAST).
  8. Output:
     - True ecliptic of date: (λ, β, distance_km, dλ/dt)  [for Pancha Angas, Sankramana, Ayanamsa]
     - True equator of date:  (α, δ, distance_km, ε, GAST) [for HorizonSolver]
Supported range: 1849-12-26 … 2150-01-22 (DE440s; requires stakeholder sign-off for historical/future scope).
Beyond ⇒ `OutOfRange` (no silent fallback).
```

Everything above the interface is ours and engine-independent:

* **`AyanamsaSpec`** — `{id, epochJd, valueAtEpochArcsec, precessionModel, meanOrTrue, source}`. Sidereal λ = λ_true − (mean ? ayanamsa_mean : ayanamsa_mean + Δψ). Measured reference: the shipped library's sidereal = λ_true − **true** ayanamsa; mean-vs-true differs ≤ 18.8″ (≤ 7.6 min on Sankramana). Default to be set after calibration; both implemented.
* **`HorizonSolver`** — finds local altitude crossings using true equatorial `(α, δ, distance_km, GAST)` plus **WGS-84 geodetic-to-geocentric observer vector subtraction** (exact topocentric Moon horizontal parallax `53.9′–61.5′`) and **dynamic angular semidiameter** $s = \arcsin(R_{\text{body}} / d)$. Supports named solar horizon conventions: upper-limb std (`−34′ − s☉ ≈ −0°50′`), centre-refracted (`−34′ ≈ −0.5667°`), centre-geometric (`0°`), IMD Rashtriya Panchang (`−31′ − s☉ ≈ −47′`), plus explicit observer-elevation dip (off by default). Explicitly returns `HorizonEventStatus.noneOnCivilDay` on skipped lunar-event days and `polarContinuousDay` / `polarContinuousNight` when `|lat| > 66°` yields no crossing. Verified against Skyfield (`G3`).
* **`CircularRootFinder`** — safeguarded bracketed Brent/Newton on $S^1$. Brackets MUST guard against the `±180°` wrap discontinuity by requiring `|f(t_{i+1}) − f(t_i)| < 180°` and positive crossing direction (`f(t_i) ≤ 0 < f(t_{i+1})`) before refining to `< 10 ms`.
* **Isolation:** no global state ⇒ any isolate may own an engine; unit tests run on any host.

### 4.1 Pancha Angas (unchanged math, now engine-agnostic & boundary-safe)
All angular quotients normalize $\theta \in [0^\circ, 360^\circ)$ and apply modular/clamp protection so floating-point values near `360.0°` never produce out-of-range indices:
- **Tithi (1–30):** `(floor(Δλ / 12°) mod 30) + 1`
- **Karana (60 half-tithis → 11 types):** `k = (floor(Δλ / 6°) mod 60) + 1` (`k=1` Kimstughna; `2..57` Bava…Vishti ×8; `58` Shakuni; `59` Chatushpada; `60` Nagava)
- **Nakshatra (1–27) & Pada (1–4):** `(floor(3·λ☾ / 40°) mod 27) + 1`, `(floor(3·λ☾ / 10°) mod 4) + 1`
- **Yoga (1–27):** `(floor(3·((λ☉ + λ☾) mod 360°) / 40°) mod 27) + 1` (sidereal sum)
- **Span boundary semantics:** `continuesFromPreviousDay` (`t_start < SR(D)`) and `spansIntoNextDay` (`t_end > SR(D+1)`) are anchored strictly to the Hindu **Savana day** `[SR(D), SR(D+1))`, with a separate `crossesCivilMidnight` flag for civil-clock UI formatting (`next day` badge).

### 4.2 Telugu Amanta month, Adhika/Kshaya, Samvatsara
* Bracket lunations by geocentric new moons `[t_NM_start, t_NM_end)`. Let `R_start = floor(λ☉(t_NM_start) / 30°) mod 12` and `R_end = floor(λ☉(t_NM_end) / 30°) mod 12` (0-based: `0 = Mesha … 11 = Meena`), and `sankramanaCount = (R_end − R_start) mod 12`:
  - **Normal (*Nija*) Masam (`sankramanaCount == 1`):** 1-based `monthIndex = ((R_start + 1) mod 12) + 1` (`1 = Chaitra … 12 = Phalguna`, equivalently `R_end + 1`). Example: Sun in Meena (`R_start = 11`) → Chaitra (`1`).
  - **Adhika Masam (`sankramanaCount == 0`, zero Sankramanas):** 1-based `monthIndex = ((R_start + 1) mod 12) + 1`, `isAdhikaMasam = true` (named like the following Nija month — e.g., Adhika Jyeshtha 2026: Sun stays in Vrishabha `R_start = R_end = 1` → `((1 + 1) mod 12) + 1 = 3`, Jyeshtha).
  - **Kshaya Masam (`sankramanaCount == 2`, two Sankramanas):** `isKshayaMasam = true`, dual (*Yugma*) month metadata records `primaryMonthIndex = ((R_start + 1) mod 12) + 1` (Shukla Paksha / first month) and `secondaryMonthIndex = ((R_start + 2) mod 12) + 1` (Krishna Paksha / paired month), with festival relocation handled per *Dharmasindhu* (*Samsarpa/Amhaspati* rules).
* **Borderline rule:** if a Sankramana lies within the combined error budget (default 10 min) of a new moon, flag `borderline` and expose the ayanamsa/tradition that decides it.
* **Samvatsara:** arithmetic South Indian Shaka cycle `((shaka + 11) mod 60) + 1`, `shaka = gregorian_year_of_Ugadi − 78`; boundary = **Nija (Shuddha) Chaitra Shukla Pratipada** start (in rare *Adhika Chaitra* years, Ugadi observance falls in Nija Chaitra per *Dharmasindhu*; civil naming policy is configurable). Check: 1987 → index 1 *Prabhava*; Ugadi 2026 → Shaka 1948 → index 40 *Parabhava*. Jovian (*Brihaspati*) reckoning is an extension.
* **`DayLabelPolicy`** decides which lunation/year a civil day shows (see Technical Design §4.4) so Kshaya Pratipada days never render contradictory combinations such as *"Chaitra Amavasya"*. Ugadi 2026 is test case #1.

### 4.3 Daily periods — *status: conventions need primary sources*
Rahu/Yama/Gulika octants (Rahu: Mon 2, Tue 7, Wed 5, Thu 6, Fri 4, Sat 3, Sun 8; Yama: Sun 5, Mon 4, Tue 3, Wed 2, Thu 1, Fri 7, Sat 6; Gulika: Sun 7, Mon 6, Tue 5, Wed 4, Thu 3, Fri 2, Sat 1) are standard and will be property-tested. Note that proportional **Brahma Muhurtham** requires previous day's Sunset `SS(D−1)` to compute `Ratrimana_{D−1}`. **Durmuhurtham, Varjyam, Amrita Kalam, Pradosha, Brahma, Abhijit** are implemented as *named convention packs*; no table is seeded until its primary source is recorded (DESIGN_REVIEW R13).

---

## 5. Spike 0 — engine qualification (must pass before Phase 2 proper)

| Gate | Criterion | Method |
|---|---|---|
| **G1 Accuracy** | Apparent ecliptic-of-date λ for Sun and Moon: **max ≤ 0.05″** vs Skyfield/DE440s, 2000 random instants 1900–2100 | golden CSV |
| **G2 Events** | 200 new/full moons + 24 Sankramanas (per ayanamsa spec) within **2 s** of Skyfield-solved events | golden CSV |
| **G3 Horizon** | Sun/Moon rise/set for 5 cities × 40 dates within **2 s** of Skyfield for identical h0 | golden CSV |
| **G4 Speed** | ≤ 50 µs per body position (AOT, host) and a day's Pancha-anga solve ≤ 100 ms on a mid-range Android reference device; if missed ⇒ add lunation cache / low-cost bracketing before continuing | benchmark |
| **G5 Packaging** | DE440s SHA-256 verified; streaming asset extraction (Android `AssetManager` / Play Asset Delivery — **not** `rootBundle.load()`) + random-access read (no full 32 MB in RAM); `readelf` on **release APK** shows all `.so` (including transitive `sqlite3`) 16 KB-aligned | CI script |
| **G6 Isolation** | two isolates compute concurrently with identical results | test |
| **G7 Licence record** | NAIF acknowledgement + kernel hash in Licences screen; dependency licence audit passes | CI script |

**If G1–G3 fail** after reasonable debugging: Fallback F1 = JME in JPL mode (after reading its C source, rebuilding with `-Wl,-z,max-page-size=16384`, and obtaining Moshier confirmation or avoiding Moshier code paths); Fallback F2 = Swiss Ephemeris with a paid licence. The `EphemerisEngine` interface makes either a drop-in.

---

## 6. Validation methodology (corrected)

1. **Engine vs oracle** (JPL via Skyfield): tight tolerances above — failures are bugs.
2. **Convention matrix:** each element is computed under every supported convention and the spread is *reported* (e.g. sunrise 06:21:13 / 06:22:20 / 06:24:42 for Hyderabad 2026-03-19).
3. **Calculated vs published Panchangams** (TTD, Rashtriya Panchang, Drik/others), ≥ 30 dates × 5 cities. Per-element tolerance is *conditional on convention parity*:

| Element | vs oracle | vs published (same convention) | If conventions differ |
|---|---|---|---|
| Tithi/Nakshatra/Yoga/Karana times | ≤ 2 s | ≤ 2 min | report, classify |
| New/full moon | ≤ 2 s | ≤ 2 min | |
| Sankramana | ≤ 5 s | ≤ 10 min (sources disagree by ≥ 9 min) | explained by ayanamsa spec |
| Sunrise/sunset | ≤ 2 s | ≤ 1 min | spread up to ≈ 3.5 min |
| Moonrise/moonset | ≤ 5 s | ≤ 2 min | |
| Discrete daily outputs (udaya tithi, masa, adhika, festival date) | — | **must match** | every mismatch classified: *engine bug / convention / borderline / source error* |

4. **Never tune to match.** A mismatch is explained in `VALIDATION_REPORT.md`; the code is only changed if the explanation is "bug".
5. **Government holidays are not an oracle** for astronomical festivals (Holi: Telangana list 3 Mar vs Central 4 Mar; Sankranti 14 vs 15 Jan).
6. **Known-answer case #1:** 2026-03-19, Hyderabad: new moon `06:53:28 IST` (JPL), Pratipada ends `04:52:48 IST` 20 Mar (JPL), touches no sunrise; Ugadi/Parabhava on 19 Mar per primary regional convention. *(Note: 2026 Makara Sankramana must be recomputed cleanly with JPL DE440s in Spike 0; `02_conventions_and_events.py`'s `15:02:50` used Moshier + mean ayanamsa.)*

---

## 7. Licensing summary
* JPL DE440s: NAIF rules freely permit redistributing unmodified kernels (and also permit modification/subsetting provided NASA/JPL/NAIF attribution is replaced with the modifier's attribution). Default: ship **unmodified** with NAIF acknowledgement and recorded SHA-256; Sun/Earth/Moon subsetting remains a documented APK-size fallback option.
* No GPL/AGPL code in the shipped binary. Swiss Ephemeris allowed only as an offline oracle.
* Own algorithms cite IAU/SOFA/Meeus/NAIF sources in code; no third-party code is copied.
* Fonts: SIL OFL 1.1. Python oracle tooling: dev-only.
* Not legal advice — counsel review recommended before commercial release.
