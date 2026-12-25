import '../../calculation/astronomy/ayanamsa_spec.dart';
import '../../calculation/astronomy/horizon_solver.dart';

/// Display language mode supporting Telugu, English, and Bilingual (Both).
enum LanguageDisplayMode {
  bilingual('BOTH', 'తెలుగు + English'),
  telugu('TE', 'తెలుగు'),
  english('EN', 'English');

  const LanguageDisplayMode(this.code, this.label);
  final String code;
  final String label;

  static LanguageDisplayMode byCode(String code) =>
      values.firstWhere((e) => e.code == code, orElse: () => bilingual);
}

/// Which lunation/Tithi labels a civil calendar day when transitions occur intra-day
/// (e.g., Ugadi 2026 Kshaya Shukla Pratipada touching neither sunrise).
enum DayLabelPolicy {
  /// Tithi & lunation active at local Sunrise (standard Drik Panchang header).
  udaya('UDAYA', 'Sunrise (Udaya Tithi)', 'సూర్యోదయ తిథి'),

  /// Tithi & lunation active at local solar midday (Madhyahna).
  madhyahna('MADHYAHNA', 'Midday (Madhyahna)', 'మధ్యాహ్న తిథి'),

  /// Tithi covering the majority of daytime (Sunrise -> Sunset).
  majorityOfDaytime('MAJORITY_DAYTIME', 'Majority of Daytime', 'పగటి అధిక వ్యాప్తి');

  const DayLabelPolicy(this.id, this.labelEn, this.labelTe);
  final String id;
  final String labelEn;
  final String labelTe;

  static DayLabelPolicy byId(String id) =>
      values.firstWhere((e) => e.id == id, orElse: () => udaya);
}

/// Lunar month naming convention (Telugu uses Amanta).
enum MonthNaming {
  amanta('AMANTA', 'Telugu Amanta', 'అమాంతం'),
  purnimanta('PURNIMANTA', 'Purnimanta (Display)', 'పూర్ణిమాంతం');

  const MonthNaming(this.id, this.labelEn, this.labelTe);
  final String id;
  final String labelEn;
  final String labelTe;

  static MonthNaming byId(String id) =>
      values.firstWhere((e) => e.id == id, orElse: () => amanta);
}

/// Samvatsara 60-year cycle reckoning.
enum SamvatsaraScheme {
  arithmeticShaka('ARITHMETIC_SHAKA', 'South Indian Arithmetic (Shaka)', 'శాలివాహన శక చక్రం'),
  jovian('JOVIAN', 'Jovian (Brihaspati — Future)', 'బార్హస్పత్య చక్రం');

  const SamvatsaraScheme(this.id, this.labelEn, this.labelTe);
  final String id;
  final String labelEn;
  final String labelTe;

  static SamvatsaraScheme byId(String id) =>
      values.firstWhere((e) => e.id == id, orElse: () => arithmeticShaka);
}

/// Ayana calculation scheme.
enum AyanaScheme {
  nirayanaSankramana('NIRAYANA_SANKRAMANA', 'Nirayana (Makara / Karkataka)', 'నిరయన (సంక్రమణ)'),
  sayanaSolstice('SAYANA_SOLSTICE', 'Sayana (Tropical Solstice)', 'సాయన (అయనాంతం)');

  const AyanaScheme(this.id, this.labelEn, this.labelTe);
  final String id;
  final String labelEn;
  final String labelTe;

  static AyanaScheme byId(String id) =>
      values.firstWhere((e) => e.id == id, orElse: () => nirayanaSankramana);
}

/// Ruthuvu (Season) calculation scheme.
enum RuthuvuScheme {
  lunarTelugu('LUNAR_TELUGU', 'Telugu Lunar (2 Masalu)', 'చాంద్రమాన ఋతువు'),
  solarNirayana('SOLAR_NIRAYANA', 'Solar Nirayana (Rashi)', 'సౌర నిరయన ఋతువు'),
  solarSayana('SOLAR_SAYANA', 'Solar Sayana (Tropical)', 'సౌర సాయన ఋతువు');

