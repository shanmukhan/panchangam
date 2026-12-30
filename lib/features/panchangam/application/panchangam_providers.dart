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

/// Persistent `(year, month)` currently displayed in the Calendar tab so
/// navigating into a specific date and pressing Back restores the exact month.
class CalendarViewMonthNotifier extends Notifier<(int year, int month)> {
  @override
  (int, int) build() {
    final now = DateTime.now();
    return (now.year, now.month);
  }

  void setYearMonth(int year, int month) {
    final dt = DateTime.utc(year, month, 1);
    final clampedYear = dt.year.clamp(1850, 2149);
    state = (clampedYear, dt.month);
  }

  void stepMonth(int delta) {
    final (y, m) = state;
    setYearMonth(y, m + delta);
  }

  void stepYear(int delta) {
    final (y, m) = state;
    state = ((y + delta).clamp(1850, 2149), m);
  }
}

final calendarViewMonthProvider =
    NotifierProvider<CalendarViewMonthNotifier, (int year, int month)>(
  CalendarViewMonthNotifier.new,
);

/// Tracks whether the Daily Panchangam detail view was opened from another tab
/// (e.g. `1` = Calendar, `2` = Festivals) so an in-app Back button and browser
/// / Android Back navigation return cleanly instead of exiting the web app.
class DetailReturnTabNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void setReturnTab(int? tab) => state = tab;
}

final detailReturnTabProvider =
    NotifierProvider<DetailReturnTabNotifier, int?>(DetailReturnTabNotifier.new);

/// Monotonic navigation revision counter bumped on in-app tab/detail transitions
/// so [RouterDelegate] syncs cleanly with browser/Android back history.
class AppNavHistoryEntry {
  const AppNavHistoryEntry({
    required this.tab,
    this.detailDateIso,
    this.fromTab,
  });

  final int tab;
  final String? detailDateIso;
  final int? fromTab;

  String toLocation() {
    if (detailDateIso != null) {
      final fromName = switch (fromTab) {
        1 => 'calendar',
        2 => 'festivals',
        _ => null,
      };
      return fromName != null
          ? '/day/$detailDateIso?from=$fromName'
          : '/day/$detailDateIso';
    }
    return switch (tab) {
      1 => '/calendar',
      2 => '/festivals',
      3 => '/settings',
      _ => '/',
    };
  }

  @override
  bool operator ==(Object other) =>
      other is AppNavHistoryEntry &&
      other.tab == tab &&
      other.detailDateIso == detailDateIso &&
      other.fromTab == fromTab;

  @override
  int get hashCode => Object.hash(tab, detailDateIso, fromTab);
}

/// Centralized navigation controller keeping tabs, detail date drill-downs,
/// browser History API (`#/...`), iOS edge-swipe, and Android Back in lockstep.
///
/// When opening a date from Calendar (`fromTab: 1`) or Festivals (`fromTab: 2`),
/// `activeTabProvider` stays on `fromTab` while `_PanchangamRouterDelegate`
/// pushes a dedicated `MaterialPage` on top of the shell—keeping `CalendarScreen`
/// mounted underneath with its exact month, selected date, and scroll position.
class AppNavigationController extends Notifier<AppNavHistoryEntry> {
  @override
  AppNavHistoryEntry build() => const AppNavHistoryEntry(tab: 0);

  void selectTab(int tab) {
    ref.read(activeTabProvider.notifier).setTab(tab);
    ref.read(detailReturnTabProvider.notifier).setReturnTab(null);
    if (tab == 1) {
      final sel = ref.read(selectedDateProvider);
      ref
          .read(calendarViewMonthProvider.notifier)
          .setYearMonth(sel.year, sel.month);
    }
    state = AppNavHistoryEntry(tab: tab);
  }

  void openDateDetail(DateTime date, {required int fromTab}) {
    final normalized = DateTime.utc(
      date.year.clamp(1850, 2149),
      date.month,
      date.day,
    );
    final iso =
        '${normalized.year.toString().padLeft(4, '0')}-'
        '${normalized.month.toString().padLeft(2, '0')}-'
        '${normalized.day.toString().padLeft(2, '0')}';
    ref.read(selectedDateProvider.notifier).setDate(normalized);
    // Preserve the originating tab (`activeTabProvider` stays on Calendar/Festivals)
    // so the underlying screen stays mounted while the Detail MaterialPage is pushed.
    ref.read(activeTabProvider.notifier).setTab(fromTab);
    ref.read(detailReturnTabProvider.notifier).setReturnTab(fromTab);
    state = AppNavHistoryEntry(
      tab: fromTab,
      detailDateIso: iso,
      fromTab: fromTab,
    );
  }

  /// Called by [Navigator.onDidRemovePage] whenever the pushed date detail page
  /// is popped (via `Navigator.pop`, Android back gesture/button, iOS edge-swipe,
  /// or the in-app Back button). Preserves [selectedDateProvider] and
  /// [calendarViewMonthProvider] untouched.
  void onDetailPagePopped() {
    final cur = state;
    if (cur.detailDateIso == null) return;
    final backTab = cur.fromTab ?? cur.tab;
    ref.read(activeTabProvider.notifier).setTab(backTab);
    ref.read(detailReturnTabProvider.notifier).setReturnTab(null);
    state = AppNavHistoryEntry(tab: backTab);
  }

  /// Returns `true` if handled internally (e.g. returning from Date Detail to
  /// Calendar/Festivals, or from a secondary tab back to `నేఁడు` / Today).
  bool handleBack() {
    final cur = state;
    if (cur.detailDateIso != null && cur.fromTab != null) {
      onDetailPagePopped();
      return true;
    }
    if (cur.tab != 0) {
      ref.read(activeTabProvider.notifier).setTab(0);
      ref.read(detailReturnTabProvider.notifier).setReturnTab(null);
      state = const AppNavHistoryEntry(tab: 0);
      return true;
    }
    return false;
  }

  void applyExternalRoute(AppNavHistoryEntry entry) {
    if (entry.detailDateIso != null) {
      final parts = entry.detailDateIso!.split('-');
      if (parts.length == 3) {
        final y = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final d = int.tryParse(parts[2]);
        if (y != null && m != null && d != null) {
          ref.read(selectedDateProvider.notifier).setDate(DateTime.utc(y, m, d));
        }
      }
      final baseTab = entry.fromTab ?? 0;
      ref.read(activeTabProvider.notifier).setTab(baseTab);
      ref.read(detailReturnTabProvider.notifier).setReturnTab(entry.fromTab);
      state = AppNavHistoryEntry(
        tab: baseTab,
        detailDateIso: entry.detailDateIso,
        fromTab: entry.fromTab,
      );
      return;
    }
    ref.read(activeTabProvider.notifier).setTab(entry.tab);
    ref.read(detailReturnTabProvider.notifier).setReturnTab(null);
    state = entry;
  }
}

final appNavigationProvider =
    NotifierProvider<AppNavigationController, AppNavHistoryEntry>(
  AppNavigationController.new,
);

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
