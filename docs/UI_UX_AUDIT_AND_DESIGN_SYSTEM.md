# Telugu Panchangam — Mobile UI/UX Audit, 2026 Design System & Implementation Progress

> **Status:** **ALL PHASES (1–6) COMPLETED & VERIFIED ON PHYSICAL MOTO G52**  
> **Device Verified:** Physical Moto g52 (`1080×2400`, `432×960 dp`, Android)  
> **Screenshots:** 18 BEFORE captures in [`docs/ui_audit/before/`](ui_audit/before/) · 17 AFTER captures in [`docs/ui_audit/after/`](ui_audit/after/)  
> **Engine Safety Verification:** `git diff --stat lib/calculation/` → **0 files changed** (100% pure UI/UX modernisation; zero astronomical or date-conversion edits)  
> **QA Results:** `dart analyze` → **0 issues** · `flutter test` → **35/35 PASSED** (including Android/iOS Calendar back-navigation regression suite & 360dp 1.3× text-scale zero-overflow test) · 16 KB-aligned release APK (`100.3 MB`) built and installed cleanly on Moto g52.

---

## 1. Screen & Surface Inventory (Phase 1)

| # | Screen / Surface | File | Modernisation Status |
|---|---|---|---|
| 1 | **Bootstrap / Splash Screen** | `lib/main.dart` | **DONE** — Surya-Chandra `app_icon.png` with golden halo + edge-to-edge startup |
| 2 | **Home / Daily Panchangam** | `lib/features/home/presentation/home_panchangam_screen.dart` | **DONE** — At-a-Glance Strip, live `Now / ప్రస్తుతం` Angas & Muhurthams, flush-right timings, equal-height tiles |
| 3 | **Pushed Date Detail** | `lib/app/app.dart` + `home_panchangam_screen.dart` | **DONE** — Native `← Calendar` AppBar + full-width non-truncating date navigator |
| 4 | **Monthly Wall Calendar** | `lib/features/calendar/presentation/calendar_screen.dart` | **DONE** — Unified 1-row toolbar (~100dp reclaimed), vector `LunarDiscIcon`, deduplicated Pournami/Amavasya, restrained Today/Selected |
| 5 | **Yearly Calendar Overview** | `lib/features/calendar/presentation/calendar_screen.dart` | **DONE** — Compact 3×4 grid fitting all 12 months on 1 phone screen with Telugu Masa hints |
| 6 | **Festivals Explorer** | `lib/features/festivals/presentation/festivals_explorer_screen.dart` | **DONE** — Animated shimmer skeleton loader + non-clipping Monthly Vratams card |
| 7 | **Government Holidays** | `lib/features/festivals/presentation/festivals_explorer_screen.dart` | **DONE** — WCAG AAA dark/light badges + state-accurate Gazette confirmation copy |
| 8 | **Settings & Conventions** | `lib/features/settings/presentation/settings_screen.dart` | **DONE** — Collapsible Astronomical Conventions + non-truncating bottom-sheet pickers |
| 9 | **Astronomical Debug Inspector** | `lib/features/debug_inspector/presentation/debug_inspector_screen.dart` | **DONE** — One-tap Copy Diagnostics AppBar action + tabular numerals + edge-to-edge |
| 10 | **Location Picker Modal Sheet** | `lib/features/location/presentation/location_picker_sheet.dart` | **DONE** — Midnight-indigo dark surface + clean 1-line `State · Coords · TZ` subtitles |
| 11 | **Design System & Chrome** | `lib/core/theme/app_theme.dart`, `lib/core/widgets/panchangam_ui.dart`, `MainActivity.kt`, `styles.xml` | **DONE** — Explicit M3 surface ladders (zero olive bleed), `PanchangamColors` `ThemeExtension`, offline `Noto Sans Telugu` (4 weights), Android/iOS edge-to-edge |

---

## 2. Prioritised UI/UX Issue Tracker (P0 – P3) — 17 / 17 RESOLVED

