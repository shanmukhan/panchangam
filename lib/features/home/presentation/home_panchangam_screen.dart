import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../core/widgets/edge_safe_swipe_detector.dart';
import '../../../core/widgets/telugu_language_glyph.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../../domain/entities/geo_location.dart';
import '../../../domain/entities/panchangam_entities.dart';
import '../../debug_inspector/presentation/debug_inspector_screen.dart';
import '../../location/presentation/location_picker_sheet.dart';
import '../../panchangam/application/panchangam_providers.dart';
import '../../panchangam/presentation/widgets/celestial_widgets.dart';

/// Primary Daily Telugu Panchangam experience ("నేఁడు / Today" tab).
///
/// Engineered for:
/// - Full-bleed edge-to-edge scrolling (scrollbar at page edge; mouse wheel
///   works across the entire viewport width)
/// - Generous responsive layout up to 1680px (1-col phone, 2-col tablet/laptop,
///   3-col wide desktop Bento dashboard)
/// - 100% pure Telugu vocabulary in `LanguageDisplayMode.telugu` (`నేఁడు`,
///   `దినము`, `నుండి`, `+1ది`, `తె./ఉ./మ./సా./రా.`, Telugu `అ` glyph)
class HomePanchangamScreen extends ConsumerStatefulWidget {
  const HomePanchangamScreen({
    super.key,
    this.isPushedDetail = false,
    this.returnTab,
  });

  /// `true` when rendered inside a pushed [MaterialPage] route opened from
  /// Calendar or Festivals. Disables horizontal day-swipe gestures so back
  /// edge-swipes (Android & iOS) can never mutate the selected date.
  final bool isPushedDetail;

  /// Originating tab index (`1` = Calendar, `2` = Festivals) when pushed.
  final int? returnTab;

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

