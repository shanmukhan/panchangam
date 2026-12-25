import '../../domain/entities/convention_registry.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/panchangam_entities.dart';
import '../panchangam/panchangam_calculator.dart';

/// Observance time window (*Kala-Vyapti*) per *Dharmasindhu / Nirnayasindhu*.
enum KalaVyapti {
  arunodaya,
  udaya,
  purvahna,
  madhyahna,
  aparahna,
  sayahna,
  pradosha,
  nishita,
  chandrodaya,
}

/// Declarative Telugu & Hindu Festival Nirnaya Rule.
class _TithiFestivalRule {
  const _TithiFestivalRule({
    required this.code,
    required this.nameTe,
    required this.nameEn,
    required this.shortDescTe,
    required this.shortDescEn,
    required this.category,
    required this.regional,
    required this.isMajor,
    required this.targetMonth, // 1..12 or null for monthly observances
    required this.targetTithi, // 1..30
    required this.kalaVyapti,
    this.nijaOnly = true,
    this.rejectPrevTithiVedha = false,
    this.vaishnavaOverrideUdaya = false,
    this.tieBreakerNakshatraIndex,
  });

  final String code;
  final String nameTe;
  final String nameEn;
  final String shortDescTe;
  final String shortDescEn;
  final String category;
  final String regional;
  final bool isMajor;
  final int? targetMonth;
  final int targetTithi;
  final KalaVyapti kalaVyapti;
  final bool nijaOnly;
  final bool rejectPrevTithiVedha;
  final bool vaishnavaOverrideUdaya;
  final int? tieBreakerNakshatraIndex;
}

/// Evaluates authentic *Dharmasindhu / Telugu Amanta* festival *Nirnaya* rules
/// using exact astronomical *Kala-vyapti* windows (Arunodaya, Udaya, Purvahna,
/// Madhyahna, Aparahna, Sayahna, Pradosha, Nishita, Chandrodaya), Kshaya/Vriddhi
/// fallback, Smarta vs. Vaishnava rules, and regional Telugu special solvers.
class FestivalNirnayaEngine {
  FestivalNirnayaEngine(this._calc);

  final PanchangamCalculator _calc;

  /// Evaluates all festivals falling on Gregorian date `(year, month, day)`.
  ///
  /// Uses a 3-day sliding window `[D-1, D, D+1]` so two-day *Ubhadina*
  /// tie-breakers, Kshaya Tithis (e.g. Ugadi 2026), and Sankranti trilogy
  /// (Bhogi/Sankranti/Kanuma) are always resolved accurately without needing
  /// to compute the whole year for a single day view!
  List<FestivalOccurrence> computeFestivalsForDay({
    required DailyPanchangam today,
    required GeoLocation location,
    required CalculationConfig config,
    DailyPanchangam? yesterday,
    DailyPanchangam? tomorrow,
  }) {
    final dt = DateTime.utc(
      today.englishCalendar.year,
      today.englishCalendar.month,
      today.englishCalendar.day,
    );
    final prevDt = dt.subtract(const Duration(days: 1));
    final nextDt = dt.add(const Duration(days: 1));

    final prev = yesterday ??
        _calc.computeDay(
          year: prevDt.year,
          month: prevDt.month,
          day: prevDt.day,
          location: location,
          config: config,
          includeNextSyzygies: false,
        );
    final next = tomorrow ??
        _calc.computeDay(
          year: nextDt.year,
          month: nextDt.month,
          day: nextDt.day,
          location: location,
          config: config,
          includeNextSyzygies: false,
        );

    final results = <FestivalOccurrence>[];

    // 1. Declarative Tithi + Kala-Vyapti Festival Rules
    for (final rule in _rules) {
      final occ = _evaluateTithiRule(
        rule: rule,
        prev: prev,
        today: today,
        next: next,
        config: config,
      );
      if (occ != null) results.add(occ);
    }

    // 2. Special Algorithmic Solvers
    results.addAll(
      _evaluateMakaraSankrantiTrilogy(
        prev: prev,
        today: today,
        next: next,
        config: config,
      ),
    );

    final varalakshmi = _evaluateVaralakshmiVratam(
      today: today,
      location: location,
      config: config,
    );
    if (varalakshmi != null) results.add(varalakshmi);

    final vaikuntha = _evaluateVaikunthaEkadashi(
      prev: prev,
      today: today,
      next: next,
      config: config,
    );
    if (vaikuntha != null) results.add(vaikuntha);

    final bonalu = _evaluateBonalu(today: today);
    if (bonalu != null) results.add(bonalu);

    final bathukamma = _evaluateBathukamma(prev: prev, today: today, next: next);
    if (bathukamma != null) results.add(bathukamma);

    // Deduplicate by festivalCode and sort major festivals first.
    final seen = <String>{};
    final unique = <FestivalOccurrence>[];
    for (final f in results) {
      if (seen.add(f.festivalCode)) unique.add(f);
    }
    unique.sort((a, b) {
      if (a.isMajor != b.isMajor) return a.isMajor ? -1 : 1;
      return a.nameEn.compareTo(b.nameEn);
    });
    return unique;
  }

  /// Computes all major & regional festivals across an entire Gregorian [year].
  List<FestivalOccurrence> computeFestivalsForYear({
    required int year,
    required GeoLocation location,
    required CalculationConfig config,
    bool includeMonthlyObservances = false,
  }) {
    final days = <DailyPanchangam>[];
    // Include Dec 31 of prior year and Jan 1 of next year for edge tie-breaking.
    final start = DateTime.utc(year - 1, 12, 31);
    final end = DateTime.utc(year + 1, 1, 1);
    for (var cur = start; !cur.isAfter(end); cur = cur.add(const Duration(days: 1))) {
      days.add(
        _calc.computeDay(
          year: cur.year,
          month: cur.month,
          day: cur.day,
          location: location,
          config: config,
          includeNextSyzygies: false,
        ),
      );
    }

    final all = <FestivalOccurrence>[];
    for (var i = 1; i < days.length - 1; i++) {
      final fests = computeFestivalsForDay(
        today: days[i],
        yesterday: days[i - 1],
        tomorrow: days[i + 1],
        location: location,
        config: config,
      );
      for (final f in fests) {
        if (!includeMonthlyObservances && f.category == 'MASIK_OBSERVANCE') {
          continue;
        }
        all.add(f);
      }
    }
    return all;
  }

