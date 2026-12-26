import '../../calculation/astronomy/horizon_solver.dart';
import 'convention_registry.dart';
import 'geo_location.dart';

/// Bitmask constants for borderline / convention-sensitive outcomes.
class BorderlineFlags {
  const BorderlineFlags._();

  static const int none = 0;
  static const int tithiNearSunrise = 1 << 0; // <= 2 min from Sunrise
  static const int sankramanaNearNewMoon = 1 << 1; // <= 10 min (Adhika/Kshaya sensitivity)
  static const int highDeltaTUncertainty = 1 << 2; // > 5 s (post-2040)
  static const int kshayaTithiDay = 1 << 3; // Tithi starts > SR(D) and ends < SR(D+1)
}

/// Time-bounded interval for a Pancha Anga (Tithi, Nakshatra, Pada, Yoga, Karana).
class AngaSpan {
  const AngaSpan({
    required this.index,
    required this.nameTe,
    required this.nameEn,
    required this.startUtc,
    required this.endUtc,
    required this.continuesFromPreviousDay,
    required this.spansIntoNextDay,
    required this.crossesCivilMidnight,
    this.abbrevTe = '',
    this.paksha,
    this.pakshaTe,
    this.pakshaEn,
    this.pada,
    this.isKshaya = false,
    this.isVriddhi = false,
    this.auspiciousness,
    this.karanaHalfIndex,
  });

  final int index;
  final String nameTe;
  final String nameEn;
  final String abbrevTe;
  final DateTime startUtc;
  final DateTime endUtc;

  /// True when `startUtc < SR(D)` (active before today's Hindu Savana day began).
  final bool continuesFromPreviousDay;

  /// True when `endUtc > SR(D+1)` (continues past tomorrow's Sunrise).
  final bool spansIntoNextDay;

  /// True when `endUtc` falls on the next local civil calendar date.
  final bool crossesCivilMidnight;

  final String? paksha; // 'SHUKLA' | 'KRISHNA'
  final String? pakshaTe;
  final String? pakshaEn;
  final int? pada; // 1..4 for Nakshatra Pada
  final bool isKshaya;
  final bool isVriddhi;
  final String? auspiciousness;
  final int? karanaHalfIndex; // 1..60

  Duration get totalDuration => endUtc.difference(startUtc);

  Duration remainingAt(DateTime instantUtc) {
    if (instantUtc.isAfter(endUtc)) return Duration.zero;
    if (instantUtc.isBefore(startUtc)) return totalDuration;
    return endUtc.difference(instantUtc);
  }

  double progressAt(DateTime instantUtc) {
    final totalMs = totalDuration.inMilliseconds;
    if (totalMs <= 0) return 1.0;
    final elapsedMs = instantUtc.difference(startUtc).inMilliseconds;
    return (elapsedMs / totalMs).clamp(0.0, 1.0);
  }
}

/// Standard Gregorian civil calendar metrics.
class EnglishCalendarInfo {
  const EnglishCalendarInfo({
    required this.year,
    required this.month,
    required this.day,
    required this.weekdayIso,
    required this.isoWeekNumber,
    required this.dayOfYear,
    required this.isLeapYear,
  });

  final int year;
  final int month;
  final int day;
  final int weekdayIso; // 1=Mon..7=Sun
  final int isoWeekNumber;
  final int dayOfYear;
  final bool isLeapYear;

  String get isoDate =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  int get epochDay =>
      DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ 86400000;
}

/// Complete Telugu Amanta Lunar Calendar metadata for a civil day.
class TeluguCalendarInfo {
  const TeluguCalendarInfo({
    required this.samvatsaraIndex,
    required this.samvatsaraTe,
    required this.samvatsaraEn,
    required this.shakaYear,
    required this.teluguMonthIndex,
    required this.teluguMonthTe,
    required this.teluguMonthEn,
    required this.isAdhikaMasam,
    required this.isKshayaMasam,
    required this.paksha,
    required this.pakshaTe,
    required this.pakshaEn,
    required this.udayaTithiIndex,
    required this.udayaTithiTe,
    required this.udayaTithiEn,
    required this.udayaTithiAbbrevTe,
    required this.ayanaIndex,
    required this.ayanaTe,
    required this.ayanaEn,
    required this.ruthuvuIndex,
    required this.ruthuvuTe,
    required this.ruthuvuEn,
    required this.savanaWeekdayIso,
    required this.vaaramTe,
    required this.vaaramSanskritTe,
    required this.vaaramEn,
    required this.vaaramAbbrevTe,
    this.secondaryTeluguMonthIndex,
    this.secondaryTeluguMonthTe,
    this.secondaryTeluguMonthEn,
    this.intraDayTransitionNoteTe,
    this.intraDayTransitionNoteEn,
  });

