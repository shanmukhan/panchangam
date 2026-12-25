# Database Design Document – Telugu Panchangam

**Project:** Telugu Panchangam – Complete Hindu Calendar  
**Phase:** Phase 1 – Database Architecture  
**Database Engine:** SQLite 3 via **Drift ORM (`drift: ^2.36.0` + `drift_flutter: ^0.3.1`)**

---

## 1. Database Design Philosophy

1. **No Pre-populated Daily Panchangam Dumps:** Consistent with Section 11, daily Panchangam values are **never** stored as static manually entered calendars. Instead, SQLite stores:
   - **Canonical Master Datasets** (bilingual Telugu & English tables for the 60 Samvatsaralu, 12 Masalu, 30 Tithis, 27 Nakshatras with Ghati offsets, 27 Yogas, 11 Karanas, 7 Vaarams, 6 Ruthuvulu, 2 Ayanas, and 12 Rashis).
   - **Declarative Festival Definitions & *Nirnaya* Rules** + dynamically computed/cached `festival_occurrences`.
   - **Authoritative Year-Specific Government Holiday Notifications** (`national_holidays` and `state_holidays`), strictly separated from astronomical festival calculations and carrying full official Gazette / G.O. provenance.
   - **Locations & User Preferences**.
   - **Deterministic Astronomical Calculation Cache & Metadata** (`calculation_profiles` + `cached_panchangam_results`) so visited dates/months load in `< 2 ms` offline while retaining full provenance and sub-second precision.
2. **Sub-Second Timestamp Precision:** All astronomical transition instants (Tithi/Nakshatra/Yoga/Karana start & end, Sunrise/Sunset, Moonrise/Moonset, Sankramana, Puja windows) are stored as **64-bit `INTEGER` UTC epoch milliseconds (`utc_ms`)** paired with an explicit **IANA `timezone_id`** (e.g., `Asia/Kolkata`). Civil calendar dates are stored as canonical ISO-8601 `TEXT` (`YYYY-MM-DD`) plus integer `epoch_day` for fast range indexing. Zero precision is lost to string rounding or local DST ambiguity.
3. **SQLite Performance & Integrity Configuration:**
   - `PRAGMA foreign_keys = ON;`
   - `PRAGMA journal_mode = WAL;` (concurrent background isolate writes + UI reads without locking)
   - `PRAGMA synchronous = NORMAL;`
   - Transactional schema migrations and idempotent versioned seeders (`dataset_versions` tracking).

---

## 2. Entity-Relationship Diagram

