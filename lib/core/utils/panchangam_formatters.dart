import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../calculation/astronomy/horizon_solver.dart';
import '../../domain/entities/convention_registry.dart';

/// Centralized bilingual & timezone-aware formatters for Telugu Panchangam UI.
class PanchangamFormatters {
  const PanchangamFormatters._();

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

  static String formatTime(
    DateTime utc, {
    required String timezoneId,
    required bool use24h,
    DateTime? referenceCivilDate,
  }) {
    final loc = tz.getLocation(timezoneId);
    final local = tz.TZDateTime.from(utc, loc);
    final timeStr = use24h
        ? DateFormat('HH:mm').format(local)
        : DateFormat('hh:mm a').format(local);

    if (referenceCivilDate != null) {
      final refDay = DateTime.utc(
        referenceCivilDate.year,
        referenceCivilDate.month,
        referenceCivilDate.day,
      );
      final evDay = DateTime.utc(local.year, local.month, local.day);
      final diff = evDay.difference(refDay).inDays;
      if (diff == 1) return '$timeStr (+1d)';
      if (diff == -1) return '$timeStr (-1d)';
      if (diff != 0) return '${DateFormat('dd MMM').format(local)}, $timeStr';
    }
    return timeStr;
  }

  static String formatDateTime(
    DateTime utc, {
    required String timezoneId,
    required bool use24h,
  }) {
    final loc = tz.getLocation(timezoneId);
    final local = tz.TZDateTime.from(utc, loc);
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
        );
      case HorizonEventStatus.noneOnCivilDay:
        return mode == LanguageDisplayMode.telugu ? 'ఈ రోజు లేదు' : 'No event today';
      case HorizonEventStatus.polarContinuousDay:
        return mode == LanguageDisplayMode.telugu ? 'ధ్రువ పగలు (24 గం)' : 'Polar Day (24h)';
      case HorizonEventStatus.polarContinuousNight:
        return mode == LanguageDisplayMode.telugu ? 'ధ్రువ రాత్రి' : 'Polar Night';
    }
  }

  static String formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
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
    final en = DateFormat('EEE, dd MMM yyyy').format(date);
    if (mode == LanguageDisplayMode.english) return en;
    const monthsTe = [
      'జనవరి', 'ఫిబ్రవరి', 'మార్చి', 'ఏప్రిల్', 'మే', 'జూన్',
      'జులై', 'ఆగస్టు', 'సెప్టెంబర్', 'అక్టోబర్', 'నవంబర్', 'డిసెంబర్',
    ];
    final te = '${date.day} ${monthsTe[date.month - 1]} ${date.year}';
    return mode == LanguageDisplayMode.telugu ? te : en;
  }

  static String monthName(int month, LanguageDisplayMode mode) {
    const en = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    const te = [
      'జనవరి', 'ఫిబ్రవరి', 'మార్చి', 'ఏప్రిల్', 'మే', 'జూన్',
      'జులై', 'ఆగస్టు', 'సెప్టెంబర్', 'అక్టోబర్', 'నవంబర్', 'డిసెంబర్',
    ];
    final idx = (month - 1).clamp(0, 11);
    return switch (mode) {
      LanguageDisplayMode.telugu => te[idx],
      LanguageDisplayMode.english => en[idx],
      LanguageDisplayMode.bilingual => '${en[idx]} · ${te[idx]}',
    };
  }
}