  const RuthuvuScheme(this.id, this.labelEn, this.labelTe);
  final String id;
  final String labelEn;
  final String labelTe;

  static RuthuvuScheme byId(String id) =>
      values.firstWhere((e) => e.id == id, orElse: () => lunarTelugu);
}

/// Festival observance Sampradaya (governs Ekadashi Dashami-vedha, Janmashtami, etc.).
enum FestivalTradition {
  smarta('SMARTA', 'Smarta (Telugu General)', 'స్మార్త సంప్రదాయం'),
  vaishnava('VAISHNAVA', 'Vaishnava (Sri Jayanti / Arunodaya)', 'వైష్ణవ సంప్రదాయం');

  const FestivalTradition(this.id, this.labelEn, this.labelTe);
  final String id;
  final String labelEn;
  final String labelTe;

  static FestivalTradition byId(String id) =>
      values.firstWhere((e) => e.id == id, orElse: () => smarta);
}

/// State regional holiday scope.
enum StateHolidayScope {
  both('BOTH', 'Telangana & Andhra Pradesh', 'తెలంగాణ & ఆంధ్రప్రదేశ్'),
  telangana('TG', 'Telangana Only', 'తెలంగాణ'),
  andhraPradesh('AP', 'Andhra Pradesh Only', 'ఆంధ్రప్రదేశ్');

  const StateHolidayScope(this.code, this.labelEn, this.labelTe);
  final String code;
  final String labelEn;
  final String labelTe;

  static StateHolidayScope byCode(String code) =>
      values.firstWhere((e) => e.code == code, orElse: () => both);
}

/// Makara Sankranti day assignment convention pack.
enum SankrantiRulePack {
  /// Traditional Telugu almanac / Punya Kala next-day rule when Sankramana falls after Aparahna/Sunset.
  teluguPunyaKala(
    'TELUGU_PUNYA_KALA@1',
    'Telugu Punya Kala (After Aparahna → Next Day)',
    'తెలుగు పుణ్యకాల నియమం (అపరాహ్ణం తర్వాత → మరుసటి దినము)',
  ),

  /// Strictly daytime before Sunset -> same day; after Sunset -> next day.
  sunsetCutoff(
    'SUNSET_CUTOFF@1',
    'Strict Sunset Cut-off (Before Sunset → Same Day)',
    'సూర్యాస్తమయ నియమం (అస్తమయం లోపు → అదే దినము)',
  );

  const SankrantiRulePack(this.id, this.labelEn, this.labelTe);
  final String id;
  final String labelEn;
  final String labelTe;

  static SankrantiRulePack byId(String id) =>
      values.firstWhere((e) => e.id == id, orElse: () => teluguPunyaKala);
}

/// Versioned calculation configuration governing every Panchangam & Festival output.
class CalculationConfig {
  const CalculationConfig({
    this.ayanamsaSpec = AyanamsaSpec.lahiriTrue,
    this.sunriseConvention = SunriseConvention.upperLimbStd,
    this.applyElevationDip = false,
    this.dayLabelPolicy = DayLabelPolicy.udaya,
    this.monthNaming = MonthNaming.amanta,
    this.samvatsaraScheme = SamvatsaraScheme.arithmeticShaka,
    this.ayanaScheme = AyanaScheme.nirayanaSankramana,
    this.ruthuvuScheme = RuthuvuScheme.lunarTelugu,
    this.festivalTradition = FestivalTradition.smarta,
    this.sankrantiRulePack = SankrantiRulePack.teluguPunyaKala,
    this.muhurthamPackId = 'TELUGU_CLASSICAL@1',
    this.festivalRulePackId = 'TELUGU_AMANTA@1',
    this.tzdataVersion = '2025b',
  });