| Priority | ID | Issue | Status | Resolution Summary | Before → After Evidence |
|---|---|---|---|---|---|
| **P0** | `P0-1` | Date header truncated to `Wed, 09 D...` on pushed Date Detail | **RESOLVED** | Added native `← Calendar` + `Today` AppBar on mobile `PanchangamDateDetailPage`, giving the date stepper 100% width | [`before/08`](ui_audit/before/08_date_detail.png) → [`after/08`](ui_audit/after/08_date_detail.png) |
| **P0** | `P0-2` | Festivals blank black cold-load void + clipped `FilterChip` text | **RESOLVED** | Added pure-Flutter `PanchangamSkeletonList` shimmer + full-width non-clipping Vratams toggle card | [`before/09`](ui_audit/before/09_festivals.png) → [`after/09_shimmer`](ui_audit/after/09_festivals_shimmer.png), [`after/09b`](ui_audit/after/09b_festivals_loaded.png) |
| **P0** | `P0-3` | Ended Anga styled as primary while live Anga lacked `Now / ప్రస్తుతం` cue | **RESOLVED** | Dimmed ended spans (`Ended / ముగిసింది`), highlighted active Angas & Muhurthams with live `● Now / ప్రస్తుతం` pill & progress bar | [`before/01`](ui_audit/before/01_home_top.png) → [`after/01`](ui_audit/after/01_home_top.png), [`after/14`](ui_audit/after/14_home_light_telugu.png) |
| **P1** | `P1-1` | Dark Mode `ColorScheme.fromSeed(diyaGlow)` generated muddy olive-brown surfaces | **RESOLVED** | Replaced with explicit Midnight Celestial Indigo `ColorScheme.dark` + `PanchangamColors` `ThemeExtension` | [`before/04`](ui_audit/before/04_location_picker.png), [`before/11`](ui_audit/before/11_settings_top.png) → [`after/04`](ui_audit/after/04_location_picker.png), [`after/11`](ui_audit/after/11_settings_top.png) |
| **P1** | `P1-2` | Sunrise/Sunset, Rahu Kalam & Auspicious Muhurtham buried below fold | **RESOLVED** | Added 2×2 **At-a-Glance Strip** right below Hero (Sunrise, Sunset, Rahu Kalam, and Auspicious Abhijit — automatically falling back to Amrita Kalam on Wednesdays!) | [`before/01`](ui_audit/before/01_home_top.png) → [`after/01`](ui_audit/after/01_home_top.png), [`after/14`](ui_audit/after/14_home_light_telugu.png) |
| **P1** | `P1-3` | Calendar 4–5 row header bloat, invisible dark `🌑`, duplicate Moon icons, glaring yellow Today block | **RESOLVED** | Unified 1-row toolbar (~100dp reclaimed), custom vector `LunarDiscIcon`, primary-observance deduplication, restrained gold-ringed Today + date pill | [`before/05`](ui_audit/before/05_calendar_month.png), [`before/15`](ui_audit/before/15_calendar_light_telugu.png) → [`after/05`](ui_audit/after/05_calendar_month.png), [`after/15`](ui_audit/after/15_calendar_light_telugu.png) |
| **P1** | `P1-4` | Pancha Anga time column stopped ~56px short of right edge (`Flexible` bug) | **RESOLVED** | Replaced `Flexible(flex: 5)` with `Expanded(flex: 5)` + `FontFeature.tabularFigures()` | [`before/02`](ui_audit/before/02_home_mid.png) → [`after/02`](ui_audit/after/02_home_mid.png) |
| **P1** | `P1-5` | Opaque black status & navigation bars (missing edge-to-edge) | **RESOLVED** | Enabled `WindowCompat.setDecorFitsSystemWindows(window, false)`, transparent bar styles, `SystemUiMode.edgeToEdge`, and adaptive `AnnotatedRegion<SystemUiOverlayStyle>` | All [`after/*.png`](ui_audit/after/) |
| **P1** | `P1-6` | Settings exposed all 7 technical dropdowns at top level + truncated labels | **RESOLVED** | Grouped under collapsible `ExpansionTile` with active summary + full-width non-truncating modal bottom-sheet pickers | [`before/12`](ui_audit/before/12_settings_bottom.png) → [`after/11`](ui_audit/after/11_settings_top.png), [`after/12`](ui_audit/after/12_settings_expanded.png) |
| **P2** | `P2-1` | Thin OS fallback Telugu strokes + proportional numerals | **RESOLVED** | Bundled official **Noto Sans Telugu** static weights (`400/500/600/700`, OFL-1.1, offline) + `FontFeature.tabularFigures()` | [`after/01`](ui_audit/after/01_home_top.png), [`after/14`](ui_audit/after/14_home_light_telugu.png) |
| **P2** | `P2-2` | Hero Samvatsara orphaned `1948` & pills wrapped onto 2 lines | **RESOLVED** | Single-line `FittedBox` Samvatsara pill + compact single-row Ayana/Ruthuvu pills + vector lunar icons | [`before/14`](ui_audit/before/14_home_light_telugu.png) → [`after/14`](ui_audit/after/14_home_light_telugu.png) |
| **P2** | `P2-3` | Uneven Rashi tiles; dark indigo holiday badge failed WCAG AA; `(DEC-05)` dev note shown to users | **RESOLVED** | `IntrinsicHeight` equal-height tiles, high-contrast Horizon & Holiday semantic tokens (`> 7:1`), state-accurate Gazette confirmation text | [`before/10`](ui_audit/before/10_holidays.png) → [`after/10`](ui_audit/after/10_holidays.png) |
| **P2** | `P2-4` | Location Picker wrapped `Asia/\nKolkata` onto 3 lines | **RESOLVED** | Compact 1-line `State · Lat°N, Lon°E · TZ` subtitles + active checkmark badge | [`before/04`](ui_audit/before/04_location_picker.png) → [`after/04`](ui_audit/after/04_location_picker.png) |
| **P2** | `P2-5` | Year view cards were oversized empty 2-column boxes | **RESOLVED** | Compact 3×4 grid fitting all 12 months on 1 screen with Telugu Masa hints (`మార్గశిర – పుష్య`) & current-month highlight | [`before/07`](ui_audit/before/07_calendar_year.png) → [`after/07`](ui_audit/after/07_calendar_year.png) |
| **P2** | `P2-6` | 35+ hardcoded inline `Color(0xFF...)` & spacing literals across screens | **RESOLVED** | Consolidated into `PanchangamColors` (`ThemeExtension`), `PanchangamSpacing`, `PanchangamRadii`, and `panchangam_ui.dart` | `lib/core/theme/app_theme.dart`, `lib/core/widgets/panchangam_ui.dart` |
| **P3** | `P3-1` | Bootstrap splash showed legacy `'పం'` circle instead of custom icon | **RESOLVED** | Displays `assets/icon/app_icon.png` with golden celestial glow halo | `lib/main.dart` |
| **P3** | `P3-2` | Subtle haptic feedback & Copy Diagnostics button | **RESOLVED** | Added `HapticFeedback.selectionClick()` on key controls + one-tap Copy Diagnostics AppBar action | [`after/13`](ui_audit/after/13_debug_inspector.png) |