  // ---- Core Kala-Vyapti Window Evaluator ----

  (DateTime, DateTime)? _kalaWindow(DailyPanchangam day, KalaVyapti kala) {
    final sr = day.astronomy.sunrise.utcDateTime;
    final ss = day.astronomy.sunset.utcDateTime;
    final dinamana = day.astronomy.dinamana;
    final ratrimana = day.astronomy.ratrimana;
    if (sr == null || ss == null || dinamana == null) return null;

    DateTime frac(DateTime base, Duration span, double f) =>
        base.add(Duration(milliseconds: (span.inMilliseconds * f).round()));

    switch (kala) {
      case KalaVyapti.arunodaya:
        // 4 civil Ghatis (96 min) before Sunrise.
        return (sr.subtract(const Duration(minutes: 96)), sr);
      case KalaVyapti.udaya:
        return (sr, sr.add(const Duration(seconds: 1)));
      case KalaVyapti.purvahna:
        // First 1/3 of daytime (Tridha).
        return (sr, frac(sr, dinamana, 1.0 / 3.0));
      case KalaVyapti.madhyahna:
        // Middle 1/5 of daytime (Panchadha).
        return (frac(sr, dinamana, 2.0 / 5.0), frac(sr, dinamana, 3.0 / 5.0));
      case KalaVyapti.aparahna:
        // 4th 1/5 of daytime (Panchadha).
        return (frac(sr, dinamana, 3.0 / 5.0), frac(sr, dinamana, 4.0 / 5.0));
      case KalaVyapti.sayahna:
        // 5th 1/5 of daytime ending at Sunset.
        return (frac(sr, dinamana, 4.0 / 5.0), ss);
      case KalaVyapti.pradosha:
        final night = ratrimana ?? const Duration(hours: 12);
        return (ss, frac(ss, night, 3.0 / 15.0));
      case KalaVyapti.nishita:
        final night = ratrimana ?? const Duration(hours: 12);
        return (frac(ss, night, 7.0 / 15.0), frac(ss, night, 8.0 / 15.0));
      case KalaVyapti.chandrodaya:
        final mr = day.astronomy.moonrise.utcDateTime;
        if (mr == null) return null;
        return (mr, mr.add(const Duration(minutes: 15)));
    }
  }

  /// Checks whether [day] belongs to the Amanta month of [rule] at the exact
  /// midpoint of the target Tithi span (handling Kshaya Shukla Pratipada days
  /// like Ugadi 2026 where Sunrise is still Phalguna Amavasya!).
  bool _matchesMonthForTithi({
    required DailyPanchangam day,
    required AngaSpan tithiSpan,
    required _TithiFestivalRule rule,
    required CalculationConfig config,
  }) {
    if (rule.targetMonth == null) return true; // Monthly observance
    // Evaluate Amanta lunation at midpoint of the target Tithi span so that
    // Shukla Pratipada starting after Sunrise on Mar 19, 2026 resolves to Chaitra!
    final midUtc = tithiSpan.startUtc.add(
      Duration(milliseconds: tithiSpan.totalDuration.inMilliseconds ~/ 2),
    );
    final midJdTt = _calc.engine.ut1ToTt(_calc.engine.utcDateTimeToJdUt1(midUtc));
    final lun = _calc.monthResolver.resolveForInstant(midJdTt, config.ayanamsaSpec);
    if (rule.nijaOnly && lun.isAdhikaMasam) return false;
    return lun.monthIndex == rule.targetMonth;
  }

  int _overlapMs(DateTime a0, DateTime a1, DateTime b0, DateTime b1) {
    final s = a0.isAfter(b0) ? a0 : b0;
    final e = a1.isBefore(b1) ? a1 : b1;
    final diff = e.difference(s).inMilliseconds;
    return diff > 0 ? diff : 0;
  }

  ({int overlapMs, bool matches, AngaSpan? span, (DateTime, DateTime)? window})
      _scoreDay(
    DailyPanchangam day,
    _TithiFestivalRule rule,
    CalculationConfig config,
  ) {
    final effectiveKala =
        (rule.vaishnavaOverrideUdaya && config.festivalTradition == FestivalTradition.vaishnava)
            ? KalaVyapti.udaya
            : rule.kalaVyapti;
    final win = _kalaWindow(day, effectiveKala);
    if (win == null) return (overlapMs: 0, matches: false, span: null, window: null);

    AngaSpan? targetSpan;
    for (final t in day.tithis) {
      if (t.index == rule.targetTithi) {
        targetSpan = t;
        break;
      }
    }
    if (targetSpan == null) return (overlapMs: 0, matches: false, span: null, window: win);
    if (!_matchesMonthForTithi(day: day, tithiSpan: targetSpan, rule: rule, config: config)) {
      return (overlapMs: 0, matches: false, span: null, window: win);
    }

    // Strict previous-tithi Vedha rejection (e.g., Saptami-viddha Durga Ashtami
    // or Dashami-viddha Vaishnava Ekadashi at Arunodaya).
    if (rule.rejectPrevTithiVedha) {
      final sr = day.astronomy.sunrise.utcDateTime!;
      final checkInstant = config.festivalTradition == FestivalTradition.vaishnava
          ? sr.subtract(const Duration(minutes: 96)) // Arunodaya Dashami-Vedha
          : sr;
      if (targetSpan.startUtc.isAfter(checkInstant)) {
        return (overlapMs: 0, matches: false, span: targetSpan, window: win);
      }
    }

    final ov = _overlapMs(targetSpan.startUtc, targetSpan.endUtc, win.$1, win.$2);
    return (overlapMs: ov, matches: ov > 0, span: targetSpan, window: win);
  }