  final int samvatsaraIndex; // 1..60
  final String samvatsaraTe;
  final String samvatsaraEn;
  final int shakaYear;

  final int teluguMonthIndex; // 1..12
  final String teluguMonthTe;
  final String teluguMonthEn;
  final int? secondaryTeluguMonthIndex; // Non-null only for Kshaya (Yugma) Masam
  final String? secondaryTeluguMonthTe;
  final String? secondaryTeluguMonthEn;
  final bool isAdhikaMasam;
  final bool isKshayaMasam;

  final String paksha; // 'SHUKLA' | 'KRISHNA'
  final String pakshaTe;
  final String pakshaEn;

  final int udayaTithiIndex; // 1..30
  final String udayaTithiTe;
  final String udayaTithiEn;
  final String udayaTithiAbbrevTe;

  final int ayanaIndex; // 1=Uttarayanam, 2=Dakshinayanam
  final String ayanaTe;
  final String ayanaEn;

  final int ruthuvuIndex; // 1..6
  final String ruthuvuTe;
  final String ruthuvuEn;

  final int savanaWeekdayIso; // 1..7
  final String vaaramTe;
  final String vaaramSanskritTe;
  final String vaaramEn;
  final String vaaramAbbrevTe;

  /// Non-null when a new Masa or Samvatsara starts intra-day (e.g., Ugadi 2026 Kshaya Pratipada).
  final String? intraDayTransitionNoteTe;
  final String? intraDayTransitionNoteEn;

  static String _dropTrailingAnusvaraTe(String s) =>
      s.endsWith('ం') ? s.substring(0, s.length - 1) : s;

  static String _dropTrailingMEn(String s) =>
      s.endsWith('m') ? s.substring(0, s.length - 1) : s;

  String get fullMasaTe {
    if (isAdhikaMasam) return 'అధిక $teluguMonthTe';
    if (isKshayaMasam && secondaryTeluguMonthTe != null) {
      return 'క్షయ $teluguMonthTe–$secondaryTeluguMonthTe';
    }
    return teluguMonthTe;
  }

  String get fullMasaEn {
    if (isAdhikaMasam) return 'Adhika $teluguMonthEn';
    if (isKshayaMasam && secondaryTeluguMonthEn != null) {
      return 'Kshaya $teluguMonthEn–$secondaryTeluguMonthEn';
    }
    return teluguMonthEn;
  }

  /// Grammatically accurate Telugu Samasa compound with `మాసం` (drops trailing `ం`,
  /// e.g. `మార్గశిర మాసం`, `చైత్ర మాసం`, `అధిక జ్యేష్ఠ మాసం`).
  String get fullMasaWithLabelTe {
    final base = _dropTrailingAnusvaraTe(teluguMonthTe);
    if (isAdhikaMasam) return 'అధిక $base మాసం';
    if (isKshayaMasam && secondaryTeluguMonthTe != null) {
      return 'క్షయ $base–${_dropTrailingAnusvaraTe(secondaryTeluguMonthTe!)} మాసం';
    }
    return '$base మాసం';
  }

  /// Grammatically accurate English compound with `Masam` (drops trailing `m`,
  /// e.g. `Margasira Masam`, `Chaitra Masam`, `Adhika Jyeshtha Masam`).
  String get fullMasaWithLabelEn {
    final base = _dropTrailingMEn(teluguMonthEn);
    if (isAdhikaMasam) return 'Adhika $base Masam';
    if (isKshayaMasam && secondaryTeluguMonthEn != null) {
      return 'Kshaya $base–${_dropTrailingMEn(secondaryTeluguMonthEn!)} Masam';
    }
    return '$base Masam';
  }
}

/// Raw & derived astronomical state at local Sunrise for a date & location.
class AstronomyDetails {
  const AstronomyDetails({
    required this.sunSiderealLonDeg,
    required this.moonSiderealLonDeg,
    required this.sunTropicalLonDeg,
    required this.sunRashiIndex,
    required this.sunRashiTe,
    required this.sunRashiEn,
    required this.moonRashiIndex,
    required this.moonRashiTe,
    required this.moonRashiEn,
    required this.ayanamsaDeg,
    required this.ayanamsaSpecId,
    required this.moonIlluminationPercent,
    required this.isWaxingMoon,
    required this.synodicAgeDays,
    required this.sunrise,
    required this.sunset,
    required this.moonrise,
    required this.moonset,
    required this.deltaTSeconds,
    required this.deltaTUncertaintySeconds,
    required this.engineId,
    required this.engineVersion,
    this.dinamana,
    this.ratrimana,
    this.sankramanaOnDateUtc,
    this.sankramanaRashiIndex,
    this.sankramanaNameTe,
    this.sankramanaNameEn,
    this.nextPournamiStartUtc,
    this.nextPournamiEndUtc,
    this.nextAmavasyaStartUtc,
    this.nextAmavasyaEndUtc,
  });

