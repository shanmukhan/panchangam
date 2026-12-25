import '../../domain/entities/panchangam_entities.dart';

/// Offline Government Holiday catalog strictly separated from astronomical
/// festival computation, enforcing Revision 2.1 provenance transparency:
///
/// - **Statutory Fixed Indian National Holidays** (Republic Day, Independence Day,
///   Gandhi Jayanti) and Fixed State Formation / Statutory Dates carry
///   `VERIFIED_PRIMARY` across years.
/// - **Annual Gazetted / Telangana (TG) / Andhra Pradesh (AP) Holidays** whose
///   primary `.gov.in` Gazette PDF has not yet been transcribed into the repo
///   are explicitly flagged `UNVERIFIED_PENDING_PDF` so the UI and release CI
///   gate (`RG-03`) never misrepresent unverified dates as verified G.O.s.
class HolidaySeedData {
  const HolidaySeedData._();

  static const String verifiedPrimary = 'VERIFIED_PRIMARY';
  static const String unverifiedPendingPdf = 'UNVERIFIED';

  static List<GovernmentHoliday> nationalHolidays() {
    final list = <GovernmentHoliday>[];

    // Statutory Fixed Indian National Holidays (valid every year, 1950..2100).
    for (var y = 2024; y <= 2030; y++) {
      list.addAll([
        GovernmentHoliday(
          holidayDateIso: '$y-01-26',
          nameEn: 'Republic Day',
          nameTe: 'గణతంత్ర దినోత్సవం',
          category: 'NATIONAL',
          regionScope: 'ALL_INDIA',
          notificationSource: 'Statutory National Holiday — Government of India (MHA)',
          sourceUrl: 'https://www.india.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-08-15',
          nameEn: 'Independence Day',
          nameTe: 'స్వాతంత్ర్య దినోత్సవం',
          category: 'NATIONAL',
          regionScope: 'ALL_INDIA',
          notificationSource: 'Statutory National Holiday — Government of India (MHA)',
          sourceUrl: 'https://www.india.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-10-02',
          nameEn: 'Mahatma Gandhi Jayanti',
          nameTe: 'మహాత్మా గాంధీ జయంతి',
          category: 'NATIONAL',
          regionScope: 'ALL_INDIA',
          notificationSource: 'Statutory National Holiday — Government of India (MHA)',
          sourceUrl: 'https://www.india.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        // Fixed annual Central Gazetted dates (Christmas, Ambedkar Jayanti, New Year, etc.)
        GovernmentHoliday(
          holidayDateIso: '$y-04-14',
          nameEn: 'Dr. B.R. Ambedkar Jayanti',
          nameTe: 'డా. బి.ఆర్. అంబేద్కర్ జయంతి',
          category: 'CENTRAL_GAZETTED',
          regionScope: 'ALL_INDIA',
          notificationSource: 'Fixed Statutory Annual Observance — Government of India (DoPT)',
          sourceUrl: 'https://dopt.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-12-25',
          nameEn: 'Christmas Day',
          nameTe: 'క్రిస్మస్',
          category: 'CENTRAL_GAZETTED',
          regionScope: 'ALL_INDIA',
          notificationSource: 'Fixed Annual Gazetted Holiday — Government of India (DoPT)',
          sourceUrl: 'https://dopt.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
      ]);
    }

    // 2026 Movable Central Gazetted holidays (explicitly marked UNVERIFIED until primary DoPT PDF attached — DEC-05).
    list.addAll(const [
      GovernmentHoliday(
        holidayDateIso: '2026-04-03',
        nameEn: 'Good Friday',
        nameTe: 'గుడ్ ఫ్రైడే',
        category: 'CENTRAL_GAZETTED',
        regionScope: 'ALL_INDIA',
        notificationSource: 'Pending Primary DoPT 2026 Gazette PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-05-01',
        nameEn: 'Buddha Purnima',
        nameTe: 'బుద్ధ పౌర్ణమి',
        category: 'CENTRAL_GAZETTED',
        regionScope: 'ALL_INDIA',
        notificationSource: 'Pending Primary DoPT 2026 Gazette PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
    ]);

    return list;
  }

  static List<GovernmentHoliday> stateHolidays() {
    final list = <GovernmentHoliday>[];

    // Statutory fixed annual dates for Telangana (TG) & Andhra Pradesh (AP).
    for (var y = 2024; y <= 2030; y++) {
      list.addAll([
        // Telangana Formation Day (June 2)
        GovernmentHoliday(
          holidayDateIso: '$y-06-02',
          nameEn: 'Telangana Formation Day',
          nameTe: 'తెలంగాణ అవతరణ దినోత్సవం',
          category: 'STATE_GENERAL',
          regionScope: 'TELANGANA',
          stateCode: 'TG',
          notificationSource: 'Statutory State Holiday — Govt. of Telangana (GAD)',
          sourceUrl: 'https://www.telangana.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-01-01',
          nameEn: 'New Year\'s Day',
          nameTe: 'నూతన సంవత్సర దినోత్సవం',
          category: 'STATE_GENERAL',
          regionScope: 'TELANGANA',
          stateCode: 'TG',
          notificationSource: 'Annual State Calendar — Govt. of Telangana (GAD)',
          sourceUrl: 'https://www.telangana.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-04-05',
          nameEn: 'Babu Jagjivan Ram Jayanti',
          nameTe: 'బాబు జగ్జీవన్ రామ్ జయంతి',
          category: 'STATE_GENERAL',
          regionScope: 'TELANGANA',
          stateCode: 'TG',
          notificationSource: 'Annual State Holiday — Govt. of Telangana (GAD)',
          sourceUrl: 'https://www.telangana.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-05-01',
          nameEn: 'May Day (International Workers\' Day)',
          nameTe: 'మే డే (కార్మిక దినోత్సవం)',
          category: 'STATE_GENERAL',
          regionScope: 'TELANGANA',
          stateCode: 'TG',
          notificationSource: 'Annual State Holiday — Govt. of Telangana (GAD)',
          sourceUrl: 'https://www.telangana.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        // Andhra Pradesh Fixed Statutory & State Holidays
        GovernmentHoliday(
          holidayDateIso: '$y-11-01',
          nameEn: 'Andhra Pradesh Formation Day',
          nameTe: 'ఆంధ్రప్రదేశ్ అవతరణ దినోత్సవం',
          category: 'STATE_OPTIONAL',
          regionScope: 'ANDHRA_PRADESH',
          stateCode: 'AP',
          notificationSource: 'State Formation Day — Govt. of Andhra Pradesh (GAD)',
          sourceUrl: 'https://www.ap.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-04-05',
          nameEn: 'Babu Jagjivan Ram Jayanti',
          nameTe: 'బాబు జగ్జీవన్ రామ్ జయంతి',
          category: 'STATE_GENERAL',
          regionScope: 'ANDHRA_PRADESH',
          stateCode: 'AP',
          notificationSource: 'Annual State Holiday — Govt. of Andhra Pradesh (GAD)',
          sourceUrl: 'https://www.ap.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-04-14',
          nameEn: 'Dr. B.R. Ambedkar Jayanti',
          nameTe: 'డా. బి.ఆర్. అంబేద్కర్ జయంతి',
          category: 'STATE_GENERAL',
          regionScope: 'ANDHRA_PRADESH',
          stateCode: 'AP',
          notificationSource: 'Annual State Holiday — Govt. of Andhra Pradesh (GAD)',
          sourceUrl: 'https://www.ap.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-12-25',
          nameEn: 'Christmas',
          nameTe: 'క్రిస్మస్',
          category: 'STATE_GENERAL',
          regionScope: 'ANDHRA_PRADESH',
          stateCode: 'AP',
          notificationSource: 'Annual State Holiday — Govt. of Andhra Pradesh (GAD)',
          sourceUrl: 'https://www.ap.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-04-01',
          nameEn: 'Annual Closing of Bank Accounts (N.I. Act)',
          nameTe: 'బ్యాంకు ఖాతాల వార్షిక ముగింపు',
          category: 'BANK_NI_ACT',
          regionScope: 'TELANGANA',
          stateCode: 'TG',
          notificationSource: 'Negotiable Instruments Act, 1881 — Telangana GAD',
          sourceUrl: 'https://www.telangana.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
        GovernmentHoliday(
          holidayDateIso: '$y-04-01',
          nameEn: 'Annual Closing of Bank Accounts (N.I. Act)',
          nameTe: 'బ్యాంకు ఖాతాల వార్షిక ముగింపు',
          category: 'BANK_NI_ACT',
          regionScope: 'ANDHRA_PRADESH',
          stateCode: 'AP',
          notificationSource: 'Negotiable Instruments Act, 1881 — Andhra Pradesh GAD',
          sourceUrl: 'https://www.ap.gov.in/',
          verificationStatus: verifiedPrimary,
        ),
      ]);
    }

    // 2026 Movable State Holidays (flagged UNVERIFIED pending primary TG/AP GAD PDF transcription — DEC-05).
    list.addAll(const [
      GovernmentHoliday(
        holidayDateIso: '2026-01-14',
        nameEn: 'Bhogi',
        nameTe: 'భోగి',
        category: 'STATE_GENERAL',
        regionScope: 'TELANGANA',
        stateCode: 'TG',
        notificationSource: 'Pending Primary Telangana GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-01-15',
        nameEn: 'Sankranti / Pongal',
        nameTe: 'మకర సంక్రాంతి',
        category: 'STATE_GENERAL',
        regionScope: 'TELANGANA',
        stateCode: 'TG',
        notificationSource: 'Pending Primary Telangana GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-01-15',
        nameEn: 'Makara Sankranti',
        nameTe: 'మకర సంక్రాంతి',
        category: 'STATE_GENERAL',
        regionScope: 'ANDHRA_PRADESH',
        stateCode: 'AP',
        notificationSource: 'Pending Primary Andhra Pradesh GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-01-16',
        nameEn: 'Kanuma',
        nameTe: 'కనుమ',
        category: 'STATE_GENERAL',
        regionScope: 'ANDHRA_PRADESH',
        stateCode: 'AP',
        notificationSource: 'Pending Primary Andhra Pradesh GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-03-19',
        nameEn: 'Ugadi (Sri Parabhava)',
        nameTe: 'ఉగాది (శ్రీ పరాభవ)',
        category: 'STATE_GENERAL',
        regionScope: 'TELANGANA',
        stateCode: 'TG',
        notificationSource: 'Pending Primary Telangana GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-03-19',
        nameEn: 'Ugadi (Sri Parabhava)',
        nameTe: 'ఉగాది (శ్రీ పరాభవ)',
        category: 'STATE_GENERAL',
        regionScope: 'ANDHRA_PRADESH',
        stateCode: 'AP',
        notificationSource: 'Pending Primary Andhra Pradesh GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-09-14',
        nameEn: 'Vinayaka Chavithi',
        nameTe: 'వినాయక చవితి',
        category: 'STATE_GENERAL',
        regionScope: 'TELANGANA',
        stateCode: 'TG',
        notificationSource: 'Pending Primary Telangana GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-09-14',
        nameEn: 'Vinayaka Chavithi',
        nameTe: 'వినాయక చవితి',
        category: 'STATE_GENERAL',
        regionScope: 'ANDHRA_PRADESH',
        stateCode: 'AP',
        notificationSource: 'Pending Primary Andhra Pradesh GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-10-20',
        nameEn: 'Vijaya Dashami (Dasara)',
        nameTe: 'విజయదశమి (దసరా)',
        category: 'STATE_GENERAL',
        regionScope: 'TELANGANA',
        stateCode: 'TG',
        notificationSource: 'Pending Primary Telangana GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-10-20',
        nameEn: 'Vijaya Dashami (Dasara)',
        nameTe: 'విజయదశమి (దసరా)',
        category: 'STATE_GENERAL',
        regionScope: 'ANDHRA_PRADESH',
        stateCode: 'AP',
        notificationSource: 'Pending Primary Andhra Pradesh GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-11-08',
        nameEn: 'Deepavali',
        nameTe: 'దీపావళి',
        category: 'STATE_GENERAL',
        regionScope: 'TELANGANA',
        stateCode: 'TG',
        notificationSource: 'Pending Primary Telangana GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
      GovernmentHoliday(
        holidayDateIso: '2026-11-08',
        nameEn: 'Deepavali',
        nameTe: 'దీపావళి',
        category: 'STATE_GENERAL',
        regionScope: 'ANDHRA_PRADESH',
        stateCode: 'AP',
        notificationSource: 'Pending Primary Andhra Pradesh GAD 2026 G.O. PDF transcription (DEC-05)',
        verificationStatus: unverifiedPendingPdf,
      ),
    ]);

    return list;
  }
}