```mermaid
erDiagram
    RUTHUVUS ||--o{ TELUGU_MONTHS : "contains (2 months)"
    SAMVATSARAS {
        int cycle_index PK "1..60"
        text name_te
        text name_en
        text meaning_te
        text meaning_en
    }
    RUTHUVUS {
        int ruthuvu_index PK "1..6"
        text name_te
        text name_en
        text season_meaning_en
    }
    AYANAS {
        int ayana_index PK "1..2"
        text name_te
        text name_en
        real nirayana_start_deg
        real nirayana_end_deg
    }
    TELUGU_MONTHS {
        int month_index PK "1..12"
        text name_te
        text name_en
        int ruthuvu_index FK
    }
    TITHIS {
        int tithi_index PK "1..30"
        text paksha "SHUKLA | KRISHNA"
        int paksha_day "1..15"
        text name_te
        text name_en
        text abbrev_te
        text tithi_class "NANDA | BHADRA | JAYA | RIKTA | PURNA"
    }
    NAKSHATRAS {
        int nakshatra_index PK "1..27"
        text name_te
        text name_en
        real start_deg
        real end_deg
        real varjyam_offset_ghatis
        real varjyam_secondary_offset_ghatis
        real amrita_offset_ghatis
    }
    YOGAS {
        int yoga_index PK "1..27"
        text name_te
        text name_en
        text auspiciousness
    }
    KARANAS {
        int karana_index PK "1..11"
        text karana_kind "CHARA | STHIRA"
        int chara_cycle_order "nullable 0..6"
        text name_te
        text name_en
    }
    VAARAMS {
        int weekday_iso PK "1=Mon..7=Sun"
        text name_te
        text sanskrit_name_te
        text name_en
        text abbrev_te
        int rahu_octant "1..8"
        int yama_octant "1..8"
        int gulika_octant "1..8"
        text durmuhurtham_slots_json
    }
    RASHIS {
        int rashi_index PK "1..12"
        text name_te
        text name_en
        text sankramana_name_te
        text sankramana_name_en
        real start_deg
        real end_deg
    }

    FESTIVAL_DEFINITIONS ||--|{ FESTIVAL_CALCULATION_RULES : "governed by"
    FESTIVAL_DEFINITIONS ||--o{ FESTIVAL_OCCURRENCES : "materializes as"
    CALCULATION_PROFILES ||--o{ FESTIVAL_OCCURRENCES : "computed under"
    CALCULATION_PROFILES ||--o{ CACHED_PANCHANGAM_RESULTS : "computed under"
    LOCATIONS ||--o{ CALCULATION_PROFILES : "located at"
    LOCATIONS ||--o{ USER_PREFERENCES : "active location"

    FESTIVAL_DEFINITIONS {
        text festival_code PK
        text name_te
        text name_en
        text short_desc_te
        text short_desc_en
        text category
        text regional_applicability
        int is_major
    }
    FESTIVAL_CALCULATION_RULES {
        int rule_id PK
        text festival_code FK
        text calendar_convention "AMANTA"
        text rule_type "LUNAR_TITHI | SOLAR_SANKRAMANA | WEEKDAY_IN_PAKSHA | MULTI_DAY_SPAN | CUSTOM_SOLVER"
        int target_month_index
        text target_paksha
        int target_tithi_index
        int target_rashi_index
        int target_nakshatra_index
        int target_weekday_iso
        text kala_vyapti "UDAYA | ARUNODAYA | PURVAHNA | MADHYAHNA | APARAHNA | SAYAHNA | PRADOSHA | NISHITA | CHANDRODAYA"
        text vedha_tie_breaker
        text adhika_masam_policy "NIJA_ONLY | BOTH | ADHIKA_ONLY"
        int day_offset
        text extra_params_json
    }
    FESTIVAL_OCCURRENCES {
        int occurrence_id PK
        text festival_code FK
        int profile_id FK
        int gregorian_year
        text observance_date "YYYY-MM-DD"
        int associated_tithi_index FK
        int puja_start_utc_ms
        int puja_end_utc_ms
        text nirnaya_explanation
        int computed_at_utc_ms
    }
    NATIONAL_HOLIDAYS {
        int holiday_id PK
        text holiday_date "YYYY-MM-DD"
        int notification_year
        text name_en
        text name_te
        text category "NATIONAL | CENTRAL_GAZETTED | CENTRAL_RESTRICTED"
        text region_scope "ALL_INDIA | DELHI_CGEWCC | HYDERABAD_CGEWCC"
        text notification_source
        int is_moon_sighting_dependent
        int last_updated_utc_ms
    }
    STATE_HOLIDAYS {
        int holiday_id PK
        text holiday_date "YYYY-MM-DD"
        int notification_year
        text state_code "TG | AP"
        text state_name
        text name_en
        text name_te
        text category "STATE_GENERAL | STATE_OPTIONAL | BANK_NI_ACT"
        text notification_source
        int is_moon_sighting_dependent
        int last_updated_utc_ms
    }
    LOCATIONS {
        int location_id PK
        text city_name_en
        text city_name_te
        text state_region_en
        text state_region_te
        text country_code
        real latitude
        real longitude
        real elevation_m
        text timezone_id
        int is_builtin
        int is_favorite
        int created_at_utc_ms
    }
    USER_PREFERENCES {
        int singleton_id PK "Always 1"
        text language_mode "BOTH | TE | EN"
        int active_location_id FK
        text calculation_tradition "DRIK_GANITA"
        text ayanamsa_mode "LAHIRI | TRUE_CITRA | LAHIRI_ICRC | KP | RAMAN | SURYA_SIDDHANTA"
        text sunrise_convention "DISC_CENTER_REFRACTED | HINDU_TRUE_CENTER | UPPER_LIMB"
        text calendar_convention "TELUGU_AMANTA"
        text ayana_convention "NIRAYANA_SANKALPA | TROPICAL_SOLSTICE"
        text ruthuvu_convention "LUNAR_TELUGU | SOLAR_TROPICAL"
        text theme_mode "SYSTEM | LIGHT | DARK"
        int use_24h_format
        int notifications_enabled
        int daily_reminder_minutes_from_midnight
        int updated_at_utc_ms
    }
    CALCULATION_PROFILES {
        int profile_id PK
        text profile_hash UK
        text engine_name
        text engine_version
        text ayanamsa_mode
        text calculation_convention
        text sunrise_convention
        text ayana_convention
        text ruthuvu_convention
        int location_id FK
        real latitude
        real longitude
        real elevation_m
        text timezone_id
        int created_at_utc_ms
    }
    CACHED_PANCHANGAM_RESULTS {
        int profile_id PK, FK
        text gregorian_date PK "YYYY-MM-DD"
        int epoch_day
        int samvatsara_index FK
        int telugu_month_index FK
        int is_adhika_masam
        int is_kshaya_masam
        int udaya_tithi_index FK
        int udaya_nakshatra_index FK
        int is_pournami
        int is_amavasya
        int sankramana_rashi_index
        int sunrise_utc_ms
        int sunset_utc_ms
        real ayanamsa_deg
        text payload_json "Full serialized DailyPanchangam snapshot"
        int calculated_at_utc_ms
    }
```

