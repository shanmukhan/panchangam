# Telugu Panchangam (తెలుగు పంచాంగం)

An observatory-grade, offline-first Flutter & Web application that computes the complete **Telugu Panchangam** (Drik Ganita / Amanta lunar calendar), classical **Muhurthams**, *Dharmasindhu* **Telugu festivals** (*Nirnaya* rules), and **Indian National, Telangana (`TG`), and Andhra Pradesh (`AP`)** government holidays for any Gregorian date (`1850–2149`) and global location.

- **Live Web Application:** [https://lahari.org/panchangam/](https://lahari.org/panchangam/)
- **Supported Platforms:** Web (`lahari.org/panchangam/`), Android (16 KB ELF page-size compliant), iOS, macOS

## Architecture Highlights

- **100% Pure-Dart NASA JPL DE440s Kernel (`lib/calculation/`):** Random-access DAF/SPK Type-2 reader (`RandomAccessFile` ~20 KB RAM on native; zero-copy `Uint8List` on Web), IAU 2006 Fukushima–Williams precession + frame bias, IAU 2000B nutation, BCRS light-time & relativistic aberration (`max 0.0022″` vs. Skyfield across 2,000 instants), 7 versioned Ayanamsas, antipodal-safe $S^1$ Brent solver, and WGS-84 topocentric Moon/Sun horizon solver.
- **Complete Telugu Calendar & Festival *Nirnaya*:** 60-year Samvatsara cycle, Amanta Masam (with Adhika & dual-month Kshaya Masam), 5 Angas + Nakshatra Padas, 10 daily Muhurthams with classical citations, and 30+ Telugu festivals + monthly vratams across 9 *Kala-vyapti* windows (Smarta & Vaishnava).
- **Cross-Platform Persistence (`lib/data/`):** 21-table Drift SQLite database (native FFI + Web `WasmDatabase` via `sqlite3.wasm` & `drift_worker.js`), two-tier caching, 39 built-in Telugu/Indian/diaspora cities (Hyderabad default) + GPS & custom coordinates.
- **Adaptive Material 3 UI (`lib/features/`):** "Temple Gold & Celestial Indigo" Light/Dark themes, custom Surya-Chandra multi-platform app icon (`tools/generate_app_icons.py`), custom `MoonPhaseOrb` & `SunArcWidget` painters, instant 1-tap `తెలుగు / English / Both` toggle (with authentic pure-Telugu `నేఁడు`, `దినము`, `+1ది`, `తె./ఉ./మ./సా./రా.`, and Telugu `అ` glyph), printed Telugu **Wall-Calendar** month view + companion tables, full-bleed edge-to-edge scrolling, `D±1` adjacent-day prefetching, and responsive phone (`NavigationBar`) / tablet & wide desktop (`NavigationRail` + 2/3-column Bento grid up to `1720px`) layouts.

## Build, Test & Deploy

```bash
# Static analysis & full test suite (30 unit, multi-city, pure-Telugu & responsive widget tests)
dart analyze
flutter test

# Android release APK + Google Play 16 KB ELF alignment & SPDX license audits
flutter build apk --release
./tools/check_16kb_alignment.sh build/app/outputs/flutter-apk/app-release.apk
python3 tools/audit_licenses.py

# Build & deploy Flutter Web bundle to Raspberry Pi (https://lahari.org/panchangam/)
./deploy/deploy-web.sh lipi@192.168.1.13
```

## Documentation & Tracking

- [**Development Plan, Bug Registry & Progress Tracker**](DEVELOPMENT_PLAN_AND_TRACKER.md) — live source of truth for status, gates, and pre-store sign-offs
- [**Development Issues & Root-Cause Log**](DEVELOPMENT_ISSUES_LOG.md) — chronological log of all 17 technical/packaging/UI/deployment issues, root causes, fixes & regression guards
- [**Astronomical & Release Validation Report**](VALIDATION_REPORT.md) — measured Spike 0 (`G1–G7`), 6-city 2026 benchmarks & 16 KB ELF verification
- [Independent Architecture Review](ARCHITECTURE_REVIEW.md) & [Design Review (Revision 2)](docs/DESIGN_REVIEW.md)
- [Calculation Engine Evaluation](docs/CALCULATION_ENGINE_EVALUATION.md) · [Technical Design](docs/TECHNICAL_DESIGN.md) · [Database Design](docs/DATABASE_DESIGN.md) · [Implementation Plan](docs/IMPLEMENTATION_PLAN.md)