  static EdgeInsets _responsivePagePadding(double viewportWidth,
      {double top = 8, double bottom = 28}) {
    const maxContent = 1680.0;
    final basePad = viewportWidth >= 1200
        ? 28.0
        : viewportWidth >= 760
            ? 20.0
            : 14.0;
    final extra = math.max(0.0, (viewportWidth - maxContent) / 2.0);
    return EdgeInsets.fromLTRB(basePad + extra, top, basePad + extra, bottom);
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
    final returnTab = widget.returnTab ?? ref.watch(detailReturnTabProvider);
    final showTopLocationAndLanguage =
        MediaQuery.sizeOf(context).width < PanchangamAdaptiveShell.railBreakpoint;

    final now = DateTime.now();
    final isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;

    return EdgeSafeSwipeDetector(
      // Disable horizontal day-stepping swipe on pushed Calendar/Festival detail
      // routes so Android & iOS back edge-swipes never mutate selectedDateProvider.
      // On the root Today tab, center-screen swipes still step days while screen
      // edge zones and route transitions are safely ignored.
      enabled: !widget.isPushedDetail,
      onSwipeLeft: () => ref.read(selectedDateProvider.notifier).nextDay(),
      onSwipeRight: () => ref.read(selectedDateProvider.notifier).previousDay(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final headerPad = _responsivePagePadding(w, top: 8, bottom: 6);
          final listPad = _responsivePagePadding(w, top: 8, bottom: 28);
          final contentW = w - listPad.horizontal;
          final isThreeCol = contentW >= 1260;
          final isTwoCol = !isThreeCol && contentW >= 740;

          return Column(
            children: [
              _StickyDateLocationHeader(
                padding: headerPad,
                selectedDate: selectedDate,
                isToday: isToday,
                location: location,
                mode: mode,
                showLocationAndLanguage: showTopLocationAndLanguage,
                returnTab: returnTab,
                onBackToOrigin: returnTab == null
                    ? null
                    : () {
                        if (widget.isPushedDetail) {
                          Navigator.of(context).maybePop();
                        } else {
                          ref.read(appNavigationProvider.notifier).handleBack();
                        }
                      },
                onPrev: () =>
                    ref.read(selectedDateProvider.notifier).previousDay(),
                onNext: () => ref.read(selectedDateProvider.notifier).nextDay(),
                onToday: () {
                  ref.read(selectedDateProvider.notifier).goToday();
                  if (returnTab != null) {
                    ref.read(appNavigationProvider.notifier).selectTab(0);
                  }
                },
                onPickDate: () => _pickDate(selectedDate),
                onOpenLocation: () => showLocationPickerSheet(context),
                onCycleLanguage: () =>
                    ref.read(preferencesProvider.notifier).cycleLanguageMode(),
              ),
              Expanded(
                child: dailyAsync.when(
                  loading: () => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(
                          mode == LanguageDisplayMode.telugu
                              ? 'పంచాంగ గణన జరుగుతోంది...'
                              : 'Computing DE440s Panchangam...',
                        ),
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
                            mode == LanguageDisplayMode.telugu
                                ? 'ఈ తేదీకి పంచాంగ గణన సాధ్యపడలేదు.\n$err'
                                : 'Unable to compute Panchangam for this date.\n$err',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () =>
                                ref.invalidate(dailyPanchangamProvider),
                            child: Text(
                              mode == LanguageDisplayMode.telugu
                                  ? 'మళ్ళీ ప్రయత్నించండి'
                                  : 'Retry',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  data: (day) {
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: ListView(
                        key: ValueKey(
                          '${day.englishCalendar.isoDate}-${day.location.id}-${mode.code}',
                        ),
                        padding: listPad,
                        children: [
                          _CelestialHeroCard(
                            day: day,
                            mode: mode,
                            use24h: use24h,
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
                          if (isThreeCol)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 11,
                                  child: _PanchaAngasCard(
                                    day: day,
                                    mode: mode,
                                    use24h: use24h,
                                    isToday: isToday,
                                    showPadas: _showPadas,
                                    onTogglePadas: () => setState(
                                      () => _showPadas = !_showPadas,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  flex: 10,
                                  child: _MuhurthamTimelineCard(
                                    day: day,
                                    mode: mode,
                                    use24h: use24h,
                                    filter: _muhurthamFilter,
                                    onFilterChanged: (f) => setState(
                                      () => _muhurthamFilter = f,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  flex: 10,
                                  child: Column(
                                    children: [
                                      _SunMoonCelestialCard(
                                        day: day,
                                        mode: mode,
                                        use24h: use24h,
                                        isToday: isToday,
                                        onJumpDate: (d) => ref
                                            .read(selectedDateProvider.notifier)
                                            .setDate(d),
                                      ),
                                      const SizedBox(height: 14),
                                      _AstronomicalOverviewCard(
                                        day: day,
                                        mode: mode,
                                        use24h: use24h,
                                        initiallyExpanded: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          else if (isTwoCol)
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
                                        isToday: isToday,
                                        onJumpDate: (d) => ref
                                            .read(selectedDateProvider.notifier)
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
                                        initiallyExpanded: true,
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
                              isToday: isToday,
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
            ],
          );
        },
      ),
    );
  }
}

class _StickyDateLocationHeader extends StatelessWidget {
  const _StickyDateLocationHeader({
    required this.padding,
    required this.selectedDate,
    required this.isToday,
    required this.location,
    required this.mode,
    required this.showLocationAndLanguage,
    required this.returnTab,
    required this.onBackToOrigin,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
    required this.onPickDate,
    required this.onOpenLocation,
    required this.onCycleLanguage,
  });

  final EdgeInsets padding;
  final DateTime selectedDate;
  final bool isToday;
  final GeoLocation location;
  final LanguageDisplayMode mode;
  final bool showLocationAndLanguage;
  final int? returnTab;
  final VoidCallback? onBackToOrigin;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final VoidCallback onPickDate;
  final VoidCallback onOpenLocation;
  final VoidCallback onCycleLanguage;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pureTe = mode == LanguageDisplayMode.telugu;
    final langLabel = switch (mode) {
      LanguageDisplayMode.bilingual => 'తె+En',
      LanguageDisplayMode.telugu => 'తెలుగు',
      LanguageDisplayMode.english => 'EN',
    };
    final backLabel = switch (returnTab) {
      1 => pureTe ? 'క్యాలెండర్' : 'Calendar',
      2 => pureTe ? 'పండుగలు' : 'Festivals',
      _ => pureTe ? 'వెనుకకు' : 'Back',
    };

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: padding,
        child: Column(
          children: [
            if (showLocationAndLanguage) ...[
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
                    avatar: TeluguLanguageGlyph(
                      size: 19,
                      color: cs.primary,
                    ),
                    label: Text(langLabel),
                    onPressed: onCycleLanguage,
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Row(
              children: [
                if (onBackToOrigin != null) ...[
                  FilledButton.tonalIcon(
                    key: const Key('detail_back_button'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: onBackToOrigin,
                    icon: const Icon(Icons.arrow_back_rounded, size: 17),
                    label: Text(backLabel),
                  ),
                  const SizedBox(width: 8),
                ],
                IconButton.filledTonal(
                  key: const Key('prev_day_button'),
                  tooltip: mode == LanguageDisplayMode.telugu
                      ? 'మునుపటి దినము'
                      : 'Previous Day',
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
                  tooltip: mode == LanguageDisplayMode.telugu
                      ? 'తదుపరి దినము'
                      : 'Next Day',
                  visualDensity: VisualDensity.compact,
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
                if (!isToday) ...[
                  const SizedBox(width: 6),
                  FilledButton.tonal(
                    key: const Key('jump_today_button'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: onToday,
                    child: Text(
                      mode == LanguageDisplayMode.telugu ? 'నేఁడు' : 'Today',
                    ),
                  ),
                ],
              ],
            ),
          ],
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
  });

  final DailyPanchangam day;
  final LanguageDisplayMode mode;
  final bool use24h;

  @override
  Widget build(BuildContext context) {
    final tc = day.teluguCalendar;
    final astro = day.astronomy;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
            color:
                const Color(0xFF1D264B).withValues(alpha: isDark ? 0.45 : 0.22),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                          switch (mode) {
                            LanguageDisplayMode.telugu =>
                              'శ్రీ ${tc.samvatsaraTe} నామ సంవత్సరం · శాలివాహన శకం ${tc.shakaYear}',
                            LanguageDisplayMode.english =>
                              'Sri ${tc.samvatsaraEn} Nama Samvatsaram · Shaka ${tc.shakaYear}',
                            LanguageDisplayMode.bilingual =>
                              'శ్రీ ${tc.samvatsaraTe} నామ సంవత్సరం · ${tc.samvatsaraEn}',
                          },
                          style: const TextStyle(
                            color: Color(0xFFFDE6A8),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            PanchangamFormatters.primaryText(
                              tc.fullMasaWithLabelTe,
                              tc.fullMasaWithLabelEn,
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
                                tc.isAdhikaMasam
                                    ? PanchangamFormatters.inlineText(
                                        'అధికం',
                                        'Adhika',
                                        mode,
                                      )
                                    : PanchangamFormatters.inlineText(
                                        'క్షయం',
                                        'Kshaya',
                                        mode,
                                      ),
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
                          '${tc.fullMasaWithLabelEn} · ${tc.pakshaEn}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      const SizedBox(height: 6),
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
                  _HeroAccentPill(
                    text:
                        '🌕 ${PanchangamFormatters.inlineText('పౌర్ణమి', 'Pournami', mode)}',
                    bg: const Color(0xFFFDE68A),
                    fg: const Color(0xFF422006),
                  ),
                if (day.isAmavasya)
                  _HeroAccentPill(
                    text:
                        '🌑 ${PanchangamFormatters.inlineText('అమావాస్య', 'Amavasya', mode)}',
                    bg: const Color(0xFFCBD5E1),
                    fg: const Color(0xFF0F172A),
                  ),
                if (day.hasSankramana)
                  _HeroAccentPill(
                    text:
                        '☀️ ${PanchangamFormatters.inlineText(day.astronomy.sankramanaNameTe ?? 'సంక్రమణం', day.astronomy.sankramanaNameEn ?? 'Sankramana', mode)}',
                    bg: const Color(0xFFFED7AA),
                    fg: const Color(0xFF7C2D12),
                  ),
                if (day.isBorderline)
                  InkWell(
                    onTap: () => _showBorderlineDialog(context, day, mode),
                    borderRadius: BorderRadius.circular(12),
                    child: _HeroAccentPill(
                      text: mode == LanguageDisplayMode.telugu
                          ? '⚠️ సరిహద్దు సమయం'
                          : '⚠️ Borderline Timing',
                      bg: const Color(0xFFFEF08A),
                      fg: const Color(0xFF713F12),
                    ),
                  ),
              ],
            ),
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

  void _showBorderlineDialog(
    BuildContext context,
    DailyPanchangam day,
    LanguageDisplayMode mode,
  ) {
    final pureTe = mode == LanguageDisplayMode.telugu;
    final reasons = <String>[
      if ((day.borderlineFlags & BorderlineFlags.tithiNearSunrise) != 0)
        pureTe
            ? '• తిథి ముగింపు సూర్యోదయానికి 2 నిమిషాల లోపు ఉంది (సూర్యోదయ సంప్రదాయాన్ని బట్టి మారవచ్చు).'
            : '• Tithi boundary falls within 2 minutes of local Sunrise (convention-sensitive across Sunrise definitions).',
      if ((day.borderlineFlags & BorderlineFlags.sankramanaNearNewMoon) != 0)
        pureTe
            ? '• సూర్య సంక్రమణం అమావాస్యకు 10 నిమిషాల లోపు ఉంది (అధిక/క్షయ మాస సరిహద్దు).'
            : '• Solar Sankramana falls within 10 minutes of New Moon (Adhika/Kshaya Masam sensitive across Ayanamsas).',
      if ((day.borderlineFlags & BorderlineFlags.kshayaTithiDay) != 0)
        pureTe
            ? '• ఈ దినమున క్షయ తిథి ఉన్నది (సూర్యోదయం తర్వాత ప్రారంభమై మరుసటి సూర్యోదయం లోపు ముగుస్తుంది).'
            : '• Kshaya Tithi occurs today (starts after Sunrise and ends before tomorrow\'s Sunrise).',
      if ((day.borderlineFlags & BorderlineFlags.highDeltaTUncertainty) != 0)
        pureTe
            ? '• సుదూర కాల ΔT అనిశ్చితి 5 సెకన్ల కంటే ఎక్కువగా ఉంది (±${day.astronomy.deltaTUncertaintySeconds.toStringAsFixed(1)} సె.).'
            : '• Far-future/historical ΔT uncertainty exceeds 5 seconds (±${day.astronomy.deltaTUncertaintySeconds.toStringAsFixed(1)}s).',
    ];
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(pureTe ? 'సరిహద్దు సమయ గమనిక' : 'Borderline Timing Note'),
        content: Text(reasons.join('\n\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(pureTe ? 'సరే' : 'OK'),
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
    final pureTe = mode == LanguageDisplayMode.telugu;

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
                      'నేఁటి పండుగలు & సెలవులు',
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
                                ? (pureTe ? 'తెలంగాణ' : 'TG')
                                : (pureTe ? 'ఆంధ్రప్రదేశ్' : 'AP'),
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
                        _formatPujaWindow(
                          f,
                          timezoneId: day.location.timezoneId,
                          use24h: use24h,
                          mode: mode,
                        ),
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: cs.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      pureTe
                          ? 'నిర్ణయ ప్రమాణం: ${f.nirnayaExplanationTe ?? f.nirnayaExplanation}'
                          : 'Nirnaya: ${f.nirnayaExplanation}',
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
                            pureTe
                                ? '${_regionTe(h.stateCode)} · ${_holidayCatTe(h.category)}'
                                    '${h.isMoonSightingDependent ? ' · చంద్ర దర్శనం ఆధారం' : ''}'
                                : '${h.regionScope} · ${h.category.replaceAll('_', ' ')}'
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
                          ? (pureTe ? 'ధృవీకరించబడింది' : 'Verified')
                          : (pureTe ? 'గెజిట్ పెండింగ్' : 'Pending Gazette'),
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

  static String _formatPujaWindow(
    FestivalOccurrence f, {
    required String timezoneId,
    required bool use24h,
    required LanguageDisplayMode mode,
  }) {
    final label = PanchangamFormatters.primaryText(
      f.pujaWindowLabelTe ?? 'పూజా సమయం',
      f.pujaWindowLabelEn ?? 'Puja Window',
      mode,
    );
    final start = PanchangamFormatters.formatTime(
      f.pujaStartUtc!,
      timezoneId: timezoneId,
      use24h: use24h,
      mode: mode,
    );
    final end = PanchangamFormatters.formatTime(
      f.pujaEndUtc!,
      timezoneId: timezoneId,
      use24h: use24h,
      mode: mode,
    );
    return start == end ? '$label: $start' : '$label: $start – $end';
  }

  static String _regionTe(String? stateCode) => switch (stateCode) {
        'TG' => 'తెలంగాణ',
        'AP' => 'ఆంధ్రప్రదేశ్',
        _ => 'భారతదేశం',
      };

  static String _holidayCatTe(String cat) => switch (cat) {
        'NATIONAL' => 'జాతీయ సెలవు',
        'CENTRAL_GAZETTED' => 'కేంద్ర ప్రభుత్వ సెలవు',
        'STATE_GENERAL' => 'రాష్ట్ర సాధారణ సెలవు',
        'STATE_OPTIONAL' => 'ఐచ్ఛిక సెలవు',
        'BANK_NI_ACT' => 'బ్యాంకు సెలవు',
        _ => cat,
      };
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
    final pureTe = mode == LanguageDisplayMode.telugu;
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
                      ? (pureTe ? 'సూర్యోదయం ఆధారం' : 'Sunrise-anchored')
                      : PanchangamFormatters.primaryText(
                          day.config.dayLabelPolicy.labelTe,
                          day.config.dayLabelPolicy.labelEn,
                          mode,
                        ),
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
                label: Text(pureTe ? 'పాదాలు' : 'Padas'),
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
                        color:
                            cs.surfaceContainerHighest.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${PanchangamFormatters.primaryText(p.nameTe, p.nameEn, mode)} '
                        '${pureTe ? '${p.pada ?? 1}వ పాదం' : 'P${p.pada ?? 1}'} → '
                        '${PanchangamFormatters.formatTime(p.endUtc, timezoneId: day.location.timezoneId, use24h: use24h, mode: mode, referenceCivilDate: refDate)}',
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
    final pureTe = mode == LanguageDisplayMode.telugu;
    final endLabel = PanchangamFormatters.formatTime(
      span.endUtc,
      timezoneId: timezoneId,
      use24h: use24h,
      mode: mode,
      referenceCivilDate: refDate,
    );
    final startLabel = PanchangamFormatters.formatTime(
      span.startUtc,
      timezoneId: timezoneId,
      use24h: use24h,
      mode: mode,
      referenceCivilDate: refDate,
    );
    final primaryName =
        span.pakshaTe != null && mode != LanguageDisplayMode.english
            ? '${span.pakshaTe} ${span.nameTe}'
            : span.pakshaEn != null && mode == LanguageDisplayMode.english
                ? '${span.pakshaEn} ${span.nameEn}'
                : PanchangamFormatters.primaryText(
                    span.nameTe, span.nameEn, mode);
    final secondaryName = mode == LanguageDisplayMode.bilingual
        ? (span.pakshaEn != null
            ? '${span.pakshaEn} ${span.nameEn}'
            : span.nameEn)
        : null;
    final progress = span.progressAt(refInstant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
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
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: isPrimary
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isPrimary
                                      ? cs.onSurface
                                      : cs.onSurface.withValues(alpha: 0.82),
                                ),
                      ),
                      if (span.isKshaya)
                        _TinyTag(
                          label: PanchangamFormatters.inlineText(
                              'క్షయం', 'Kshaya', mode),
                          color: PanchangamTheme.cautionAmber,
                        ),
                      if (span.isVriddhi)
                        _TinyTag(
                          label: PanchangamFormatters.inlineText(
                              'వృద్ధి', 'Vriddhi', mode),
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
            Flexible(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    pureTe ? '$endLabel వరకు' : 'Until $endLabel',
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: cs.primary,
                        ),
                  ),
                  Text(
                    span.continuesFromPreviousDay
                        ? (pureTe ? 'నిన్నటి నుండి' : 'Continues')
                        : (pureTe ? '$startLabel నుండి' : 'From $startLabel'),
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
    required this.isToday,
    required this.onJumpDate,
  });

  final DailyPanchangam day;
  final LanguageDisplayMode mode;
  final bool use24h;
  final bool isToday;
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
              latitudeDeg: day.location.latitude,
              timezoneId: tzId,
              use24h: use24h,
              languageMode: mode,
              isToday: isToday,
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (astro.nextPournamiEndUtc != null)
                  ActionChip(
                    avatar: const Text('🌕', style: TextStyle(fontSize: 13)),
                    label: Text(
                      '${mode == LanguageDisplayMode.telugu ? 'తదుపరి పౌర్ణమి' : 'Next Pournami'}: '
                      '${PanchangamFormatters.formatDateTime(astro.nextPournamiEndUtc!, timezoneId: tzId, use24h: use24h, mode: mode)}',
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
                      '${PanchangamFormatters.formatDateTime(astro.nextAmavasyaEndUtc!, timezoneId: tzId, use24h: use24h, mode: mode)}',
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
                  label:
                      Text(mode == LanguageDisplayMode.telugu ? 'అన్నీ' : 'All'),
                  selected: filter == 'ALL',
                  onSelected: (_) => onFilterChanged('ALL'),
                ),
                ChoiceChip(
                  label: Text(
                    mode == LanguageDisplayMode.telugu
                        ? 'శుభ సమయం'
                        : 'Auspicious',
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
                    ? 'ఈ దినమున ఈ విభాగంలో కాలాలు లేవు.'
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
    final pureTe = mode == LanguageDisplayMode.telugu;
    final startStr = PanchangamFormatters.formatTime(
      m.startUtc,
      timezoneId: timezoneId,
      use24h: use24h,
      mode: mode,
      referenceCivilDate: refDate,
    );
    final endStr = PanchangamFormatters.formatTime(
      m.endUtc,
      timezoneId: timezoneId,
      use24h: use24h,
      mode: mode,
      referenceCivilDate: refDate,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(
                PanchangamFormatters.inlineText(m.nameTe, m.nameEn, mode)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$startStr – $endStr'),
                const SizedBox(height: 8),
                Text(
                  pureTe
                      ? 'శాస్త్ర ప్రమాణం: ${m.sourceCitation}'
                      : 'Rule Basis: ${m.sourceCitation}',
                ),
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
                child: Text(pureTe ? 'మూసివేయండి' : 'Close'),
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
                        ? (pureTe ? 'శుభం' : 'Auspicious')
                        : (pureTe ? 'జాగ్రత్త' : 'Caution'),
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
    this.initiallyExpanded = false,
  });

  final DailyPanchangam day;
  final LanguageDisplayMode mode;
  final bool use24h;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ec = day.englishCalendar;
    final astro = day.astronomy;
    final pureTe = mode == LanguageDisplayMode.telugu;

    final ayanName = PanchangamFormatters.primaryText(
      day.config.ayanamsaSpec.displayNameTe,
      astro.ayanamsaSpecId,
      mode,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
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
          pureTe
              ? 'నాసా జె.పి.ఎల్ DE440s · $ayanName · ${ec.isoWeekNumber}వ వారం'
              : 'NASA JPL DE440s · ${astro.ayanamsaSpecId} · Week ${ec.isoWeekNumber}',
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: cs.onSurfaceVariant),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _KvRow(
            pureTe ? 'గ్రెగోరియన్ తేదీ' : 'Gregorian Date',
            pureTe
                ? '${ec.day} ${PanchangamFormatters.monthsTe[ec.month - 1]} ${ec.year} '
                    '(${ec.dayOfYear}వ దినము${ec.isLeapYear ? ' · లీపు సంవత్సరం' : ''})'
                : '${ec.isoDate} (Day ${ec.dayOfYear}${ec.isLeapYear ? ' · Leap Year' : ''})',
          ),
          _KvRow(
            pureTe ? 'వారము సంఖ్య' : 'ISO Week',
            pureTe ? '${ec.isoWeekNumber}వ వారం' : 'Week ${ec.isoWeekNumber}',
          ),
          _KvRow(
            pureTe ? 'సూర్య నిరయన రేఖాంశం' : 'Sun Sidereal λ',
            '${PanchangamFormatters.formatDms(astro.sunSiderealLonDeg)} '
            '(${pureTe ? astro.sunRashiTe : astro.sunRashiEn})',
          ),
          _KvRow(
            pureTe ? 'చంద్ర నిరయన రేఖాంశం' : 'Moon Sidereal λ',
            '${PanchangamFormatters.formatDms(astro.moonSiderealLonDeg)} '
            '(${pureTe ? astro.moonRashiTe : astro.moonRashiEn})',
          ),
          _KvRow(
            pureTe
                ? 'అయనాంశం (${day.config.ayanamsaSpec.displayNameTe})'
                : 'Ayanamsa (${astro.ayanamsaSpecId})',
            PanchangamFormatters.formatDms(astro.ayanamsaDeg),
          ),
          _KvRow(
            pureTe ? 'చంద్ర వయస్సు' : 'Synodic Moon Age',
            pureTe
                ? '${astro.synodicAgeDays.toStringAsFixed(2)} దినములు'
                : '${astro.synodicAgeDays.toStringAsFixed(2)} days',
          ),
          if (astro.sankramanaOnDateUtc != null)
            _KvRow(
              pureTe ? 'సూర్య సంక్రమణం' : 'Solar Sankramana',
              pureTe
                  ? '${astro.sankramanaNameTe} — ${PanchangamFormatters.formatTime(astro.sankramanaOnDateUtc!, timezoneId: day.location.timezoneId, use24h: use24h, mode: mode)}'
                  : '${astro.sankramanaNameEn} at ${PanchangamFormatters.formatTime(astro.sankramanaOnDateUtc!, timezoneId: day.location.timezoneId, use24h: use24h, mode: mode)}',
            ),
          _KvRow(
            pureTe ? 'గణన యంత్రం & ΔT' : 'Engine & ΔT',
            pureTe
                ? 'DE440s · ΔT=${astro.deltaTSeconds.toStringAsFixed(2)} సె. (±${astro.deltaTUncertaintySeconds.toStringAsFixed(2)} సె.)'
                : '${astro.engineId} v${astro.engineVersion} · ΔT=${astro.deltaTSeconds.toStringAsFixed(2)}s (±${astro.deltaTUncertaintySeconds.toStringAsFixed(2)}s)',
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
              label: Text(
                pureTe
                    ? 'ఖగోళ సాంకేతిక వివరాలు తెరవండి'
                    : 'Open Astronomical Debug Inspector',
              ),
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
