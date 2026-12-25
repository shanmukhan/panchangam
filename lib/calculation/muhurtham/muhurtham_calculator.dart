import '../../domain/entities/panchangam_entities.dart';
import '../data/telugu_master_data.dart';

/// Computes daily auspicious and cautionary Telugu Panchangam Muhurtham windows
/// from exact local Sunrise/Sunset and active Nakshatra spans.
///
/// Every generated window carries its explicit classical source citation so
/// conventions remain transparent and inspectable.
class MuhurthamCalculator {
  const MuhurthamCalculator._();

  static const _srcRahu = 'Classical South Indian Octant Division (1/8 Dinamana)';
  static const _srcAbhijit = 'Muhurta Chintamani (8th of 15 daytime Muhurtas)';
  static const _srcBrahma = 'Ashtanga Hridayam / Classical Panchangam (14th of 15 nighttime Muhurtas)';
  static const _srcDurmuhurtham = 'Muhurta Chintamani / Telugu Panchangam (1/15 Muhurta slots)';
  static const _srcPradosha = 'Dharmasindhu (3 nighttime Muhurtas = 3/15 Ratrimana post-sunset)';
  static const _srcNishita = 'Dharmasindhu (8th of 15 nighttime Muhurtas centered on apparent midnight)';
  static const _srcVarjyamAmrita = 'Kala Vidhana / Telugu Panchangam 60-Ghati Nakshatra Table';

  // Classical Telugu Durmuhurtham 1-indexed 1/15th Muhurta slots by ISO weekday (1=Mon..7=Sun).
  // Positive = Daytime Muhurta (1..15); Negative = Nighttime Muhurta (e.g., -7 = 7th night Muhurta).
  static const Map<int, List<int>> _durmuhurthamSlots = {
    1: [9, 12], // Monday
    2: [4, -7], // Tuesday: 4th daytime + 7th nighttime
    3: [8], // Wednesday
    4: [6, 12], // Thursday
    5: [4, 9], // Friday
    6: [1, 2], // Saturday
    7: [14], // Sunday
  };

  // Classical 27-Nakshatra Varjyam (Tyajyam) primary, optional secondary (Moola),
  // and Amrita Kalam start offsets out of 60 Ghatis (duration = 4 Ghatis each).
  // Index 0 = Ashwini .. 26 = Revati.
  static const List<({double varjyam, double? varjyam2, double amrita})>
      _nakshatraGhatiOffsets = [
    (varjyam: 50, varjyam2: null, amrita: 42), // 1 Ashwini
    (varjyam: 24, varjyam2: null, amrita: 48), // 2 Bharani
    (varjyam: 30, varjyam2: null, amrita: 54), // 3 Krittika
    (varjyam: 40, varjyam2: null, amrita: 52), // 4 Rohini
    (varjyam: 14, varjyam2: null, amrita: 38), // 5 Mrigashira
    (varjyam: 21, varjyam2: null, amrita: 35), // 6 Ardra
    (varjyam: 30, varjyam2: null, amrita: 54), // 7 Punarvasu
    (varjyam: 20, varjyam2: null, amrita: 44), // 8 Pushyami
    (varjyam: 32, varjyam2: null, amrita: 56), // 9 Ashlesha
    (varjyam: 30, varjyam2: null, amrita: 54), // 10 Magha
    (varjyam: 20, varjyam2: null, amrita: 44), // 11 Pubba
    (varjyam: 18, varjyam2: null, amrita: 42), // 12 Uttara
    (varjyam: 21, varjyam2: null, amrita: 45), // 13 Hasta
    (varjyam: 20, varjyam2: null, amrita: 44), // 14 Chitta
    (varjyam: 14, varjyam2: null, amrita: 38), // 15 Swati
    (varjyam: 14, varjyam2: null, amrita: 38), // 16 Vishakha
    (varjyam: 10, varjyam2: null, amrita: 34), // 17 Anuradha
    (varjyam: 14, varjyam2: null, amrita: 38), // 18 Jyeshtha
    (varjyam: 20, varjyam2: 56, amrita: 44), // 19 Moola (dual Varjyam: 20 & 56 Ghatis)
    (varjyam: 24, varjyam2: null, amrita: 48), // 20 Purvashadha
    (varjyam: 20, varjyam2: null, amrita: 44), // 21 Uttarashadha
    (varjyam: 10, varjyam2: null, amrita: 34), // 22 Shravanam
    (varjyam: 10, varjyam2: null, amrita: 34), // 23 Dhanishta
    (varjyam: 18, varjyam2: null, amrita: 42), // 24 Shatabhisham
    (varjyam: 16, varjyam2: null, amrita: 40), // 25 Purvabhadra
    (varjyam: 24, varjyam2: null, amrita: 48), // 26 Uttarabhadra
    (varjyam: 30, varjyam2: null, amrita: 54), // 27 Revati
  ];