  final double sunSiderealLonDeg;
  final double moonSiderealLonDeg;
  final double sunTropicalLonDeg;
  final int sunRashiIndex;
  final String sunRashiTe;
  final String sunRashiEn;
  final int moonRashiIndex;
  final String moonRashiTe;
  final String moonRashiEn;
  final double ayanamsaDeg;
  final String ayanamsaSpecId;
  final double moonIlluminationPercent; // 0..100
  final bool isWaxingMoon;
  final double synodicAgeDays; // 0..29.53

  final HorizonEvent sunrise;
  final HorizonEvent sunset;
  final HorizonEvent moonrise;
  final HorizonEvent moonset;
  final Duration? dinamana;
  final Duration? ratrimana;

  final DateTime? sankramanaOnDateUtc;
  final int? sankramanaRashiIndex;
  final String? sankramanaNameTe;
  final String? sankramanaNameEn;

  final DateTime? nextPournamiStartUtc;
  final DateTime? nextPournamiEndUtc;
  final DateTime? nextAmavasyaStartUtc;
  final DateTime? nextAmavasyaEndUtc;

  final double deltaTSeconds;
  final double deltaTUncertaintySeconds;
  final String engineId;
  final String engineVersion;
}

/// Daily auspicious or cautionary Muhurtham time window.
class MuhurthamWindow {
  const MuhurthamWindow({
    required this.id,
    required this.nameTe,
    required this.nameEn,
    required this.startUtc,
    required this.endUtc,
    required this.isAuspicious,
    required this.sourceCitation,
    this.noteTe,
    this.noteEn,
  });

  final String id;
  final String nameTe;
  final String nameEn;
  final DateTime startUtc;
  final DateTime endUtc;
  final bool isAuspicious;
  final String sourceCitation;
  final String? noteTe;
  final String? noteEn;
}

/// Computed Telugu / Hindu festival occurrence with Nirnaya provenance.
class FestivalOccurrence {
  const FestivalOccurrence({
    required this.festivalCode,
    required this.nameTe,
    required this.nameEn,
    required this.shortDescTe,
    required this.shortDescEn,
    required this.observanceDateIso,
    required this.category,
    required this.regionalApplicability,
    required this.isMajor,
    required this.isBorderline,
    required this.nirnayaExplanation,
    this.nirnayaExplanationTe,
    this.pujaWindowLabelEn,
    this.pujaWindowLabelTe,
    this.pujaStartUtc,
    this.pujaEndUtc,
  });

  final String festivalCode;
  final String nameTe;
  final String nameEn;
  final String shortDescTe;
  final String shortDescEn;
  final String observanceDateIso;
  final String category;
  final String regionalApplicability;
  final bool isMajor;
  final bool isBorderline;
  final String nirnayaExplanation;
  final String? nirnayaExplanationTe;
  final String? pujaWindowLabelEn;
  final String? pujaWindowLabelTe;
  final DateTime? pujaStartUtc;
  final DateTime? pujaEndUtc;
}

/// Government holiday strictly separated from astronomical festival calculation.
class GovernmentHoliday {
  const GovernmentHoliday({
    required this.holidayDateIso,
    required this.nameEn,
    required this.nameTe,
    required this.category,
    required this.regionScope,
    required this.notificationSource,
    required this.verificationStatus,
    this.stateCode,
    this.sourceUrl,
    this.isMoonSightingDependent = false,
  });

  final String holidayDateIso;
  final String nameEn;
  final String nameTe;
  final String category; // NATIONAL | CENTRAL_GAZETTED | STATE_GENERAL | STATE_OPTIONAL | BANK_NI_ACT
  final String regionScope;
  final String? stateCode; // null for central, 'TG' or 'AP' for state
  final String notificationSource;
  final String? sourceUrl;
  final String verificationStatus; // VERIFIED_PRIMARY | UNVERIFIED
  final bool isMoonSightingDependent;
}

