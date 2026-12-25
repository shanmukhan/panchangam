import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../../domain/entities/geo_location.dart';
import '../../../domain/entities/panchangam_entities.dart';
import '../../debug_inspector/presentation/debug_inspector_screen.dart';
import '../../location/presentation/location_picker_sheet.dart';
import '../../panchangam/application/panchangam_providers.dart';
import '../../panchangam/presentation/widgets/celestial_widgets.dart';

/// Primary Daily Telugu Panchangam experience ("Today" tab).
///
/// Features:
/// - Sticky Date & Location header with 1-tap `తె/En/Both` language switch
/// - Horizontal swipe navigation (`D-1` / `D+1` prefetched for instant response)
/// - Celestial Gradient Hero Banner with real-time DE440s `MoonPhaseOrb`
/// - Festival & Government Holiday Spotlight Card with provenance badges
/// - Responsive 2-column Bento layout (`>= 720px`) via `LayoutBuilder`
/// - Pancha Angas with expandable Nakshatra Padas, live progress & `+1d`/`Kshaya` tags
/// - Solar Arc & Moon details with jumpable Next Pournami / Amavasya pills
/// - Filterable Auspicious vs. Cautionary Muhurtham timeline with source citations
/// - Expandable Astronomical & Calendar Overview Card
class HomePanchangamScreen extends ConsumerStatefulWidget {
  const HomePanchangamScreen({super.key});

  @override
  ConsumerState<HomePanchangamScreen> createState() =>
      _HomePanchangamScreenState();
}

class _HomePanchangamScreenState extends ConsumerState<HomePanchangamScreen> {
  String _muhurthamFilter = 'ALL'; // ALL | AUSPICIOUS | CAUTION
  bool _showPadas = false;