  FestivalOccurrence? _evaluateTithiRule({
    required _TithiFestivalRule rule,
    required DailyPanchangam prev,
    required DailyPanchangam today,
    required DailyPanchangam next,
    required CalculationConfig config,
  }) {
    final sPrev = _scoreDay(prev, rule, config);
    final sToday = _scoreDay(today, rule, config);
    final sNext = _scoreDay(next, rule, config);

    // Special Kshaya Tithi fallback (e.g., Ugadi 2026: Chaitra Shukla Pratipada
    // starts after Sunrise on Mar 19 and ends before Sunrise on Mar 20, so
    // UDAYA overlap is 0 on both days, yet span is wholly inside today's Savana day!).
    final todayHasKshayaTarget = sToday.span != null &&
        sToday.span!.isKshaya &&
        _matchesMonthForTithi(
          day: today,
          tithiSpan: sToday.span!,
          rule: rule,
          config: config,
        );

    var selected = false;
    var reason = '';
    var reasonTe = '';

    if (sToday.matches) {
      bool hasTieNak(DailyPanchangam d) =>
          rule.tieBreakerNakshatraIndex != null &&
          d.nakshatras.any((n) => n.index == rule.tieBreakerNakshatraIndex);

      if (sPrev.matches) {
        if (rule.tieBreakerNakshatraIndex != null && hasTieNak(today) && !hasTieNak(prev)) {
          selected = true;
          reason = 'Ubhadina tie-break via Nakshatra yoga';
          reasonTe = 'ఉభయదిన తిథి — నక్షత్ర యోగ ప్రమాణంతో నిర్ణయం';
        } else {
          selected = sToday.overlapMs > sPrev.overlapMs;
          reason = 'Ubhadina vyapti resolved to second day';
          reasonTe = 'ఉభయదిన వ్యాప్తి — అధిక వ్యాప్తి గల రెండవ దినమున నిర్ణయం';
        }
      } else if (sNext.matches) {
        if (rule.tieBreakerNakshatraIndex != null && hasTieNak(next) && !hasTieNak(today)) {
          selected = false;
        } else {
          selected = sToday.overlapMs >= sNext.overlapMs;
          reason = 'Ubhadina vyapti resolved to first day';
          reasonTe = 'ఉభయదిన వ్యాప్తి — మొదటి దినమున నిర్ణయం';
        }
      } else {
        selected = true;
        reason = '${rule.kalaVyapti.name.toUpperCase()} vyapti match';
        reasonTe = '${_kalaLabelTe(rule.kalaVyapti)} వ్యాప్తి ప్రమాణం';
      }
    } else if (todayHasKshayaTarget && !sPrev.matches && !sNext.matches) {
      selected = true;
      reason = 'Kshaya Tithi fallback (wholly inside today\'s Savana day, e.g. Ugadi 2026)';
      reasonTe = 'క్షయ తిథి నిర్ణయం (ఈ సావన దినమున అంతర్గత తిథి)';
    }

    if (!selected) return null;

    final win = sToday.window;
    return FestivalOccurrence(
      festivalCode: rule.code,
      nameTe: rule.nameTe,
      nameEn: rule.nameEn,
      shortDescTe: rule.shortDescTe,
      shortDescEn: rule.shortDescEn,
      observanceDateIso: today.englishCalendar.isoDate,
      category: rule.category,
      regionalApplicability: rule.regional,
      isMajor: rule.isMajor,
      isBorderline: today.isBorderline,
      nirnayaExplanation: reason,
      nirnayaExplanationTe: reasonTe,
      pujaWindowLabelEn: _kalaLabelEn(rule.kalaVyapti),
      pujaWindowLabelTe: _kalaLabelTe(rule.kalaVyapti),
      pujaStartUtc: win?.$1,
      pujaEndUtc: win?.$2,
    );
  }

  // ---- Special Algorithmic Festival Solvers ----

  List<FestivalOccurrence> _evaluateMakaraSankrantiTrilogy({
    required DailyPanchangam prev,
    required DailyPanchangam today,
    required DailyPanchangam next,
    required CalculationConfig config,
  }) {
    // Only evaluate around Jan 12..17.
    if (today.englishCalendar.month != 1 ||
        today.englishCalendar.day < 12 ||
        today.englishCalendar.day > 17) {
      return const [];
    }

    // Check which of [prev, today, next] contains Makara Sankramana (Rashi 10).
    DateTime? sankrantiCivilDate;

    void checkDay(DailyPanchangam d) {
      if (d.astronomy.sankramanaRashiIndex != 10 || d.astronomy.sankramanaOnDateUtc == null) {
        return;
      }
      final sankUtc = d.astronomy.sankramanaOnDateUtc!;
      final ssUtc = d.astronomy.sunset.utcDateTime;
      final srUtc = d.astronomy.sunrise.utcDateTime;
      final din = d.astronomy.dinamana;

      final bool shiftToNextDay;
      if (config.sankrantiRulePack == SankrantiRulePack.sunsetCutoff) {
        shiftToNextDay = ssUtc != null && sankUtc.isAfter(ssUtc);
      } else {
        // Telugu Punya Kala pack: if Sankramana occurs after midday/Aparahna start
        // (3/5 Dinamana) or after Sunset, Telugu almanacs / state calendars celebrate on next day.
        final cutoff = (srUtc != null && din != null)
            ? srUtc.add(Duration(milliseconds: (din.inMilliseconds * 3 / 5).round()))
            : ssUtc;
        shiftToNextDay = cutoff != null && sankUtc.isAfter(cutoff);
      }

      final base = DateTime.utc(
        d.englishCalendar.year,
        d.englishCalendar.month,
        d.englishCalendar.day,
      );
      sankrantiCivilDate = shiftToNextDay ? base.add(const Duration(days: 1)) : base;
    }

    checkDay(prev);
    checkDay(today);
    checkDay(next);

    // Also inspect 2 days back for Kanuma if Sankramana shifted from prev-1 -> prev.
    if (sankrantiCivilDate == null) {
      final twoBack = DateTime.utc(
        today.englishCalendar.year,
        today.englishCalendar.month,
        today.englishCalendar.day,
      ).subtract(const Duration(days: 2));
      final d2 = _calc.computeDay(
        year: twoBack.year,
        month: twoBack.month,
        day: twoBack.day,
        location: today.location,
        config: config,
        includeNextSyzygies: false,
      );
      checkDay(d2);
    }

    if (sankrantiCivilDate == null) return const [];

    final curDate = DateTime.utc(
      today.englishCalendar.year,
      today.englishCalendar.month,
      today.englishCalendar.day,
    );
    final diffDays = curDate.difference(sankrantiCivilDate!).inDays;

    if (diffDays == -1) {
      return [
        FestivalOccurrence(
          festivalCode: 'BHOGI',
          nameTe: 'భోగి',
          nameEn: 'Bhogi',
          shortDescTe: 'సంక్రాంతి పండుగ మొదటి దినము — భోగి మంటలు, భోగి పళ్ళు',
          shortDescEn: 'First day of Sankranti harvest festival celebrated with Bhogi bonfires',
          observanceDateIso: today.englishCalendar.isoDate,
          category: 'SOLAR_FESTIVAL',
          regionalApplicability: 'ALL_TELUGU',
          isMajor: true,
          isBorderline: false,
          nirnayaExplanation: 'Day preceding Makara Sankranti (${config.sankrantiRulePack.id})',
          nirnayaExplanationTe: 'మకర సంక్రాంతికి ముందు దినము',
        ),
      ];
    }
    if (diffDays == 0) {
      return [
        FestivalOccurrence(
          festivalCode: 'MAKARA_SANKRANTI',
          nameTe: 'మకర సంక్రాంతి',
          nameEn: 'Makara Sankranti',
          shortDescTe: 'సూర్యుడు మకర రాశిలోకి ప్రవేశించే ఉత్తరాయణ పుణ్యకాల పండుగ',
          shortDescEn: 'Harvest festival marking the sidereal entry of the Sun into Makara Rashi (Uttarayanam)',
          observanceDateIso: today.englishCalendar.isoDate,
          category: 'SOLAR_FESTIVAL',
          regionalApplicability: 'ALL_TELUGU',
          isMajor: true,
          isBorderline: true, // Always note convention transparency on afternoon Sankramana
          nirnayaExplanation: 'Makara Sankramana rule pack: ${config.sankrantiRulePack.labelEn}',
          nirnayaExplanationTe: config.sankrantiRulePack.labelTe,
        ),
      ];
    }
    if (diffDays == 1) {
      return [
        FestivalOccurrence(
          festivalCode: 'KANUMA',
          nameTe: 'కనుమ',
          nameEn: 'Kanuma',
          shortDescTe: 'పశుపక్ష్యాదులను పూజించే సంక్రాంతి మూడవ దినము',
          shortDescEn: 'Third day of Sankranti honoring cattle and agricultural prosperity',
          observanceDateIso: today.englishCalendar.isoDate,
          category: 'SOLAR_FESTIVAL',
          regionalApplicability: 'ALL_TELUGU',
          isMajor: true,
          isBorderline: false,
          nirnayaExplanation: 'Day following Makara Sankranti (${config.sankrantiRulePack.id})',
          nirnayaExplanationTe: 'మకర సంక్రాంతి తర్వాతి దినము',
        ),
      ];
    }
    return const [];
  }