---

## 3. Detailed Table Schemas & Constraints

### 3.1 Master Telugu Calendar & Pancha Anga Tables

#### 1. `samvatsaras` (60 Rows – *Prabhavadi Shashti Samvatsaralu*)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `cycle_index` | `INTEGER` | `PRIMARY KEY CHECK (cycle_index BETWEEN 1 AND 60)` | 1 = ప్రభవ (Prabhava) … 39 = విశ్వావసు (Vishwavasu) … 40 = పరాభవ (Parabhava) … 60 = అక్షయ (Akshaya) |
| `name_te` | `TEXT` | `NOT NULL UNIQUE` | Authentic Telugu script name |
| `name_en` | `TEXT` | `NOT NULL UNIQUE` | Standard scholarly English transliteration |
| `meaning_te` | `TEXT` | `NULL` | Traditional Telugu meaning / attribute |
| `meaning_en` | `TEXT` | `NULL` | Traditional English meaning / gloss |

#### 2. `ruthuvus` (6 Rows)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `ruthuvu_index` | `INTEGER` | `PRIMARY KEY CHECK (ruthuvu_index BETWEEN 1 AND 6)` | 1..6 (Vasantha, Greeshma, Varsha, Sharad, Hemanta, Shishira) |
| `name_te` | `TEXT` | `NOT NULL` | `వసంత ఋతువు`, `గ్రీష్మ ఋతువు`, `వర్ష ఋతువు`, `శరదృతువు`, `హేమంత ఋతువు`, `శిశిర ఋతువు` |
| `name_en` | `TEXT` | `NOT NULL` | `Vasantha Ruthuvu`, `Greeshma Ruthuvu`, etc. |
| `season_meaning_en` | `TEXT` | `NOT NULL` | `Spring`, `Summer`, `Monsoon`, `Autumn`, `Pre-Winter`, `Winter` |