  /// Computes all daily auspicious and cautionary Muhurthams for [day].
  ///
  /// Pass [previousDaySunsetUtc] (`SS(D-1)`) so proportional Brahma Muhurtham
  /// uses exact previous night length `Ratrimana_{D-1}`.
  static List<MuhurthamWindow> computeForDay({
    required DailyPanchangam day,
    DateTime? previousDaySunsetUtc,
  }) {
    final sr = day.astronomy.sunrise.utcDateTime;
    final ss = day.astronomy.sunset.utcDateTime;
    final dinamana = day.astronomy.dinamana;
    final ratrimana = day.astronomy.ratrimana;

    if (sr == null || ss == null || dinamana == null) {
      return const []; // Polar day/night: sunrise-anchored Muhurthams undefined.
    }

    final windows = <MuhurthamWindow>[];
    final weekday = day.teluguCalendar.savanaWeekdayIso;
    final vaaram = TeluguMasterData.vaarams[weekday - 1];

    DateTime fracSpan(DateTime base, Duration span, double f) =>
        base.add(Duration(milliseconds: (span.inMilliseconds * f).round()));

    // 1. Brahma Muhurtham (14th nighttime Muhurta of previous night)
    final prevNight = (previousDaySunsetUtc != null && sr.isAfter(previousDaySunsetUtc))
        ? sr.difference(previousDaySunsetUtc)
        : const Duration(hours: 12);
    windows.add(
      MuhurthamWindow(
        id: 'brahma_muhurtham',
        nameTe: 'బ్రహ్మ ముహూర్తం',
        nameEn: 'Brahma Muhurtham',
        startUtc: sr.subtract(Duration(milliseconds: (prevNight.inMilliseconds * 2 / 15).round())),
        endUtc: sr.subtract(Duration(milliseconds: (prevNight.inMilliseconds / 15).round())),
        isAuspicious: true,
        sourceCitation: _srcBrahma,
        noteTe: 'ధ్యానం, జపం, అధ్యయనానికి శ్రేష్ఠం',
        noteEn: 'Ideal for meditation, prayer & study',
      ),
    );

    // 2. Abhijit Muhurtham (8th daytime Muhurta)
    final abhijitStart = fracSpan(sr, dinamana, 7.0 / 15.0);
    final abhijitEnd = fracSpan(sr, dinamana, 8.0 / 15.0);
    final isWednesday = weekday == DateTime.wednesday;
    windows.add(
      MuhurthamWindow(
        id: 'abhijit_muhurtham',
        nameTe: 'అభిజిత్ ముహూర్తం',
        nameEn: 'Abhijit Muhurtham',
        startUtc: abhijitStart,
        endUtc: abhijitEnd,
        isAuspicious: !isWednesday,
        sourceCitation: _srcAbhijit,
        noteTe: isWednesday
            ? 'బుధవారం అభిజిత్ ముహూర్తం వర్జ్యంగా పరిగణిస్తారు'
            : 'శుభకార్యాలకు విశేష శుభ సమయం',
        noteEn: isWednesday
            ? 'Traditionally avoided on Wednesdays (overlaps Durmuhurtham)'
            : 'Highly auspicious solar midday window',
      ),
    );

    // 3. Rahu Kalam (1/8 Dinamana)
    windows.add(
      MuhurthamWindow(
        id: 'rahu_kalam',
        nameTe: 'రాహు కాలం',
        nameEn: 'Rahu Kalam',
        startUtc: fracSpan(sr, dinamana, (vaaram.rahuOctant - 1) / 8.0),
        endUtc: fracSpan(sr, dinamana, vaaram.rahuOctant / 8.0),
        isAuspicious: false,
        sourceCitation: _srcRahu,
      ),
    );

    // 4. Yamagandam (1/8 Dinamana)
    windows.add(
      MuhurthamWindow(
        id: 'yamagandam',
        nameTe: 'యమగండం',
        nameEn: 'Yamagandam',
        startUtc: fracSpan(sr, dinamana, (vaaram.yamaOctant - 1) / 8.0),
        endUtc: fracSpan(sr, dinamana, vaaram.yamaOctant / 8.0),
        isAuspicious: false,
        sourceCitation: _srcRahu,
      ),
    );

    // 5. Gulika Kalam (1/8 Dinamana)
    windows.add(
      MuhurthamWindow(
        id: 'gulika_kalam',
        nameTe: 'గుళిక కాలం',
        nameEn: 'Gulika Kalam',
        startUtc: fracSpan(sr, dinamana, (vaaram.gulikaOctant - 1) / 8.0),
        endUtc: fracSpan(sr, dinamana, vaaram.gulikaOctant / 8.0),
        isAuspicious: false,
        sourceCitation: _srcRahu,
      ),
    );

    // 6. Durmuhurtham (1/15th day/night slots)
    final slots = _durmuhurthamSlots[weekday] ?? const [];
    for (var i = 0; i < slots.length; i++) {
      final slot = slots[i];
      if (slot > 0) {
        windows.add(
          MuhurthamWindow(
            id: 'durmuhurtham_${i + 1}',
            nameTe: slots.length > 1 ? 'దుర్ముహూర్తం ${i + 1}' : 'దుర్ముహూర్తం',
            nameEn: slots.length > 1 ? 'Durmuhurtham ${i + 1}' : 'Durmuhurtham',
            startUtc: fracSpan(sr, dinamana, (slot - 1) / 15.0),
            endUtc: fracSpan(sr, dinamana, slot / 15.0),
            isAuspicious: false,
            sourceCitation: _srcDurmuhurtham,
          ),
        );
      } else if (ratrimana != null) {
        final nightSlot = -slot;
        windows.add(
          MuhurthamWindow(
            id: 'durmuhurtham_night',
            nameTe: 'దుర్ముహూర్తం (రాత్రి)',
            nameEn: 'Durmuhurtham (Night)',
            startUtc: fracSpan(ss, ratrimana, (nightSlot - 1) / 15.0),
            endUtc: fracSpan(ss, ratrimana, nightSlot / 15.0),
            isAuspicious: false,
            sourceCitation: _srcDurmuhurtham,
          ),
        );
      }
    }

    // 7. Pradosha Kalam & 8. Nishita Kalam (require Ratrimana)
    if (ratrimana != null) {
      final pradoshaStart = ss;
      final pradoshaEnd = fracSpan(ss, ratrimana, 3.0 / 15.0);
      final isTrayodashiPradosha = day.tithis.any(
        (t) =>
            (t.index == 13 || t.index == 28) &&
            t.startUtc.isBefore(pradoshaEnd) &&
            t.endUtc.isAfter(pradoshaStart),
      );
      windows.add(
        MuhurthamWindow(
          id: 'pradosha_kalam',
          nameTe: isTrayodashiPradosha ? 'ప్రదోష వ్రత కాలం' : 'ప్రదోష కాలం',
          nameEn: isTrayodashiPradosha ? 'Pradosha Vratam Kalam' : 'Pradosha Kalam',
          startUtc: pradoshaStart,
          endUtc: pradoshaEnd,
          isAuspicious: true,
          sourceCitation: _srcPradosha,
          noteTe: isTrayodashiPradosha ? 'త్రయోదశి ప్రదోష శివారాధన కాలం' : 'సాయంకాల శివారాధన సమయం',
          noteEn: isTrayodashiPradosha ? 'Trayodashi Pradosha Vratam Shiva Puja window' : 'Evening Shiva worship window',
        ),
      );

      windows.add(
        MuhurthamWindow(
          id: 'nishita_kalam',
          nameTe: 'నిశీథ కాలం',
          nameEn: 'Nishita Kalam',
          startUtc: fracSpan(ss, ratrimana, 7.0 / 15.0),
          endUtc: fracSpan(ss, ratrimana, 8.0 / 15.0),
          isAuspicious: true,
          sourceCitation: _srcNishita,
        ),
      );
    }

    // 9 & 10. Nakshatra-proportional Varjyam (Tyajyam) & Amrita Kalam
    // Filter to windows overlapping today's Savana day [SR(D), SR(D+1)).
    final savanaEnd = ratrimana != null ? ss.add(ratrimana) : sr.add(const Duration(hours: 24));

    void addIfIntersects({
      required String id,
      required String nameTe,
      required String nameEn,
      required DateTime start,
      required DateTime end,
      required bool auspicious,
      String? noteTe,
      String? noteEn,
    }) {
      if (end.isAfter(sr) && start.isBefore(savanaEnd)) {
        windows.add(
          MuhurthamWindow(
            id: id,
            nameTe: nameTe,
            nameEn: nameEn,
            startUtc: start,
            endUtc: end,
            isAuspicious: auspicious,
            sourceCitation: _srcVarjyamAmrita,
            noteTe: noteTe,
            noteEn: noteEn,
          ),
        );
      }
    }

    for (final nak in day.nakshatras) {
      final offsets = _nakshatraGhatiOffsets[nak.index - 1];
      final durMs = nak.totalDuration.inMilliseconds;
      if (durMs <= 0) continue;

      final vStart = nak.startUtc.add(Duration(milliseconds: (durMs * offsets.varjyam / 60.0).round()));
      final vEnd = vStart.add(Duration(milliseconds: (durMs * 4.0 / 60.0).round()));
      addIfIntersects(
        id: 'varjyam_${nak.index}',
        nameTe: 'వర్జ్యం',
        nameEn: 'Varjyam (Tyajyam)',
        start: vStart,
        end: vEnd,
        auspicious: false,
        noteTe: '${nak.nameTe} నక్షత్రం',
        noteEn: '${nak.nameEn} Nakshatram',
      );

      if (offsets.varjyam2 != null) {
        final v2Start = nak.startUtc.add(Duration(milliseconds: (durMs * offsets.varjyam2! / 60.0).round()));
        final v2End = v2Start.add(Duration(milliseconds: (durMs * 4.0 / 60.0).round()));
        addIfIntersects(
          id: 'varjyam2_${nak.index}',
          nameTe: 'వర్జ్యం (ద్వితీయ)',
          nameEn: 'Varjyam (Secondary)',
          start: v2Start,
          end: v2End,
          auspicious: false,
          noteTe: '${nak.nameTe} నక్షత్రం (అంత్య వర్జ్యం)',
          noteEn: '${nak.nameEn} Nakshatram (End)',
        );
      }

      final aStart = nak.startUtc.add(Duration(milliseconds: (durMs * offsets.amrita / 60.0).round()));
      final aEnd = aStart.add(Duration(milliseconds: (durMs * 4.0 / 60.0).round()));
      addIfIntersects(
        id: 'amrita_${nak.index}',
        nameTe: 'అమృత కాలం',
        nameEn: 'Amrita Kalam',
        start: aStart,
        end: aEnd,
        auspicious: true,
        noteTe: '${nak.nameTe} నక్షత్రం',
        noteEn: '${nak.nameEn} Nakshatram',
      );
    }

    windows.sort((a, b) => a.startUtc.compareTo(b.startUtc));
    return windows;
  }
}
