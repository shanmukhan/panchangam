/// Canonical pure-Dart Telugu & English Panchangam terminology and astronomical
/// lookup tables owned by the calculation layer (zero SQLite dependency).
class TeluguMasterData {
  const TeluguMasterData._();

  // ---- 60 Samvatsaralu (1 = Prabhava .. 60 = Akshaya) ----
  static const List<(String te, String en)> samvatsaras = [
    ('ప్రభవ', 'Prabhava'),
    ('విభవ', 'Vibhava'),
    ('శుక్ల', 'Shukla'),
    ('ప్రమోదూత', 'Pramoduta'),
    ('ప్రజోత్పత్తి', 'Prajothpatti'),
    ('అంగీరస', 'Angirasa'),
    ('శ్రీముఖ', 'Srimukha'),
    ('భావ', 'Bhava'),
    ('యువ', 'Yuva'),
    ('ధాత', 'Dhata'),
    ('ఈశ్వర', 'Ishwara'),
    ('బహుధాన్య', 'Bahudhanya'),
    ('ప్రమాది', 'Pramadi'),
    ('విక్రమ', 'Vikrama'),
    ('వృష', 'Vrisha'),
    ('చిత్రభాను', 'Chitrabhanu'),
    ('స్వభాను', 'Svabhanu'),
    ('తారణ', 'Tarana'),
    ('పార్థివ', 'Parthiva'),
    ('వ్యయ', 'Vyaya'),
    ('సర్వజిత్', 'Sarvajit'),
    ('సర్వధారి', 'Sarvadhari'),
    ('విరోధి', 'Virodhi'),
    ('వికృతి', 'Vikriti'),
    ('ఖర', 'Khara'),
    ('నందన', 'Nandana'),
    ('విజయ', 'Vijaya'),
    ('జయ', 'Jaya'),
    ('మన్మథ', 'Manmatha'),
    ('దుర్ముఖి', 'Durmukhi'),
    ('హేవిళంబి', 'Hevilambi'),
    ('విళంబి', 'Vilambi'),
    ('వికారి', 'Vikari'),
    ('శార్వరి', 'Sharvari'),
    ('ప్లవ', 'Plava'),
    ('శుభకృత్', 'Shubhakrit'),
    ('శోభకృత్', 'Shobhakrit'),
    ('క్రోధి', 'Krodhi'),
    ('విశ్వావసు', 'Vishwavasu'),
    ('పరాభవ', 'Parabhava'),
    ('ప్లవంగ', 'Plavanga'),
    ('కీలక', 'Kilaka'),
    ('సౌమ్య', 'Saumya'),
    ('సాధారణ', 'Sadharana'),
    ('విరోధికృత్', 'Virodhikrit'),
    ('పరీధావి', 'Paridhavi'),
    ('ప్రమాదీచ', 'Pramadicha'),
    ('ఆనంద', 'Ananda'),
    ('రాక్షస', 'Rakshasa'),
    ('నల', 'Nala'),
    ('పింగళ', 'Pingala'),
    ('కాళయుక్తి', 'Kalayukti'),
    ('సిద్ధార్థి', 'Siddharthi'),
    ('రౌద్రి', 'Raudri'),
    ('దుర్మతి', 'Durmati'),
    ('దుందుభి', 'Dundubhi'),
    ('రుధిరోద్గారి', 'Rudhirodgari'),
    ('రక్తాక్షి', 'Raktakshi'),
    ('క్రోధన', 'Krodhana'),
    ('అక్షయ', 'Akshaya'),
  ];

  // ---- 12 Telugu Masalu (1 = Chaitram .. 12 = Phalgunam) ----
  static const List<(String te, String en, int ruthuvuIndex)> teluguMonths = [
    ('చైత్రం', 'Chaitram', 1),
    ('వైశాఖం', 'Vaisakham', 1),
    ('జ్యేష్ఠం', 'Jyeshtham', 2),
    ('ఆషాఢం', 'Ashadham', 2),
    ('శ్రావణం', 'Sravanam', 3),
    ('భాద్రపదం', 'Bhadrapadam', 3),
    ('ఆశ్వయుజం', 'Ashwayujam', 4),
    ('కార్తీకం', 'Karthikam', 4),
    ('మార్గశిరం', 'Margasiram', 5),
    ('పుష్యం', 'Pushyam', 5),
    ('మాఘం', 'Magham', 6),
    ('ఫాల్గుణం', 'Phalgunam', 6),
  ];