#### 3. `ayanas` (2 Rows)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `ayana_index` | `INTEGER` | `PRIMARY KEY CHECK (ayana_index IN (1, 2))` | 1 = Uttarayanam, 2 = Dakshinayanam |
| `name_te` | `TEXT` | `NOT NULL` | `ఉత్తరాయణం`, `దక్షిణాయనం` |
| `name_en` | `TEXT` | `NOT NULL` | `Uttarayanam`, `Dakshinayanam` |
| `nirayana_start_deg` | `REAL` | `NOT NULL` | `270.0` (Makara) for Uttarayanam; `90.0` (Karkataka) for Dakshinayanam |
| `nirayana_end_deg` | `REAL` | `NOT NULL` | `90.0` / `270.0` |

#### 4. `telugu_months` (12 Rows)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `month_index` | `INTEGER` | `PRIMARY KEY CHECK (month_index BETWEEN 1 AND 12)` | 1 = Chaitram (`చైత్రం`) … 12 = Phalgunam (`ఫాల్గుణం`) |
| `name_te` | `TEXT` | `NOT NULL UNIQUE` | Telugu script month name |
| `name_en` | `TEXT` | `NOT NULL UNIQUE` | English transliteration |
| `ruthuvu_index` | `INTEGER` | `NOT NULL REFERENCES ruthuvus(ruthuvu_index)` | Maps pairs of months $(1,2)\to 1 \dots (11,12)\to 6$ |

#### 5. `tithis` (30 Rows)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `tithi_index` | `INTEGER` | `PRIMARY KEY CHECK (tithi_index BETWEEN 1 AND 30)` | $1..14$ Shukla Padyami–Chaturdashi, $15$ Pournami, $16..29$ Krishna Padyami–Chaturdashi, $30$ Amavasya |
| `paksha` | `TEXT` | `NOT NULL CHECK (paksha IN ('SHUKLA', 'KRISHNA'))` | `SHUKLA` ($1..15$, శుక్ల పక్షం) or `KRISHNA` ($16..30$, కృష్ణ / బహుళ పక్షం) |
| `paksha_day` | `INTEGER` | `NOT NULL CHECK (paksha_day BETWEEN 1 AND 15)` | 1..15 within the fortnight |
| `name_te` | `TEXT` | `NOT NULL` | Telugu Tithi name (`పాడ్యమి`, `విదియ`, `తదియ`, `చవితి` … `పౌర్ణమి`, `అమావాస్య`) |
| `name_en` | `TEXT` | `NOT NULL` | English transliteration (`Padyami / Pratipada`, `Vidiya / Dwitiya`, etc.) |
| `abbrev_te` | `TEXT` | `NOT NULL` | Compact label for Monthly Calendar cells (`శు.పా`, `శు.వి`, `పౌర్ణమి`, `బ.పా`, `అమా`) |
| `tithi_class` | `TEXT` | `NOT NULL` | `NANDA`, `BHADRA`, `JAYA`, `RIKTA`, `PURNA` |

#### 6. `nakshatras` (27 Rows)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `nakshatra_index` | `INTEGER` | `PRIMARY KEY CHECK (nakshatra_index BETWEEN 1 AND 27)` | 1 = అశ్విని (Ashwini) … 27 = రేవతి (Revati) |
| `name_te` | `TEXT` | `NOT NULL UNIQUE` | Authentic Telugu script (`అశ్విని`, `భరణి`, `కృత్తిక`, `రోహిణి`, `మృగశిర`, `ఆర్ద్ర` …) |
| `name_en` | `TEXT` | `NOT NULL UNIQUE` | Standard English name |
| `start_deg` | `REAL` | `NOT NULL` | $(i - 1) \times 40.0 / 3.0$ |
| `end_deg` | `REAL` | `NOT NULL` | $i \times 40.0 / 3.0$ |
| `varjyam_offset_ghatis` | `REAL` | `NOT NULL` | Primary Varjyam start offset out of 60 Ghatis |
| `varjyam_secondary_offset_ghatis` | `REAL` | `NULL` | Optional secondary offset where applicable (e.g., Moola end-of-star rule) |
| `amrita_offset_ghatis` | `REAL` | `NOT NULL` | Amrita Kalam start offset out of 60 Ghatis |