  Future<void> _pickDate(DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1850, 1, 1),
      lastDate: DateTime(2149, 12, 31),
    );
    if (picked != null) {
      ref.read(selectedDateProvider.notifier).setDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final prefs = ref.watch(preferencesProvider).value;
    final mode = prefs?.languageMode ?? LanguageDisplayMode.bilingual;
    final use24h = prefs?.use24hFormat ?? false;
    final location =
        ref.watch(activeLocationProvider).value ?? GeoLocation.hyderabad;
    final dailyAsync = ref.watch(dailyPanchangamProvider);

    final now = DateTime.now();
    final isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v < -350) {
          ref.read(selectedDateProvider.notifier).nextDay();
        } else if (v > 350) {
          ref.read(selectedDateProvider.notifier).previousDay();
        }
      },
      child: Column(
        children: [
          _StickyDateLocationHeader(
            selectedDate: selectedDate,
            isToday: isToday,
            location: location,
            mode: mode,
            onPrev: () =>
                ref.read(selectedDateProvider.notifier).previousDay(),
            onNext: () => ref.read(selectedDateProvider.notifier).nextDay(),
            onToday: () => ref.read(selectedDateProvider.notifier).goToday(),
            onPickDate: () => _pickDate(selectedDate),
            onOpenLocation: () => showLocationPickerSheet(context),
            onCycleLanguage: () =>
                ref.read(preferencesProvider.notifier).cycleLanguageMode(),
          ),
          Expanded(
            child: dailyAsync.when(
              loading: () => const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Computing DE440s Panchangam...'),
                  ],
                ),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        'Unable to compute Panchangam for this date.\n$err',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => ref.invalidate(dailyPanchangamProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (day) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 760;
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: ListView(
                            key: ValueKey(
                              '${day.englishCalendar.isoDate}-${day.location.id}-${mode.code}',
                            ),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                            children: [
                              _CelestialHeroCard(
                                day: day,
                                mode: mode,
                                use24h: use24h,
                                onJumpDate: (d) => ref
                                    .read(selectedDateProvider.notifier)
                                    .setDate(d),
                              ),
                              if (day.festivals.isNotEmpty ||
                                  day.holidays.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                _FestivalsAndHolidaysSpotlight(
                                  day: day,
                                  mode: mode,
                                  use24h: use24h,
                                ),
                              ],
                              const SizedBox(height: 14),
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 11,
                                      child: Column(
                                        children: [
                                          _PanchaAngasCard(
                                            day: day,
                                            mode: mode,
                                            use24h: use24h,
                                            isToday: isToday,
                                            showPadas: _showPadas,
                                            onTogglePadas: () => setState(
                                              () => _showPadas = !_showPadas,
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          _SunMoonCelestialCard(
                                            day: day,
                                            mode: mode,
                                            use24h: use24h,
                                            onJumpDate: (d) => ref
                                                .read(
                                                  selectedDateProvider.notifier,
                                                )
                                                .setDate(d),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      flex: 10,
                                      child: Column(
                                        children: [
                                          _MuhurthamTimelineCard(
                                            day: day,
                                            mode: mode,
                                            use24h: use24h,
                                            filter: _muhurthamFilter,
                                            onFilterChanged: (f) => setState(
                                              () => _muhurthamFilter = f,
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          _AstronomicalOverviewCard(
                                            day: day,
                                            mode: mode,
                                            use24h: use24h,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                _PanchaAngasCard(
                                  day: day,
                                  mode: mode,
                                  use24h: use24h,
                                  isToday: isToday,
                                  showPadas: _showPadas,
                                  onTogglePadas: () => setState(
                                    () => _showPadas = !_showPadas,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _SunMoonCelestialCard(
                                  day: day,
                                  mode: mode,
                                  use24h: use24h,
                                  onJumpDate: (d) => ref
                                      .read(selectedDateProvider.notifier)
                                      .setDate(d),
                                ),
                                const SizedBox(height: 14),
                                _MuhurthamTimelineCard(
                                  day: day,
                                  mode: mode,
                                  use24h: use24h,
                                  filter: _muhurthamFilter,
                                  onFilterChanged: (f) =>
                                      setState(() => _muhurthamFilter = f),
                                ),
                                const SizedBox(height: 14),
                                _AstronomicalOverviewCard(
                                  day: day,
                                  mode: mode,
                                  use24h: use24h,
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyDateLocationHeader extends StatelessWidget {
  const _StickyDateLocationHeader({
    required this.selectedDate,
    required this.isToday,
    required this.location,
    required this.mode,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
    required this.onPickDate,
    required this.onOpenLocation,
    required this.onCycleLanguage,
  });

  final DateTime selectedDate;
  final bool isToday;
  final GeoLocation location;
  final LanguageDisplayMode mode;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final VoidCallback onPickDate;
  final VoidCallback onOpenLocation;
  final VoidCallback onCycleLanguage;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final langLabel = switch (mode) {
      LanguageDisplayMode.bilingual => 'తె+En',
      LanguageDisplayMode.telugu => 'తెలుగు',
      LanguageDisplayMode.english => 'EN',
    };

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Column(
              children: [
                // Row 1: App Title + Location Chip + 1-Tap Language Cycle Chip
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        key: const Key('location_picker_button'),
                        onTap: onOpenLocation,
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 18,
                                color: cs.primary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  PanchangamFormatters.inlineText(
                                    location.cityNameTe,
                                    location.cityNameEn,
                                    mode,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: cs.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      key: const Key('language_cycle_chip'),
                      visualDensity: VisualDensity.compact,
                      avatar: Icon(
                        Icons.translate_rounded,
                        size: 15,
                        color: cs.primary,
                      ),
                      label: Text(langLabel),
                      onPressed: onCycleLanguage,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Row 2: ◀  [ Date Picker Pill ]  ▶  [ Today ]
                Row(
                  children: [
                    IconButton.filledTonal(
                      key: const Key('prev_day_button'),
                      tooltip: 'Previous Day',
                      visualDensity: VisualDensity.compact,
                      onPressed: onPrev,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        key: const Key('date_picker_pill'),
                        onTap: onPickDate,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: cs.outlineVariant.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 15,
                                color: cs.primary,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  PanchangamFormatters.formatGregorianHeader(
                                    selectedDate,
                                    mode,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      key: const Key('next_day_button'),
                      tooltip: 'Next Day',
                      visualDensity: VisualDensity.compact,
                      onPressed: onNext,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                    if (!isToday) ...[
                      const SizedBox(width: 6),
                      FilledButton.tonal(
                        key: const Key('jump_today_button'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: onToday,
                        child: Text(
                          mode == LanguageDisplayMode.telugu ? 'ఈ రోజు' : 'Today',
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CelestialHeroCard extends StatelessWidget {
  const _CelestialHeroCard({
    required this.day,
    required this.mode,
    required this.use24h,
    required this.onJumpDate,
  });

  final DailyPanchangam day;
  final LanguageDisplayMode mode;
  final bool use24h;
  final ValueChanged<DateTime> onJumpDate;

  @override
  Widget build(BuildContext context) {
    final tc = day.teluguCalendar;
    final astro = day.astronomy;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Warm Temple Vermilion-to-Indigo Celestial Gradient
    final gradientColors = isDark
        ? const [Color(0xFF1A2242), Color(0xFF28193B), Color(0xFF3E1F2A)]
        : const [Color(0xFF1D264B), Color(0xFF53233A), Color(0xFF9E331A)];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D264B).withValues(alpha: isDark ? 0.45 : 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Samvatsaram + Moon Phase Orb
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Samvatsaram badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: PanchangamTheme.diyaGlow
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          mode == LanguageDisplayMode.english
                              ? 'Sri ${tc.samvatsaraEn} Nama Samvatsaram · Shaka ${tc.shakaYear}'
                              : 'శ్రీ ${tc.samvatsaraTe} నామ సంవత్సరం'
                                  '${mode == LanguageDisplayMode.bilingual ? ' · ${tc.samvatsaraEn}' : ''}',
                          style: const TextStyle(
                            color: Color(0xFFFDE6A8),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Masa & Paksha
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            PanchangamFormatters.primaryText(
                              '${tc.fullMasaTe} మాసం',
                              '${tc.fullMasaEn} Masam',
                              mode,
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.38,
                            ),
                          ),
                          if (tc.isAdhikaMasam || tc.isKshayaMasam)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: PanchangamTheme.diyaGlow,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tc.isAdhikaMasam ? 'అధిక / Adhika' : 'క్షయ / Kshaya',
                                style: const TextStyle(
                                  color: Color(0xFF1D1810),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (mode == LanguageDisplayMode.bilingual)
                        Text(
                          '${tc.fullMasaEn} Masam · ${tc.pakshaEn}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      const SizedBox(height: 6),
                      // Prominent Udaya Tithi + Vaaram
                      Text(
                        mode == LanguageDisplayMode.english
                            ? '${tc.pakshaEn} ${tc.udayaTithiEn} · ${tc.vaaramEn}'
                            : '${tc.pakshaTe} ${tc.udayaTithiTe} · ${tc.vaaramTe}',
                        style: const TextStyle(
                          color: Color(0xFFFFF8E7),
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          height: 1.42,
                        ),
                      ),
                      if (mode == LanguageDisplayMode.bilingual)
                        Text(
                          '${tc.udayaTithiEn} · ${tc.vaaramEn}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 12.5,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  children: [
                    MoonPhaseOrb(
                      illuminationPercent: astro.moonIlluminationPercent,
                      isWaxing: astro.isWaxingMoon,
                      size: 72,
                    ),
                    Text(
                      '${astro.moonIlluminationPercent.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Color(0xFFFDE6A8),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      astro.isWaxingMoon
                          ? (mode == LanguageDisplayMode.telugu
                              ? 'శుక్ల'
                              : 'Waxing')
                          : (mode == LanguageDisplayMode.telugu
                              ? 'కృష్ణ'
                              : 'Waning'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Ayana & Ruthuvu Pills
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _HeroGlassPill(
                  icon: Icons.wb_sunny_outlined,
                  text: PanchangamFormatters.inlineText(
                    tc.ayanaTe,
                    tc.ayanaEn,
                    mode,
                  ),
                ),
                _HeroGlassPill(
                  icon: Icons.eco_outlined,
                  text: PanchangamFormatters.inlineText(
                    tc.ruthuvuTe,
                    tc.ruthuvuEn,
                    mode,
                  ),
                ),
                if (day.isPournami)
                  const _HeroAccentPill(
                    text: '🌕 పౌర్ణమి · Pournami',
                    bg: Color(0xFFFDE68A),
                    fg: Color(0xFF422006),
                  ),
                if (day.isAmavasya)
                  const _HeroAccentPill(
                    text: '🌑 అమావాస్య · Amavasya',
                    bg: Color(0xFFCBD5E1),
                    fg: Color(0xFF0F172A),
                  ),
                if (day.hasSankramana)
                  _HeroAccentPill(
                    text:
                        '☀️ ${day.astronomy.sankramanaNameTe ?? ''} · ${day.astronomy.sankramanaNameEn ?? 'Sankramana'}',
                    bg: const Color(0xFFFED7AA),
                    fg: const Color(0xFF7C2D12),
                  ),
                if (day.isBorderline)
                  InkWell(
                    onTap: () => _showBorderlineDialog(context, day),
                    borderRadius: BorderRadius.circular(12),
                    child: const _HeroAccentPill(
                      text: '⚠️ Borderline Timing',
                      bg: Color(0xFFFEF08A),
                      fg: Color(0xFF713F12),
                    ),
                  ),
              ],
            ),
            // Intra-day transition callout (e.g., Ugadi 2026 Kshaya Pratipada!)
            if (tc.intraDayTransitionNoteEn != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: PanchangamTheme.diyaGlow.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: PanchangamTheme.diyaGlow.withValues(alpha: 0.65),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: Color(0xFFFDE68A),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            PanchangamFormatters.primaryText(
                              tc.intraDayTransitionNoteTe ?? '',
                              tc.intraDayTransitionNoteEn ?? '',
                              mode,
                            ),
                            style: const TextStyle(
                              color: Color(0xFFFFFBEB),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                          if (mode == LanguageDisplayMode.bilingual &&
                              tc.intraDayTransitionNoteEn != null)
                            Text(
                              tc.intraDayTransitionNoteEn!,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.82),
                                fontSize: 11.5,
                                height: 1.38,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showBorderlineDialog(BuildContext context, DailyPanchangam day) {
    final reasons = <String>[
      if ((day.borderlineFlags & BorderlineFlags.tithiNearSunrise) != 0)
        '• Tithi boundary falls within 2 minutes of local Sunrise (convention-sensitive across Sunrise definitions).',
      if ((day.borderlineFlags & BorderlineFlags.sankramanaNearNewMoon) != 0)
        '• Solar Sankramana falls within 10 minutes of New Moon (Adhika/Kshaya Masam sensitive across Ayanamsas).',
      if ((day.borderlineFlags & BorderlineFlags.kshayaTithiDay) != 0)
        '• Kshaya Tithi occurs today (starts after Sunrise and ends before tomorrow\'s Sunrise).',
      if ((day.borderlineFlags & BorderlineFlags.highDeltaTUncertainty) != 0)
        '• Far-future/historical ΔT uncertainty exceeds 5 seconds (±${day.astronomy.deltaTUncertaintySeconds.toStringAsFixed(1)}s).',
    ];
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borderline Timing Note'),
        content: Text(reasons.join('\n\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _HeroGlassPill extends StatelessWidget {
  const _HeroGlassPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFFFDE6A8)),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAccentPill extends StatelessWidget {
  const _HeroAccentPill({
    required this.text,
    required this.bg,
    required this.fg,
  });

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FestivalsAndHolidaysSpotlight extends StatelessWidget {
  const _FestivalsAndHolidaysSpotlight({
    required this.day,
    required this.mode,
    required this.use24h,
  });

  final DailyPanchangam day;
  final LanguageDisplayMode mode;
  final bool use24h;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.celebration_rounded, size: 20, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    PanchangamFormatters.primaryText(
                      'ఈ రోజు పండుగలు & సెలవులు',
                      'Festivals & Holidays Today',
                      mode,
                    ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final f in day.festivals) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: cs.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('🪔 ', style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Text(
                            PanchangamFormatters.inlineText(
                              f.nameTe,
                              f.nameEn,
                              mode,
                            ),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (f.regionalApplicability == 'TELANGANA' ||
                            f.regionalApplicability == 'ANDHRA_PRADESH')
                          _TinyTag(
                            label: f.regionalApplicability == 'TELANGANA'
                                ? 'TG'
                                : 'AP',
                            color: PanchangamTheme.stateIndigo,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      PanchangamFormatters.primaryText(
                        f.shortDescTe,
                        f.shortDescEn,
                        mode,
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (f.pujaStartUtc != null && f.pujaEndUtc != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${f.pujaWindowLabelEn ?? 'Puja Window'}: '
                        '${PanchangamFormatters.formatTime(f.pujaStartUtc!, timezoneId: day.location.timezoneId, use24h: use24h)} – '
                        '${PanchangamFormatters.formatTime(f.pujaEndUtc!, timezoneId: day.location.timezoneId, use24h: use24h)}',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      'Nirnaya: ${f.nirnayaExplanation}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
            for (final h in day.holidays) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: (h.stateCode == null
                          ? PanchangamTheme.nationalGreen
                          : PanchangamTheme.stateIndigo)
                      .withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Text(
                      h.stateCode == null ? '🇮🇳' : '🏛️',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            PanchangamFormatters.inlineText(
                              h.nameTe,
                              h.nameEn,
                              mode,
                            ),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${h.regionScope} · ${h.category.replaceAll('_', ' ')}'
                            '${h.isMoonSightingDependent ? ' · Subject to moon sighting' : ''}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    _TinyTag(
                      label: h.verificationStatus == 'VERIFIED_PRIMARY'
                          ? 'Verified'
                          : 'Pending Gazette',
                      color: h.verificationStatus == 'VERIFIED_PRIMARY'
                          ? PanchangamTheme.auspiciousGreen
                          : PanchangamTheme.cautionAmber,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PanchaAngasCard extends StatelessWidget {
  const _PanchaAngasCard({
    required this.day,
    required this.mode,
    required this.use24h,
    required this.isToday,
    required this.showPadas,
    required this.onTogglePadas,
  });

  final DailyPanchangam day;
  final LanguageDisplayMode mode;
  final bool use24h;
  final bool isToday;
  final bool showPadas;
  final VoidCallback onTogglePadas;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final refInstant = isToday
        ? DateTime.now().toUtc()
        : (day.astronomy.sunrise.utcDateTime ??
            DateTime.utc(
              day.englishCalendar.year,
              day.englishCalendar.month,
              day.englishCalendar.day,
              6,
            ));
    final refDate = DateTime.utc(
      day.englishCalendar.year,
      day.englishCalendar.month,
      day.englishCalendar.day,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_mosaic_rounded,
                    size: 20, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    PanchangamFormatters.primaryText(
                      'పంచాంగం (5 అంగాలు)',
                      'Pancha Angas (5 Limbs)',
                      mode,
                    ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  day.config.dayLabelPolicy.id == 'UDAYA'
                      ? (mode == LanguageDisplayMode.telugu
                          ? 'సూర్యోదయం ఆధారం'
                          : 'Sunrise-anchored')
                      : day.config.dayLabelPolicy.labelEn,
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _AngaGroupSection(
              icon: Icons.brightness_3_rounded,
              titleTe: 'తిథి',
              titleEn: 'Tithi',
              spans: day.tithis,
              mode: mode,
              timezoneId: day.location.timezoneId,
              use24h: use24h,
              refInstant: refInstant,
              refDate: refDate,
            ),
            const Divider(height: 22),
            _AngaGroupSection(
              icon: Icons.stars_rounded,
              titleTe: 'నక్షత్రం',
              titleEn: 'Nakshatram',
              spans: day.nakshatras,
              mode: mode,
              timezoneId: day.location.timezoneId,
              use24h: use24h,
              refInstant: refInstant,
              refDate: refDate,
              trailingHeader: TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: onTogglePadas,
                icon: Icon(
                  showPadas
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 16,
                ),
                label: Text(
                  mode == LanguageDisplayMode.telugu ? 'పాదాలు' : 'Padas',
                ),
              ),
            ),
            if (showPadas && day.padas.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final p in day.padas)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${PanchangamFormatters.primaryText(p.nameTe, p.nameEn, mode)} P${p.pada ?? 1} → '
                        '${PanchangamFormatters.formatTime(p.endUtc, timezoneId: day.location.timezoneId, use24h: use24h, referenceCivilDate: refDate)}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                ],
              ),
            ],
            const Divider(height: 22),
            _AngaGroupSection(
              icon: Icons.all_inclusive_rounded,
              titleTe: 'యోగం',
              titleEn: 'Yogam',
              spans: day.yogas,
              mode: mode,
              timezoneId: day.location.timezoneId,
              use24h: use24h,
              refInstant: refInstant,
              refDate: refDate,
            ),
            const Divider(height: 22),
            _AngaGroupSection(
              icon: Icons.timelapse_rounded,
              titleTe: 'కరణం',
              titleEn: 'Karanam',
              spans: day.karanas,
              mode: mode,
              timezoneId: day.location.timezoneId,
              use24h: use24h,
              refInstant: refInstant,
              refDate: refDate,
            ),
            const Divider(height: 22),
            // 5th Anga: Vaaram (Weekday)
            Row(
              children: [
                Icon(Icons.today_rounded, size: 17, color: cs.primary),
                const SizedBox(width: 8),
                Text(
                  PanchangamFormatters.primaryText('వారం', 'Vaaram', mode),
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    mode == LanguageDisplayMode.english
                        ? day.teluguCalendar.vaaramEn
                        : '${day.teluguCalendar.vaaramTe} (${day.teluguCalendar.vaaramSanskritTe})'
                            '${mode == LanguageDisplayMode.bilingual ? ' · ${day.teluguCalendar.vaaramEn}' : ''}',
                    textAlign: TextAlign.end,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AngaGroupSection extends StatelessWidget {
  const _AngaGroupSection({
    required this.icon,
    required this.titleTe,
    required this.titleEn,
    required this.spans,
    required this.mode,
    required this.timezoneId,
    required this.use24h,
    required this.refInstant,
    required this.refDate,
    this.trailingHeader,
  });

  final IconData icon;
  final String titleTe;
  final String titleEn;
  final List<AngaSpan> spans;
  final LanguageDisplayMode mode;
  final String timezoneId;
  final bool use24h;
  final DateTime refInstant;
  final DateTime refDate;
  final Widget? trailingHeader;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 17, color: cs.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                PanchangamFormatters.inlineText(titleTe, titleEn, mode),
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            ?trailingHeader,
          ],
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < spans.length; i++) ...[
          _AngaSpanRow(
            span: spans[i],
            isPrimary: i == 0,
            mode: mode,
            timezoneId: timezoneId,
            use24h: use24h,
            refInstant: refInstant,
            refDate: refDate,
          ),
          if (i < spans.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _AngaSpanRow extends StatelessWidget {
  const _AngaSpanRow({
    required this.span,
    required this.isPrimary,
    required this.mode,
    required this.timezoneId,
    required this.use24h,
    required this.refInstant,
    required this.refDate,
  });

  final AngaSpan span;
  final bool isPrimary;
  final LanguageDisplayMode mode;
  final String timezoneId;
  final bool use24h;
  final DateTime refInstant;
  final DateTime refDate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final endLabel = PanchangamFormatters.formatTime(
      span.endUtc,
      timezoneId: timezoneId,
      use24h: use24h,
      referenceCivilDate: refDate,
    );
    final startLabel = PanchangamFormatters.formatTime(
      span.startUtc,
      timezoneId: timezoneId,
      use24h: use24h,
      referenceCivilDate: refDate,
    );
    final primaryName = span.pakshaTe != null && mode != LanguageDisplayMode.english
        ? '${span.pakshaTe} ${span.nameTe}'
        : span.pakshaEn != null && mode == LanguageDisplayMode.english
            ? '${span.pakshaEn} ${span.nameEn}'
            : PanchangamFormatters.primaryText(span.nameTe, span.nameEn, mode);
    final secondaryName = mode == LanguageDisplayMode.bilingual
        ? (span.pakshaEn != null ? '${span.pakshaEn} ${span.nameEn}' : span.nameEn)
        : null;
    final progress = span.progressAt(refInstant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        primaryName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: isPrimary
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isPrimary
                                  ? cs.onSurface
                                  : cs.onSurface.withValues(alpha: 0.82),
                            ),
                      ),
                      if (span.isKshaya)
                        const _TinyTag(
                          label: 'క్షయ · Kshaya',
                          color: PanchangamTheme.cautionAmber,
                        ),
                      if (span.isVriddhi)
                        const _TinyTag(
                          label: 'వృద్ధి · Vriddhi',
                          color: PanchangamTheme.auspiciousGreen,
                        ),
                    ],
                  ),
                  if (secondaryName != null)
                    Text(
                      secondaryName,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  mode == LanguageDisplayMode.telugu
                      ? '$endLabel వరకు'
                      : 'Until $endLabel',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: cs.primary,
                      ),
                ),
                Text(
                  span.continuesFromPreviousDay
                      ? (mode == LanguageDisplayMode.telugu
                          ? 'నిన్నటి నుండి'
                          : 'Continues')
                      : 'From $startLabel',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
        if (isPrimary) ...[
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: cs.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
            ),
          ),
        ],
      ],
    );
  }
}

class _SunMoonCelestialCard extends StatelessWidget {
  const _SunMoonCelestialCard({
    required this.day,
    required this.mode,
    required this.use24h,
    required this.onJumpDate,
  });

  final DailyPanchangam day;
  final LanguageDisplayMode mode;
  final bool use24h;
  final ValueChanged<DateTime> onJumpDate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final astro = day.astronomy;
    final tzId = day.location.timezoneId;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.wb_sunny_rounded, size: 20, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    PanchangamFormatters.primaryText(
                      'సూర్య & చంద్ర గమనం',
                      'Sun & Moon Timings',
                      mode,
                    ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SunArcWidget(
              astronomy: astro,
              timezoneId: tzId,
              use24h: use24h,
              languageMode: mode,
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.bedtime_outlined,
                    label: PanchangamFormatters.primaryText(
                        'చంద్రోదయం', 'Moonrise', mode),
                    value: PanchangamFormatters.formatHorizonEvent(
                      astro.moonrise,
                      timezoneId: tzId,
                      use24h: use24h,
                      mode: mode,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.dark_mode_outlined,
                    label: PanchangamFormatters.primaryText(
                        'చంద్రాస్తమయం', 'Moonset', mode),
                    value: PanchangamFormatters.formatHorizonEvent(
                      astro.moonset,
                      timezoneId: tzId,
                      use24h: use24h,
                      mode: mode,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.brightness_2_rounded,
                    label: PanchangamFormatters.primaryText(
                        'చంద్ర రాశి', 'Moon Rashi', mode),
                    value: PanchangamFormatters.inlineText(
                      astro.moonRashiTe,
                      astro.moonRashiEn,
                      mode,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.flare_rounded,
                    label: PanchangamFormatters.primaryText(
                        'సూర్య రాశి', 'Sun Rashi', mode),
                    value: PanchangamFormatters.inlineText(
                      astro.sunRashiTe,
                      astro.sunRashiEn,
                      mode,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Next Pournami & Next Amavasya interactive jump pills
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (astro.nextPournamiEndUtc != null)
                  ActionChip(
                    avatar: const Text('🌕', style: TextStyle(fontSize: 13)),
                    label: Text(
                      '${mode == LanguageDisplayMode.telugu ? 'తదుపరి పౌర్ణమి' : 'Next Pournami'}: '
                      '${PanchangamFormatters.formatDateTime(astro.nextPournamiEndUtc!, timezoneId: tzId, use24h: use24h)}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    onPressed: () {
                      final d = astro.nextPournamiEndUtc!;
                      onJumpDate(DateTime.utc(d.year, d.month, d.day));
                    },
                  ),
                if (astro.nextAmavasyaEndUtc != null)
                  ActionChip(
                    avatar: const Text('🌑', style: TextStyle(fontSize: 13)),
                    label: Text(
                      '${mode == LanguageDisplayMode.telugu ? 'తదుపరి అమావాస్య' : 'Next Amavasya'}: '
                      '${PanchangamFormatters.formatDateTime(astro.nextAmavasyaEndUtc!, timezoneId: tzId, use24h: use24h)}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    onPressed: () {
                      final d = astro.nextAmavasyaEndUtc!;
                      onJumpDate(DateTime.utc(d.year, d.month, d.day));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: cs.primary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _MuhurthamTimelineCard extends StatelessWidget {
  const _MuhurthamTimelineCard({
    required this.day,
    required this.mode,
    required this.use24h,
    required this.filter,
    required this.onFilterChanged,
  });

  final DailyPanchangam day;
  final LanguageDisplayMode mode;
  final bool use24h;
  final String filter;
  final ValueChanged<String> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final refDate = DateTime.utc(
      day.englishCalendar.year,
      day.englishCalendar.month,
      day.englishCalendar.day,
    );

    final filtered = day.muhurthams.where((m) {
      if (filter == 'AUSPICIOUS') return m.isAuspicious;
      if (filter == 'CAUTION') return !m.isAuspicious;
      return true;
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 20, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    PanchangamFormatters.primaryText(
                      'ముహూర్తాలు & కాలాలు',
                      'Muhurthams & Timings',
                      mode,
                    ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text(mode == LanguageDisplayMode.telugu ? 'అన్నీ' : 'All'),
                  selected: filter == 'ALL',
                  onSelected: (_) => onFilterChanged('ALL'),
                ),
                ChoiceChip(
                  label: Text(
                    mode == LanguageDisplayMode.telugu ? 'శుభ సమయం' : 'Auspicious',
                  ),
                  selected: filter == 'AUSPICIOUS',
                  onSelected: (_) => onFilterChanged('AUSPICIOUS'),
                ),
                ChoiceChip(
                  label: Text(
                    mode == LanguageDisplayMode.telugu
                        ? 'వర్జ్యం / అశుభం'
                        : 'Cautionary',
                  ),
                  selected: filter == 'CAUTION',
                  onSelected: (_) => onFilterChanged('CAUTION'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              Text(
                mode == LanguageDisplayMode.telugu
                    ? 'ఈ రోజు ఈ విభాగంలో కాలాలు లేవు.'
                    : 'No windows in this category today.',
                style: Theme.of(context).textTheme.bodySmall,
              )
            else
              for (final m in filtered) ...[
                _MuhurthamRow(
                  m: m,
                  mode: mode,
                  timezoneId: day.location.timezoneId,
                  use24h: use24h,
                  refDate: refDate,
                  accent: m.isAuspicious
                      ? (isDark
                          ? PanchangamTheme.auspiciousGreenDark
                          : PanchangamTheme.auspiciousGreen)
                      : (isDark
                          ? PanchangamTheme.cautionAmberDark
                          : PanchangamTheme.cautionAmber),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _MuhurthamRow extends StatelessWidget {
  const _MuhurthamRow({
    required this.m,
    required this.mode,
    required this.timezoneId,
    required this.use24h,
    required this.refDate,
    required this.accent,
  });

  final MuhurthamWindow m;
  final LanguageDisplayMode mode;
  final String timezoneId;
  final bool use24h;
  final DateTime refDate;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final startStr = PanchangamFormatters.formatTime(
      m.startUtc,
      timezoneId: timezoneId,
      use24h: use24h,
      referenceCivilDate: refDate,
    );
    final endStr = PanchangamFormatters.formatTime(
      m.endUtc,
      timezoneId: timezoneId,
      use24h: use24h,
      referenceCivilDate: refDate,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(PanchangamFormatters.inlineText(m.nameTe, m.nameEn, mode)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$startStr – $endStr'),
                const SizedBox(height: 8),
                Text('Rule Basis: ${m.sourceCitation}'),
                if (m.noteEn != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    PanchangamFormatters.primaryText(
                      m.noteTe ?? m.noteEn!,
                      m.noteEn!,
                      mode,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border(left: BorderSide(color: accent, width: 4)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PanchangamFormatters.primaryText(m.nameTe, m.nameEn, mode),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (mode == LanguageDisplayMode.bilingual)
                    Text(
                      m.nameEn,
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  if (m.noteEn != null)
                    Text(
                      PanchangamFormatters.primaryText(
                        m.noteTe ?? m.noteEn!,
                        m.noteEn!,
                        mode,
                      ),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$startStr – $endStr',
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    m.isAuspicious
                        ? (mode == LanguageDisplayMode.telugu
                            ? 'శుభం'
                            : 'Auspicious')
                        : (mode == LanguageDisplayMode.telugu
                            ? 'జాగ్రత్త'
                            : 'Caution'),
                    textAlign: TextAlign.end,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AstronomicalOverviewCard extends StatelessWidget {
  const _AstronomicalOverviewCard({
    required this.day,
    required this.mode,
    required this.use24h,
  });

  final DailyPanchangam day;
  final LanguageDisplayMode mode;
  final bool use24h;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ec = day.englishCalendar;
    final astro = day.astronomy;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.public_rounded, color: cs.primary),
        title: Text(
          PanchangamFormatters.primaryText(
            'ఖగోళ & గ్రెగోరియన్ వివరాలు',
            'Astronomical & Calendar Details',
            mode,
          ),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        subtitle: Text(
          'NASA JPL DE440s · ${astro.ayanamsaSpecId} · Week ${ec.isoWeekNumber}',
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: cs.onSurfaceVariant),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _KvRow('Gregorian Date', '${ec.isoDate} (Day ${ec.dayOfYear}${ec.isLeapYear ? ' · Leap Year' : ''})'),
          _KvRow('ISO Week', 'Week ${ec.isoWeekNumber}'),
          _KvRow('Sun Sidereal λ', '${PanchangamFormatters.formatDms(astro.sunSiderealLonDeg)} (${astro.sunRashiEn})'),
          _KvRow('Moon Sidereal λ', '${PanchangamFormatters.formatDms(astro.moonSiderealLonDeg)} (${astro.moonRashiEn})'),
          _KvRow('Ayanamsa (${astro.ayanamsaSpecId})', PanchangamFormatters.formatDms(astro.ayanamsaDeg)),
          _KvRow('Synodic Moon Age', '${astro.synodicAgeDays.toStringAsFixed(2)} days'),
          if (astro.sankramanaOnDateUtc != null)
            _KvRow(
              'Solar Sankramana',
              '${astro.sankramanaNameEn} at ${PanchangamFormatters.formatTime(astro.sankramanaOnDateUtc!, timezoneId: day.location.timezoneId, use24h: use24h)}',
            ),
          _KvRow(
            'Engine & ΔT',
            '${astro.engineId} v${astro.engineVersion} · ΔT=${astro.deltaTSeconds.toStringAsFixed(2)}s (±${astro.deltaTUncertaintySeconds.toStringAsFixed(2)}s)',
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DebugInspectorScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.science_outlined, size: 17),
              label: const Text('Open Astronomical Debug Inspector'),
            ),
          ),
        ],
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _TinyTag extends StatelessWidget {
  const _TinyTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