/// Complete computed Telugu Panchangam snapshot for one Gregorian date & location.
class DailyPanchangam {
  const DailyPanchangam({
    required this.englishCalendar,
    required this.teluguCalendar,
    required this.location,
    required this.config,
    required this.astronomy,
    required this.tithis,
    required this.nakshatras,
    required this.padas,
    required this.yogas,
    required this.karanas,
    required this.muhurthams,
    required this.festivals,
    required this.holidays,
    required this.isPournami,
    required this.isAmavasya,
    required this.borderlineFlags,
    required this.calculatedAtUtc,
  });

  final EnglishCalendarInfo englishCalendar;
  final TeluguCalendarInfo teluguCalendar;
  final GeoLocation location;
  final CalculationConfig config;
  final AstronomyDetails astronomy;
  final List<AngaSpan> tithis;
  final List<AngaSpan> nakshatras;
  final List<AngaSpan> padas;
  final List<AngaSpan> yogas;
  final List<AngaSpan> karanas;
  final List<MuhurthamWindow> muhurthams;
  final List<FestivalOccurrence> festivals;
  final List<GovernmentHoliday> holidays;
  final bool isPournami;
  final bool isAmavasya;
  final int borderlineFlags;
  final DateTime calculatedAtUtc;

  bool get isBorderline => borderlineFlags != BorderlineFlags.none;
  bool get hasSankramana => astronomy.sankramanaOnDateUtc != null;

  DailyPanchangam copyWith({
    List<MuhurthamWindow>? muhurthams,
    List<FestivalOccurrence>? festivals,
    List<GovernmentHoliday>? holidays,
  }) =>
      DailyPanchangam(
        englishCalendar: englishCalendar,
        teluguCalendar: teluguCalendar,
        location: location,
        config: config,
        astronomy: astronomy,
        tithis: tithis,
        nakshatras: nakshatras,
        padas: padas,
        yogas: yogas,
        karanas: karanas,
        muhurthams: muhurthams ?? this.muhurthams,
        festivals: festivals ?? this.festivals,
        holidays: holidays ?? this.holidays,
        isPournami: isPournami,
        isAmavasya: isAmavasya,
        borderlineFlags: borderlineFlags,
        calculatedAtUtc: calculatedAtUtc,
      );
}

/// Rich daily summary used by the Telugu Wall-Calendar Monthly & Yearly grids.
class MonthlyDaySummary {
  const MonthlyDaySummary({
    required this.date,
    required this.udayaTithiIndex,
    required this.udayaTithiAbbrevTe,
    required this.teluguMonthIndex,
    required this.isAdhikaMasam,
    required this.isPournami,
    required this.isAmavasya,
    required this.hasSankramana,
    required this.hasFestival,
    required this.hasNationalHoliday,
    required this.hasStateHoliday,
    this.samvatsaraTe = '',
    this.samvatsaraEn = '',
    this.pakshaAbbrevTe = '',
    this.pakshaEn = '',
    this.udayaTithiTe = '',
    this.udayaTithiEn = '',
    this.udayaTithiEndUtc,
    this.udayaNakshatraTe = '',
    this.udayaNakshatraEn = '',
    this.udayaNakshatraEndUtc,
    this.varjyamStartUtc,
    this.varjyamEndUtc,
    this.sunriseUtc,
    this.sunsetUtc,
    this.sankramanaNameTe,
    this.sankramanaNameEn,
    this.primaryFestivalTe,
    this.primaryFestivalEn,
    this.allFestivalsTe = const [],
    this.allFestivalsEn = const [],
  });

  final DateTime date;
  final int udayaTithiIndex;
  final String udayaTithiAbbrevTe;
  final int teluguMonthIndex;
  final bool isAdhikaMasam;
  final bool isPournami;
  final bool isAmavasya;
  final bool hasSankramana;
  final bool hasFestival;
  final bool hasNationalHoliday;
  final bool hasStateHoliday;

  final String samvatsaraTe;
  final String samvatsaraEn;
  final String pakshaAbbrevTe; // 'శు.' or 'బ.'
  final String pakshaEn; // 'Shukla' or 'Krishna'
  final String udayaTithiTe;
  final String udayaTithiEn;
  final DateTime? udayaTithiEndUtc;
  final String udayaNakshatraTe;
  final String udayaNakshatraEn;
  final DateTime? udayaNakshatraEndUtc;
  final DateTime? varjyamStartUtc;
  final DateTime? varjyamEndUtc;
  final DateTime? sunriseUtc;
  final DateTime? sunsetUtc;
  final String? sankramanaNameTe;
  final String? sankramanaNameEn;

  final String? primaryFestivalTe;
  final String? primaryFestivalEn;
  final List<String> allFestivalsTe;
  final List<String> allFestivalsEn;
}