#### 7. `yogas` (27 Rows)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `yoga_index` | `INTEGER` | `PRIMARY KEY CHECK (yoga_index BETWEEN 1 AND 27)` | 1 = విష్కంభం (Vishkambha) … 27 = వైధృతి (Vaidhriti) |
| `name_te` | `TEXT` | `NOT NULL UNIQUE` | Telugu Yoga name |
| `name_en` | `TEXT` | `NOT NULL UNIQUE` | English Yoga name |
| `auspiciousness` | `TEXT` | `NOT NULL` | `SHUBHA`, `ASHUBHA`, `MISRA` |

#### 8. `karanas` (11 Rows)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `karana_index` | `INTEGER` | `PRIMARY KEY CHECK (karana_index BETWEEN 1 AND 11)` | 1..7 Movable (*Chara*), 8..11 Fixed (*Sthira*) |
| `karana_kind` | `TEXT` | `NOT NULL CHECK (karana_kind IN ('CHARA', 'STHIRA'))` | Movable vs Fixed |
| `chara_cycle_order` | `INTEGER` | `NULL` | `0..6` for Bava..Vishti; `NULL` for Shakuni, Chatushpada, Nagava, Kimstughna |
| `name_te` | `TEXT` | `NOT NULL UNIQUE` | `బవ`, `బాలవ`, `కౌలవ`, `తైతిల`, `గరజ`, `వణిజ`, `విష్టి (భద్ర)`, `శకుని`, `చతుష్పాద`, `నాగవ`, `కింస్తుఘ్న` |
| `name_en` | `TEXT` | `NOT NULL UNIQUE` | English transliteration |

#### 9. `vaarams` (7 Rows)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `weekday_iso` | `INTEGER` | `PRIMARY KEY CHECK (weekday_iso BETWEEN 1 AND 7)` | Dart `DateTime.monday` (1) .. `DateTime.sunday` (7) |
| `name_te` | `TEXT` | `NOT NULL` | `సోమవారం` .. `ఆదివారం` |
| `sanskrit_name_te` | `TEXT` | `NOT NULL` | Traditional Sankalpa form (`ఇందువాసరే` .. `భానువాసరే`) |
| `name_en` | `TEXT` | `NOT NULL` | `Monday` .. `Sunday` |
| `abbrev_te` | `TEXT` | `NOT NULL` | `సో`, `మంగళ`, `బు`, `గు`, `శు`, `శ`, `ఆ` |
| `rahu_octant` | `INTEGER` | `NOT NULL CHECK (rahu_octant BETWEEN 1 AND 8)` | Daytime 1/8th slot for Rahu Kalam |
| `yama_octant` | `INTEGER` | `NOT NULL CHECK (yama_octant BETWEEN 1 AND 8)` | Daytime 1/8th slot for Yamagandam |
| `gulika_octant` | `INTEGER` | `NOT NULL CHECK (gulika_octant BETWEEN 1 AND 8)` | Daytime 1/8th slot for Gulika Kalam |
| `durmuhurtham_slots_json` | `TEXT` | `NOT NULL` | Structured JSON array of 1/15th day/night slots (e.g. Tuesday `[ {"period":"DAY","index":4}, {"period":"NIGHT","index":7} ]`) |

