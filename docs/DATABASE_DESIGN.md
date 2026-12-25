# Database Design Document – Telugu Panchangam

**Project:** Telugu Panchangam – Complete Hindu Calendar  
**Phase:** Phase 1 – Database Architecture  
**Database Engine:** SQLite 3 via **Drift ORM (`drift: ^2.36.0` + `drift_flutter: ^0.3.1` — versions to be confirmed via `flutter pub get`)**  
**Revision 2.1 (post final architecture review):** ER diagram and all 20 table schemas fully synchronized with two-level cache (`astro_event_cache` with `'NONE'` sentinel + `day_cache`), `dataset_versions` DDL, `national_holidays` UNIQUE fix, `ON DELETE SET NULL`, Andhra Pradesh (`AP`) + Telangana (`TG`) holiday provenance, `Smarta`/`Vaishnava` + `DayLabelPolicy` preferences, and nullable disabled Muhurtham display copies. See [DESIGN_REVIEW.md](DESIGN_REVIEW.md), [ARCHITECTURE_REVIEW.md](../ARCHITECTURE_REVIEW.md), and [DEVELOPMENT_PLAN_AND_TRACKER.md](../DEVELOPMENT_PLAN_AND_TRACKER.md).

---

## 1. Database Design Philosophy

1. **No Pre-populated Daily Panchangam Dumps:** Daily Panchangam values are **never** stored as static manually entered calendars. Instead, SQLite stores:
   - **Canonical Master Display Datasets** (bilingual Telugu & English tables for the 60 Samvatsaralu, 12 Masalu, 30 Tithis, 27 Nakshatras, 27 Yogas, 11 Karanas, 7 Vaarams, 6 Ruthuvulu, 2 Ayanas, and 12 Rashis — note that the calculation layer owns its computational constants in Dart with primary-source citations and never reads SQLite).
   - **Declarative Festival Metadata & Rule Packs** (`festival_definitions`, `festival_calculation_rules`) + dynamically computed/cached `festival_occurrences`.
   - **Authoritative Year-Specific Government Holiday Notifications** (`national_holidays` and `state_holidays` for **Telangana `TG`** and **Andhra Pradesh `AP`**), strictly separated from astronomical festival calculations and carrying full primary Gazette / G.O. PDF provenance (`verification_status`).
   - **Locations & User Preferences**.
   - **Two-Level Astronomical Calculation Cache & Metadata** (`calculation_profiles`, `astro_event_cache`, and `day_cache`) supporting fast offline Month/Year/Daily lookups while retaining full convention provenance and sub-second precision (latency budgets are targets to be verified in Spike 0).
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
        real varjyam_offset_ghatis "nullable display copy"
        real varjyam_secondary_offset_ghatis "nullable display copy"
        real amrita_offset_ghatis "nullable display copy"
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
        text durmuhurtham_slots_json "nullable display copy"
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
    CALCULATION_PROFILES ||--o{ DAY_CACHE : "computed under"
    LOCATIONS |o--o{ CALCULATION_PROFILES : "optional ref (ON DELETE SET NULL)"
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
        text festival_tradition "ALL | SMARTA | VAISHNAVA"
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
        int is_borderline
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
        text source_url
        int source_retrieved_utc_ms
        text verification_status "VERIFIED_PRIMARY | UNVERIFIED"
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
        text source_url
        int source_retrieved_utc_ms
        text verification_status "VERIFIED_PRIMARY | UNVERIFIED"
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
        text selected_state_code "TG | AP | BOTH"
        text calculation_tradition "DRIK_GANITA"
        text ayanamsa_spec_id "LAHIRI_MEAN@1 | LAHIRI_TRUE@1 | ..."
        text sunrise_convention "UPPER_LIMB_STD | CENTRE_REFRACTED | CENTRE_GEOMETRIC | IMD_47"
        int observer_elevation_dip_enabled "0 default"
        text day_label_policy "UDAYA | MADHYAHNA | MAJORITY_DAYTIME"
        text month_naming "AMANTA | PURNIMANTA"
        text samvatsara_scheme "ARITHMETIC_SHAKA | JOVIAN"
        text ayana_scheme "NIRAYANA_SANKRAMANA | SAYANA_SOLSTICE"
        text ruthuvu_scheme "LUNAR_TELUGU | SOLAR_NIRAYANA | SOLAR_SAYANA"
        text festival_tradition "SMARTA | VAISHNAVA"
        text muhurtham_pack_id "e.g. TELUGU_STD@1"
        text festival_rule_pack "e.g. TELUGU_AMANTA@1"
        text theme_mode "SYSTEM | LIGHT | DARK"
        int use_24h_format
        int notifications_enabled
        int daily_reminder_minutes_from_midnight
        int updated_at_utc_ms
    }
    CALCULATION_PROFILES {
        int profile_id PK
        text profile_key UK "canonical string"
        text engine_id
        text engine_version "semver + reductions + kernel SHA-256"
        text ayanamsa_spec_id
        text sunrise_convention
        real observer_elevation_m_used "0.0 unless dip enabled"
        text day_label_policy
        text month_naming
        text samvatsara_scheme
        text ayana_scheme
        text ruthuvu_scheme
        text festival_tradition
        text muhurtham_pack_id
        text festival_rule_pack
        int location_id FK "nullable, ON DELETE SET NULL"
        real latitude
        real longitude
        text timezone_id
        text tzdata_version
        int created_at_utc_ms
    }
    ASTRO_EVENT_CACHE {
        text engine_version PK
        text ayanamsa_spec_id PK "non-null sentinel NONE for geocentric"
        text kind PK "NEW_MOON | FULL_MOON | SANKRAMANA | ..."
        int utc_ms PK
        text payload_json
    }
    DAY_CACHE {
        int profile_id PK, FK
        text gregorian_date PK "YYYY-MM-DD"
        int epoch_day
        int samvatsara_index FK
        int telugu_month_index FK
        int secondary_telugu_month_index "nullable, Kshaya Yugma month"
        int is_adhika_masam
        int is_kshaya_masam
        int udaya_tithi_index FK
        int udaya_nakshatra_index FK
        int is_pournami
        int is_amavasya
        int sankramana_rashi_index "nullable"
        int sunrise_utc_ms
        int sunset_utc_ms
        int borderline_flags "bitmask"
        real delta_t_uncertainty_s
        text payload_json "Full serialized DailyPanchangam snapshot"
        int calculated_at_utc_ms
    }
    DATASET_VERSIONS {
        text dataset_id PK "master | cities | festivals | holidays_in | holidays_tg | holidays_ap"
        text schema_version
        text content_version
        text sha256_hex
        text signature_hex "nullable for bundled, required for remote sync"
        int applied_at_utc_ms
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
> **Revision 2:** the *calculation* layer owns Varjyam/Amrita offset tables as Dart constants with source citations (and they stay disabled until a primary source is recorded). The `varjyam_*`/`amrita_*` columns below are a read-only display/export copy; calculation never reads SQLite.

| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `nakshatra_index` | `INTEGER` | `PRIMARY KEY CHECK (nakshatra_index BETWEEN 1 AND 27)` | 1 = అశ్విని (Ashwini) … 27 = రేవతి (Revati) |
| `name_te` | `TEXT` | `NOT NULL UNIQUE` | Authentic Telugu script (`అశ్విని`, `భరణి`, `కృత్తిక`, `రోహిణి`, `మృగశిర`, `ఆర్ద్ర` …) |
| `name_en` | `TEXT` | `NOT NULL UNIQUE` | Standard English name |
| `start_deg` | `REAL` | `NOT NULL` | $(i - 1) \times 40.0 / 3.0$ |
| `end_deg` | `REAL` | `NOT NULL` | $i \times 40.0 / 3.0$ |
| `varjyam_offset_ghatis` | `REAL` | `NULL` | Optional display copy; populated only after primary source is recorded |
| `varjyam_secondary_offset_ghatis` | `REAL` | `NULL` | Optional secondary display copy (e.g., Moola) after primary source is recorded |
| `amrita_offset_ghatis` | `REAL` | `NULL` | Optional display copy; populated only after primary source is recorded |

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
> **Revision 2.1:** the *calculation* layer owns Rahu/Yama/Gulika octants and Durmuhurtham slot packs as Dart constants with source citations; the columns below are read-only display/export copies (`durmuhurtham_slots_json` stays `NULL` until a primary source is verified).

| Column | SQLite Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `weekday_iso` | `INTEGER` | `PRIMARY KEY CHECK (weekday_iso BETWEEN 1 AND 7)` | Dart `DateTime.monday` (1) .. `DateTime.sunday` (7) |
| `name_te` | `TEXT` | `NOT NULL` | `సోమవారం` .. `ఆదివారం` |
| `sanskrit_name_te` | `TEXT` | `NOT NULL` | Traditional Sankalpa form (`ఇందువాసరే` .. `భానువాసరే`) |
| `name_en` | `TEXT` | `NOT NULL` | `Monday` .. `Sunday` |
| `abbrev_te` | `TEXT` | `NOT NULL` | `సో`, `మం`, `బు`, `గు`, `శు`, `శ`, `ఆ` (uniform 1-syllable calendar header labels) |
| `rahu_octant` | `INTEGER` | `NOT NULL CHECK (rahu_octant BETWEEN 1 AND 8)` | Daytime 1/8th slot for Rahu Kalam (display copy) |
| `yama_octant` | `INTEGER` | `NOT NULL CHECK (yama_octant BETWEEN 1 AND 8)` | Daytime 1/8th slot for Yamagandam (display copy) |
| `gulika_octant` | `INTEGER` | `NOT NULL CHECK (gulika_octant BETWEEN 1 AND 8)` | Daytime 1/8th slot for Gulika Kalam (display copy) |
| `durmuhurtham_slots_json` | `TEXT` | `NULL` | Nullable display copy; populated only after primary source verification |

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
- Stores declarative rule-pack snapshots and optional user-approved rule updates loaded by the Data layer and injected into `FestivalNirnayaEngine` as pure-Dart domain value objects (the calculation layer owns built-in versioned `FestivalRulePack` defaults and never imports Drift/SQLite).
- Supports `festival_tradition` (`ALL | SMARTA | VAISHNAVA`) in rule parameters so Smarta and Vaishnava observances (e.g., Ekadashi, Janmashtami) resolve cleanly.
- Indexed on `(calendar_convention, target_month_index, rule_type)`.

#### 13. `festival_occurrences`
- Materialized cache of solved festival dates for `(profile_id, gregorian_year)`.
- Indexes:
  - `UNIQUE (festival_code, profile_id, observance_date)` (supports 0, 1, or 2 occurrences per Gregorian year such as Vaikuntha Ekadashi)
  - `idx_festival_occ_profile_date ON festival_occurrences(profile_id, observance_date)`
  - `idx_festival_occ_profile_year ON festival_occurrences(profile_id, gregorian_year)`

#### 14. `national_holidays` & 15. `state_holidays`
> **Provenance rule (Revision 2.1):** a row is inserted only after transcription from the *primary* official Gazette/G.O. PDF with `source_url`, `source_retrieved_utc_ms`, and page reference. `verification_status = 'UNVERIFIED'` rows are excluded from release builds. Unverified notification numbers quoted in Revision 1 drafts were purged.

Strictly separated from astronomical calculations so official government Gazette notifications are preserved verbatim without fabrication:
- **`national_holidays`:** Stores Indian National Holidays (Republic Day, Independence Day, Mahatma Gandhi Jayanti), Central Government Gazetted Holidays, and Central Government Restricted Holidays, transcribed from official DoPT primary PDFs.
- **`state_holidays`:** Stores State Government holidays by `state_code` supporting both **`TG` (Telangana)** and **`AP` (Andhra Pradesh)**, explicitly distinguishing:
  - `STATE_GENERAL` — Telangana / Andhra Pradesh General Holidays (transcribed from respective State GAD primary G.O. PDFs).
  - `STATE_OPTIONAL` — Telangana / Andhra Pradesh Optional Holidays.
  - `BANK_NI_ACT` — Negotiable Instruments Act, 1881 Bank Holidays (transcribed from respective State GAD primary G.O. PDFs).
- Indexes:
  - `UNIQUE (holiday_date, category, region_scope, name_en)` on `national_holidays` *(includes `name_en` so co-occurring same-day DoPT holidays such as Jan 14 Makara Sankranti/Pongal/Magha Bihu or Apr 14 Vaisakhi/Vishu/Tamil New Year never collide)*
  - `UNIQUE (holiday_date, state_code, category, name_en)` on `state_holidays`
  - `idx_state_holidays_date ON state_holidays(holiday_date, state_code)`

---

### 3.3 Locations, Preferences & Astronomical Cache Tables

#### 16. `locations`
- Seeded with **Hyderabad, Telangana, India (`17.3850, 78.4867`, `542.0 m`, `Asia/Kolkata`)** as `location_id = 1` (default), plus 150+ Telangana, Andhra Pradesh, Indian, and global diaspora cities.
- Indexes: `idx_locations_search_en ON locations(city_name_en)`, `idx_locations_fav ON locations(is_favorite DESC, city_name_en ASC)`.

#### 17. `user_preferences`
- Single-row configuration table (`CHECK (singleton_id = 1)`) storing language mode, active `location_id`, `selected_state_code` (`TG | AP | BOTH`), calculation tradition, `ayanamsa_spec_id`, `sunrise_convention`, `observer_elevation_dip_enabled`, `day_label_policy`, `month_naming`, `samvatsara_scheme`, `ayana_scheme`, `ruthuvu_scheme`, `festival_tradition` (`SMARTA | VAISHNAVA`), `muhurtham_pack_id`, `festival_rule_pack`, theme mode, time format, and notification preferences.

#### 18. `calculation_profiles`, 19. `astro_event_cache`, 20. `day_cache` & `dataset_versions`
Implements two-level astronomical metadata and caching (total **20 Drift tables**, including `dataset_versions`). Revision 1 cached only whole days; measurement showed a cold day costs tens of ms and festival years need lunation-level data, so caching is two-level.

- **`calculation_profiles`** — the exact provenance tuple a result was computed with:
  - `engine_id` (`DE440S_DART`), `engine_version` (engine semantic version + reductions version + **kernel SHA-256**)
  - `ayanamsa_spec_id` (e.g. `LAHIRI_MEAN@1`, versioned — epoch value, precession model, mean/true)
  - `sunrise_convention` (e.g. `UPPER_LIMB_STD`), `observer_elevation_m_used` (`0.0` unless dip enabled)
  - `day_label_policy`, `month_naming`, `samvatsara_scheme`, `ayana_scheme`, `ruthuvu_scheme`, `festival_tradition` (`SMARTA | VAISHNAVA`), `muhurtham_pack_id@ver`, `festival_rule_pack@ver`
  - `location_id` (`INTEGER NULL REFERENCES locations(location_id) ON DELETE SET NULL` — deleting a custom location never fails under `PRAGMA foreign_keys = ON` and historical profile snapshots retain their coordinate copy)
  - `latitude`, `longitude`, `timezone_id`, `tzdata_version`
  - `profile_key` — **canonical pipe-delimited string** of all provenance fields above (`UNIQUE`; no hashing needed for cache keys; `package:crypto` is kept solely for `de440s.bsp` and dataset SHA-256 checks)
  - `created_at_utc_ms`
- **`astro_event_cache`** (profile-independent where possible):
  - `PRIMARY KEY (engine_version, ayanamsa_spec_id, kind, utc_ms)` where `ayanamsa_spec_id` is **`NOT NULL`** using the sentinel **`'NONE'`** for Ayanamsa-independent geocentric events (`NEW_MOON`, `FULL_MOON`, `TITHI_BOUNDARY`) so SQLite `UNIQUE` / `ON CONFLICT` deduplication works reliably (avoiding SQLite's `NULL != NULL` pitfall).
  - `kind` ∈ `NEW_MOON`, `FULL_MOON`, `SANKRAMANA`, `TITHI_BOUNDARY`, `NAKSHATRA_BOUNDARY`… Indexed by `(engine_version, ayanamsa_spec_id, kind, utc_ms)`.
- **`day_cache`** keyed `PRIMARY KEY (profile_id, gregorian_date)`:
  - Indexed summary columns used by the month grid without parsing JSON: `samvatsara_index`, `telugu_month_index`, `secondary_telugu_month_index` (`NULL` except Kshaya *Yugma* Masam), `is_adhika_masam`, `is_kshaya_masam`, `udaya_tithi_index`, `udaya_nakshatra_index`, `is_pournami`, `is_amavasya`, `sankramana_rashi_index` (`NULL` on non-Sankramana days), `sunrise_utc_ms`, `sunset_utc_ms`, **`borderline_flags`** (bitmask), **`delta_t_uncertainty_s`**.
  - `payload_json` — versioned full `DailyPanchangam` (all `AngaSpan` instants in UTC ms, Padas, periods, rise/set, longitudes) + `calculated_at_utc_ms`.
  - Index: `idx_day_cache_month ON day_cache(profile_id, epoch_day)`.
- **`dataset_versions`** (Table 20):
  - Columns: `dataset_id TEXT PRIMARY KEY` (`master | cities | festivals | holidays_in | holidays_tg | holidays_ap`), `schema_version TEXT NOT NULL`, `content_version TEXT NOT NULL`, `sha256_hex TEXT NOT NULL`, `signature_hex TEXT NULL`, `applied_at_utc_ms INTEGER NOT NULL`.
- Supported range is enforced before insert (DE440s: 1849-12-26 … 2150-01-22); out-of-range requests are never cached or approximated.

---

## 4. Cache Invalidation & Offline Dataset Update Lifecycle

1. **Automatic engine-upgrade invalidation:** `engine_version` includes the engine/reductions semantic version, the convention-registry versions and the kernel SHA-256; any change yields a new `profile_key`, so stale rows are never read and are swept in the background.
2. **Versioned Offline Seed & Optional Sync (`dataset_versions` table):**
   - On first launch (or app upgrade), `BundledAssetSeeder` compares bundled JSON manifest versions against `dataset_versions` and runs an atomic SQLite upsert transaction.
   - When the user triggers *"Update Holiday & Festival Datasets"* while online, `OptionalDatasetUpdater` validates incoming JSON schema, **Ed25519 signature (against a pinned public key)**, and SHA-256 digest before upserting `national_holidays`, `state_holidays`, and `festival_definitions`, recording `applied_at_utc_ms`. User preferences and saved custom locations are never overwritten.