  // ---- 6 Ruthuvulu (1 = Vasantha .. 6 = Shishira) ----
  static const List<(String te, String en, String meaningEn)> ruthuvus = [
    ('వసంత ఋతువు', 'Vasantha Ruthuvu', 'Spring'),
    ('గ్రీష్మ ఋతువు', 'Greeshma Ruthuvu', 'Summer'),
    ('వర్ష ఋతువు', 'Varsha Ruthuvu', 'Monsoon'),
    ('శరదృతువు', 'Sharad Ruthuvu', 'Autumn'),
    ('హేమంత ఋతువు', 'Hemanta Ruthuvu', 'Pre-Winter'),
    ('శిశిర ఋతువు', 'Shishira Ruthuvu', 'Winter'),
  ];

  // ---- 2 Ayanas (1 = Uttarayanam, 2 = Dakshinayanam) ----
  static const List<(String te, String en)> ayanas = [
    ('ఉత్తరాయణం', 'Uttarayanam'),
    ('దక్షిణాయనం', 'Dakshinayanam'),
  ];

  // ---- 15 Tithi Base Names (index 0..13 shared by Shukla & Krishna; 14 = Pournami / Amavasya) ----
  static const List<(String te, String en, String abbrevShortTe)> tithiBaseNames = [
    ('పాడ్యమి', 'Padyami (Pratipada)', 'పా'),
    ('విదియ', 'Vidiya (Dwitiya)', 'వి'),
    ('తదియ', 'Tadiya (Tritiya)', 'త'),
    ('చవితి', 'Chavithi (Chaturthi)', 'చ'),
    ('పంచమి', 'Panchami', 'పం'),
    ('షష్ఠి', 'Shashti', 'ష'),
    ('సప్తమి', 'Saptami', 'స'),
    ('అష్టమి', 'Ashtami', 'అ'),
    ('నవమి', 'Navami', 'న'),
    ('దశమి', 'Dashami', 'ద'),
    ('ఏకాదశి', 'Ekadashi', 'ఏ'),
    ('ద్వాదశి', 'Dwadashi', 'ద్వా'),
    ('త్రయోదశి', 'Trayodashi', 'త్ర'),
    ('చతుర్దశి', 'Chaturdashi', 'చతు'),
  ];

  static ({
    String paksha,
    String pakshaTe,
    String pakshaEn,
    String nameTe,
    String nameEn,
    String abbrevTe,
    String tithiClass,
  }) tithiInfo(int tithiIndex1To30) {
    final idx = tithiIndex1To30.clamp(1, 30);
    final isShukla = idx <= 15;
    final paksha = isShukla ? 'SHUKLA' : 'KRISHNA';
    final pakshaTe = isShukla ? 'శుక్ల పక్షం' : 'కృష్ణ (బహుళ) పక్షం';
    final pakshaEn = isShukla ? 'Shukla Paksha' : 'Krishna Paksha';
    final day = isShukla ? idx : idx - 15;

    final tithiClass = switch (day) {
      1 || 6 || 11 => 'NANDA',
      2 || 7 || 12 => 'BHADRA',
      3 || 8 || 13 => 'JAYA',
      4 || 9 || 14 => 'RIKTA',
      _ => 'PURNA',
    };

    if (idx == 15) {
      return (
        paksha: paksha,
        pakshaTe: pakshaTe,
        pakshaEn: pakshaEn,
        nameTe: 'పౌర్ణమి',
        nameEn: 'Pournami (Full Moon)',
        abbrevTe: 'పౌర్ణమి',
        tithiClass: tithiClass,
      );
    }
    if (idx == 30) {
      return (
        paksha: paksha,
        pakshaTe: pakshaTe,
        pakshaEn: pakshaEn,
        nameTe: 'అమావాస్య',
        nameEn: 'Amavasya (New Moon)',
        abbrevTe: 'అమా',
        tithiClass: tithiClass,
      );
    }

    final base = tithiBaseNames[day - 1];
    final prefix = isShukla ? 'శు.' : 'బ.';
    return (
      paksha: paksha,
      pakshaTe: pakshaTe,
      pakshaEn: pakshaEn,
      nameTe: base.$1,
      nameEn: base.$2,
      abbrevTe: '$prefix${base.$3}',
      tithiClass: tithiClass,
    );
  }