  FestivalOccurrence? _evaluateVaralakshmiVratam({
    required DailyPanchangam today,
    required GeoLocation location,
    required CalculationConfig config,
  }) {
    // Friday in Nija Sravana Shukla Paksha immediately preceding/on Sravana Pournami.
    if (today.teluguCalendar.savanaWeekdayIso != DateTime.friday) return null;
    if (today.teluguCalendar.teluguMonthIndex != 5 || today.teluguCalendar.isAdhikaMasam) {
      return null;
    }
    if (today.teluguCalendar.paksha != 'SHUKLA') return null;
    // If 7 days later is Krishna Paksha (or next month), this Friday is the last Friday <= Pournami!
    final nextFri = DateTime.utc(
      today.englishCalendar.year,
      today.englishCalendar.month,
      today.englishCalendar.day,
    ).add(const Duration(days: 7));
    final d7 = _calc.computeDay(
      year: nextFri.year,
      month: nextFri.month,
      day: nextFri.day,
      location: location,
      config: config,
      includeNextSyzygies: false,
    );
    if (d7.teluguCalendar.paksha == 'SHUKLA' && d7.teluguCalendar.teluguMonthIndex == 5) {
      return null;
    }
    return FestivalOccurrence(
      festivalCode: 'VARALAKSHMI_VRATAM',
      nameTe: 'వరలక్ష్మీ వ్రతం',
      nameEn: 'Varalakshmi Vratam',
      shortDescTe: 'శ్రావణ పౌర్ణమికి ముందు వచ్చే శుక్రవారం జరుపుకునే మహాలక్ష్మీ వ్రతం',
      shortDescEn: 'Auspicious Friday in Nija Sravana Shukla Paksha preceding Sravana Pournami',
      observanceDateIso: today.englishCalendar.isoDate,
      category: 'VRATAM',
      regionalApplicability: 'ALL_TELUGU',
      isMajor: true,
      isBorderline: false,
      nirnayaExplanation: 'Last Friday in Nija Sravana Shukla Paksha before Pournami',
    );
  }

  FestivalOccurrence? _evaluateVaikunthaEkadashi({
    required DailyPanchangam prev,
    required DailyPanchangam today,
    required DailyPanchangam next,
    required CalculationConfig config,
  }) {
    // Shukla Ekadashi while sidereal Sun traverses Dhanur Rashi (Rashi 9, Dhanurmasam).
    if (today.astronomy.sunRashiIndex != 9) return null;
    const rule = _TithiFestivalRule(
      code: 'VAIKUNTHA_EKADASHI',
      nameTe: 'వైకుంఠ (ముక్కోటి) ఏకాదశి',
      nameEn: 'Vaikuntha (Mukkoti) Ekadashi',
      shortDescTe: 'ధనుర్మాస శుక్ల ఏకాదశి — శ్రీమహావిష్ణు ఉత్తర ద్వార దర్శన పర్వదినం',
      shortDescEn: 'Dhanurmasa Shukla Ekadashi — sacred Vaikuntha Dwara Darshanam',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: null,
      targetTithi: 11,
      kalaVyapti: KalaVyapti.udaya,
      rejectPrevTithiVedha: true,
    );
    return _evaluateTithiRule(
      rule: rule,
      prev: prev,
      today: today,
      next: next,
      config: config,
    );
  }

