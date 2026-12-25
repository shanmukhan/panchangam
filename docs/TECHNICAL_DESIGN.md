# Technical Design Document – Telugu Panchangam (తెలుగు పంచాంగం)

**Project:** Telugu Panchangam – Complete Hindu Calendar  
**Phase:** Phase 1 – Technical Investigation & Architecture — **Revision 2.1 (post final architecture review)**  
**Stack:** Flutter 3.44.6 · Dart 3.12.2 · Material 3 · Riverpod 3.5 · Drift SQLite 2.36 · own pure-Dart `EphemerisEngine` over NASA JPL DE440s (no custom native code)

> **Revision 2.1 notice.** Revision 1's FFI engine (`jpl_moshier_ephemeris_dart`), invented benchmarks, and unverified secondary citations were retracted in [DESIGN_REVIEW.md](DESIGN_REVIEW.md). Remaining cross-doc contradictions, astrometric pipeline gaps, Andhra Pradesh holiday scope, and festival/cache rules identified in [ARCHITECTURE_REVIEW.md](../ARCHITECTURE_REVIEW.md) are reconciled below and tracked in [DEVELOPMENT_PLAN_AND_TRACKER.md](../DEVELOPMENT_PLAN_AND_TRACKER.md).

---

## 1. Architectural Vision & Design Principles

The **Telugu Panchangam** application is an offline-first, scientifically rigorous, bilingual (Telugu & English) mobile calendar and computational almanac. Its architecture enforces five non-negotiable invariants:

