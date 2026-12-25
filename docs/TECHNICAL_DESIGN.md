# Technical Design Document – Telugu Panchangam (తెలుగు పంచాంగం)

**Project:** Telugu Panchangam – Complete Hindu Calendar  
**Phase:** Phase 1 – Technical Investigation & Architecture  
**Stack:** Flutter 3.44.6 · Dart 3.12.2 · Material 3 · Riverpod 3.5 · Drift SQLite 2.36 · `jpl_moshier_ephemeris_dart` 2.1 (FFI)

---

## 1. Architectural Vision & Design Principles

The **Telugu Panchangam** application is an offline-first, scientifically rigorous, bilingual (Telugu & English) mobile calendar and computational almanac. Its architecture enforces five non-negotiable invariants:

1. **Zero Hardcoded Daily Panchangam Data:** Every Tithi, Nakshatra, Yoga, Karana, Sunrise/Sunset, Moonrise/Moonset, Sankramana, Lunar Month, Samvatsaram, Muhurtham, and Festival date is computed dynamically from real astronomical ephemerides and codified *Dharmasindhu / Nirnayasindhu* rules.
2. **Strict Separation of Concerns:** The astronomical calculation kernel and calendrical rule engines have **zero Flutter/UI imports** and **zero SQLite dependencies**—they are pure, deterministic Dart/FFI modules testable standalone via `dart test` / `flutter test`.
3. **100% Offline Operation:** All ephemeris code, timezone databases (`Asia/Kolkata` and global IANA zones), Telugu Unicode fonts (`Noto Sans Telugu` & `Noto Serif Telugu`), master Panchangam terminology, city coordinates, festival rules, and verified government holiday notifications ship inside the APK bundle. No remote API, account login, analytics tracker, or cloud backend is required.
4. **60/120 FPS Responsive UI via Dedicated Worker Isolate:** Stateful C FFI ephemeris computations run inside a long-lived background `Isolate` backed by a two-tier cache (in-memory LRU + Drift SQLite), ensuring instant single-day navigation (`< 5 ms`) and smooth 30-day Month / 365-day Year grid rendering (`< 40 ms`).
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
        SyncDS["OptionalDatasetUpdater (HTTPS JSON Signature/Schema Validator)"]
    end

    subgraph Calc["5. Calculation Engine Layer (Background Isolate)"]
        IsoBridge["CalculationIsolatePool (Serialized Worker)"]
        AstroPort["AstronomicalEngine Interface"]
        JmeImpl["JmeFfiAstronomicalEngine (Moshier DE404 / ELP2000-82B / JPL)"]
        MeeusImpl["MeeusAstronomiaEngine (Pure-Dart Verification / Fallback)"]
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
    AstroPort --> JmeImpl
    AstroPort --> MeeusImpl