  FestivalOccurrence? _evaluateBonalu({required DailyPanchangam today}) {
    // Telangana regional cycle: Sundays in Nija Ashadha Masam (4).
    if (today.teluguCalendar.teluguMonthIndex != 4 || today.teluguCalendar.isAdhikaMasam) {
      return null;
    }
    if (today.teluguCalendar.savanaWeekdayIso != DateTime.sunday) return null;
    final tithi = today.teluguCalendar.udayaTithiIndex;
    if (tithi >= 12 && tithi <= 19) {
      return FestivalOccurrence(
        festivalCode: 'SECUNDERABAD_BONALU',
        nameTe: 'సికింద్రాబాద్ ఉజ్జయిని మహాంకాళి బోనాలు',
        nameEn: 'Secunderabad Ujjaini Mahankali Bonalu',
        shortDescTe: 'ఆషాఢ మాసంలో తెలంగాణ రాష్ట్ర పండుగ బోనాలు (ఆలయ కమిటీ ప్రకటనకు లోబడి)',
        shortDescEn: 'Telangana state Ashadha festival honoring Goddess Mahankali (subject to temple announcement)',
        observanceDateIso: today.englishCalendar.isoDate,
        category: 'REGIONAL_TELUGU',
        regionalApplicability: 'TELANGANA',
        isMajor: true,
        isBorderline: true,
        nirnayaExplanation: 'Ashadha Sunday near Pournami (Telangana Bonalu cycle)',
      );
    }
    if (tithi >= 20 && tithi <= 27) {
      return FestivalOccurrence(
        festivalCode: 'HYDERABAD_BONALU',
        nameTe: 'హైదరాబాద్ లాల్ దర్వాజా బోనాలు',
        nameEn: 'Hyderabad Lal Darwaza Bonalu',
        shortDescTe: 'ఆషాఢ కృష్ణ పక్ష ఆదివారం జరుపుకునే హైదరాబాద్ బోనాల ఉత్సవం',
        shortDescEn: 'Old City Hyderabad Bonalu celebrations during Ashadha Krishna Paksha',
        observanceDateIso: today.englishCalendar.isoDate,
        category: 'REGIONAL_TELUGU',
        regionalApplicability: 'TELANGANA',
        isMajor: true,
        isBorderline: true,
        nirnayaExplanation: 'Ashadha Krishna Paksha Sunday following Secunderabad Bonalu',
      );
    }
    return null;
  }

  FestivalOccurrence? _evaluateBathukamma({
    required DailyPanchangam prev,
    required DailyPanchangam today,
    required DailyPanchangam next,
  }) {
    // Engili Poola Bathukamma on Bhadrapada Amavasya (Month 6, Tithi 30)
    if (today.teluguCalendar.teluguMonthIndex == 6 &&
        !today.teluguCalendar.isAdhikaMasam &&
        today.teluguCalendar.udayaTithiIndex == 30) {
      return FestivalOccurrence(
        festivalCode: 'ENGILI_POOLA_BATHUKAMMA',
        nameTe: 'ఎంగిలిపూల బతుకమ్మ · మహాలయ అమావాస్య',
        nameEn: 'Engili Poola Bathukamma · Mahalaya Amavasya',
        shortDescTe: 'తొమ్మిది దినముల తెలంగాణ పూల పండుగ బతుకమ్మ ప్రారంభ దినము',
        shortDescEn: 'Opening day of Telangana\'s 9-day Bathukamma floral festival on Mahalaya Amavasya',
        observanceDateIso: today.englishCalendar.isoDate,
        category: 'REGIONAL_TELUGU',
        regionalApplicability: 'TELANGANA',
        isMajor: true,
        isBorderline: false,
        nirnayaExplanation: 'Bhadrapada Amavasya (Mahalaya Amavasya)',
      );
    }
    // Saddula Bathukamma on Ashwayuja Shukla Ashtami (Month 7, Tithi 8)
    if (today.teluguCalendar.teluguMonthIndex == 7 &&
        !today.teluguCalendar.isAdhikaMasam &&
        today.teluguCalendar.udayaTithiIndex == 8 &&
        prev.teluguCalendar.udayaTithiIndex != 8) {
      return FestivalOccurrence(
        festivalCode: 'SADDULA_BATHUKAMMA',
        nameTe: 'సద్దుల బతుకమ్మ',
        nameEn: 'Saddula Bathukamma',
        shortDescTe: 'బతుకమ్మ తొమ్మిదవ మరియు ముగింపు మహా ఉత్సవం (దుర్గాష్టమి)',
        shortDescEn: 'Grand finale (9th day) of Telangana\'s Bathukamma festival on Durgashtami',
        observanceDateIso: today.englishCalendar.isoDate,
        category: 'REGIONAL_TELUGU',
        regionalApplicability: 'TELANGANA',
        isMajor: true,
        isBorderline: today.isBorderline,
        nirnayaExplanation: 'Ashwayuja Shukla Ashtami (Durgashtami)',
      );
    }
    return null;
  }

  static String _kalaLabelEn(KalaVyapti k) => switch (k) {
        KalaVyapti.arunodaya => 'Arunodaya (Pre-dawn)',
        KalaVyapti.udaya => 'Sunrise (Udaya)',
        KalaVyapti.purvahna => 'Purvahna (Forenoon)',
        KalaVyapti.madhyahna => 'Madhyahna (Midday)',
        KalaVyapti.aparahna => 'Aparahna (Afternoon)',
        KalaVyapti.sayahna => 'Sayahna (Evening)',
        KalaVyapti.pradosha => 'Pradosha Kalam',
        KalaVyapti.nishita => 'Nishita Kalam (Midnight)',
        KalaVyapti.chandrodaya => 'Chandrodaya (Moonrise)',
      };

  static String _kalaLabelTe(KalaVyapti k) => switch (k) {
        KalaVyapti.arunodaya => 'అరుణోదయ కాలం',
        KalaVyapti.udaya => 'సూర్యోదయ కాలం',
        KalaVyapti.purvahna => 'పూర్వాహ్ణ కాలం',
        KalaVyapti.madhyahna => 'మధ్యాహ్న కాలం',
        KalaVyapti.aparahna => 'అపరాహ్ణ కాలం',
        KalaVyapti.sayahna => 'సాయాహ్న కాలం',
        KalaVyapti.pradosha => 'ప్రదోష కాలం',
        KalaVyapti.nishita => 'నిశీథ కాలం',
        KalaVyapti.chandrodaya => 'చంద్రోదయ కాలం',
      };