  // ---- 27 Nakshatras (1 = Ashwini .. 27 = Revati) ----
  static const List<(String te, String en)> nakshatras = [
    ('అశ్విని', 'Ashwini'),
    ('భరణి', 'Bharani'),
    ('కృత్తిక', 'Krittika'),
    ('రోహిణి', 'Rohini'),
    ('మృగశిర', 'Mrigashira'),
    ('ఆర్ద్ర', 'Ardra'),
    ('పునర్వసు', 'Punarvasu'),
    ('పుష్యమి', 'Pushyami'),
    ('ఆశ్లేష', 'Ashlesha'),
    ('మఘ', 'Magha'),
    ('పుబ్బ (పూర్వ ఫల్గుణి)', 'Pubba (Purva Phalguni)'),
    ('ఉత్తర (ఉత్తర ఫల్గుణి)', 'Uttara (Uttara Phalguni)'),
    ('హస్త', 'Hasta'),
    ('చిత్త', 'Chitta'),
    ('స్వాతి', 'Swati'),
    ('విశాఖ', 'Vishakha'),
    ('అనూరాధ', 'Anuradha'),
    ('జ్యేష్ఠ', 'Jyeshtha'),
    ('మూల', 'Moola'),
    ('పూర్వాషాఢ', 'Purvashadha'),
    ('ఉత్తరాషాఢ', 'Uttarashadha'),
    ('శ్రవణం', 'Shravanam'),
    ('ధనిష్ఠ', 'Dhanishta'),
    ('శతభిషం', 'Shatabhisham'),
    ('పూర్వాభాద్ర', 'Purvabhadra'),
    ('ఉత్తరాభాద్ర', 'Uttarabhadra'),
    ('రేవతి', 'Revati'),
  ];

  // ---- 27 Yogas (1 = Vishkambha .. 27 = Vaidhriti) ----
  static const List<(String te, String en, String auspiciousness)> yogas = [
    ('విష్కంభం', 'Vishkambha', 'ASHUBHA'),
    ('ప్రీతి', 'Priti', 'SHUBHA'),
    ('ఆయుష్మాన్', 'Ayushman', 'SHUBHA'),
    ('సౌభాగ్యం', 'Saubhagya', 'SHUBHA'),
    ('శోభనం', 'Shobhana', 'SHUBHA'),
    ('అతిగండం', 'Atiganda', 'ASHUBHA'),
    ('సుకర్మ', 'Sukarma', 'SHUBHA'),
    ('ధృతి', 'Dhriti', 'SHUBHA'),
    ('శూలం', 'Shoola', 'ASHUBHA'),
    ('గండం', 'Ganda', 'ASHUBHA'),
    ('వృద్ధి', 'Vriddhi', 'SHUBHA'),
    ('ధ్రువం', 'Dhruva', 'SHUBHA'),
    ('వ్యాఘాతం', 'Vyaghata', 'ASHUBHA'),
    ('హర్షణం', 'Harshana', 'SHUBHA'),
    ('వజ్రం', 'Vajra', 'ASHUBHA'),
    ('సిద్ధి', 'Siddhi', 'SHUBHA'),
    ('వ్యతీపాతం', 'Vyatipata', 'ASHUBHA'),
    ('వరీయాన్', 'Variyan', 'SHUBHA'),
    ('పరిఘం', 'Parigha', 'ASHUBHA'),
    ('శివం', 'Shiva', 'SHUBHA'),
    ('సిద్ధం', 'Siddha', 'SHUBHA'),
    ('సాధ్యం', 'Sadhya', 'SHUBHA'),
    ('శుభం', 'Shubha', 'SHUBHA'),
    ('శుక్లం', 'Shukla', 'SHUBHA'),
    ('బ్రహ్మం', 'Brahma', 'SHUBHA'),
    ('ఇంద్రం', 'Indra', 'SHUBHA'),
    ('వైధృతి', 'Vaidhriti', 'ASHUBHA'),
  ];

  // ---- 11 Karanas (1..7 Chara, 8..11 Sthira) ----
  static const List<(String te, String en, bool isChara)> karanas = [
    ('బవ', 'Bava', true),
    ('బాలవ', 'Balava', true),
    ('కౌలవ', 'Kaulava', true),
    ('తైతిల', 'Taitila', true),
    ('గరజ', 'Garaja', true),
    ('వణిజ', 'Vanija', true),
    ('విష్టి (భద్ర)', 'Vishti (Bhadra)', true),
    ('శకుని', 'Shakuni', false),
    ('చతుష్పాద', 'Chatushpada', false),
    ('నాగవ', 'Nagava', false),
    ('కింస్తుఘ్న', 'Kimstughna', false),
  ];

