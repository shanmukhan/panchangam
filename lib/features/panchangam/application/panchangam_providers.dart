import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/panchangam_repository.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../../domain/entities/geo_location.dart';
import '../../../domain/entities/panchangam_entities.dart';

/// Injected at app bootstrap (`main.dart`) after opening Drift & CalculationIsolate.
final panchangamRepositoryProvider = Provider<PanchangamRepository>(
  (ref) => throw UnimplementedError('panchangamRepositoryProvider must be overridden at startup'),
);

/// Active bottom navigation tab index (`0=Today, 1=Calendar, 2=Festivals, 3=Settings`).
class ActiveTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) => state = index;
}

final activeTabProvider = NotifierProvider<ActiveTabNotifier, int>(ActiveTabNotifier.new);

/// Currently selected civil Gregorian date (date-only UTC midnight representation).
class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day);
  }

  void setDate(DateTime d) {
    final clampedYear = d.year.clamp(1850, 2149);
    state = DateTime.utc(clampedYear, d.month, d.day);
  }

  void nextDay() => setDate(state.add(const Duration(days: 1)));

  void previousDay() => setDate(state.subtract(const Duration(days: 1)));

  void goToday() {
    final now = DateTime.now();
    state = DateTime.utc(now.year, now.month, now.day);
  }
}

final selectedDateProvider =
    NotifierProvider<SelectedDateNotifier, DateTime>(SelectedDateNotifier.new);

/// Persistent user preferences backed by Drift SQLite `user_preferences`.
class PreferencesNotifier extends AsyncNotifier<AppPreferencesState> {
  @override
  Future<AppPreferencesState> build() async {
    final repo = ref.watch(panchangamRepositoryProvider);
    return repo.loadPreferences();
  }

  Future<void> updatePrefs(AppPreferencesState Function(AppPreferencesState cur) transform) async {
    final cur = state.value ?? await future;
    final next = transform(cur);
    state = AsyncData(next);
    final repo = ref.read(panchangamRepositoryProvider);
    await repo.savePreferences(next);
  }

  Future<void> cycleLanguageMode() => updatePrefs((cur) {
        final next = switch (cur.languageMode) {
          LanguageDisplayMode.bilingual => LanguageDisplayMode.telugu,
          LanguageDisplayMode.telugu => LanguageDisplayMode.english,
          LanguageDisplayMode.english => LanguageDisplayMode.bilingual,
        };
        return cur.copyWith(languageMode: next);
      });
}

final preferencesProvider =
    AsyncNotifierProvider<PreferencesNotifier, AppPreferencesState>(PreferencesNotifier.new);

/// Convenience synchronous selector for Flutter ThemeMode.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode = ref.watch(preferencesProvider).value?.themeMode ?? 'SYSTEM';
  return switch (mode) {
    'LIGHT' => ThemeMode.light,
    'DARK' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

/// All built-in + user custom locations from Drift SQLite.
final locationsProvider = FutureProvider<List<GeoLocation>>((ref) async {
  final repo = ref.watch(panchangamRepositoryProvider);
  return repo.getAllLocations();
});

/// Currently active [GeoLocation] derived from `preferencesProvider`.
final activeLocationProvider = FutureProvider<GeoLocation>((ref) async {
  final prefs = await ref.watch(preferencesProvider.future);
  final repo = ref.watch(panchangamRepositoryProvider);
  return repo.getLocationById(prefs.activeLocationId);
});

/// Reactive complete [DailyPanchangam] for the active date, city & conventions.
/// Automatically prefetches adjacent `D-1` and `D+1` days in the background
/// so horizontal swipes feel instantaneous!
final dailyPanchangamProvider = FutureProvider<DailyPanchangam>((ref) async {
  final date = ref.watch(selectedDateProvider);
  final prefs = await ref.watch(preferencesProvider.future);
  final location = await ref.watch(activeLocationProvider.future);
  final repo = ref.watch(panchangamRepositoryProvider);

  final result = await repo.getDailyPanchangam(
    date: date,
    location: location,
    config: prefs.calculationConfig,
    stateScope: prefs.stateHolidayScope,
  );

  // Fire-and-forget adjacent-day prefetch for instant swipe transitions.
  unawaited(
    Future<void>(() async {
      try {
        await repo.getDailyPanchangam(
          date: date.add(const Duration(days: 1)),
          location: location,
          config: prefs.calculationConfig,
          stateScope: prefs.stateHolidayScope,
        );
        await repo.getDailyPanchangam(
          date: date.subtract(const Duration(days: 1)),
          location: location,
          config: prefs.calculationConfig,
          stateScope: prefs.stateHolidayScope,
        );
      } catch (_) {
        // Ignore out-of-range edge prefetch errors silently.
      }
    }),
  );

  return result;
});

/// Monthly calendar grid summaries for `(year, month)`.
final monthSummariesProvider =
    FutureProvider.family<List<MonthlyDaySummary>, (int year, int month)>((ref, ym) async {
  final prefs = await ref.watch(preferencesProvider.future);
  final location = await ref.watch(activeLocationProvider.future);
  final repo = ref.watch(panchangamRepositoryProvider);
  return repo.getMonthSummaries(
    year: ym.$1,
    month: ym.$2,
    location: location,
    config: prefs.calculationConfig,
    stateScope: prefs.stateHolidayScope,
  );
});

/// Yearly festivals list for `(year, includeMonthlyObservances)`.
final yearlyFestivalsProvider =
    FutureProvider.family<List<FestivalOccurrence>, (int year, bool includeMonthly)>((ref, arg) async {
  final prefs = await ref.watch(preferencesProvider.future);
  final location = await ref.watch(activeLocationProvider.future);
  final repo = ref.watch(panchangamRepositoryProvider);
  return repo.getFestivalsForYear(
    year: arg.$1,
    location: location,
    config: prefs.calculationConfig,
    includeMonthly: arg.$2,
  );
});

/// Yearly India + Telangana + Andhra Pradesh government holidays.
final yearlyHolidaysProvider =
    FutureProvider.family<List<GovernmentHoliday>, int>((ref, year) async {
  final prefs = await ref.watch(preferencesProvider.future);
  final repo = ref.watch(panchangamRepositoryProvider);
  return repo.getHolidaysForYear(
    year: year,
    stateScope: prefs.stateHolidayScope,
  );
});