```

### Layer Dependency Rules
- **Presentation (`lib/features/*/presentation`, `lib/app/`)**: Depends only on `State` and `Domain` entities plus `core/localization` and `core/theme`. Never touches `Drift` or `jpl_moshier_ephemeris_dart`.
- **Application / State (`lib/features/*/application`)**: Riverpod `Notifier` / `AsyncNotifier` providers orchestrating reactive updates whenever `selectedDate`, `activeLocation`, or `calculationConfig` changes.
- **Domain (`lib/domain/`)**: Immutable value objects, sealed result types, and repository interfaces. Zero third-party UI or database imports.
- **Calculation (`lib/calculation/`)**: Pure computational astronomy, root-finding solvers, Amanta lunar month state machine, Muhurtham math, and festival *Nirnaya* rule evaluator. Depends only on `jpl_moshier_ephemeris_dart`, `astronomia`, and `timezone`.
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
│   ├── data/
│   │   ├── master_panchangam_te_en.json     # 60 Samvatsaralu, 12 Masalu, 30 Tithis, 27 Nakshatras (+Ghati offsets), 27 Yogas, 11 Karanas, 12 Rashis, 6 Ruthuvulu, 2 Ayanas, 7 Vaarams
│   │   ├── cities_seed.json                 # Hyderabad (default), AP/Telangana districts, major Indian & global Telugu diaspora cities
│   │   ├── festival_rules_seed.json         # Structured Dharmasindhu Nirnaya rules & Telugu/English descriptions for 40+ festivals
│   │   └── holidays/
│   │       ├── india_central_2025_2026.json # Verified DoPT notifications (e.g. F.No.12/2/2023-JCA)
│   │       └── telangana_2025_2026.json     # Verified Telangana GAD notifications (e.g. G.O.Rt.No.1715 & G.O.Rt.No.1716)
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
│   │   │   ├── astronomical_engine.dart     # Abstract engine contract
│   │   │   ├── jme_ffi_engine.dart          # Primary native C engine (Moshier / ELP2000-82B / JPL)
│   │   │   ├── meeus_dart_engine.dart       # Secondary pure-Dart engine
│   │   │   ├── root_finder.dart             # Safeguarded Newton-Raphson / Brent solver on S^1 circle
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

Traditional Hindu and Telugu festival dates **cannot** be computed by naive `udayaTithi == targetTithi` matching—as demonstrated by **Ugadi 2026 (`2026-03-19`)** where Chaitra Shukla Pratipada is a *Kshaya Tithi* (`06:52 AM` to next day `04:52 AM`, touching neither sunrise), or **Maha Shivaratri** (*Nishita-vyapini*), or **Deepavali** (*Pradosha-vyapini*), or **Atla Taddi** (*Chandrodaya-vyapini*).

We model festival rules declaratively using a typed **Nirnaya Rule DSL** stored in `festival_calculation_rules` and evaluated against exact astronomical day windows:

#### A. Supported *Kala-Vyapti* (Observance Time Windows)
Given $\text{SR}(D)$, $\text{SS}(D)$, $\text{SR}(D+1)$, $\text{Dinamana} = \text{SS} - \text{SR}$, and $\text{Ratrimana} = \text{SR}_{+1} - \text{SS}$:
1. **`ARUNODAYA`**: $[\text{SR} - 4\text{ Ghatis (96 min)},\; \text{SR}]$ — used for *Naraka Chaturdashi* Abhyanga Snanam, *Vaikuntha / Smarta-Vaishnava Ekadashi Dashami-Vedha* check, and *Ratha Saptami*.
2. **`UDAYA` (Sunrise)**: Instant $\text{SR}(D)$ (with automatic *Kshaya Tithi* fallback: if target Tithi starts $> \text{SR}(D)$ and ends $< \text{SR}(D+1)$, assigned to day $D$ for *Purvaviddha*-eligible festivals like **Ugadi**, or $D$ / $D+1$ per specific *Vedha* rule).
3. **`PURVAHNA`** (First $1/5$ or $1/3$ of daytime): Used for **Akshaya Tritiya**.
4. **`MADHYAHNA`** (Middle $1/5$ of *Panchadha* daytime: $[\text{SR} + \frac{2}{5}\text{Dinamana},\; \text{SR} + \frac{3}{5}\text{Dinamana}]$, or middle $1/3$ *Trisadha*): Used for **Sri Rama Navami**, **Vinayaka Chavithi**, **Durga Ashtami**, **Subrahmanya Shashti**, and **Rishi Panchami**.
5. **`APARAHNA`** (4th $1/5$ of *Panchadha* daytime: $[\text{SR} + \frac{3}{5}\text{Dinamana},\; \text{SR} + \frac{4}{5}\text{Dinamana}]$): Used for **Vijayadashami (Dasara)** (combined with *Shravana Nakshatra* check).
6. **`SAYAHNA`** (5th $1/5$ of daytime ending at Sunset): Used for **Narasimha Jayanti** (with *Swati Nakshatra* check).
7. **`PRADOSHA`** ($[\text{SS},\; \text{SS} + \frac{3}{15}\text{Ratrimana}]$): Used for **Deepavali (Lakshmi Puja)**, **Karthika Pournami**, **Holi (Kamadahana)**, and **Vat Savitri / Purnima** variants.
8. **`NISHITA`** ($[\text{SS} + \frac{7}{15}\text{Ratrimana},\; \text{SS} + \frac{8}{15}\text{Ratrimana}]$): Used for **Maha Shivaratri** and **Sri Krishna Janmashtami** (with *Rohini Nakshatra* Sri Jayanti distinction).
9. **`CHANDRODAYA` (Moonrise)**: Instant of local Moonrise $\text{MR}(D)$ after Sunset: Used for **Atla Taddi** (Ashwayuja Bahula Tritiya at Moonrise) and **Sankashti Chaturthi**.

#### B. Multi-Day, Solar, and Regional Telugu Rules
- **Two-Day Tie-Breaking (*Ubhadina Vyapti*):**
  - If target Tithi covers the required *Kala-vyapti* on **both** day $D$ and day $D+1$: resolved by `tie_breaker` (`FIRST_DAY` / `SECOND_DAY` / `GREATER_OVERLAP` / `NAKSHATRA_YOGA`, e.g., *Paraviddha* preference avoiding *Saptami-viddha* for Durga Ashtami and avoiding *Dashami-viddha* for Ekadashi).
  - If target Tithi covers the required *Kala-vyapti* on **neither** day: resolved by `neither_day_fallback` (e.g., *Purva-dina* vs *Para-dina* or closest boundary overlap per *Dharmasindhu*).
- **Adhika Masam Policy:** In a year with an Adhika Masam (such as *Adhika Jyeshtha 2026*), standard annual festivals belong to the **Nija (Shuddha) Masam** (`adhika_policy = NIJA_ONLY`), while monthly observances (Ekadashi, Pradosham, Masa Shivaratri, Sankashti, Pournami, Amavasya) occur in **both** Adhika and Nija months (`BOTH_ADHIKA_AND_NIJA`).
- **Special Algorithmic Solvers (`special_festival_solvers.dart`):**
  1. **Makara Sankranti Trilogy (Bhogi · Makara Sankranti · Kanuma):** Driven by exact sidereal **Makara Sankramana** ($\lambda_{\odot} = 270^\circ$). Under Telugu Panchangam rules, if Makara Sankramana occurs before Sunset on day $D$, Makara Sankranti is observed on $D$; if it occurs after Sunset at night, Makara Sankranti is observed on $D+1$ (e.g., Sankramana night of Jan 14, 2026 $\implies$ **Makara Sankranti on Jan 15, 2026**, **Bhogi on Jan 14, 2026**, **Kanuma on Jan 16, 2026**, matching Telangana `G.O.Rt.No.1715`!).
  2. **Varalakshmi Vratam:** The Friday (`Shukravaaram`) in **Nija Sravana Shukla Paksham** immediately preceding (or coinciding with) Sravana Pournami.
  3. **Bonalu (Telangana Regional Cycle):** Ashadha Masam cycle—Golconda Bonalu opening (first Thursday/Sunday after Ashadha Shukla Pratipada), Secunderabad Ujjaini Mahankali Bonalu (3rd Sunday of Ashadham), and Hyderabad Lal Darwaza / Old City Bonalu (following Sunday in late Ashadham / early Sravanam).
  4. **Bathukamma (9-Day Telangana State Festival):** Starts on **Bhadrapada Amavasya** (*Engili Poola Bathukamma* / Mahalaya Amavasya), progresses daily through the 8 days of Ashwayuja Shukla Paksham, and culminates on *Saddula Bathukamma* (Ashwayuja Shukla Ashtami / Durgashtami, accounting for any Kshaya/Vriddhi Tithi inside Sharannavaratri so the 9th day aligns properly before Dasara).
  5. **Hanuman Jayanti (Dual Pan-Indian & Telugu Support):** Both **Chaitra Pournami** (*Hanuman Jayanti / Hanuman Deeksha Prarambham*) and **Vaisakha Bahula Dashami** with Purvabhadra/Uttarabhadra (*Telugu Hanuman Jayanti* celebrated across Andhra Pradesh & Telangana).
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
  - Users can manually enter arbitrary `(name, latitude [-66°..+66°], longitude [-180°..+180°], timezoneId)` and save unlimited favorite locations.
- **Reactive Recalculation:** Switching location updates `ActiveLocationNotifier`, invalidating active Riverpod providers and immediately recomputing Sunrise, Sunset, Moonrise, Moonset, local *Udaya Tithi*, Muhurthams, and location-dependent Festival *Nirnaya* dates.

---

### 4.3 Two-Tier Caching & Worker Isolate Performance Design

| Operation | Cold Compute (Isolate, `libjme`) | Warm SQLite Cache Hit | In-Memory LRU Hit |
| :--- | :---: | :---: | :---: |
| Single Day Complete Panchangam | `~3–6 ms` | `~1.5 ms` | `< 0.1 ms` |
| Monthly Calendar Grid (30–31 days) | `~45–75 ms` (batched in single Isolate message) | `~8 ms` | `< 0.5 ms` |
| Yearly Festival & Holiday Index (365 days) | `~180–280 ms` (background precompute + cached) | `~12 ms` | `< 1 ms` |

- **Cache Key Deterministic Hash:**
  $$\text{CacheKey} = \text{SHA256}\big(\text{engineName} \parallel \text{engineVersion} \parallel \text{round}(\phi, 4) \parallel \text{round}(\lambda, 4) \parallel \text{tzId} \parallel \text{ayanamsa} \parallel \text{sunriseMode} \parallel \text{calendarMode}\big)$$
- Whenever the user changes location, Ayanamsa, or sunrise convention, the config hash changes cleanly without corrupting cached data for previously visited cities, and stale cache rows exceeding a configurable row cap (e.g. 5,000 day snapshots $\approx 8\text{ MB}$) are pruned via LRU.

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
   - **Hero Telugu Calendar Banner:** Telugu Samvatsaram (Telugu + English), Masa (with *Adhika/Kshaya* badge when applicable), Paksham, Udaya Tithi, Vaaram, Ayana, and Ruthuvu, plus visual badges for **Pournami** (🌕), **Amavasya** (🌑), **Sankramanam** (☀️), **Festivals** (🪔), **National Holiday** (🇮🇳), and **Telangana State Holiday** (🏛️).
   - **Structured Expandable Sections (8 Cards):**
     1. *Calendar Overview* (Gregorian date, month, year, weekday, ISO week #, day-of-year #, leap-year indicator + complete Telugu calendar fields).
     2. *Pancha Angas* (Prominent cards for Tithi, Nakshatram + Pada 1–4, Yogam, Karanam sequence, Vaaram — showing exact start/end times, live/sunrise remaining duration progress bar, and `Continues from yesterday` / `Spans into tomorrow` indicators).
     3. *Sunrise & Sunset* (Sunrise, Sunset, Dinamana / daylight length).
     4. *Moon Details* (Moonrise, Moonset, visual Moon phase SVG/Canvas widget + illumination %, Moon Rashi, Next Pournami & Next Amavasya dates/times).
     5. *Daily Muhurtham & Timings* (Color-coded auspicious green vs cautionary amber timeline for Abhijit, Brahma, Amrita Kalam, Pradosham, Nishita Kalam vs Rahu Kalam, Yamagandam, Gulika Kalam, Durmuhurtham, Varjyam).
     6. *Telugu Festivals & Pandagalu* (Rich cards for today's festivals with Telugu/English names, Tithi, Puja observance window, category, regional tag, and description).
     7. *Government Holidays* (National, Central Govt, Telangana General, Telangana Optional, Bank N.I. Act holidays with official G.O. notification citation).
     8. *Additional Astronomical Details* (Sun sidereal longitude & Rashi, Moon sidereal longitude, exact Ayanamsa angle, Solar Sankramana date/time, active calculation metadata).
2. **Calendar (`నెల / సంవత్సర క్యాలెండర్`)**:
   - Segmented toggle between **Monthly Calendar** and **Yearly Calendar** + quick Month/Year jump sheet & "Go to Date" dialog.
   - **Monthly Grid:** Each day cell displays Gregorian day number, concise Telugu Tithi abbreviation (e.g., `శు.పా`, `బ.అ`, or `🌕`/`🌑`), and distinct colored dots/icons for Festivals, National Holidays, State Holidays, and Sankramanam. Tapping any cell opens that date's complete Daily Panchangam.
   - **Yearly Grid:** 12-month overview highlighting festival/holiday density and tapping straight into any month or individual date.
3. **Festivals & Holidays Explorer (`పండుగలు & సెలవులు`)**:
   - Tabs for *Upcoming*, *Month-wise Festivals*, and *Government Holidays* (filterable by National / Central / Telangana General / Telangana Optional / Bank) + instant Telugu & English search bar and Year switcher (works across historical & future years for astronomical festivals, and displays verified bundled years for government G.O. notifications with clear notice when viewing un-notified future years).
4. **Settings (`సెట్టింగులు`)**:
   - Display Language (`తెలుగు` / `English` / `Both`), Saved Locations manager, Calculation Tradition, Ayanamsa selector, Sunrise convention, Calendar/Ayana/Ruthuvu convention, Theme (`System` / `Light` / `Dark`), 12h/24h time format, Notification preferences (daily Panchangam & upcoming festival local reminders), Offline Dataset Update check, and Developer Calculation Inspector.

---

## 6. Offline-First & Dataset Update Architecture

- **Zero Mandatory Network Calls:** The app never performs automatic startup network requests that could stall launch or fail offline.
- **Holiday vs. Festival Separation:**
  - Astronomical festivals work offline for **any year** supported by the ephemeris engine (e.g., 1900–2100+ out of the box).
  - Government holidays (`national_holidays`, `state_holidays`) depend on annual official Gazette / DoPT / Telangana GAD notifications that governments publish in Q4 of the preceding year. We bundle verified official datasets (with exact notification numbers such as DoPT `F.No.12/2/2023-JCA` and Telangana `G.O.Rt.No.1715` & `G.O.Rt.No.1716` for 2026) and never invent un-notified government holiday dates.
- **Optional Dataset Updater:** In Settings, an explicit *"Check for Holiday & Rule Dataset Updates"* action fetches a versioned JSON manifest over HTTPS when online, validates JSON schema version and SHA-256 integrity, and upserts updated `government_holidays` / `festival_definitions` into SQLite transactionally while preserving 100% offline fallback if offline or unreachable.