#### 10. `rashis` (12 Rows)
| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `rashi_index` | `INTEGER` | `PRIMARY KEY CHECK (rashi_index BETWEEN 1 AND 12)` | 1 = మేషం (Mesham) … 12 = మీనం (Meenam) |
| `name_te` | `TEXT` | `NOT NULL UNIQUE` | Telugu Rashi name |
| `name_en` | `TEXT` | `NOT NULL UNIQUE` | English transliteration |
| `sankramana_name_te` | `TEXT` | `NOT NULL` | e.g., `మకర సంక్రాంతి / మకర సంక్రమణం` |
| `sankramana_name_en` | `TEXT` | `NOT NULL` | e.g., `Makara Sankramanam` |
| `start_deg` | `REAL` | `NOT NULL` | `(rashi_index - 1) * 30.0` |
| `end_deg` | `REAL` | `NOT NULL` | `rashi_index * 30.0` |

---

### 3.2 Festivals & Government Holidays Tables

#### 11. `festival_definitions`
- Stores master bilingual metadata for 40+ Hindu & regional Telugu festivals (Ugadi, Sri Rama Navami, Hanuman Jayanti [Pan-Indian & Telugu Vaisakha], Akshaya Tritiya, Narasimha Jayanti, Vat Savitri, Bonalu, Varalakshmi Vratam, Raksha Bandhan, Sri Krishna Janmashtami, Vinayaka Chavithi, Rishi Panchami, Bathukamma [Engili Poola through Saddula], Sharannavaratri, Durga Ashtami, Vijayadashami, Atla Taddi, Naraka Chaturdashi, Deepavali, Nagula Chavithi, Karthika Pournami, Subrahmanya Shashti, Vaikuntha / Mukkoti Ekadashi, Bhogi, Makara Sankranti, Kanuma, Ratha Saptami, Bhishma Ekadashi, Maha Shivaratri, Holi, Guru Purnima, Vasantha Panchami, etc.).
- Columns: `festival_code` (`TEXT PK`), `name_te`, `name_en`, `short_desc_te`, `short_desc_en`, `category` (`MAJOR_FESTIVAL`, `VRATAM`, `REGIONAL_TELUGU`, `JAYANTI`, `SOLAR_FESTIVAL`, `MASIK_OBSERVANCE`), `regional_applicability` (`ALL_TELUGU`, `TELANGANA`, `ANDHRA_PRADESH`, `PAN_INDIA`), `is_major` (`INTEGER`).

#### 12. `festival_calculation_rules`
- Stores codified *Nirnaya* rules separating festival logic from presentation.
- Indexed on `(calendar_convention, target_month_index, rule_type)`.

#### 13. `festival_occurrences`
- Materialized cache of solved festival dates for `(profile_id, gregorian_year)`.
- Indexes:
  - `UNIQUE (festival_code, profile_id, observance_date)`
  - `idx_festival_occ_profile_date ON festival_occurrences(profile_id, observance_date)`
  - `idx_festival_occ_profile_year ON festival_occurrences(profile_id, gregorian_year)`

#### 14. `national_holidays` & 15. `state_holidays`
Strictly separated from astronomical calculations so official government Gazette notifications are preserved verbatim without fabrication:
- **`national_holidays`:** Stores Indian National Holidays (Republic Day, Independence Day, Mahatma Gandhi Jayanti), Central Government Gazetted Holidays, and Central Government Restricted Holidays, citing official DoPT notifications (e.g., `DoPT O.M. F.No.12/2/2023-JCA dated 03-07-2025` for 2026).
- **`state_holidays`:** Stores State Government holidays by `state_code` (primary: `TG` Telangana), explicitly distinguishing:
  - `STATE_GENERAL` — Telangana General Holidays (e.g., `G.O.Rt.No.1715, General Administration (Spl.E) Dept., Govt. of Telangana, dated 06-12-2025`, Annexure-I).
  - `STATE_OPTIONAL` — Telangana Optional Holidays (`G.O.Rt.No.1715`, Annexure-II).
  - `BANK_NI_ACT` — Negotiable Instruments Act, 1881 Bank Holidays (`G.O.Rt.No.1716, General Administration (Spl.E) Dept., Govt. of Telangana, dated 06-12-2025`).
