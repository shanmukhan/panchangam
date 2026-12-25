import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../calculation/astronomy/horizon_solver.dart';
import '../../domain/entities/convention_registry.dart';

/// Centralized bilingual & pure-Telugu timezone-aware formatters.
///
/// Guarantees **zero English leakage** in [LanguageDisplayMode.telugu]:
/// - Classical Telugu day Period prefixes instead of AM/PM (`తె.`, `ఉ.`, `మ.`, `సా.`, `రా.`)
/// - `+1ది` / `-1ది` (`దినము`) instead of `+1d` / `-1d`
/// - `11 గం. 47 ని.` instead of `11h 47m`
/// - Telugu month & weekday names across all dates and badges
class PanchangamFormatters {
  const PanchangamFormatters._();

  static const List<String> monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static const List<String> monthsShortEn = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> monthsTe = [
    'జనవరి', 'ఫిబ్రవరి', 'మార్చి', 'ఏప్రిల్', 'మే', 'జూన్',
    'జులై', 'ఆగస్టు', 'సెప్టెంబర్', 'అక్టోబర్', 'నవంబర్', 'డిసెంబర్',
  ];

  static const List<String> monthsShortTe = [
    'జన', 'ఫిబ్ర', 'మార్చి', 'ఏప్రి', 'మే', 'జూన్',
    'జులై', 'ఆగ', 'సెప్టెం', 'అక్టో', 'నవం', 'డిసెం',
  ];

  /// ISO weekday 1=Mon..7=Sun short Telugu names.
  static const List<String> weekdaysShortTeIso = [
    'సోమ', 'మంగళ', 'బుధ', 'గురు', 'శుక్ర', 'శని', 'ఆది',
  ];

  static String primaryText(String te, String en, LanguageDisplayMode mode) =>
      switch (mode) {
        LanguageDisplayMode.telugu => te,
        LanguageDisplayMode.english => en,
        LanguageDisplayMode.bilingual => te,
      };

  static String? secondaryText(String te, String en, LanguageDisplayMode mode) =>
      mode == LanguageDisplayMode.bilingual ? en : null;

  static String inlineText(String te, String en, LanguageDisplayMode mode) =>
      switch (mode) {
        LanguageDisplayMode.telugu => te,
        LanguageDisplayMode.english => en,
        LanguageDisplayMode.bilingual => '$te · $en',
      };

  /// Traditional Telugu Panchangam 5-kala prefix matching printed Telugu wall calendars:
  /// `తె.` (04:00–05:59 తెల్లవారుజామున), `ఉ.` (06:00–11:59 ఉదయం),
  /// `మ.` (12:00–15:59 మధ్యాహ్నం), `సా.` (16:00–18:59 సాయంత్రం), `రా.` (19:00–03:59 రాత్రి).
  static String teluguKalaPrefix(int hour24) {
    if (hour24 >= 4 && hour24 < 6) return 'తె.';
    if (hour24 >= 6 && hour24 < 12) return 'ఉ.';
    if (hour24 >= 12 && hour24 < 16) return 'మ.';
    if (hour24 >= 16 && hour24 < 19) return 'సా.';
    return 'రా.';
  }

  static String _formatClockOnly(
    tz.TZDateTime local, {
    required bool use24h,
    required bool pureTelugu,
  }) {
    if (use24h) {
      return DateFormat('HH:mm').format(local);
    }
    if (pureTelugu) {
      final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
      final mm = local.minute.toString().padLeft(2, '0');
      return '${teluguKalaPrefix(local.hour)} ${h12.toString().padLeft(2, '0')}:$mm';
    }
    return DateFormat('hh:mm a').format(local);
  }

  /// Compact wall-calendar cell time (e.g. `రా. 7:03`, `ఉ. 10:03`, or `07:03 PM`).
  static String formatWallCalendarTime(
    DateTime utc, {
    required String timezoneId,
    required bool use24h,
    required LanguageDisplayMode mode,
    bool showKalaPrefix = true,
  }) {
    final loc = tz.getLocation(timezoneId);
    final local = tz.TZDateTime.from(utc, loc);
    if (use24h) {
      return DateFormat('HH:mm').format(local);
    }
    if (mode != LanguageDisplayMode.english) {
      final h12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
      final mm = local.minute.toString().padLeft(2, '0');
      return showKalaPrefix
          ? '${teluguKalaPrefix(local.hour)} $h12:$mm'
          : '$h12:$mm';
    }
    return DateFormat('h:mm a').format(local);
  }