  // ---- Codified Dharmasindhu / Telugu Amanta Festival Rules ----
  static const List<_TithiFestivalRule> _rules = [
    _TithiFestivalRule(
      code: 'UGADI',
      nameTe: 'ఉగాది (తెలుగు నూతన సంవత్సరం)',
      nameEn: 'Ugadi (Telugu New Year)',
      shortDescTe: 'చైత్ర శుక్ల పాడ్యమి — తెలుగు నూతన సంవత్సరాది, పంచాంగ శ్రవణం',
      shortDescEn: 'Telugu New Year beginning Nija Chaitra Masam and the new Samvatsaram',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 1,
      targetTithi: 1,
      kalaVyapti: KalaVyapti.udaya,
    ),
    _TithiFestivalRule(
      code: 'SRI_RAMA_NAVAMI',
      nameTe: 'శ్రీరామ నవమి',
      nameEn: 'Sri Rama Navami',
      shortDescTe: 'చైత్ర శుక్ల నవమి మధ్యాహ్న వ్యాప్తి — శ్రీ సీతారామ కళ్యాణ మహోత్సవం',
      shortDescEn: 'Birth anniversary of Lord Sri Rama observed during Chaitra Shukla Navami Madhyahna',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 1,
      targetTithi: 9,
      kalaVyapti: KalaVyapti.madhyahna,
    ),
    _TithiFestivalRule(
      code: 'HANUMAN_JAYANTI_CHAITRA',
      nameTe: 'హనుమాన్ జయంతి (చైత్ర పౌర్ణమి)',
      nameEn: 'Hanuman Jayanti (Chaitra Pournami)',
      shortDescTe: 'చైత్ర పౌర్ణమి — హనుమద్ దీక్ష ఆరంభం / ఉత్తర భారత హనుమాన్ జయంతి',
      shortDescEn: 'Pan-Indian Hanuman Jayanti and start of 41-day Telugu Hanuman Deeksha',
      category: 'JAYANTI',
      regional: 'PAN_INDIA',
      isMajor: false,
      targetMonth: 1,
      targetTithi: 15,
      kalaVyapti: KalaVyapti.udaya,
    ),
    _TithiFestivalRule(
      code: 'AKSHAYA_TRITIYA',
      nameTe: 'అక్షయ తృతీయ',
      nameEn: 'Akshaya Tritiya',
      shortDescTe: 'వైశాఖ శుక్ల తదియ — అక్షయ పుణ్యఫల దాయక శుభదినం',
      shortDescEn: 'Auspicious Vaisakha Shukla Tritiya observed during Purvahna',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 2,
      targetTithi: 3,
      kalaVyapti: KalaVyapti.purvahna,
    ),
    _TithiFestivalRule(
      code: 'NARASIMHA_JAYANTI',
      nameTe: 'నరసింహ జయంతి',
      nameEn: 'Narasimha Jayanti',
      shortDescTe: 'వైశాఖ శుక్ల చతుర్దశి సాయాహ్న కాలం — శ్రీ లక్ష్మీనరసింహ అవతార దినం',
      shortDescEn: 'Appearance day of Lord Narasimha observed during Sayahna',
      category: 'JAYANTI',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 2,
      targetTithi: 14,
      kalaVyapti: KalaVyapti.sayahna,
    ),
    _TithiFestivalRule(
      code: 'TELUGU_HANUMAN_JAYANTI',
      nameTe: 'తెలుగు హనుమాన్ జయంతి',
      nameEn: 'Telugu Hanuman Jayanti',
      shortDescTe: 'వైశాఖ బహుళ దశమి — ఆంధ్రప్రదేశ్, తెలంగాణలో జరుపుకునే హనుమాన్ జయంతి',
      shortDescEn: 'Traditional Telugu Hanuman Jayanti on Vaisakha Bahula Dashami',
      category: 'REGIONAL_TELUGU',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 2,
      targetTithi: 25,
      kalaVyapti: KalaVyapti.udaya,
    ),
    _TithiFestivalRule(
      code: 'TOLI_EKADASHI',
      nameTe: 'తొలి ఏకాదశి (శయన ఏకాదశి)',
      nameEn: 'Toli Ekadashi (Devshayani Ekadashi)',
      shortDescTe: 'ఆషాఢ శుక్ల ఏకాదశి — చాతుర్మాస్య వ్రత ఆరంభం',
      shortDescEn: 'First major Ekadashi of Dakshinayanam marking Chaturmasya',
      category: 'VRATAM',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 4,
      targetTithi: 11,
      kalaVyapti: KalaVyapti.udaya,
      rejectPrevTithiVedha: true,
    ),
    _TithiFestivalRule(
      code: 'GURU_PURNIMA',
      nameTe: 'గురు పౌర్ణమి (వ్యాస పౌర్ణమి)',
      nameEn: 'Guru Purnima (Vyasa Purnima)',
      shortDescTe: 'ఆషాఢ పౌర్ణమి — వేదవ్యాస మహర్షి మరియు గురుపూజ దినం',
      shortDescEn: 'Sacred Ashadha Pournami dedicated to Maharshi Vyasa and spiritual teachers',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 4,
      targetTithi: 15,
      kalaVyapti: KalaVyapti.udaya,
    ),
    _TithiFestivalRule(
      code: 'RAKSHA_BANDHAN',
      nameTe: 'రాఖీ పౌర్ణమి · శ్రావణ పౌర్ణమి',
      nameEn: 'Raksha Bandhan · Sravana Pournami',
      shortDescTe: 'శ్రావణ పౌర్ణమి — రక్షాబంధన్ మరియు ఉపాకర్మ (జంధ్యాల పౌర్ణమి)',
      shortDescEn: 'Sravana Pournami celebrating sibling bonds and Upakarma',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 5,
      targetTithi: 15,
      kalaVyapti: KalaVyapti.aparahna,
    ),
    _TithiFestivalRule(
      code: 'KRISHNA_JANMASHTAMI',
      nameTe: 'శ్రీ కృష్ణాష్టమి (జన్మాష్టమి)',
      nameEn: 'Sri Krishna Janmashtami',
      shortDescTe: 'శ్రావణ బహుళ అష్టమి నిశీథ వ్యాప్తి — శ్రీకృష్ణ జన్మదిన మహోత్సవం',
      shortDescEn: 'Birth anniversary of Lord Sri Krishna (Nishita for Smarta, Udaya for Vaishnava)',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 5,
      targetTithi: 23,
      kalaVyapti: KalaVyapti.nishita,
      vaishnavaOverrideUdaya: true,
    ),
    _TithiFestivalRule(
      code: 'VINAYAKA_CHAVITHI',
      nameTe: 'వినాయక చవితి (గణేశ్ చతుర్థి)',
      nameEn: 'Vinayaka Chavithi (Ganesh Chaturthi)',
      shortDescTe: 'భాద్రపద శుక్ల చవితి మధ్యాహ్న వ్యాప్తి — శ్రీ మహాగణపతి పూజ',
      shortDescEn: 'Bhadrapada Shukla Chavithi observed during Madhyahna',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 6,
      targetTithi: 4,
      kalaVyapti: KalaVyapti.madhyahna,
    ),
    _TithiFestivalRule(
      code: 'RISHI_PANCHAMI',
      nameTe: 'ఋషి పంచమి',
      nameEn: 'Rishi Panchami',
      shortDescTe: 'భాద్రపద శుక్ల పంచమి — సప్తర్షి పూజ వ్రతం',
      shortDescEn: 'Reverence to the Saptarishis on Bhadrapada Shukla Panchami',
      category: 'VRATAM',
      regional: 'ALL_TELUGU',
      isMajor: false,
      targetMonth: 6,
      targetTithi: 5,
      kalaVyapti: KalaVyapti.madhyahna,
    ),
    _TithiFestivalRule(
      code: 'DURGA_ASHTAMI',
      nameTe: 'దుర్గాష్టమి (మహాష్టమి)',
      nameEn: 'Durga Ashtami (Mahashtami)',
      shortDescTe: 'ఆశ్వయుజ శుక్ల అష్టమి — శరన్నవరాత్రి ఎనిమిదవ దినము దుర్గా పూజ',
      shortDescEn: 'Eighth day of Sharannavaratri honoring Goddess Durga (Saptami-vedha free)',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 7,
      targetTithi: 8,
      kalaVyapti: KalaVyapti.udaya,
      rejectPrevTithiVedha: true,
    ),
    _TithiFestivalRule(
      code: 'VIJAYADASHAMI',
      nameTe: 'విజయదశమి (దసరా)',
      nameEn: 'Vijayadashami (Dasara)',
      shortDescTe: 'ఆశ్వయుజ శుక్ల దశమి అపరాహ్ణ వ్యాప్తి — శమీ పూజ, ఆయుధ పూజ',
      shortDescEn: 'Triumph of Dharma observed during Ashwayuja Shukla Dashami Aparahna',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 7,
      targetTithi: 10,
      kalaVyapti: KalaVyapti.aparahna,
      tieBreakerNakshatraIndex: 22, // Shravanam Nakshatra yoga tie-breaker
    ),
    _TithiFestivalRule(
      code: 'ATLA_TADDI',
      nameTe: 'అట్ల తద్ది',
      nameEn: 'Atla Taddi',
      shortDescTe: 'ఆశ్వయుజ బహుళ తదియ చంద్రోదయ వ్యాప్తి — తెలుగు స్త్రీల సౌభాగ్య వ్రతం',
      shortDescEn: 'Traditional Telugu festival observed at Moonrise on Ashwayuja Bahula Tritiya',
      category: 'REGIONAL_TELUGU',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 7,
      targetTithi: 18,
      kalaVyapti: KalaVyapti.chandrodaya,
    ),
    _TithiFestivalRule(
      code: 'NARAKA_CHATURDASHI',
      nameTe: 'నరక చతుర్దశి',
      nameEn: 'Naraka Chaturdashi',
      shortDescTe: 'ఆశ్వయుజ బహుళ చతుర్దశి అరుణోదయ వ్యాప్తి — అభ్యంగన స్నానం',
      shortDescEn: 'Pre-dawn Abhyanga Snanam on Ashwayuja Bahula Chaturdashi Arunodaya',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 7,
      targetTithi: 29,
      kalaVyapti: KalaVyapti.arunodaya,
    ),
    _TithiFestivalRule(
      code: 'DEEPAVALI',
      nameTe: 'దీపావళి (లక్ష్మీ పూజ)',
      nameEn: 'Deepavali (Lakshmi Puja)',
      shortDescTe: 'ఆశ్వయుజ అమావాస్య ప్రదోష వ్యాప్తి — దీపాల పండుగ, శ్రీ మహాలక్ష్మీ పూజ',
      shortDescEn: 'Festival of Lights observed during Ashwayuja Amavasya Pradosha Kalam',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 7,
      targetTithi: 30,
      kalaVyapti: KalaVyapti.pradosha,
    ),
    _TithiFestivalRule(
      code: 'NAGULA_CHAVITHI',
      nameTe: 'నాగుల చవితి',
      nameEn: 'Nagula Chavithi',
      shortDescTe: 'కార్తీక శుక్ల చవితి — తెలుగు రాష్ట్రాలలో విశేష నాగదేవత ఆరాధన',
      shortDescEn: 'Primary Telugu Nagula Chavithi observed four days after Deepavali',
      category: 'REGIONAL_TELUGU',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 8,
      targetTithi: 4,
      kalaVyapti: KalaVyapti.udaya,
    ),
    _TithiFestivalRule(
      code: 'KARTHIKA_POURNAMI',
      nameTe: 'కార్తీక పౌర్ణమి',
      nameEn: 'Karthika Pournami',
      shortDescTe: 'కార్తీక పౌర్ణమి ప్రదోష వ్యాప్తి — జ్వాలా తోరణం, 365 వత్తుల దీపారాధన',
      shortDescEn: 'Sacred Karthika Pournami celebrated with lamps and Jwala Toranam during Pradosha',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 8,
      targetTithi: 15,
      kalaVyapti: KalaVyapti.pradosha,
    ),
    _TithiFestivalRule(
      code: 'SUBRAHMANYA_SHASHTI',
      nameTe: 'సుబ్రహ్మణ్య షష్ఠి',
      nameEn: 'Subrahmanya Shashti',
      shortDescTe: 'మార్గశిర శుక్ల షష్ఠి — శ్రీ సుబ్రహ్మణ్యేశ్వర స్వామి ఆరాధన',
      shortDescEn: 'Margasira Shukla Shashti dedicated to Lord Subrahmanya',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 9,
      targetTithi: 6,
      kalaVyapti: KalaVyapti.madhyahna,
    ),
    _TithiFestivalRule(
      code: 'RATHA_SAPTAMI',
      nameTe: 'రథ సప్తమి',
      nameEn: 'Ratha Saptami',
      shortDescTe: 'మాఘ శుక్ల సప్తమి అరుణోదయ వ్యాప్తి — సూర్య జయంతి, జిల్లేడు ఆకుల స్నానం',
      shortDescEn: 'Surya Jayanti observed at Arunodaya on Magha Shukla Saptami',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 11,
      targetTithi: 7,
      kalaVyapti: KalaVyapti.arunodaya,
    ),
    _TithiFestivalRule(
      code: 'BHISHMA_EKADASHI',
      nameTe: 'భీష్మ ఏకాదశి',
      nameEn: 'Bhishma Ekadashi',
      shortDescTe: 'మాఘ శుక్ల ఏకాదశి — విష్ణు సహస్రనామ పారాయణ విశేష దినం',
      shortDescEn: 'Magha Shukla Ekadashi commemorating Vishnu Sahasranama',
      category: 'VRATAM',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 11,
      targetTithi: 11,
      kalaVyapti: KalaVyapti.udaya,
      rejectPrevTithiVedha: true,
    ),
    _TithiFestivalRule(
      code: 'MAHA_SHIVARATRI',
      nameTe: 'మహా శివరాత్రి',
      nameEn: 'Maha Shivaratri',
      shortDescTe: 'మాఘ బహుళ చతుర్దశి నిశీథ వ్యాప్తి — జాగరణ, లింగోద్భవ కాల అభిషేకం',
      shortDescEn: 'Great Night of Lord Shiva observed on Magha Bahula Chaturdashi Nishita Kalam',
      category: 'MAJOR_FESTIVAL',
      regional: 'ALL_TELUGU',
      isMajor: true,
      targetMonth: 11,
      targetTithi: 29,
      kalaVyapti: KalaVyapti.nishita,
    ),
    _TithiFestivalRule(
      code: 'HOLI',
      nameTe: 'హోళీ (కామదహనం / రంగుల పండుగ)',
      nameEn: 'Holi (Kamadahana)',
      shortDescTe: 'ఫాల్గుణ పౌర్ణమి ప్రదోష వ్యాప్తి — వసంతోత్సవం, రంగుల పండుగ',
      shortDescEn: 'Spring Festival of Colors on Phalguna Pournami Pradosha',
      category: 'MAJOR_FESTIVAL',
      regional: 'PAN_INDIA',
      isMajor: true,
      targetMonth: 12,
      targetTithi: 15,
      kalaVyapti: KalaVyapti.pradosha,
    ),
    // Monthly Vratams (occur in BOTH Adhika and Nija months)
    _TithiFestivalRule(
      code: 'MASIK_SHUKLA_EKADASHI',
      nameTe: 'శుక్ల ఏకాదశి',
      nameEn: 'Shukla Ekadashi',
      shortDescTe: 'శుక్ల పక్ష ఏకాదశి ఉపవాస వ్రతం',
      shortDescEn: 'Waxing fortnight Ekadashi Vratam',
      category: 'MASIK_OBSERVANCE',
      regional: 'ALL_TELUGU',
      isMajor: false,
      targetMonth: null,
      targetTithi: 11,
      kalaVyapti: KalaVyapti.udaya,
      nijaOnly: false,
      rejectPrevTithiVedha: true,
    ),
    _TithiFestivalRule(
      code: 'MASIK_KRISHNA_EKADASHI',
      nameTe: 'బహుళ ఏకాదశి',
      nameEn: 'Krishna Ekadashi',
      shortDescTe: 'కృష్ణ పక్ష ఏకాదశి ఉపవాస వ్రతం',
      shortDescEn: 'Waning fortnight Ekadashi Vratam',
      category: 'MASIK_OBSERVANCE',
      regional: 'ALL_TELUGU',
      isMajor: false,
      targetMonth: null,
      targetTithi: 26,
      kalaVyapti: KalaVyapti.udaya,
      nijaOnly: false,
      rejectPrevTithiVedha: true,
    ),
    _TithiFestivalRule(
      code: 'MASIK_SHUKLA_PRADOSHAM',
      nameTe: 'ప్రదోష వ్రతం (శుక్ల)',
      nameEn: 'Pradosha Vratam (Shukla)',
      shortDescTe: 'త్రయోదశి ప్రదోష కాల శివపూజ',
      shortDescEn: 'Bi-monthly Trayodashi Pradosha Shiva worship',
      category: 'MASIK_OBSERVANCE',
      regional: 'ALL_TELUGU',
      isMajor: false,
      targetMonth: null,
      targetTithi: 13,
      kalaVyapti: KalaVyapti.pradosha,
      nijaOnly: false,
    ),
    _TithiFestivalRule(
      code: 'MASIK_KRISHNA_PRADOSHAM',
      nameTe: 'ప్రదోష వ్రతం (బహుళ)',
      nameEn: 'Pradosha Vratam (Krishna)',
      shortDescTe: 'కృష్ణ త్రయోదశి ప్రదోష కాల శివపూజ',
      shortDescEn: 'Bi-monthly Krishna Trayodashi Pradosha Shiva worship',
      category: 'MASIK_OBSERVANCE',
      regional: 'ALL_TELUGU',
      isMajor: false,
      targetMonth: null,
      targetTithi: 28,
      kalaVyapti: KalaVyapti.pradosha,
      nijaOnly: false,
    ),
    _TithiFestivalRule(
      code: 'SANKASHTI_CHATURTHI',
      nameTe: 'సంకష్టహర చతుర్థి',
      nameEn: 'Sankashti Chaturthi',
      shortDescTe: 'కృష్ణ చవితి చంద్రోదయ వ్యాప్తి — శ్రీ గణపతి వ్రతం',
      shortDescEn: 'Monthly Moonrise Chaturthi dedicated to Lord Ganesha',
      category: 'MASIK_OBSERVANCE',
      regional: 'ALL_TELUGU',
      isMajor: false,
      targetMonth: null,
      targetTithi: 19,
      kalaVyapti: KalaVyapti.chandrodaya,
      nijaOnly: false,
    ),
    _TithiFestivalRule(
      code: 'MASA_SHIVARATRI',
      nameTe: 'మాస శివరాత్రి',
      nameEn: 'Masa Shivaratri',
      shortDescTe: 'ప్రతి నెల బహుళ చతుర్దశి నిశీథ కాల శివారాధన',
      shortDescEn: 'Monthly Krishna Chaturdashi Nishita worship of Lord Shiva',
      category: 'MASIK_OBSERVANCE',
      regional: 'ALL_TELUGU',
      isMajor: false,
      targetMonth: null,
      targetTithi: 29,
      kalaVyapti: KalaVyapti.nishita,
      nijaOnly: false,
    ),
  ];
}