- Indexes:
  - `UNIQUE (holiday_date, category, region_scope)` on `national_holidays`
  - `UNIQUE (holiday_date, state_code, category, name_en)` on `state_holidays`
  - `idx_state_holidays_date ON state_holidays(holiday_date, state_code)`

---

### 3.3 Locations, Preferences & Astronomical Cache Tables

#### 16. `locations`
- Seeded with **Hyderabad, Telangana, India (`17.3850, 78.4867`, `542.0 m`, `Asia/Kolkata`)** as `location_id = 1` (default), plus 150+ Telangana, Andhra Pradesh, Indian, and global diaspora cities.
- Indexes: `idx_locations_search_en ON locations(city_name_en)`, `idx_locations_fav ON locations(is_favorite DESC, city_name_en ASC)`.

#### 17. `user_preferences`
- Single-row configuration table (`CHECK (singleton_id = 1)`) storing language mode, active `location_id`, calculation tradition, Ayanamsa, Sunrise convention, Calendar convention, Ayana/Ruthuvu conventions, theme mode, time format, and notification preferences.

#### 18. `calculation_profiles` & `cached_panchangam_results`
Implements the astronomical metadata & caching requirements of Section 11:
- **`calculation_profiles`** normalizes the exact astronomical provenance tuple:
  - `engine_name` (e.g. `JME_MOSHIER_ELP82B` or `JME_JPL_DE440S`)
  - `engine_version` (e.g. `2.1.0+calc1.0.0`)
  - `ayanamsa_mode` (e.g. `LAHIRI`)
  - `calculation_convention` (e.g. `DRIK_GANITA_TELUGU_AMANTA`)
  - `sunrise_convention` (e.g. `DISC_CENTER_REFRACTED`)
  - `ayana_convention`, `ruthuvu_convention`
  - `latitude`, `longitude`, `elevation_m`, `timezone_id`
  - `profile_hash` (`UNIQUE` deterministic SHA-256 digest)
- **`cached_panchangam_results`** stores each computed day keyed by `PRIMARY KEY (profile_id, gregorian_date)`:
  - Denormalized indexed summary columns (`udaya_tithi_index`, `telugu_month_index`, `samvatsara_index`, `is_adhika_masam`, `is_kshaya_masam`, `is_pournami`, `is_amavasya`, `sankramana_rashi_index`, `sunrise_utc_ms`, `sunset_utc_ms`, `ayanamsa_deg`) enable **instant SQL queries for Monthly Calendar badges** without parsing JSON for all 31 days.
  - `payload_json` holds the full versioned `DailyPanchangam` object graph (all `AngaSpan` millisecond timestamps, Padas, Muhurtham windows, Moonrise/Moonset, longitudes) together with `calculated_at_utc_ms`.
  - Index: `idx_cached_panchangam_month ON cached_panchangam_results(profile_id, epoch_day)`.

---

## 4. Cache Invalidation & Offline Dataset Update Lifecycle

1. **Automatic Engine Upgrade Invalidation:** `engine_version` includes both the native ephemeris version (`2.1.0`) and our internal Panchangam schema version (`calc1`). Bumping `calc` version naturally creates a new `profile_hash`, cleanly bypassing outdated cache rows and sweeping old profiles in the background.
2. **Versioned Offline Seed & Optional Sync (`dataset_versions` helper table):**
   - On first launch (or app upgrade), `BundledAssetSeeder` compares bundled JSON manifest versions against `dataset_versions` and runs an atomic SQLite upsert transaction.
   - When the user triggers *"Update Holiday & Festival Datasets"* while online, `OptionalDatasetUpdater` validates incoming JSON schema + SHA-256 digest before upserting `national_holidays`, `state_holidays`, and `festival_definitions`, recording `last_updated_utc_ms`. User preferences and saved custom locations are never overwritten.