  static String formatTime(
    DateTime utc, {
    required String timezoneId,
    required bool use24h,
    LanguageDisplayMode mode = LanguageDisplayMode.bilingual,
    DateTime? referenceCivilDate,
  }) {
    final loc = tz.getLocation(timezoneId);
    final local = tz.TZDateTime.from(utc, loc);
    final pureTe = mode == LanguageDisplayMode.telugu;
    final timeStr = _formatClockOnly(
      local,
      use24h: use24h,
      pureTelugu: pureTe,
    );

    if (referenceCivilDate != null) {
      final refDay = DateTime.utc(
        referenceCivilDate.year,
        referenceCivilDate.month,
        referenceCivilDate.day,
      );
      final evDay = DateTime.utc(local.year, local.month, local.day);
      final diff = evDay.difference(refDay).inDays;
      if (diff == 1) return pureTe ? '$timeStr (+1ది)' : '$timeStr (+1d)';
      if (diff == -1) return pureTe ? '$timeStr (-1ది)' : '$timeStr (-1d)';
      if (diff != 0) {
        if (pureTe) {
          return '${local.day} ${monthsShortTe[local.month - 1]}, $timeStr';
        }
        return '${DateFormat('dd MMM').format(local)}, $timeStr';
      }
    }
    return timeStr;
  }

  static String formatDateTime(
    DateTime utc, {
    required String timezoneId,
    required bool use24h,
    LanguageDisplayMode mode = LanguageDisplayMode.bilingual,
  }) {
    final loc = tz.getLocation(timezoneId);
    final local = tz.TZDateTime.from(utc, loc);
    final pureTe = mode == LanguageDisplayMode.telugu;
    if (pureTe) {
      final clock = _formatClockOnly(local, use24h: use24h, pureTelugu: true);
      return '${local.day} ${monthsTe[local.month - 1]} ${local.year}, $clock';
    }
    final pattern = use24h ? 'dd MMM yyyy, HH:mm' : 'dd MMM yyyy, hh:mm a';
    return DateFormat(pattern).format(local);
  }

  static String formatHorizonEvent(
    HorizonEvent event, {
    required String timezoneId,
    required bool use24h,
    required LanguageDisplayMode mode,
  }) {
    switch (event.status) {
      case HorizonEventStatus.normal:
        return formatTime(
          event.utcDateTime!,
          timezoneId: timezoneId,
          use24h: use24h,
          mode: mode,
        );
      case HorizonEventStatus.noneOnCivilDay:
        return mode == LanguageDisplayMode.telugu
            ? 'ఈ దినము లేదు'
            : 'No event today';
      case HorizonEventStatus.polarContinuousDay:
        return mode == LanguageDisplayMode.telugu
            ? 'ధ్రువ పగలు (24 గం.)'
            : 'Polar Day (24h)';
      case HorizonEventStatus.polarContinuousNight:
        return mode == LanguageDisplayMode.telugu
            ? 'ధ్రువ రాత్రి'
            : 'Polar Night';
    }
  }

  static String formatDuration(
    Duration d, [
    LanguageDisplayMode mode = LanguageDisplayMode.bilingual,
  ]) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (mode == LanguageDisplayMode.telugu) {
      return '$h గం. ${m.toString().padLeft(2, '0')} ని.';
    }
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  static String formatDms(double deg) {
    final norm = ((deg % 360.0) + 360.0) % 360.0;
    final d = norm.floor();
    final minRem = (norm - d) * 60.0;
    final m = minRem.floor();
    final s = ((minRem - m) * 60.0).round();
    return '$d° ${m.toString().padLeft(2, '0')}′ ${s.toString().padLeft(2, '0')}″';
  }

  static String formatGregorianHeader(DateTime date, LanguageDisplayMode mode) {
    if (mode == LanguageDisplayMode.telugu) {
      final wdTe = weekdaysShortTeIso[(date.weekday - 1).clamp(0, 6)];
      return '$wdTe, ${date.day} ${monthsTe[date.month - 1]} ${date.year}';
    }
    return DateFormat('EEE, dd MMM yyyy').format(date);
  }

  static String monthName(int month, LanguageDisplayMode mode) {
    final idx = (month - 1).clamp(0, 11);
    return switch (mode) {
      LanguageDisplayMode.telugu => monthsTe[idx],
      LanguageDisplayMode.english => monthsEn[idx],
      LanguageDisplayMode.bilingual => '${monthsTe[idx]} · ${monthsEn[idx]}',
    };
  }

  static String shortMonthName(int month, LanguageDisplayMode mode) {
    final idx = (month - 1).clamp(0, 11);
    return mode == LanguageDisplayMode.english
        ? monthsShortEn[idx]
        : monthsShortTe[idx];
  }

  static String shortWeekdayName(DateTime date, LanguageDisplayMode mode) {
    if (mode == LanguageDisplayMode.english) {
      return DateFormat('EEE').format(date);
    }
    return weekdaysShortTeIso[(date.weekday - 1).clamp(0, 6)];
  }
}