---

## 3. Modified & Added Files

### Added Files
- `assets/fonts/NotoSansTelugu-Regular.ttf`, `Medium.ttf`, `SemiBold.ttf`, `Bold.ttf` (SIL OFL 1.1, offline)
- `lib/core/widgets/panchangam_ui.dart` (reusable `PanchangamCard`, `PanchangamSectionHeader`, `PanchangamInfoTile`, `PanchangamStatusPill`, `LunarDiscIcon`, `PanchangamSkeletonList`)
- `docs/UI_UX_AUDIT_AND_DESIGN_SYSTEM.md`
- `docs/ui_audit/before/*.png` (18 captures) & `docs/ui_audit/after/*.png` (17 captures)

### Modified Files
- `pubspec.yaml` (registered `NotoSansTelugu` font family; zero new package dependencies)
- `lib/core/theme/app_theme.dart` (explicit M3 Light/Dark surface ladders, `PanchangamColors` `ThemeExtension`, `PanchangamSpacing`, `PanchangamRadii`, `PanchangamTypography`, edge-to-edge `SystemUiOverlayStyle`)
- `lib/main.dart` (`SystemUiMode.edgeToEdge`, `app_icon.png` bootstrap splash)
- `lib/app/app.dart` (`AnnotatedRegion<SystemUiOverlayStyle>`, native Back `AppBar` on mobile `PanchangamDateDetailPage`, subtle `NavigationBar` top hairline, haptics)
- `lib/features/calendar/presentation/calendar_screen.dart`
- `lib/features/home/presentation/home_panchangam_screen.dart`
- `lib/features/panchangam/presentation/widgets/celestial_widgets.dart`
- `lib/features/festivals/presentation/festivals_explorer_screen.dart`
- `lib/features/settings/presentation/settings_screen.dart`
- `lib/features/location/presentation/location_picker_sheet.dart`
- `lib/features/debug_inspector/presentation/debug_inspector_screen.dart`
- `android/app/src/main/kotlin/com/telugupanchangam/panchangam/MainActivity.kt` (`WindowCompat.setDecorFitsSystemWindows(window, false)`)
- `android/app/src/main/res/values/styles.xml` & `values-night/styles.xml` (transparent system bars)
- `test/widget_test.dart` (updated mobile Calendar toolbar finder)

---

## 4. Known Limitations & Next Optional Enhancements

1. **Web Deployment Sync:** The modernised 2026 UI + `ISS-21` back-navigation fix are verified on Android Moto g52; web build on `https://lahari.org/panchangam/` can be redeployed whenever you are ready.
2. **iOS Physical Device Smoke Check:** iOS adaptive compatibility (Cupertino swipe-back regression test, `SafeArea`, `Noto Sans Telugu` bundling) passes in Flutter's iOS test harness; final physical iPhone / Xcode Simulator visual pass is recommended before App Store submission.
3. **Optional Future Polish:** Pre-warming `yearlyFestivalsProvider` in the background isolate shortly after initial Home render so the Festivals tab opens instantaneously with zero wait even on cold launch.