  final AyanamsaSpec ayanamsaSpec;
  final SunriseConvention sunriseConvention;
  final bool applyElevationDip;
  final DayLabelPolicy dayLabelPolicy;
  final MonthNaming monthNaming;
  final SamvatsaraScheme samvatsaraScheme;
  final AyanaScheme ayanaScheme;
  final RuthuvuScheme ruthuvuScheme;
  final FestivalTradition festivalTradition;
  final SankrantiRulePack sankrantiRulePack;
  final String muhurthamPackId;
  final String festivalRulePackId;
  final String tzdataVersion;

  /// Canonical pipe-delimited profile key matching `DATABASE_DESIGN.md` §3.3.
  String buildProfileKey({
    required String engineId,
    required String engineVersion,
    required double latitude,
    required double longitude,
    required double elevationM,
    required String timezoneId,
  }) {
    final elevUsed = applyElevationDip ? elevationM.toStringAsFixed(1) : '0.0';
    return [
      engineId,
      engineVersion,
      ayanamsaSpec.id,
      sunriseConvention.id,
      elevUsed,
      dayLabelPolicy.id,
      monthNaming.id,
      samvatsaraScheme.id,
      ayanaScheme.id,
      ruthuvuScheme.id,
      festivalTradition.id,
      sankrantiRulePack.id,
      muhurthamPackId,
      festivalRulePackId,
      latitude.toStringAsFixed(4),
      longitude.toStringAsFixed(4),
      timezoneId,
      tzdataVersion,
    ].join('|');
  }

  CalculationConfig copyWith({
    AyanamsaSpec? ayanamsaSpec,
    SunriseConvention? sunriseConvention,
    bool? applyElevationDip,
    DayLabelPolicy? dayLabelPolicy,
    MonthNaming? monthNaming,
    SamvatsaraScheme? samvatsaraScheme,
    AyanaScheme? ayanaScheme,
    RuthuvuScheme? ruthuvuScheme,
    FestivalTradition? festivalTradition,
    SankrantiRulePack? sankrantiRulePack,
    String? muhurthamPackId,
    String? festivalRulePackId,
  }) =>
      CalculationConfig(
        ayanamsaSpec: ayanamsaSpec ?? this.ayanamsaSpec,
        sunriseConvention: sunriseConvention ?? this.sunriseConvention,
        applyElevationDip: applyElevationDip ?? this.applyElevationDip,
        dayLabelPolicy: dayLabelPolicy ?? this.dayLabelPolicy,
        monthNaming: monthNaming ?? this.monthNaming,
        samvatsaraScheme: samvatsaraScheme ?? this.samvatsaraScheme,
        ayanaScheme: ayanaScheme ?? this.ayanaScheme,
        ruthuvuScheme: ruthuvuScheme ?? this.ruthuvuScheme,
        festivalTradition: festivalTradition ?? this.festivalTradition,
        sankrantiRulePack: sankrantiRulePack ?? this.sankrantiRulePack,
        muhurthamPackId: muhurthamPackId ?? this.muhurthamPackId,
        festivalRulePackId: festivalRulePackId ?? this.festivalRulePackId,
        tzdataVersion: tzdataVersion,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalculationConfig &&
          ayanamsaSpec.id == other.ayanamsaSpec.id &&
          sunriseConvention == other.sunriseConvention &&
          applyElevationDip == other.applyElevationDip &&
          dayLabelPolicy == other.dayLabelPolicy &&
          monthNaming == other.monthNaming &&
          samvatsaraScheme == other.samvatsaraScheme &&
          ayanaScheme == other.ayanaScheme &&
          ruthuvuScheme == other.ruthuvuScheme &&
          festivalTradition == other.festivalTradition &&
          sankrantiRulePack == other.sankrantiRulePack &&
          muhurthamPackId == other.muhurthamPackId &&
          festivalRulePackId == other.festivalRulePackId;

  @override
  int get hashCode => Object.hash(
        ayanamsaSpec.id,
        sunriseConvention,
        applyElevationDip,
        dayLabelPolicy,
        monthNaming,
        samvatsaraScheme,
        ayanaScheme,
        ruthuvuScheme,
        festivalTradition,
        sankrantiRulePack,
        muhurthamPackId,
        festivalRulePackId,
      );
}
