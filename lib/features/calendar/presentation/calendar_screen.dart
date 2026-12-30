import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation/data/telugu_master_data.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../core/widgets/edge_safe_swipe_detector.dart';
import '../../../core/widgets/panchangam_ui.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../../domain/entities/geo_location.dart';
import '../../../domain/entities/panchangam_entities.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Monthly & Yearly Telugu Panchangam Wall-Calendar Screen ("క్యాలెండర్ / Calendar").
///
/// Modernised 2026 mobile & desktop layout:
/// - Compact unified 2-row mobile header reclaiming ~100dp of vertical space
/// - Custom vector [LunarDiscIcon] markers replacing OS emoji (WCAG AA+ in Dark & Light)
/// - Deduplicated primary-observance Pournami/Amavasya markers on grid & panels
/// - Restrained ring/pill Today vs. Selected states without glaring dark blocks
/// - Edge-safe horizontal swipe for month navigation that never fights back gestures
/// - Compact 3-column Year Overview with Telugu Masa hints
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  bool _yearMode = false;

  void _stepMonth(int delta) {
    HapticFeedback.selectionClick();
    ref.read(calendarViewMonthProvider.notifier).stepMonth(delta);
  }

  void _stepYear(int delta) {
    HapticFeedback.selectionClick();
    ref.read(calendarViewMonthProvider.notifier).stepYear(delta);
  }

  Future<void> _goToDateDialog(int viewYear, int viewMonth) async {
    unawaited(HapticFeedback.selectionClick());
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(viewYear, viewMonth, 1),
      firstDate: DateTime(1850, 1, 1),
      lastDate: DateTime(2149, 12, 31),
    );
    if (picked != null) {
      ref
          .read(calendarViewMonthProvider.notifier)
          .setYearMonth(picked.year, picked.month);
      setState(() => _yearMode = false);
      ref
          .read(appNavigationProvider.notifier)
          .openDateDetail(picked, fromTab: 1);
    }
  }

  bool _isCalendarRouteActiveAndSettled() {
    final route = ModalRoute.of(context);
    if (route == null) return true;
    if (!route.isCurrent) return false;
    if (route.popGestureInProgress) return false;
    final primary = route.animation;
    if (primary != null && primary.status != AnimationStatus.completed) {
      return false;
    }
    final secondary = route.secondaryAnimation;
    if (secondary != null && secondary.status != AnimationStatus.dismissed) {
      return false;
    }
    return true;
  }

  void _openDay(DateTime date) {
    // Prevent accidental date selection while a pushed route transition or
    // platform back-swipe animation is in progress.
    if (!_isCalendarRouteActiveAndSettled()) return;
    HapticFeedback.selectionClick();
    ref.read(appNavigationProvider.notifier).openDateDetail(date, fromTab: 1);
  }

  static EdgeInsets _responsivePagePadding(
    double viewportWidth, {
    double top = 8,
    double bottom = 28,
  }) {
    const maxContent = 1720.0;
    final basePad = viewportWidth >= 1200
        ? 24.0
        : viewportWidth >= 760
            ? 18.0
            : 12.0;
    final extra = math.max(0.0, (viewportWidth - maxContent) / 2.0);
    return EdgeInsets.fromLTRB(basePad + extra, top, basePad + extra, bottom);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final prefs = ref.watch(preferencesProvider).value;
    final mode = prefs?.languageMode ?? LanguageDisplayMode.bilingual;
    final use24h = prefs?.use24hFormat ?? false;
    final loc =
        ref.watch(activeLocationProvider).value ?? GeoLocation.hyderabad;
    final selectedDate = ref.watch(selectedDateProvider);
    final (viewYear, viewMonth) = ref.watch(calendarViewMonthProvider);
    final pureTe = mode == LanguageDisplayMode.telugu;

    final stepperLabel = _yearMode
        ? '$viewYear'
        : pureTe
            ? '${PanchangamFormatters.monthsTe[viewMonth - 1]} $viewYear'
            : '${PanchangamFormatters.monthsShortEn[viewMonth - 1]} $viewYear';

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final isDesktopToolbar = w >= 760;
        final headerPad = _responsivePagePadding(w, top: 8, bottom: 6);
        final bodyPad = _responsivePagePadding(w, top: 2, bottom: 24);

        final modeSegmented = SegmentedButton<bool>(
          showSelectedIcon: false,
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: isDesktopToolbar ? 12 : 8),
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          segments: [
            ButtonSegment<bool>(
              value: false,
              label: Text(pureTe ? 'నెల' : 'Month'),
            ),
            ButtonSegment<bool>(
              value: true,
              label: Text(pureTe ? 'సం.' : 'Year'),
            ),
          ],
          selected: {_yearMode},
          onSelectionChanged: (s) {
            HapticFeedback.selectionClick();
            setState(() => _yearMode = s.first);
          },
        );

        final stepperControls = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CompactStepIconButton(
              icon: Icons.chevron_left_rounded,
              tooltip: _yearMode
                  ? (pureTe ? 'మునుపటి సంవత్సరం' : 'Previous Year')
                  : (pureTe ? 'మునుపటి నెల' : 'Previous Month'),
              onPressed: () => _yearMode ? _stepYear(-1) : _stepMonth(-1),
            ),
            const SizedBox(width: 4),
            InkWell(
              borderRadius: BorderRadius.circular(PanchangamRadii.sm),
              onTap: () => _goToDateDialog(viewYear, viewMonth),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Text(
                  stepperLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: PanchangamTypography.tabular,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            _CompactStepIconButton(
              icon: Icons.chevron_right_rounded,
              tooltip: _yearMode
                  ? (pureTe ? 'తదుపరి సంవత్సరం' : 'Next Year')
                  : (pureTe ? 'తదుపరి నెల' : 'Next Month'),
              onPressed: () => _yearMode ? _stepYear(1) : _stepMonth(1),
            ),
          ],
        );

        final goToDateButton = isDesktopToolbar
            ? FilledButton.tonalIcon(
                key: const Key('calendar_goto_date_button'),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => _goToDateDialog(viewYear, viewMonth),
                icon: const Icon(Icons.event_available_rounded, size: 17),
                label: Text(pureTe ? 'తేదీకి వెళ్ళండి' : 'Go to Date'),
              )
            : IconButton(
                key: const Key('calendar_goto_date_button'),
                tooltip: pureTe ? 'తేదీకి వెళ్ళండి' : 'Go to Date',
                onPressed: () => _goToDateDialog(viewYear, viewMonth),
                style: IconButton.styleFrom(
                  backgroundColor: cs.surfaceContainerHigh,
                  foregroundColor: cs.primary,
                  minimumSize: const Size(40, 40),
                ),
                icon: const Icon(Icons.event_available_rounded, size: 19),
              );

        return Column(
          children: [
            // Unified compact single-row toolbar on BOTH mobile & desktop!
            Padding(
              padding: headerPad,
              child: isDesktopToolbar
                  ? Row(
                      children: [
                        Text(
                          PanchangamFormatters.primaryText(
                            'పంచాంగ క్యాలెండర్',
                            'Panchangam Calendar',
                            mode,
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Center(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 6,
                              children: [
                                modeSegmented,
                                stepperControls,
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        goToDateButton,
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: stepperControls,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        modeSegmented,
                        const SizedBox(width: 6),
                        goToDateButton,
                      ],
                    ),
            ),
            Expanded(
              child: _yearMode
                  ? _YearOverviewGrid(
                      year: viewYear,
                      mode: mode,
                      padding: bodyPad,
                      onSelectMonth: (m) {
                        HapticFeedback.selectionClick();
                        ref
                            .read(calendarViewMonthProvider.notifier)
                            .setYearMonth(viewYear, m);
                        setState(() => _yearMode = false);
                      },
                    )
                  : EdgeSafeSwipeDetector(
                      enabled: !_yearMode,
                      onSwipeLeft: () => _stepMonth(1),
                      onSwipeRight: () => _stepMonth(-1),
                      child: _MonthCalendarBody(
                        year: viewYear,
                        month: viewMonth,
                        mode: mode,
                        use24h: use24h,
                        timezoneId: loc.timezoneId,
                        selectedDate: selectedDate,
                        padding: bodyPad,
                        viewportWidth: w - bodyPad.horizontal,
                        onTapDay: _openDay,
                        cs: cs,
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _CompactStepIconButton extends StatelessWidget {
  const _CompactStepIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: cs.surfaceContainerHigh,
        foregroundColor: cs.onSurface,
        minimumSize: const Size(40, 40),
        padding: EdgeInsets.zero,
      ),
      icon: Icon(icon, size: 22),
    );
  }
}

class _MonthCalendarBody extends ConsumerWidget {
  const _MonthCalendarBody({
    required this.year,
    required this.month,
    required this.mode,
    required this.use24h,
    required this.timezoneId,
    required this.selectedDate,
    required this.padding,
    required this.viewportWidth,
    required this.onTapDay,
    required this.cs,
  });

  final int year;
  final int month;
  final LanguageDisplayMode mode;
  final bool use24h;
  final String timezoneId;
  final DateTime selectedDate;
  final EdgeInsets padding;
  final double viewportWidth;
  final ValueChanged<DateTime> onTapDay;
  final ColorScheme cs;

  static String _masaLabel(int idx, bool adhika, LanguageDisplayMode mode) {
    final m = TeluguMasterData.teluguMonths[(idx - 1).clamp(0, 11)];
    if (mode == LanguageDisplayMode.english) {
      final stem =
          m.$2.endsWith('m') ? m.$2.substring(0, m.$2.length - 1) : m.$2;
      return adhika ? 'Adhika $stem' : stem;
    }
    final stem = m.$1.endsWith('ం') ? m.$1.substring(0, m.$1.length - 1) : m.$1;
    return adhika ? 'అధిక $stem' : stem;
  }

  static String _shortMasaTagTe(int idx, bool adhika) {
    const shortTe = [
      'చైత్ర',
      'వైశాఖ',
      'జ్యేష్ఠ',
      'ఆషాఢ',
      'శ్రావణ',
      'భాద్ర',
      'ఆశ్వ',
      'కార్తీక',
      'మార్గ',
      'పుష్య',
      'మాఘ',
      'ఫాల్గుణ',
    ];
    final base = shortTe[(idx - 1).clamp(0, 11)];
    return adhika ? 'అ.$base' : base;
  }

  /// Deduplicates spanning Pournami across two consecutive calendar days so
  /// only the primary observance/Udaya day displays the Full Moon badge.
  static bool _isPrimaryPournami(List<MonthlyDaySummary> list, int idx) {
    final s = list[idx];
    if (!s.isPournami) return false;
    final hasUdaya = s.udayaTithiTe.contains('పౌర్ణమి') ||
        s.udayaTithiEn.toLowerCase().contains('pournami');
    if (hasUdaya) return true;
    final prevAlso = idx > 0 && list[idx - 1].isPournami;
    final nextAlso = idx + 1 < list.length && list[idx + 1].isPournami;
    if (nextAlso) return false; // Next day holds the primary Udaya Pournami
    if (prevAlso) return false; // Previous day already held it
    return true;
  }

  /// Deduplicates spanning Amavasya across two consecutive calendar days so
  /// only the primary observance/Udaya day displays the New Moon badge.
  static bool _isPrimaryAmavasya(List<MonthlyDaySummary> list, int idx) {
    final s = list[idx];
    if (!s.isAmavasya) return false;
    final hasUdaya = s.udayaTithiTe.contains('అమావాస్య') ||
        s.udayaTithiEn.toLowerCase().contains('amavasya');
    if (hasUdaya) return true;
    final prevAlso = idx > 0 && list[idx - 1].isAmavasya;
    final nextAlso = idx + 1 < list.length && list[idx + 1].isAmavasya;
    if (nextAlso) return false;
    if (prevAlso) return false;
    return true;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summariesAsync = ref.watch(monthSummariesProvider((year, month)));
    final pureTe = mode == LanguageDisplayMode.telugu;
    final pc = context.panchangamColors;

    return summariesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(
          pureTe ? 'నెల వివరాలు లోడ్ కాలేదు: $e' : 'Error loading month: $e',
        ),
      ),
      data: (summaries) {
        if (summaries.isEmpty) return const SizedBox.shrink();

        final showSidebarBeside = viewportWidth >= 1200;
        final isSingleRowBanner = viewportWidth >= 760;
        final gridAreaWidth =
            showSidebarBeside ? viewportWidth * 0.73 - 14 : viewportWidth;
        final approxCellWidth = (gridAreaWidth - 24) / 7.0;
        final isRichDesktopCell = approxCellWidth >= 88;
        final isWideWebCell = approxCellWidth >= 135;

        final firstDay = DateTime.utc(year, month, 1);
        final leadingBlanks = firstDay.weekday % 7; // Sun=0..Sat=6
        final totalCells = leadingBlanks + summaries.length;

        final dFirst = summaries.first;
        final dLast = summaries.last;
        final firstMasa =
            _masaLabel(dFirst.teluguMonthIndex, dFirst.isAdhikaMasam, mode);
        final lastMasa =
            _masaLabel(dLast.teluguMonthIndex, dLast.isAdhikaMasam, mode);

        final bannerSubtitle = mode == LanguageDisplayMode.english
            ? 'Sri ${dFirst.samvatsaraEn} · '
                '$firstMasa ${dFirst.pakshaEn} ${dFirst.udayaTithiEn} → '
                '$lastMasa ${dLast.pakshaEn} ${dLast.udayaTithiEn}'
            : 'శ్రీ ${dFirst.samvatsaraTe} · '
                '$firstMasa ${dFirst.pakshaAbbrevTe}${dFirst.udayaTithiTe} – '
                '$lastMasa ${dLast.pakshaAbbrevTe}${dLast.udayaTithiTe}';

        final bannerTitle = switch (mode) {
          LanguageDisplayMode.telugu =>
            '${PanchangamFormatters.monthsTe[month - 1]} $year',
          LanguageDisplayMode.english =>
            '${PanchangamFormatters.monthsEn[month - 1].toUpperCase()} $year',
          LanguageDisplayMode.bilingual =>
            '${PanchangamFormatters.monthsTe[month - 1]} · ${PanchangamFormatters.monthsEn[month - 1].toUpperCase()} $year',
        };

        final gridWidget = _buildWallCalendarGrid(
          context: context,
          summaries: summaries,
          leadingBlanks: leadingBlanks,
          totalCells: totalCells,
          isRichDesktopCell: isRichDesktopCell,
          isWideWebCell: isWideWebCell,
        );

        final companionWidget = _WallCalendarCompanionPanels(
          summaries: summaries,
          mode: mode,
          use24h: use24h,
          timezoneId: timezoneId,
          isWideWeb: isWideWebCell,
          onTapDay: onTapDay,
        );

        return ListView(
          key: const PageStorageKey<String>('calendar_month_scroll'),
          padding: padding,
          children: [
            // Compact Samvatsaram & Telugu Masam Banner
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSingleRowBanner ? 18 : 14,
                vertical: isSingleRowBanner ? 10 : 9,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PanchangamRadii.md),
                gradient: LinearGradient(
                  colors: pc.heroGradient,
                ),
                border: Border.all(
                  color: pc.heroBorder.withValues(alpha: 0.45),
                  width: 1,
                ),
              ),
              child: isSingleRowBanner
                  ? Row(
                      children: [
                        Text(
                          bannerTitle,
                          style: TextStyle(
                            color: pc.heroGold,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                            height: 1.25,
                            fontFeatures: PanchangamTypography.tabular,
                          ),
                        ),
                        Container(
                          width: 1.5,
                          height: 18,
                          margin: const EdgeInsets.symmetric(horizontal: 14),
                          color: pc.heroGold.withValues(alpha: 0.4),
                        ),
                        Expanded(
                          child: Text(
                            bannerSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFFBEB),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 15,
                          color: pc.heroGold,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            bannerSubtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFFBEB),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.32,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            if (showSidebarBeside)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 27, child: gridWidget),
                  const SizedBox(width: 14),
                  Expanded(flex: 10, child: companionWidget),
                ],
              )
            else ...[
              gridWidget,
              const SizedBox(height: 14),
              companionWidget,
            ],
          ],
        );
      },
    );
  }

  Widget _buildWallCalendarGrid({
    required BuildContext context,
    required List<MonthlyDaySummary> summaries,
    required int leadingBlanks,
    required int totalCells,
    required bool isRichDesktopCell,
    required bool isWideWebCell,
  }) {
    const weekFullTe = ['ఆది', 'సోమ', 'మంగళ', 'బుధ', 'గురు', 'శుక్ర', 'శని'];
    const weekShortTe = ['ఆ', 'సో', 'మం', 'బు', 'గు', 'శు', 'శ'];
    const weekEn = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pc = context.panchangamColors;
    final now = DateTime.now();
    final aspectRatio = isWideWebCell
        ? 1.12
        : isRichDesktopCell
            ? 0.96
            : 0.68;

    return Column(
      children: [
        // Crisp Weekday Header Strip
        ClipRRect(
          borderRadius: BorderRadius.circular(PanchangamRadii.sm),
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: isWideWebCell ? 10 : 7,
                    ),
                    decoration: BoxDecoration(
                      color: i == 0
                          ? (isDark
                              ? const Color(0xFF8C2121)
                              : const Color(0xFFB42318))
                          : (isDark
                              ? const Color(0xFF1D2847)
                              : const Color(0xFF1C284C)),
                      border: i > 0
                          ? Border(
                              left: BorderSide(
                                color: Colors.white.withValues(alpha: 0.12),
                                width: 1,
                              ),
                            )
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        switch (mode) {
                          LanguageDisplayMode.english => weekEn[i],
                          LanguageDisplayMode.telugu =>
                            isRichDesktopCell ? weekFullTe[i] : weekShortTe[i],
                          LanguageDisplayMode.bilingual => isRichDesktopCell
                              ? '${weekFullTe[i]} · ${weekEn[i]}'
                              : '${weekShortTe[i]}\n${weekEn[i]}',
                        },
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isWideWebCell
                              ? 14.5
                              : isRichDesktopCell
                                  ? 13
                                  : 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.25,
                          color: i == 0
                              ? Colors.white
                              : pc.heroGold,
                          height: 1.22,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: isRichDesktopCell ? 5 : 4,
            crossAxisSpacing: isRichDesktopCell ? 5 : 4,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, idx) {
            if (idx < leadingBlanks) {
              return Container(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(PanchangamRadii.xs),
                ),
              );
            }
            final sIdx = idx - leadingBlanks;
            final s = summaries[sIdx];
            final prevMasa =
                sIdx > 0 ? summaries[sIdx - 1].teluguMonthIndex : -1;
            final showMasaTag = sIdx == 0 || s.teluguMonthIndex != prevMasa;

            final isSelected = s.date.year == selectedDate.year &&
                s.date.month == selectedDate.month &&
                s.date.day == selectedDate.day;
            final isToday = s.date.year == now.year &&
                s.date.month == now.month &&
                s.date.day == now.day;

            return _WallCalendarDayCell(
              summary: s,
              mode: mode,
              use24h: use24h,
              timezoneId: timezoneId,
              isRichDesktop: isRichDesktopCell,
              isWideWeb: isWideWebCell,
              showMasaTag: showMasaTag,
              masaShortTagTe:
                  _shortMasaTagTe(s.teluguMonthIndex, s.isAdhikaMasam),
              showPournamiDisc: _isPrimaryPournami(summaries, sIdx),
              showAmavasyaDisc: _isPrimaryAmavasya(summaries, sIdx),
              isSelected: isSelected,
              isToday: isToday,
              onTap: () => onTapDay(s.date),
            );
          },
        ),
        const SizedBox(height: 10),
        // Full-width compact legend bar with vector Moon discs
        PanchangamCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          radius: PanchangamRadii.md,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendVectorItem(
                icon: const LunarDiscIcon.pournami(size: 11),
                label: mode == LanguageDisplayMode.telugu ? 'పౌర్ణమి' : 'Pournami',
              ),
              _LegendVectorItem(
                icon: const LunarDiscIcon.amavasya(size: 11),
                label:
                    mode == LanguageDisplayMode.telugu ? 'అమావాస్య' : 'Amavasya',
              ),
              _LegendItem(
                color: pc.festivalDot,
                label:
                    mode == LanguageDisplayMode.telugu ? 'పండుగ' : 'Festival',
              ),
              _LegendItem(
                color: pc.nationalFg,
                label: mode == LanguageDisplayMode.telugu
                    ? 'జాతీయ సెలవు'
                    : 'National',
              ),
              _LegendItem(
                color: pc.stateFg,
                label: mode == LanguageDisplayMode.telugu
                    ? 'రాష్ట్ర సెలవు'
                    : 'TG / AP',
              ),
              _LegendItem(
                color: PanchangamTheme.turmericGold,
                label: mode == LanguageDisplayMode.telugu
                    ? 'సంక్రమణం'
                    : 'Sankramana',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WallCalendarDayCell extends StatelessWidget {
  const _WallCalendarDayCell({
    required this.summary,
    required this.mode,
    required this.use24h,
    required this.timezoneId,
    required this.isRichDesktop,
    required this.isWideWeb,
    required this.showMasaTag,
    required this.masaShortTagTe,
    required this.showPournamiDisc,
    required this.showAmavasyaDisc,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final MonthlyDaySummary summary;
  final LanguageDisplayMode mode;
  final bool use24h;
  final String timezoneId;
  final bool isRichDesktop;
  final bool isWideWeb;
  final bool showMasaTag;
  final String masaShortTagTe;
  final bool showPournamiDisc;
  final bool showAmavasyaDisc;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  String _cleanShortName(String raw) {
    final idx = raw.indexOf('(');
    return (idx > 0 ? raw.substring(0, idx) : raw).trim();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.panchangamColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = summary;
    final isRedDay = s.date.weekday == DateTime.sunday ||
        s.hasNationalHoliday ||
        s.hasFestival;

    // Restrained, balanced Light & Dark cell surface — no glaring solid yellow block!
    final bgColor = isSelected
        ? cs.primary.withValues(alpha: isDark ? 0.20 : 0.12)
        : isToday
            ? pc.todayFill
            : cs.surfaceContainerLow;

    final borderColor = isSelected
        ? cs.primary
        : isToday
            ? pc.todayRing
            : cs.outlineVariant.withValues(alpha: 0.72);

    final dateNumColor = isRedDay
        ? pc.sundayAccent
        : (isDark ? const Color(0xFFE6ECF8) : const Color(0xFF1A2954));

    final detailPrimaryColor = cs.onSurface;
    final detailSecondaryColor = cs.onSurfaceVariant;

    // Format Tithi & Nakshatra strings
    final tithiBase = mode == LanguageDisplayMode.english
        ? _cleanShortName(s.udayaTithiEn)
        : _cleanShortName(s.udayaTithiTe);
    final tithiWithPaksha = (s.isPournami || s.isAmavasya)
        ? tithiBase
        : mode == LanguageDisplayMode.english
            ? '${s.pakshaEn.isNotEmpty ? s.pakshaEn[0] : ''}.$tithiBase'
            : '${s.pakshaAbbrevTe}$tithiBase';

    final tithiEndStr = s.udayaTithiEndUtc != null
        ? PanchangamFormatters.formatWallCalendarTime(
            s.udayaTithiEndUtc!,
            timezoneId: timezoneId,
            use24h: use24h,
            mode: mode,
          )
        : '';

    final nakBase = mode == LanguageDisplayMode.english
        ? _cleanShortName(s.udayaNakshatraEn)
        : _cleanShortName(s.udayaNakshatraTe);
    final nakEndStr = s.udayaNakshatraEndUtc != null
        ? PanchangamFormatters.formatWallCalendarTime(
            s.udayaNakshatraEndUtc!,
            timezoneId: timezoneId,
            use24h: use24h,
            mode: mode,
          )
        : '';

    String varjyamLine = '';
    if (isRichDesktop) {
      if (s.varjyamStartUtc != null && s.varjyamEndUtc != null) {
        final vs = PanchangamFormatters.formatWallCalendarTime(
          s.varjyamStartUtc!,
          timezoneId: timezoneId,
          use24h: use24h,
          mode: mode,
        );
        final ve = PanchangamFormatters.formatWallCalendarTime(
          s.varjyamEndUtc!,
          timezoneId: timezoneId,
          use24h: use24h,
          mode: mode,
          showKalaPrefix: false,
        );
        varjyamLine =
            mode == LanguageDisplayMode.english ? 'V: $vs–$ve' : 'వ. $vs–$ve';
      } else {
        varjyamLine =
            mode == LanguageDisplayMode.english ? 'No Varjyam' : 'వర్జ్యము లేదు';
      }
    }

    final festName = mode == LanguageDisplayMode.english
        ? s.primaryFestivalEn
        : s.primaryFestivalTe;

    final cellRadius =
        isRichDesktop ? PanchangamRadii.sm : PanchangamRadii.xs + 2;

    return InkWell(
      key: Key('cal_day_${s.date.year}_${s.date.month}_${s.date.day}'),
      borderRadius: BorderRadius.circular(cellRadius),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          isRichDesktop ? 8 : 3.5,
          isRichDesktop ? 6 : 4,
          isRichDesktop ? 8 : 3.5,
          isRichDesktop ? 6 : 4,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(cellRadius),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.8 : (isToday ? 1.5 : 1.0),
          ),
        ),
        child: isRichDesktop
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top row: Masa Tag / Dots (left) + Big Date Number + Vector Moon Disc (right)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showMasaTag)
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              mode == LanguageDisplayMode.english
                                  ? TeluguMasterData
                                      .teluguMonths[
                                          (s.teluguMonthIndex - 1).clamp(0, 11)]
                                      .$2
                                      .substring(0, 4)
                                  : masaShortTagTe,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isWideWeb ? 12 : 10.5,
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
                              ),
                            ),
                          ),
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (s.hasNationalHoliday)
                              _CalDot(color: pc.nationalFg),
                            if (s.hasStateHoliday) _CalDot(color: pc.stateFg),
                            if (s.hasSankramana)
                              const _CalDot(color: PanchangamTheme.turmericGold),
                          ],
                        ),
                      const SizedBox(width: 4),
                      const Spacer(),
                      if (showPournamiDisc)
                        Padding(
                          padding: const EdgeInsets.only(top: 5, right: 5),
                          child: LunarDiscIcon.pournami(
                            size: isWideWeb ? 15 : 13,
                          ),
                        )
                      else if (showAmavasyaDisc)
                        Padding(
                          padding: const EdgeInsets.only(top: 5, right: 5),
                          child: LunarDiscIcon.amavasya(
                            size: isWideWeb ? 15 : 13,
                          ),
                        ),
                      Container(
                        padding: isSelected
                            ? const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              )
                            : EdgeInsets.zero,
                        decoration: isSelected
                            ? BoxDecoration(
                                color: cs.primary,
                                borderRadius: BorderRadius.circular(8),
                              )
                            : null,
                        child: Text(
                          '${s.date.day}',
                          style: TextStyle(
                            fontSize: isWideWeb ? 28 : 24,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? cs.onPrimary : dateNumColor,
                            fontFeatures: PanchangamTypography.tabular,
                            height: 1.05,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    '$tithiWithPaksha $tithiEndStr'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isWideWeb ? 14 : 12.5,
                      fontWeight: FontWeight.w700,
                      color: detailPrimaryColor,
                      fontFeatures: PanchangamTypography.tabular,
                      height: 1.28,
                    ),
                  ),
                  Text(
                    '$nakBase $nakEndStr'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isWideWeb ? 13 : 11.5,
                      fontWeight: FontWeight.w500,
                      color: detailSecondaryColor,
                      fontFeatures: PanchangamTypography.tabular,
                      height: 1.28,
                    ),
                  ),
                  if (festName != null && festName.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        festName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isWideWeb ? 12.5 : 11,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                          height: 1.25,
                        ),
                      ),
                    )
                  else
                    Text(
                      varjyamLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isWideWeb ? 12 : 10.5,
                        fontWeight: FontWeight.w500,
                        color: detailSecondaryColor.withValues(alpha: 0.92),
                        fontFeatures: PanchangamTypography.tabular,
                        height: 1.25,
                      ),
                    ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Container(
                          padding: isSelected
                              ? const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                )
                              : EdgeInsets.zero,
                          decoration: isSelected
                              ? BoxDecoration(
                                  color: cs.primary,
                                  borderRadius: BorderRadius.circular(6),
                                )
                              : null,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${s.date.day}',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: isSelected ? cs.onPrimary : dateNumColor,
                                fontFeatures: PanchangamTypography.tabular,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (showPournamiDisc)
                        const LunarDiscIcon.pournami(size: 11)
                      else if (showAmavasyaDisc)
                        const LunarDiscIcon.amavasya(size: 11),
                    ],
                  ),
                  Text(
                    s.udayaTithiAbbrevTe,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: detailPrimaryColor,
                      height: 1.18,
                    ),
                  ),
                  if (nakBase.isNotEmpty)
                    Text(
                      nakBase,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        color: detailSecondaryColor,
                        height: 1.18,
                      ),
                    ),
                  SizedBox(
                    height: 6,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (s.hasFestival) _CalDot(color: pc.festivalDot),
                        if (s.hasNationalHoliday) _CalDot(color: pc.nationalFg),
                        if (s.hasStateHoliday) _CalDot(color: pc.stateFg),
                        if (s.hasSankramana)
                          const _CalDot(color: PanchangamTheme.turmericGold),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Authentic Telugu Wall-Calendar Companion Panels:
/// 1. Monthly Festivals & Deduplicated Pournami / Amavasya / Sankramanas
/// 2. Sunrise & Sunset Reference Table (1st, 11th, 21st, Last day)
/// 3. Weekly Rahu Kalam Standard Strip
class _WallCalendarCompanionPanels extends StatelessWidget {
  const _WallCalendarCompanionPanels({
    required this.summaries,
    required this.mode,
    required this.use24h,
    required this.timezoneId,
    required this.isWideWeb,
    required this.onTapDay,
  });

  final List<MonthlyDaySummary> summaries;
  final LanguageDisplayMode mode;
  final bool use24h;
  final String timezoneId;
  final bool isWideWeb;
  final ValueChanged<DateTime> onTapDay;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pureTe = mode == LanguageDisplayMode.telugu;
    final panelBodyStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: isWideWeb ? 13.5 : 12.5,
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
          fontFeatures: PanchangamTypography.tabular,
        );
    final panelSubStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: isWideWeb ? 13.5 : 12,
          color: cs.onSurfaceVariant,
          fontFeatures: PanchangamTypography.tabular,
        );

    // Collect notable days with deduplicated primary Pournami/Amavasya!
    final notableEntries = <(MonthlyDaySummary, bool, bool)>[];
    for (var i = 0; i < summaries.length; i++) {
      final s = summaries[i];
      final primaryP = _MonthCalendarBody._isPrimaryPournami(summaries, i);
      final primaryA = _MonthCalendarBody._isPrimaryAmavasya(summaries, i);
      if (s.allFestivalsTe.isNotEmpty ||
          s.hasSankramana ||
          primaryP ||
          primaryA) {
        notableEntries.add((s, primaryP, primaryA));
      }
    }

    final sampleIndices = <int>{
      0,
      if (summaries.length > 10) 10,
      if (summaries.length > 20) 20,
      summaries.length - 1,
    }.toList()
      ..sort();

    return Column(
      children: [
        // 1. Festivals & Special Days of the Month
        PanchangamCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PanchangamSectionHeader(
                icon: Icons.celebration_rounded,
                title: PanchangamFormatters.primaryText(
                  'ఈ నెల పండుగలు & విశేషాలు',
                  'Festivals & Notable Days',
                  mode,
                ),
              ),
              const Divider(height: 18),
              for (final entry in notableEntries)
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onTapDay(entry.$1.date),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: isWideWeb ? 32 : 28,
                          height: isWideWeb ? 26 : 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            '${entry.$1.date.day}',
                            style: TextStyle(
                              fontSize: isWideWeb ? 13.5 : 12,
                              fontWeight: FontWeight.w800,
                              color: cs.onPrimaryContainer,
                              fontFeatures: PanchangamTypography.tabular,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (entry.$2) ...[
                          const LunarDiscIcon.pournami(size: 12),
                          const SizedBox(width: 6),
                        ] else if (entry.$3) ...[
                          const LunarDiscIcon.amavasya(size: 12),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            _describeNotableDay(entry.$1, entry.$2, entry.$3),
                            style: panelBodyStyle,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: cs.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // 2. Sunrise & Sunset Table
        PanchangamCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PanchangamSectionHeader(
                icon: Icons.wb_twilight_rounded,
                title: PanchangamFormatters.primaryText(
                  'సూర్యోదయ – సూర్యాస్తమయ పట్టిక',
                  'Sunrise & Sunset Table',
                  mode,
                ),
              ),
              const Divider(height: 18),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      pureTe ? 'తేది' : 'Date',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: isWideWeb ? 13 : 11.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      pureTe ? 'సూర్యోదయం' : 'Sunrise',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: isWideWeb ? 13 : 11.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      pureTe ? 'సూర్యాస్తమయం' : 'Sunset',
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: isWideWeb ? 13 : 11.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final i in sampleIndices)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          '${summaries[i].date.day}',
                          style: panelBodyStyle?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          summaries[i].sunriseUtc != null
                              ? PanchangamFormatters.formatTime(
                                  summaries[i].sunriseUtc!,
                                  timezoneId: timezoneId,
                                  use24h: use24h,
                                  mode: mode,
                                )
                              : '—',
                          style: panelBodyStyle,
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          summaries[i].sunsetUtc != null
                              ? PanchangamFormatters.formatTime(
                                  summaries[i].sunsetUtc!,
                                  timezoneId: timezoneId,
                                  use24h: use24h,
                                  mode: mode,
                                )
                              : '—',
                          textAlign: TextAlign.end,
                          style: panelBodyStyle,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // 3. Standard Weekday Rahu Kalam Guide
        PanchangamCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PanchangamSectionHeader(
                icon: Icons.schedule_rounded,
                title: PanchangamFormatters.primaryText(
                  'వారపు రాహుకాలం సూచిక (సగటు)',
                  'Weekly Rahu Kalam Guide',
                  mode,
                ),
              ),
              const Divider(height: 18),
              for (final row in const [
                ('ఆదివారం', 'Sunday', 'సా. 4:30 – 6:00', '04:30 PM – 06:00 PM'),
                ('సోమవారం', 'Monday', 'ఉ. 7:30 – 9:00', '07:30 AM – 09:00 AM'),
                ('మంగళవారం', 'Tuesday', 'మ. 3:00 – 4:30', '03:00 PM – 04:30 PM'),
                ('బుధవారం', 'Wednesday', 'మ. 12:00 – 1:30', '12:00 PM – 01:30 PM'),
                ('గురువారం', 'Thursday', 'మ. 1:30 – 3:00', '01:30 PM – 03:00 PM'),
                ('శుక్రవారం', 'Friday', 'ఉ. 10:30 – 12:00', '10:30 AM – 12:00 PM'),
                ('శనివారం', 'Saturday', 'ఉ. 9:00 – 10:30', '09:00 AM – 10:30 AM'),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3.5),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          mode == LanguageDisplayMode.english ? row.$2 : row.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: panelBodyStyle?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 6,
                        child: Text(
                          mode == LanguageDisplayMode.english ? row.$4 : row.$3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: panelSubStyle,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _describeNotableDay(
    MonthlyDaySummary s,
    bool primaryPournami,
    bool primaryAmavasya,
  ) {
    final items = <String>[];
    if (mode == LanguageDisplayMode.english) {
      items.addAll(s.allFestivalsEn);
      if (s.hasSankramana && s.sankramanaNameEn != null) {
        items.add(s.sankramanaNameEn!);
      }
      if (items.isEmpty && primaryPournami) items.add('Pournami');
      if (items.isEmpty && primaryAmavasya) items.add('Amavasya');
    } else {
      items.addAll(s.allFestivalsTe);
      if (s.hasSankramana && s.sankramanaNameTe != null) {
        items.add(s.sankramanaNameTe!);
      }
      if (items.isEmpty && primaryPournami) items.add('పౌర్ణమి');
      if (items.isEmpty && primaryAmavasya) items.add('అమావాస్య');
    }
    return items.join(' · ');
  }
}

class _YearOverviewGrid extends StatelessWidget {
  const _YearOverviewGrid({
    required this.year,
    required this.mode,
    required this.padding,
    required this.onSelectMonth,
  });

  final int year;
  final LanguageDisplayMode mode;
  final EdgeInsets padding;
  final ValueChanged<int> onSelectMonth;

  // Approximate traditional Telugu lunar month span corresponding to each Gregorian month.
  static const _masaHintsTe = [
    'పుష్య – మాఘ',
    'మాఘ – ఫాల్గుణ',
    'ఫాల్గుణ – చైత్ర',
    'చైత్ర – వైశాఖ',
    'వైశాఖ – జ్యేష్ఠ',
    'జ్యేష్ఠ – ఆషాఢ',
    'ఆషాఢ – శ్రావణ',
    'శ్రావణ – భాద్రపద',
    'భాద్రపద – ఆశ్వయుజ',
    'ఆశ్వయుజ – కార్తీక',
    'కార్తీక – మార్గశిర',
    'మార్గశిర – పుష్య',
  ];

  static const _masaHintsEn = [
    'Pushya – Magha',
    'Magha – Phalguna',
    'Phalguna – Chaitra',
    'Chaitra – Vaishakha',
    'Vaishakha – Jyeshtha',
    'Jyeshtha – Ashadha',
    'Ashadha – Shravana',
    'Shravana – Bhadrapada',
    'Bhadrapada – Ashwayuja',
    'Ashwayuja – Kartika',
    'Kartika – Margasira',
    'Margasira – Pushya',
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.panchangamColors;
    final now = DateTime.now();
    final pureTe = mode == LanguageDisplayMode.telugu;

    return GridView.builder(
      padding: padding,
      itemCount: 12,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 170,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.08,
      ),
      itemBuilder: (context, idx) {
        final m = idx + 1;
        final isCurrent = year == now.year && m == now.month;
        final daysInMonth = DateTime.utc(year, m + 1, 0).day;
        final masaHint = mode == LanguageDisplayMode.english
            ? _masaHintsEn[idx]
            : _masaHintsTe[idx];
        final monthTitle = switch (mode) {
          LanguageDisplayMode.telugu => PanchangamFormatters.monthsTe[idx],
          LanguageDisplayMode.english => PanchangamFormatters.monthsEn[idx],
          LanguageDisplayMode.bilingual => PanchangamFormatters.monthsTe[idx],
        };
        final monthSub = mode == LanguageDisplayMode.bilingual
            ? PanchangamFormatters.monthsShortEn[idx]
            : (pureTe ? '$daysInMonth ది.' : '$daysInMonth days');

        return InkWell(
          borderRadius: BorderRadius.circular(PanchangamRadii.md),
          onTap: () => onSelectMonth(m),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isCurrent ? pc.todayFill : cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(PanchangamRadii.md),
              border: Border.all(
                color: isCurrent ? cs.primary : cs.outlineVariant,
                width: isCurrent ? 1.6 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? cs.primary
                            : cs.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$m',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isCurrent ? cs.onPrimary : cs.onSurface,
                          fontFeatures: PanchangamTypography.tabular,
                        ),
                      ),
                    ),
                    Text(
                      monthSub,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                        fontFeatures: PanchangamTypography.tabular,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      monthTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      masaHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurfaceVariant,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CalDot extends StatelessWidget {
  const _CalDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      margin: const EdgeInsets.symmetric(horizontal: 1.2),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _LegendVectorItem extends StatelessWidget {
  const _LegendVectorItem({required this.icon, required this.label});
  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
