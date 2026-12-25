import '../../domain/entities/panchangam_entities.dart';

/// Pure Gregorian calendar helper metrics (ISO 8601 week, day-of-year, leap year).
class GregorianMetrics {
  const GregorianMetrics._();

  static bool isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);

  static int dayOfYear(int year, int month, int day) {
    final jan1 = DateTime.utc(year, 1, 1);
    final cur = DateTime.utc(year, month, day);
    return cur.difference(jan1).inDays + 1;
  }

  /// ISO 8601 week number (1..53; weeks start Monday, week 1 contains Jan 4).
  static int isoWeekNumber(int year, int month, int day) {
    final dt = DateTime.utc(year, month, day);
    final doy = dayOfYear(year, month, day);
    final w = ((doy - dt.weekday + 10) / 7).floor();
    if (w < 1) {
      return isoWeekNumber(year - 1, 12, 31);
    }
    if (w == 53) {
      final dec31 = DateTime.utc(year, 12, 31);
      if (dec31.weekday < DateTime.thursday) return 1;
    }
    return w;
  }

  static EnglishCalendarInfo compute(int year, int month, int day) {
    final dt = DateTime.utc(year, month, day);
    return EnglishCalendarInfo(
      year: year,
      month: month,
      day: day,
      weekdayIso: dt.weekday,
      isoWeekNumber: isoWeekNumber(year, month, day),
      dayOfYear: dayOfYear(year, month, day),
      isLeapYear: isLeapYear(year),
    );
  }
}