  /// Maps 1-based half-tithi index `k` (1..60) to 1-based Karana index (1..11).
  static int karanaTypeFromHalfTithi(int k1To60) {
    final k = k1To60.clamp(1, 60);
    if (k == 1) return 11; // Kimstughna
    if (k == 58) return 8; // Shakuni
    if (k == 59) return 9; // Chatushpada
    if (k == 60) return 10; // Nagava
    return ((k - 2) % 7) + 1; // 1..7 Bava..Vishti (8 full cycles)
  }

  // ---- 7 Vaarams (ISO weekday 1 = Monday .. 7 = Sunday) ----
  // Includes uniform 1-syllable Telugu calendar abbreviations ('మం' for Tuesday)
  // and standard daytime 1/8th octants for Rahu, Yamagandam, Gulika.
  static const List<({
    String te,
    String sanskritTe,
    String en,
    String abbrevTe,
    int rahuOctant,
    int yamaOctant,
    int gulikaOctant,
  })> vaarams = [
    (
      te: 'సోమవారం',
      sanskritTe: 'ఇందువాసరే',
      en: 'Monday',
      abbrevTe: 'సో',
      rahuOctant: 2,
      yamaOctant: 4,
      gulikaOctant: 6,
    ),
    (
      te: 'మంగళవారం',
      sanskritTe: 'భౌమవాసరే',
      en: 'Tuesday',
      abbrevTe: 'మం',
      rahuOctant: 7,
      yamaOctant: 3,
      gulikaOctant: 5,
    ),
    (
      te: 'బుధవారం',
      sanskritTe: 'సౌమ్యవాసరే',
      en: 'Wednesday',
      abbrevTe: 'బు',
      rahuOctant: 5,
      yamaOctant: 2,
      gulikaOctant: 4,
    ),
    (
      te: 'గురువారం',
      sanskritTe: 'బృహస్పతివాసరే',
      en: 'Thursday',
      abbrevTe: 'గు',
      rahuOctant: 6,
      yamaOctant: 1,
      gulikaOctant: 3,
    ),
    (
      te: 'శుక్రవారం',
      sanskritTe: 'భృగువాసరే',
      en: 'Friday',
      abbrevTe: 'శు',
      rahuOctant: 4,
      yamaOctant: 7,
      gulikaOctant: 2,
    ),
    (
      te: 'శనివారం',
      sanskritTe: 'స్థిరవాసరే',
      en: 'Saturday',
      abbrevTe: 'శ',
      rahuOctant: 3,
      yamaOctant: 6,
      gulikaOctant: 1,
    ),
    (
      te: 'ఆదివారం',
      sanskritTe: 'భానువాసరే',
      en: 'Sunday',
      abbrevTe: 'ఆ',
      rahuOctant: 8,
      yamaOctant: 5,
      gulikaOctant: 7,
    ),
  ];

  // ---- 12 Rashis (1 = Mesham .. 12 = Meenam) ----
  static const List<(String te, String en, String sankramanaTe, String sankramanaEn)> rashis = [
    ('మేషం', 'Mesham (Aries)', 'మేష సంక్రమణం', 'Mesha Sankramanam'),
    ('వృషభం', 'Vrishabham (Taurus)', 'వృషభ సంక్రమణం', 'Vrishabha Sankramanam'),
    ('మిథునం', 'Mithunam (Gemini)', 'మిథున సంక్రమణం', 'Mithuna Sankramanam'),
    ('కర్కాటకం', 'Karkatakam (Cancer)', 'కర్కాటక సంక్రమణం', 'Karkataka Sankramanam'),
    ('సింహం', 'Simham (Leo)', 'సింహ సంక్రమణం', 'Simha Sankramanam'),
    ('కన్య', 'Kanya (Virgo)', 'కన్యా సంక్రమణం', 'Kanya Sankramanam'),
    ('తుల', 'Tula (Libra)', 'తులా సంక్రమణం', 'Tula Sankramanam'),
    ('వృశ్చికం', 'Vrishchikam (Scorpio)', 'వృశ్చిక సంక్రమణం', 'Vrishchika Sankramanam'),
    ('ధనుస్సు', 'Dhanussu (Sagittarius)', 'ధనుస్సంక్రమణం', 'Dhanur Sankramanam'),
    ('మకరం', 'Makaram (Capricorn)', 'మకర సంక్రాంతి / సంక్రమణం', 'Makara Sankramanam'),
    ('కుంభం', 'Kumbham (Aquarius)', 'కుంభ సంక్రమణం', 'Kumbha Sankramanam'),
    ('మీనం', 'Meenam (Pisces)', 'మీన సంక్రమణం', 'Meena Sankramanam'),
  ];
}