1. **Zero Hardcoded Daily Panchangam Data:** Every Tithi, Nakshatra, Yoga, Karana, Sunrise/Sunset, Moonrise/Moonset, Sankramana, Lunar Month, Samvatsaram, Muhurtham, and Festival date is computed dynamically from real astronomical ephemerides and codified *Dharmasindhu / Nirnayasindhu* rules.
2. **Strict Separation of Concerns:** The astronomical calculation kernel and calendrical rule engines have **zero Flutter/UI imports** and **zero SQLite dependencies**—they are pure, deterministic Dart modules testable standalone via `dart test` / `flutter test`. The calculation layer also owns its constant tables (Nakshatra/Muhurtham offsets, etc.) with source citations; it never reads SQLite.
3. **100% Offline Operation:** All ephemeris code, timezone databases (`Asia/Kolkata` and global IANA zones), Telugu Unicode fonts (`Noto Sans Telugu` & `Noto Serif Telugu`), master Panchangam terminology, city coordinates, festival rules, and verified government holiday notifications ship inside the APK bundle. No remote API, account login, analytics tracker, or cloud backend is required.
4. **Responsive UI via Worker Isolate:** Calculations run in a background `Isolate` (the engine has no global state, so any isolate may own one) backed by a lunation/event cache and a per-day cache. **Performance numbers are targets, not facts, until measured in Spike 0** (Revision 1's numbers were invented; measured library cost was 76–248 µs per body position and 1.9 ms per rise/set, i.e. tens of ms per day cold). Month/year views therefore use event-based solving (new/full moons and Sankramanas once per year) rather than per-day brute force.
5. **Configurable Regional & Siddhantic Conventions:** Rather than assuming all Telugu Panchangams use identical conventions, Ayanamsa, Sunrise definition, Ayana boundary, Ruthuvu convention, and Smarta/Vaishnava festival *Nirnaya* preferences are explicit, versioned configuration parameters.

---

## 2. Layered Clean Architecture

```mermaid
flowchart TD
    subgraph Presentation["1. Presentation Layer (Flutter Material 3)"]
        HomeUI["Home & Daily Panchangam Screen"]
        MonthUI["Monthly Calendar Grid"]
        YearUI["Yearly Calendar Overview"]
        FestUI["Festival & Holiday Explorer"]
        LocUI["Location Search & GPS Picker"]
        SetUI["Settings & Debug Inspector"]
    end

    subgraph State["2. Application / State Management Layer (Riverpod 3.5)"]
        DateNav["SelectedDateNotifier"]
        ConfigProv["PanchangamConfigNotifier"]
        LocProv["ActiveLocationNotifier"]
        DailyProv["DailyPanchangamProvider"]
        MonthProv["MonthSummaryProvider"]
        FestProv["YearlyFestivals & HolidaysProvider"]
    end

    subgraph Domain["3. Domain Layer (Pure Dart Entities & Service Contracts)"]
        Entities["DailyPanchangam · AngaSpan · TeluguDate · MuhurthamSet · FestivalOccurrence · GovHoliday"]
        Repos["PanchangamRepository · MasterDataRepository · HolidayRepository · LocationRepository · PreferencesRepository"]
    end

    subgraph Data["4. Data Layer (Drift SQLite + Bundled Assets + Optional Sync)"]
        DriftDB["AppDatabase (Drift ORM / SQLite WAL)"]
        CacheDS["PanchangamCacheDataSource"]
        SeedDS["BundledAssetSeeder (Master Tables, Cities, Official Holidays JSON)"]
        SyncDS["OptionalDatasetUpdater (HTTPS Ed25519 Signature + SHA-256 + Schema Validator)"]
    end

    subgraph Calc["5. Calculation Engine Layer (Background Isolate)"]
        IsoBridge["CalculationIsolate (Background Worker)"]
        AstroPort["EphemerisEngine Interface"]
        SpkImpl["DE440sSpkEngine (pure Dart: SPK reader + TDB, light-time, aberration, IAU2006 FW precession/bias, IAU2000B nutation, GAST)"]
        Conv["Convention Registry (AyanamsaSpec, SunriseConvention, DayLabelPolicy, FestivalTradition, FestivalRulePack)"]
        Horizon["HorizonSolver (WGS-84 topocentric + dynamic semidiameter) + CircularRootFinder"]
        PanchCalc["PanchangamCalculator (5 Angas, Rise/Set, Sankramana, Syzygies)"]
        LunarCalc["TeluguLunarCalendarEngine (Amanta Masa, Adhika/Kshaya, 60 Samvatsaralu, Ayana, Ruthuvu)"]
        MuhCalc["MuhurthamCalculator (Rahu, Yama, Gulika, Durmuhurtham, Varjyam, Amrita, Pradosha, Nishita)"]
        FestEngine["FestivalNirnayaEngine (Dharmasindhu Kala-Vyapti & Vedha Solver)"]
    end

    Presentation --> State
    State --> Domain
    Data --> Domain
    Data --> Calc
    IsoBridge --> PanchCalc
    IsoBridge --> LunarCalc
    IsoBridge --> MuhCalc
    IsoBridge --> FestEngine
    PanchCalc --> AstroPort
    LunarCalc --> AstroPort
    FestEngine --> PanchCalc
    FestEngine --> LunarCalc
    AstroPort --> SpkImpl
    PanchCalc --> Horizon
    PanchCalc --> Conv
    LunarCalc --> Conv
```

### Layer Dependency Rules
- **Presentation (`lib/features/*/presentation`, `lib/app/`)**: Depends only on `State` and `Domain` entities plus `core/localization` and `core/theme`. Never touches `Drift` or the ephemeris files.
- **Application / State (`lib/features/*/application`)**: Riverpod `Notifier` / `AsyncNotifier` providers orchestrating reactive updates whenever `selectedDate`, `activeLocation`, or `calculationConfig` changes.
- **Domain (`lib/domain/`)**: Immutable value objects, sealed result types, and repository interfaces. Zero third-party UI or database imports.
- **Calculation (`lib/calculation/`)**: Pure computational astronomy, root-finding solvers, Amanta lunar month state machine, Muhurtham math, and festival *Nirnaya* rule evaluator. Depends only on `dart:io` (random-access read of the DE440s file) and `timezone`.
- **Data (`lib/data/`)**: Implements domain repositories, coordinates `CalculationIsolate` calls, persists/invalidates SQLite cache entries in Drift, seeds master bilingual tables, and manages year-specific official government holiday datasets.

---

## 3. Project Directory Structure

```text
panchangam/
├── assets/
│   ├── fonts/
│   │   ├── NotoSansTelugu-Regular.ttf
│   │   ├── NotoSansTelugu-Medium.ttf
│   │   ├── NotoSansTelugu-SemiBold.ttf
│   │   ├── NotoSansTelugu-Bold.ttf
│   │   └── NotoSerifTelugu-SemiBold.ttf
│   ├── ephemeris/
│   │   └── de440s.bsp                       # Unmodified NASA JPL DE440s (32.7 MB, SHA-256 verified; or Play Asset Delivery install-time pack)
│   ├── data/
│   │   ├── master_panchangam_te_en.json     # Display labels: 60 Samvatsaralu, 12 Masalu, 30 Tithis, 27 Nakshatras, 27 Yogas, 11 Karanas, 12 Rashis, 6 Ruthuvulu, 2 Ayanas, 7 Vaarams
│   │   ├── cities_seed.json                 # Hyderabad (default), AP/Telangana districts, major Indian & global Telugu diaspora cities
│   │   ├── festival_definitions_seed.json   # Bilingual festival metadata & optional rule-pack snapshots
│   │   └── holidays/
│   │       ├── india_central_verified.json  # Primary DoPT PDF transcription (source_url + retrieval timestamp + VERIFIED_PRIMARY)
│   │       ├── telangana_verified.json      # Primary Telangana GAD G.O. PDF transcription (General, Optional, Bank N.I. Act)
│   │       └── andhra_pradesh_verified.json # Primary Andhra Pradesh GAD G.O. PDF transcription (General, Optional, Bank N.I. Act)
│   └── icons/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart
│   │   ├── router.dart
│   │   └── bootstrap.dart
│   ├── core/
│   │   ├── constants/
│   │   ├── localization/                    # Centralized bilingual Telugu/English ARB + DisplayLanguageMode (te / en / both)
│   │   ├── theme/                           # Material 3 Light & Dark themes, Telugu typography scale, semantic festival/moon badges
│   │   └── utils/                           # Timezone formatting, Julian day helpers, angle formatters
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── calculation_config.dart
│   │   │   ├── geo_location.dart
│   │   │   ├── english_calendar_info.dart
│   │   │   ├── telugu_calendar_info.dart
│   │   │   ├── anga_span.dart               # Generic time-bounded interval for Tithi, Nakshatra, Pada, Yoga, Karana, Rashi
│   │   │   ├── astronomy_details.dart
│   │   │   ├── muhurtham_periods.dart
│   │   │   ├── festival_occurrence.dart
│   │   │   ├── government_holiday.dart
│   │   │   └── daily_panchangam.dart
│   │   ├── repositories/
│   │   └── services/
│   ├── calculation/
│   │   ├── astronomy/
│   │   │   ├── ephemeris_engine.dart        # Abstract EphemerisEngine contract (geocentric ecliptic + equatorial + GAST)
│   │   │   ├── spk_reader.dart              # DAF/SPK type-2 reader (DE440s, streaming extraction + random access)
│   │   │   ├── de440s_engine.dart           # Reductions: TDB-TT, light-time, aberration, IAU2006 FW precession/bias, IAU2000B nutation, GAST, ΔT
│   │   │   ├── ayanamsa_spec.dart           # Versioned ayanamsa definitions (mean/true)
│   │   │   ├── horizon_solver.dart          # Rise/set for named h0 conventions + WGS-84 topocentric Moon parallax & semidiameter
│   │   │   ├── root_finder.dart             # Antipodal-safe bracketed Brent/Newton solver on S^1 circle
│   │   │   └── calculation_isolate.dart     # Background worker isolate & batch scheduler
│   │   ├── panchangam/
│   │   │   ├── panchangam_calculator.dart   # Tithi, Nakshatra, Pada, Yoga, Karana, Rise/Set, Sankramana, Pournami/Amavasya
│   │   │   └── gregorian_metrics.dart       # ISO week, day-of-year, leap year
│   │   ├── lunar_calendar/
│   │   │   ├── amanta_month_resolver.dart   # New-moon bracketing, Adhika & Kshaya Masam, Kshaya Pratipada civil boundary
│   │   │   ├── samvatsara_calculator.dart   # Ugadi-anchored 60-year cycle
│   │   │   └── ayana_ruthuvu_resolver.dart  # Configurable Nirayana vs Tropical Ayana & Lunar vs Solar Ruthuvu
│   │   ├── muhurtham/
│   │   │   └── muhurtham_calculator.dart    # Rahu, Yama, Gulika, Durmuhurtham, Abhijit, Brahma, Varjyam, Amrita, Pradosha, Nishita
│   │   └── festival_rules/
│   │       ├── festival_nirnaya_engine.dart # Kala-vyapti & Purvaviddha/Paraviddha Vedha rule evaluator
│   │       └── special_festival_solvers.dart# Bonalu, Bathukamma, Varalakshmi Vratam, Vaikuntha Ekadashi, Sankranti trilogy
│   ├── data/
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   ├── tables/
│   │   │   └── daos/
│   │   ├── datasources/
│   │   ├── models/
│   │   └── repositories/
│   └── features/
│       ├── home/
│       ├── date_selection/
│       ├── panchangam/
│       ├── telugu_calendar/
│       ├── festivals/
│       ├── holidays/
│       ├── muhurtham/
│       ├── location/
│       ├── settings/
│       └── debug_inspector/                 # Phase 2 developer/QA diagnostic view for raw astronomical values
└── test/
    ├── unit/
    │   ├── astronomy/
    │   ├── panchangam/
    │   ├── lunar_calendar/
    │   ├── muhurtham/
    │   └── festival_rules/
    ├── integration/
    └── reference/                           # Multi-city reference benchmark suite & report generator
```

---

## 4. Core Calculation Subsystems

### 4.1 Festival *Nirnaya* Rule Engine (`lib/calculation/festival_rules/`)

Traditional Hindu and Telugu festival dates **cannot** be computed by naive `udayaTithi == targetTithi` matching—as demonstrated by **Ugadi 2026 (`2026-03-19`)** where Chaitra Shukla Pratipada is a *Kshaya Tithi* (JPL-computed: starts `06:53:28 IST` on 19 Mar, ends `04:52:48 IST` on 20 Mar, touching neither sunrise — published value for the start was `06:52`, second-hand and unverified), or **Maha Shivaratri** (*Nishita-vyapini*), or **Deepavali** (*Pradosha-vyapini*), or **Atla Taddi** (*Chandrodaya-vyapini*).

We model festival rules declaratively using a typed **Nirnaya Rule DSL** owned as versioned pure-Dart **`FestivalRulePack`** definitions in `lib/calculation/festival_rules/` (the Data layer may inject updated rule-pack value objects from SQLite `festival_calculation_rules`, while the calculation layer itself never imports SQLite):

#### A. Supported *Kala-Vyapti* (Observance Time Windows)
Given $\text{SR}(D)$, $\text{SS}(D)$, $\text{SR}(D+1)$, $\text{SS}(D-1)$, $\text{Dinamana} = \text{SS} - \text{SR}$, and $\text{Ratrimana} = \text{SR}_{+1} - \text{SS}$:
1. **`ARUNODAYA`** (*convention pack*: fixed `96 min` = 4 civil Ghatis **or** proportional `2/15 Ratrimana_{D-1}` before $\text{SR}(D)$; primary source cited before default lock) — used for *Naraka Chaturdashi* Abhyanga Snanam, *Vaikuntha / Smarta vs. Vaishnava Ekadashi Dashami-Vedha* check, and *Ratha Saptami*.
2. **`UDAYA` (Sunrise)**: Instant $\text{SR}(D)$ (with automatic *Kshaya Tithi* fallback: if target Tithi starts $> \text{SR}(D)$ and ends $< \text{SR}(D+1)$, assigned to day $D$ for *Purvaviddha*-eligible festivals like **Ugadi**, or $D$ / $D+1$ per specific *Vedha* rule).
3. **`PURVAHNA`** (First $1/3$ of daytime under *Tridha* division; distinct from *Pratah*, the 1st $1/5$ under *Panchadha*): Used for **Akshaya Tritiya**.
4. **`MADHYAHNA`** (Middle $1/5$ of *Panchadha* daytime: $[\text{SR} + \frac{2}{5}\text{Dinamana},\; \text{SR} + \frac{3}{5}\text{Dinamana}]$, or middle $1/3$ *Tridha*): Used for **Sri Rama Navami**, **Vinayaka Chavithi**, and **Rishi Panchami**.
   - *Dedicated Vedha Rules (not plain `MADHYAHNA`):* **Durga Ashtami** enforces strict *Saptami-vedha* rejection and computes the *Sandhi Puja* window spanning the Ashtami→Navami junction; **Subrahmanya Shashti** applies Telugu *Panchami-viddha* / Shashti rules per cited *Dharmasindhu* pack.
5. **`APARAHNA`** (4th $1/5$ of *Panchadha* daytime: $[\text{SR} + \frac{3}{5}\text{Dinamana},\; \text{SR} + \frac{4}{5}\text{Dinamana}]$): Used for **Vijayadashami (Dasara)** (combined with *Shravana Nakshatra* check).
6. **`SAYAHNA`** (5th $1/5$ of daytime ending at Sunset): Used for **Narasimha Jayanti** (with *Swati Nakshatra* check).
7. **`PRADOSHA`** (*convention pack*: `3/15 of the night` **or** `fixed 2 h 24 m after sunset` **or** `6 ghatikas`; primary source must be recorded before implementation — Revision 1 stated one definition as fact): Used for **Deepavali (Lakshmi Puja)**, **Karthika Pournami**, **Holi (Kamadahana)**, and **Vat Savitri / Purnima** variants.
8. **`NISHITA`** ($[\text{SS} + \frac{7}{15}\text{Ratrimana},\; \text{SS} + \frac{8}{15}\text{Ratrimana}]$): Used for **Maha Shivaratri** and **Smarta Sri Krishna Janmashtami** (while **Vaishnava / Sri Jayanti** evaluates *Udaya* Ashtami + *Rohini Nakshatra* via `FestivalTradition`).
9. **`CHANDRODAYA` (Moonrise)**: Instant of local Moonrise $\text{MR}(D)$ after Sunset: Used for **Atla Taddi** (Ashwayuja Bahula Tritiya at Moonrise) and **Sankashti Chaturthi**.

#### B. Multi-Day, Solar, and Regional Telugu Rules
- **Two-Day Tie-Breaking (*Ubhadina Vyapti*):**
  - If target Tithi covers the required *Kala-vyapti* on **both** day $D$ and day $D+1$: resolved by `tie_breaker` (`FIRST_DAY` / `SECOND_DAY` / `GREATER_OVERLAP` / `NAKSHATRA_YOGA`, e.g., *Paraviddha* preference avoiding *Saptami-viddha* for Durga Ashtami and avoiding *Dashami-viddha* for Ekadashi).
  - If target Tithi covers the required *Kala-vyapti* on **neither** day: resolved by `neither_day_fallback` (e.g., *Purva-dina* vs *Para-dina* or closest boundary overlap per *Dharmasindhu*).
- **Adhika Masam Policy:** In a year with an Adhika Masam (such as *Adhika Jyeshtha 2026*), standard annual festivals belong to the **Nija (Shuddha) Masam** (`adhika_policy = NIJA_ONLY`), while monthly observances (Ekadashi, Pradosham, Masa Shivaratri, Sankashti, Pournami, Amavasya) occur in **both** Adhika and Nija months (`BOTH_ADHIKA_AND_NIJA`).
- **Special Algorithmic Solvers (`special_festival_solvers.dart`):**
  1. **Makara Sankranti Trilogy (Bhogi · Makara Sankranti · Kanuma):** Driven by exact sidereal **Makara Sankramana** ($\lambda_{\odot} = 270^\circ$). **Day assignment is a configurable rule pack, not a derivation** (punya-kāla / sunset cut-off / named regional almanac). Empirical spike note: 2026 Sankramana falls in the **afternoon of 14 Jan** (`02_conventions_and_events.py` gave `15:02:50 IST` under Moshier + mean ayanamsa — to be recomputed with JPL DE440s in Spike 0), yet regional calendars split between 14 Jan and 15 Jan. Revision 1's claim of a night-time Sankramana was wrong. Both outcomes are test cases; the default pack is chosen only after calibration against the target almanac.
  2. **Varalakshmi Vratam:** The Friday (`Shukravaaram`) in **Nija Sravana Shukla Paksham** immediately preceding (or coinciding with) Sravana Pournami.
  3. **Bonalu (Telangana Regional Cycle):** Ashadha Masam cycle—Golconda Bonalu opening (first Thursday/Sunday after Ashadha Shukla Pratipada), Secunderabad Ujjaini Mahankali Bonalu (3rd Sunday of Ashadham), and Hyderabad Lal Darwaza / Old City Bonalu (following Sunday in late Ashadham / early Sravanam).
  4. **Bathukamma (9-Day Telangana State Festival):** Starts on **Bhadrapada Amavasya** (*Engili Poola Bathukamma* / Mahalaya Amavasya), progresses daily through the 8 days of Ashwayuja Shukla Paksham, and culminates on *Saddula Bathukamma* (Ashwayuja Shukla Ashtami / Durgashtami, accounting for any Kshaya/Vriddhi Tithi inside Sharannavaratri so the 9th day aligns properly before Dasara).
  5. **Hanuman Jayanti (Dual Pan-Indian & Telugu Support):** Both **Chaitra Pournami** (*Hanuman Jayanti / Hanuman Deeksha Prarambham*) and **Vaisakha Bahula Dashami** (*Telugu Hanuman Jayanti*, as observed across Andhra Pradesh & Telangana; any additional Nakshatra condition must be sourced before use).
  6. **Vaikuntha Ekadashi (Mukkoti Ekadashi):** The Shukla Paksha Ekadashi occurring while the sidereal Sun traverses **Dhanur Rashi** ($\lambda_{\odot} \in [240^\circ, 270^\circ)$, *Dhanurmasam*), evaluated with *Arunodaya Dashami-Vedha* rules.
  7. **Nagula Chavithi:** **Karthika Shukla Chavithi** (primary Telugu observance, 4 days after Deepavali) as well as optional *Sravana Shukla Chavithi* regional observance.

---

### 4.2 Location & Timezone Subsystem

- **Default Location:** Hyderabad, Telangana, India (`17.3850° N, 78.4867° E`, `Asia/Kolkata`, UTC+05:30).
- **Bundled Offline City Database (`cities_seed.json`):** 150+ curated locations with bilingual Telugu & English names:
  - All 33 district headquarters of Telangana (Hyderabad, Warangal, Nizamabad, Karimnagar, Khammam, Mahabubnagar, Nalgonda, Adilabad, Siddipet, Suryapet, Bhadrachalam, Basara, Vemulawada, Yadagirigutta, etc.).
  - All 26 district headquarters & major temple towns of Andhra Pradesh (Vijayawada, Visakhapatnam, Tirupati, Guntur, Rajahmundry, Kakinada, Nellore, Kurnool, Anantapur, Srikakulam, Srisailam, Simhachalam, Annavaram, etc.).
  - Major Indian metros (Chennai, Bengaluru, Mumbai, New Delhi, Kolkata, Pune, Ahmedabad, Varanasi).
  - Major global Telugu diaspora hubs (Dallas, Austin, Bay Area/San Jose, New Jersey/Edison, Chicago, Seattle, Atlanta, Toronto, London, Sydney, Melbourne, Singapore, Dubai) with their exact IANA timezones (`America/Chicago`, `America/Los_Angeles`, `America/New_York`, `Europe/London`, `Australia/Sydney`, `Asia/Singapore`, `Asia/Dubai`)!
- **GPS & Manual Coordinates:**
  - Uses `geolocator` (`v14.2.0`) with runtime Android permission handling (`ACCESS_COARSE_LOCATION` / `ACCESS_FINE_LOCATION`). When offline, snaps or reverse-matches nearest bundled city or creates a custom GPS coordinate entry using the device's IANA timezone (`flutter_timezone` + `timezone`).
  - Users can manually enter arbitrary `(name, latitude [-66°..+66°], longitude [-180°..+180°], timezoneId)` and save unlimited favorite locations. If GPS returns a polar latitude (`|lat| > 66°`) where Sun/Moon does not cross the horizon on a given date, `HorizonSolver` emits `polarContinuousDay` / `polarContinuousNight` gracefully without crashing and notifies the user that sunrise-dependent Muhurthams/Udaya Tithi are undefined on polar days.
- **Reactive Recalculation:** Switching location updates `ActiveLocationNotifier`, invalidating active Riverpod providers and immediately recomputing Sunrise, Sunset, Moonrise, Moonset, local *Udaya Tithi*, Muhurthams, and location-dependent Festival *Nirnaya* dates.

---

### 4.3 Caching & Worker Isolate Design (targets, to be measured in Spike 0)

Measured building blocks (host, Python/ctypes, so Dart numbers will differ): Moshier body position 248 µs, JPL-mode position 76–110 µs, rise/set solve 1.9 ms. A day needs roughly 12 root-finds (≈ 8 evaluations each, 2 bodies) plus 4 horizon events ⇒ **tens of milliseconds cold per day**; a brute-force year of festival evaluation would take tens of seconds. Therefore:

- **Event cache first:** per (engine version, ayanamsa spec) compute once per year: all new/full moons, Sankramanas, Tithi/Nakshatra boundaries are derived by bracketed refinement from these tables. Month/year views read events, they do not re-solve each day.
- **Cheap bracketing, precise refinement:** scan with a low-cost approximate position model; refine each root with the exact engine (≈ 3 evaluations).
- **Profile key & per-day cache:** `calculation_profiles.profile_key` is a *canonical pipe-delimited string* matching `DATABASE_DESIGN.md` §3.3 exactly: `engineId|engineVersion|ayanamsaSpecId|sunriseConv|elevUsed|dayLabelPolicy|monthNaming|samvatsaraScheme|ayanaScheme|ruthuvuScheme|festivalTradition|muhurthamPack|rulePack|lat4|lon4|tzId|tzdataVer`, paired with `gregorian_date` in `day_cache`'s PK `(profile_id, gregorian_date)` (no hashing needed for cache keys; `package:crypto` is kept solely for kernel/dataset SHA-256 verification).
- **Budgets (targets):** single day ≤ 100 ms cold on a mid-range Android reference device, ≤ 5 ms cached; month grid ≤ 300 ms from event cache; year festival index computed in background, ≤ 3 s, progressive UI. These are acceptance criteria for Spike 0 / Phase 5, **not claims**.
- LRU/row-cap pruning is retained; row-cap size will be set from measured row size.

---

### 4.4 `DayLabelPolicy` — which Telugu date does a civil day carry?

Ugadi 2026 shows the problem: Pratipada runs 06:53 (19 Mar) → 04:53 (20 Mar) and touches no sunrise (Hyderabad sunrise ≈ 06:20). Udaya-tithi labelling gives 19 Mar = *Phalguna Amavasya / Vishwavasu* and 20 Mar = *Chaitra Shukla Dwitiya / Parabhava* (Pratipada kshaya), whereas the festival and the Telangana holiday list are on **19 Mar**. The label of a day is therefore a policy:

| Policy | Rule |
|---|---|
| `udaya` | tithi/lunation at sunrise (Drik-style daily header) |
| `madhyahna` | tithi at local solar noon |
| `majorityOfDaytime` | tithi covering most of sunrise→sunset |
| festival override | `FestivalRulePack` may place a festival on a day whose label differs |

The default is fixed only after calibration against the chosen target almanac. The UI always shows the *intra-day* tithi/masa/samvatsara changes ("Amavasya till 06:53, then Pratipada"), so no policy hides information.

---

### 4.5 Convention Registry

Every result stores the registry ids it was computed with.

| Registry | Members (initial) | Notes |
|---|---|---|
| `AyanamsaSpec` | Lahiri(mean), Lahiri(true), Lahiri-ICRC, True-Citra, KP, Raman, Surya-Siddhanta | epoch value + precession model + mean/true; 1″ ≈ 24 s of Sankramana; measured spread 116 min across variants |
| `SunriseConvention` | upper-limb std (−0°50′), IMD Rashtriya (−0°47′), centre-refracted (−0°34′), centre-geometric (0°), + optional elevation dip | default elevation 0 m; measured Hyderabad 2026-03-19 spread 3 m 29 s |
| `DayLabelPolicy` | see 4.4 | |
| `MonthNaming` | Amanta (default); Purnimanta (future full support — not pure display relabeling due to Krishna-paksha festival & Adhika-split differences) | |
| `SamvatsaraScheme` | arithmetic Shaka (default), Jovian (extension) | |
| `AyanaScheme` | nirayana-sankramana (default), sayana-solstice | |
| `RuthuvuScheme` | lunar-month (Telugu default), solar-nirayana, solar-sayana | solar maps need cited source |
| `FestivalTradition` | Smarta (default), Vaishnava | governs Ekadashi Dashami-vedha, Janmashtami/Sri Jayanti, Rama Navami |
| `MuhurthamPack` | Rahu/Yama/Gulika (octants), Durmuhurtham, Varjyam, Amrita, Pradosha, Nishita, Brahma, Abhijit | each pack records its primary source; unsourced packs are disabled |
| `CalculationTradition` | Drik (implemented) | interface for Surya-Siddhanta/Vākya later |
| `FestivalRulePack` | Telugu-Amanta-v1 | versioned pure-Dart rules with citations |

### 4.6 Tolerance & `borderline` policy

See the table in CALCULATION_ENGINE_EVALUATION §6. A discrete outcome (festival date, Adhika month, udaya tithi) is marked `borderline` when any deciding instant lies within the engine+convention error budget of the deciding boundary (default 10 min for Sankramana-vs-new-moon, 2 min for tithi-vs-sunrise). Borderline results are shown with an "almanacs may differ" note instead of a confident date.

---

## 5. UI/UX Architecture & Localization Design

### 5.1 Design Aesthetic: "Modern Digital Telugu Almanac"
- **Visual Hierarchy:** Clean Material 3 cards, generous whitespace, warm cultural palette (Saffron/Kumkuma & Turmeric/Pasupu accents balanced with muted temple-stone surfaces in Light Mode and deep night-indigo surfaces in Dark Mode, avoiding garish clutter).
- **Bundled Telugu Typography:** `Noto Sans Telugu` (UI labels, times, numbers, dense chips) and `Noto Serif Telugu` (app header `తెలుగు పంచాంగం`, Samvatsaram & Festival titles) bundled offline in `assets/fonts/` under SIL Open Font License 1.1 with generous `height: 1.45` line metrics so stacked Telugu *vattulu* and *gunintalu* (e.g., `శ్రీ విశ్వావసు`, `భాద్రపద కృష్ణ తదియ`, `ఋతువు`) **never clip vertically** on any Android OEM renderer.
- **Tri-Mode Language Display (`LanguageDisplayMode`):**
  - `telugu`: Pure authentic Telugu terminology across every label, Tithi, Nakshatra, Rashi, Muhurtham, and description.
  - `english`: Standard English calendar labels + standard scholarly transliteration for Panchangam terms (`Chaitra Shukla Padyami`, `Sri Parabhava`).
  - `bilingual` (**Default / Both**): Primary Telugu script paired seamlessly with concise English subtitle/transliteration so every generation in a Telugu household can read it effortlessly.

### 5.2 Primary Screens & Navigation Flow

Bottom `NavigationBar` with 4 top-level destinations + persistent Location & Quick-Date Top App Bar:

1. **Today / Daily Panchangam (`హోమ్ / దిన పంచాంగం`)**:
   - **Sticky Date & Location Header:** Title `తెలుగు పంచాంగం`, active city pill (tap to switch city), `[ ◀ Prev ]  [ 📅 Selected Date Picker ]  [ Next ▶ ]`, and one-tap `[ Today ]` chip whenever viewing another date. Horizontal swipe (`PageView` / gesture) also steps day-by-day smoothly.
   - **Hero Telugu Calendar Banner:** Telugu Samvatsaram (Telugu + English), Masa (with *Adhika/Kshaya* badge when applicable), Paksham, Udaya Tithi, Vaaram, Ayana, and Ruthuvu, plus visual badges for **Pournami** (🌕), **Amavasya** (🌑), **Sankramanam** (☀️), **Festivals** (🪔), **National Holiday** (🇮🇳), and **State Holiday (Telangana / Andhra Pradesh)** (🏛️).
   - **Structured Expandable Sections (8 Cards):**
     1. *Calendar Overview* (Gregorian date, month, year, weekday, ISO week #, day-of-year #, leap-year indicator + complete Telugu calendar fields).
     2. *Pancha Angas* (Prominent cards for Tithi, Nakshatram + Pada 1–4, Yogam, Karanam sequence, Vaaram — showing exact start/end times, live/sunrise remaining duration progress bar, and `Continues from yesterday` / `Spans into tomorrow` indicators).
     3. *Sunrise & Sunset* (Sunrise, Sunset, Dinamana / daylight length).
     4. *Moon Details* (Moonrise, Moonset, visual Moon phase SVG/Canvas widget + illumination %, Moon Rashi, Next Pournami & Next Amavasya dates/times).
     5. *Daily Muhurtham & Timings* (Color-coded auspicious green vs cautionary amber timeline for Abhijit, Brahma, Amrita Kalam, Pradosham, Nishita Kalam vs Rahu Kalam, Yamagandam, Gulika Kalam, Durmuhurtham, Varjyam).
     6. *Telugu Festivals & Pandagalu* (Rich cards for today's festivals with Telugu/English names, Tithi, Puja observance window, category, regional tag, and description).
     7. *Government Holidays* (National, Central Govt, Telangana & Andhra Pradesh General, Optional, and Bank N.I. Act holidays — displaying only `VERIFIED_PRIMARY` entries with primary G.O./Gazette PDF citation).
     8. *Additional Astronomical Details* (Sun sidereal longitude & Rashi, Moon sidereal longitude, exact Ayanamsa angle, Solar Sankramana date/time, active calculation metadata, `borderline` & ΔT uncertainty indicators).
2. **Calendar (`నెల / సంవత్సర క్యాలెండర్`)**:
   - Segmented toggle between **Monthly Calendar** and **Yearly Calendar** + quick Month/Year jump sheet & "Go to Date" dialog.
   - **Monthly Grid:** Each day cell displays Gregorian day number, concise Telugu Tithi abbreviation (e.g., `శు.పా`, `బ.అ`, or `🌕`/`🌑`), and distinct colored dots/icons for Festivals, National Holidays, State Holidays, and Sankramanam. Tapping any cell opens that date's complete Daily Panchangam.
   - **Yearly Grid:** 12-month overview highlighting festival/holiday density and tapping straight into any month or individual date.
3. **Festivals & Holidays Explorer (`పండుగలు & సెలవులు`)**:
   - Tabs for *Upcoming*, *Month-wise Festivals*, and *Government Holidays* (filterable by National / Central / Telangana / Andhra Pradesh — General, Optional, Bank) + instant Telugu & English search bar and Year switcher (works across DE440s supported years for astronomical festivals, and displays verified bundled years for government G.O. notifications with clear notice when viewing un-notified future years).
4. **Settings (`సెట్టింగులు`)**:
   - Display Language (`తెలుగు` / `English` / `Both`), Saved Locations manager, State Holiday Region (`Telangana` / `Andhra Pradesh` / `Both`), Calculation Tradition, Ayanamsa selector, Sunrise convention, Day Label Policy, Smarta/Vaishnava Tradition, Calendar/Ayana/Ruthuvu conventions, Theme (`System` / `Light` / `Dark`), 12h/24h time format, Notification preferences (daily Panchangam & upcoming festival local reminders), Offline Dataset Update check, and Developer Calculation Inspector.

---

## 6. Offline-First & Dataset Update Architecture

- **Zero Mandatory Network Calls:** The app never performs automatic startup network requests that could stall launch or fail offline.
- **Holiday vs. Festival Separation:**
  - Astronomical festivals work offline across the DE440s ephemeris range (**1849-12-26 … 2150-01-22**, with ΔT high-confidence window `1900–2040` and explicit `deltaTUncertaintySeconds` flagged outside).
  - Government holidays (`national_holidays`, `state_holidays`) depend on annual official Gazette / DoPT / Telangana GAD / Andhra Pradesh GAD notifications published in Q4 of the preceding year. Only datasets transcribed from **primary official PDFs** (`verification_status = 'VERIFIED_PRIMARY'`, with `source_url`, retrieval timestamp, and page citation) may be bundled in release builds; un-notified future holiday dates are never invented.
- **Optional Dataset Updater:** In Settings, an explicit *"Check for Holiday & Rule Dataset Updates"* action fetches a versioned JSON manifest over HTTPS (`dart:io HttpClient`) when online, validates JSON schema version, **Ed25519 asymmetric signature against a pinned public key**, and SHA-256 digest before upserting updated holiday/festival tables into SQLite transactionally while preserving 100% offline fallback if offline or unreachable.
