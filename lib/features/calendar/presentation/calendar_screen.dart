import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation/data/telugu_master_data.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../../domain/entities/geo_location.dart';
import '../../../domain/entities/panchangam_entities.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Monthly & Yearly Telugu Panchangam Wall-Calendar Screen ("క్యాలెండర్ / Calendar" tab).
///
/// Designed after authentic printed Telugu Panchangam wall calendars:
/// - Full-bleed edge-to-edge scrolling (scrollbar at right edge; wheel works everywhere)
/// - Rich traditional header banner showing Samvatsaram & Telugu Masam span
/// - High-legibility day cells showing large bold date, Masam transition tag,
///   Pournami/Amavasya symbol, Tithi + end time, Nakshatra + end time,
///   Varjyam window, and festival highlight
/// - Companion panels for Monthly Festivals, Sunrise/Sunset table (1, 11, 21, end),
///   and Weekday Rahu Kalam / Yamagandam reference
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  bool _yearMode = false;
  late int _viewYear;
  late int _viewMonth;

  @override
  void initState() {
    super.initState();
    final sel = ref.read(selectedDateProvider);
    _viewYear = sel.year;
    _viewMonth = sel.month;
  }

  void _stepMonth(int delta) {
    final dt = DateTime.utc(_viewYear, _viewMonth + delta, 1);
    final clampedYear = dt.year.clamp(1850, 2149);
    setState(() {
      _viewYear = clampedYear;
      _viewMonth = dt.month;
    });
  }

  void _stepYear(int delta) {
    setState(() {
      _viewYear = (_viewYear + delta).clamp(1850, 2149);
    });
  }

  Future<void> _goToDateDialog() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_viewYear, _viewMonth, 1),
      firstDate: DateTime(1850, 1, 1),
      lastDate: DateTime(2149, 12, 31),
    );
    if (picked != null) {
      setState(() {
        _viewYear = picked.year;
        _viewMonth = picked.month;
        _yearMode = false;
      });
      ref.read(selectedDateProvider.notifier).setDate(picked);
      ref.read(activeTabProvider.notifier).setTab(0);
    }
  }

  void _openDay(DateTime date) {
    ref.read(selectedDateProvider.notifier).setDate(date);
    ref.read(activeTabProvider.notifier).setTab(0);
  }

  static EdgeInsets _responsivePagePadding(double viewportWidth,
      {double top = 8, double bottom = 28}) {
    const maxContent = 1720.0;
    final basePad = viewportWidth >= 1200
        ? 24.0
        : viewportWidth >= 760
            ? 18.0
            : 10.0;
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
    final pureTe = mode == LanguageDisplayMode.telugu;

    final stepperLabel = _yearMode
        ? '$_viewYear'
        : pureTe
            ? '${PanchangamFormatters.monthsTe[_viewMonth - 1]} $_viewYear'
            : '${PanchangamFormatters.monthsShortEn[_viewMonth - 1]} $_viewYear';

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final headerPad = _responsivePagePadding(w, top: 10, bottom: 8);
        final bodyPad = _responsivePagePadding(w, top: 4, bottom: 28);

        return Column(
          children: [
            Padding(
              padding: headerPad,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          PanchangamFormatters.primaryText(
                            'పంచాంగ క్యాలెండర్',
                            'Panchangam Calendar',
                            mode,
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      FilledButton.tonalIcon(
                        key: const Key('calendar_goto_date_button'),
                        onPressed: _goToDateDialog,
                        icon:
                            const Icon(Icons.event_available_rounded, size: 17),
                        label: Text(
                          pureTe ? 'తేదీకి వెళ్ళండి' : 'Go to Date',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment<bool>(
                            value: false,
                            label: Text(pureTe ? 'నెల' : 'Month'),
                            icon: const Icon(Icons.calendar_view_month_rounded,
                                size: 16),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            label: Text(pureTe ? 'సంవత్సరం' : 'Year'),
                            icon: const Icon(Icons.grid_view_rounded, size: 16),
                          ),
                        ],
                        selected: {_yearMode},
                        onSelectionChanged: (s) =>
                            setState(() => _yearMode = s.first),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.filledTonal(
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                _yearMode ? _stepYear(-1) : _stepMonth(-1),
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            stepperLabel,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                _yearMode ? _stepYear(1) : _stepMonth(1),
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _yearMode
                  ? _YearOverviewGrid(
                      year: _viewYear,
                      mode: mode,
                      padding: bodyPad,
                      onSelectMonth: (m) => setState(() {
                        _viewMonth = m;
                        _yearMode = false;
                      }),
                    )
                  : _MonthCalendarBody(
                      year: _viewYear,
                      month: _viewMonth,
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
          ],
        );
      },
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
      return adhika ? 'Adhika ${m.$2}' : m.$2;
    }
    return adhika ? 'అధిక ${m.$1}' : m.$1;
  }

  static String _shortMasaTagTe(int idx, bool adhika) {
    const shortTe = [
      'చైత్ర', 'వైశాఖ', 'జ్యేష్ఠ', 'ఆషాఢ', 'శ్రావణ', 'భాద్ర',
      'ఆశ్వ', 'కార్తీక', 'మార్గ', 'పుష్య', 'మాఘ', 'ఫాల్గుణ',
    ];
    final base = shortTe[(idx - 1).clamp(0, 11)];
    return adhika ? 'అ.$base' : base;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summariesAsync = ref.watch(monthSummariesProvider((year, month)));
    final pureTe = mode == LanguageDisplayMode.telugu;

    return summariesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(
          pureTe ? 'నెల వివరాలు లోడ్ కాలేదు: $e' : 'Error loading month: $e',
        ),
      ),
      data: (summaries) {
        if (summaries.isEmpty) return const SizedBox.shrink();

        final showSidebarBeside = viewportWidth >= 1240;
        final gridAreaWidth =
            showSidebarBeside ? viewportWidth * 0.73 - 14 : viewportWidth;
        final approxCellWidth = (gridAreaWidth - 30) / 7.0;
        final isRichDesktopCell = approxCellWidth >= 88;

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
            ? 'Sri ${dFirst.samvatsaraEn} Samvatsaram · '
                '$firstMasa ${dFirst.pakshaEn} ${dFirst.udayaTithiEn} to '
                '$lastMasa ${dLast.pakshaEn} ${dLast.udayaTithiEn}'
            : 'శ్రీ ${dFirst.samvatsaraTe} నామ సంవత్సరం · '
                '$firstMasa ${dFirst.pakshaAbbrevTe} ${dFirst.udayaTithiTe} నుండి '
                '$lastMasa ${dLast.pakshaAbbrevTe} ${dLast.udayaTithiTe} వరకు';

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
          approxCellWidth: approxCellWidth,
        );

        final companionWidget = _WallCalendarCompanionPanels(
          summaries: summaries,
          mode: mode,
          use24h: use24h,
          timezoneId: timezoneId,
          onTapDay: onTapDay,
        );

        return ListView(
          padding: padding,
          children: [
            // Traditional Telugu Wall-Calendar Banner Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF6B1E14),
                    Color(0xFF9E331A),
                    Color(0xFF53233A),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6B1E14).withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bannerTitle,
                          style: const TextStyle(
                            color: Color(0xFFFDE68A),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.4,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          bannerSubtitle,
                          style: const TextStyle(
                            color: Color(0xFFFFFBEB),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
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
    required double approxCellWidth,
  }) {
    const weekFullTe = ['ఆది', 'సోమ', 'మంగళ', 'బుధ', 'గురు', 'శుక్ర', 'శని'];
    const weekShortTe = ['ఆ', 'సో', 'మం', 'బు', 'గు', 'శు', 'శ'];
    const weekEn = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    final now = DateTime.now();
    // Balanced aspect ratio so cells fit Tithi, Nakshatra & Varjyam crisply without vast empty whitespace.
    final aspectRatio = isRichDesktopCell
        ? (approxCellWidth >= 145 ? 1.16 : 0.98)
        : 0.72;

    return Column(
      children: [
        // Styled Weekday Header Strip
        Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF1F2742)
                : const Color(0xFFEDE2D0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      switch (mode) {
                        LanguageDisplayMode.english => weekEn[i],
                        LanguageDisplayMode.telugu => isRichDesktopCell
                            ? weekFullTe[i]
                            : weekShortTe[i],
                        LanguageDisplayMode.bilingual => isRichDesktopCell
                            ? '${weekFullTe[i]} · ${weekEn[i]}'
                            : '${weekShortTe[i]}\n${weekEn[i]}',
                      },
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isRichDesktopCell ? 13 : 11,
                        fontWeight: FontWeight.w800,
                        color: i == 0
                            ? PanchangamTheme.kumkuma
                            : cs.onSurface,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 5,
            crossAxisSpacing: 5,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, idx) {
            if (idx < leadingBlanks) {
              return Container(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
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
              showMasaTag: showMasaTag,
              masaShortTagTe:
                  _shortMasaTagTe(s.teluguMonthIndex, s.isAdhikaMasam),
              isSelected: isSelected,
              isToday: isToday,
              onTap: () => onTapDay(s.date),
            );
          },
        ),
        const SizedBox(height: 10),
        // Legend strip
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _LegendItem(
                  color: PanchangamTheme.kumkuma,
                  label: mode == LanguageDisplayMode.telugu
                      ? 'పండుగ'
                      : 'Festival',
                ),
                _LegendItem(
                  color: PanchangamTheme.nationalGreen,
                  label: mode == LanguageDisplayMode.telugu
                      ? 'జాతీయ సెలవు'
                      : 'National Holiday',
                ),
                _LegendItem(
                  color: PanchangamTheme.stateIndigo,
                  label: mode == LanguageDisplayMode.telugu
                      ? 'రాష్ట్ర సెలవు (తె / ఆం.ప్ర)'
                      : 'TG / AP Holiday',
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
    required this.showMasaTag,
    required this.masaShortTagTe,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final MonthlyDaySummary summary;
  final LanguageDisplayMode mode;
  final bool use24h;
  final String timezoneId;
  final bool isRichDesktop;
  final bool showMasaTag;
  final String masaShortTagTe;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = summary;
    final isRedDay = s.date.weekday == DateTime.sunday ||
        s.hasNationalHoliday ||
        s.hasFestival;

    final bgColor = isSelected
        ? cs.primary
        : isToday
            ? cs.primaryContainer.withValues(alpha: 0.55)
            : Theme.of(context).cardTheme.color;

    final dateNumColor = isSelected
        ? cs.onPrimary
        : isRedDay
            ? (isDark ? const Color(0xFFF87171) : const Color(0xFFC62828))
            : (isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1A2954));

    final detailPrimaryColor = isSelected
        ? cs.onPrimary
        : cs.onSurface;
    final detailSecondaryColor = isSelected
        ? cs.onPrimary.withValues(alpha: 0.88)
        : cs.onSurfaceVariant;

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
        varjyamLine = mode == LanguageDisplayMode.english
            ? 'V: $vs–$ve'
            : 'వ. $vs–$ve';
      } else {
        varjyamLine =
            mode == LanguageDisplayMode.english ? 'No Varjyam' : 'వర్జ్యము లేదు';
      }
    }

    final festName = mode == LanguageDisplayMode.english
        ? s.primaryFestivalEn
        : s.primaryFestivalTe;

    return InkWell(
      key: Key('cal_day_${s.date.year}_${s.date.month}_${s.date.day}'),
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          isRichDesktop ? 8 : 4,
          isRichDesktop ? 6 : 4,
          isRichDesktop ? 8 : 4,
          isRichDesktop ? 6 : 4,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? cs.primary
                : isToday
                    ? cs.primary
                    : cs.outlineVariant.withValues(alpha: 0.65),
            width: isSelected || isToday ? 1.8 : 1.0,
          ),
        ),
        child: isRichDesktop
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top row: Masa Tag / Dots (left) + Big Date Number + Moon Disc (right)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showMasaTag)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.22)
                                : PanchangamTheme.kumkuma
                                    .withValues(alpha: 0.14),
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
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? Colors.white
                                  : PanchangamTheme.kumkuma,
                            ),
                          ),
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (s.hasNationalHoliday)
                              _CalDot(
                                color: isSelected
                                    ? Colors.lightGreenAccent
                                    : PanchangamTheme.nationalGreen,
                              ),
                            if (s.hasStateHoliday)
                              _CalDot(
                                color: isSelected
                                    ? Colors.lightBlueAccent
                                    : PanchangamTheme.stateIndigo,
                              ),
                            if (s.hasSankramana)
                              _CalDot(
                                color: isSelected
                                    ? Colors.yellowAccent
                                    : PanchangamTheme.turmericGold,
                              ),
                          ],
                        ),
                      const Spacer(),
                      if (s.isPournami || s.isAmavasya) ...[
                        Container(
                          width: 13,
                          height: 13,
                          margin: const EdgeInsets.only(top: 4, right: 5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: s.isPournami
                                ? const Color(0xFFFBBF24)
                                : (isSelected
                                    ? Colors.black87
                                    : const Color(0xFF1E293B)),
                            border: Border.all(
                              color: s.isPournami
                                  ? const Color(0xFFB45309)
                                  : Colors.white54,
                              width: 1.2,
                            ),
                          ),
                        ),
                      ],
                      Text(
                        '${s.date.day}',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          color: dateNumColor,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Line 1: Tithi + End Time (bold & crisp)
                  Text(
                    '$tithiWithPaksha $tithiEndStr'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: detailPrimaryColor,
                      height: 1.28,
                    ),
                  ),
                  // Line 2: Nakshatram + End Time
                  Text(
                    '$nakBase $nakEndStr'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: detailSecondaryColor,
                      height: 1.28,
                    ),
                  ),
                  // Line 3: Festival Pill (if present) OR Varjyam Window
                  if (festName != null && festName.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.20)
                            : PanchangamTheme.kumkuma.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        festName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? const Color(0xFFFDE68A)
                              : PanchangamTheme.kumkuma,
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
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: detailSecondaryColor.withValues(alpha: 0.9),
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
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${s.date.day}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: dateNumColor,
                              height: 1.05,
                            ),
                          ),
                        ),
                      ),
                      if (s.isPournami)
                        const Text('🌕', style: TextStyle(fontSize: 9))
                      else if (s.isAmavasya)
                        const Text('🌑', style: TextStyle(fontSize: 9)),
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
                      height: 1.15,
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
                        height: 1.15,
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (s.hasFestival)
                        _CalDot(
                          color: isSelected
                              ? Colors.amberAccent
                              : PanchangamTheme.kumkuma,
                        ),
                      if (s.hasNationalHoliday)
                        _CalDot(
                          color: isSelected
                              ? Colors.lightGreenAccent
                              : PanchangamTheme.nationalGreen,
                        ),
                      if (s.hasStateHoliday)
                        _CalDot(
                          color: isSelected
                              ? Colors.lightBlueAccent
                              : PanchangamTheme.stateIndigo,
                        ),
                      if (s.hasSankramana)
                        _CalDot(
                          color: isSelected
                              ? Colors.yellowAccent
                              : PanchangamTheme.turmericGold,
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

/// Authentic Telugu Wall-Calendar Companion Panels:
/// 1. Monthly Festivals & Sankramanas List
/// 2. Sunrise & Sunset Reference Table (1st, 11th, 21st, Last day)
/// 3. Weekly Rahu Kalam & Yamagandam Standard Strip
class _WallCalendarCompanionPanels extends StatelessWidget {
  const _WallCalendarCompanionPanels({
    required this.summaries,
    required this.mode,
    required this.use24h,
    required this.timezoneId,
    required this.onTapDay,
  });

  final List<MonthlyDaySummary> summaries;
  final LanguageDisplayMode mode;
  final bool use24h;
  final String timezoneId;
  final ValueChanged<DateTime> onTapDay;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pureTe = mode == LanguageDisplayMode.telugu;

    // Collect all notable days (Festivals + Sankramanas + Pournami + Amavasya)
    final notableDays = summaries.where((s) =>
        s.allFestivalsTe.isNotEmpty ||
        s.hasSankramana ||
        s.isPournami ||
        s.isAmavasya);

    // Sample dates 1, 11, 21, and last day for Sunrise/Sunset table (like printed wall calendars!)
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
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.celebration_rounded,
                        size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        PanchangamFormatters.primaryText(
                          'ఈ నెల పండుగలు & విశేషాలు',
                          'Festivals & Notable Days',
                          mode,
                        ),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
                for (final s in notableDays)
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onTapDay(s.date),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 5,
                        horizontal: 4,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              '${s.date.day}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: cs.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _describeNotableDay(s),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // 2. Sunrise & Sunset Table (1, 11, 21, Last Day — exact printed wall-calendar feature!)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.wb_twilight_rounded,
                        size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        PanchangamFormatters.primaryText(
                          'సూర్యోదయ – సూర్యాస్తమయ పట్టిక',
                          'Sunrise & Sunset Table',
                          mode,
                        ),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        pureTe ? 'తేది' : 'Date',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Text(
                        pureTe ? 'సూర్యోదయం' : 'Sunrise',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Text(
                        pureTe ? 'సూర్యాస్తమయం' : 'Sunset',
                        textAlign: TextAlign.end,
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final i in sampleIndices)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${summaries[i].date.day}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontWeight: FontWeight.w800),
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
                            style: Theme.of(context).textTheme.bodySmall,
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
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // 3. Standard Weekday Rahu Kalam Reference (like printed wall calendar right strip)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        PanchangamFormatters.primaryText(
                          'వారపు రాహుకాలం సూచిక (సగటు)',
                          'Weekly Rahu Kalam Guide',
                          mode,
                        ),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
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
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          mode == LanguageDisplayMode.english ? row.$2 : row.$1,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          mode == LanguageDisplayMode.english ? row.$4 : row.$3,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _describeNotableDay(MonthlyDaySummary s) {
    final items = <String>[];
    if (mode == LanguageDisplayMode.english) {
      items.addAll(s.allFestivalsEn);
      if (s.hasSankramana && s.sankramanaNameEn != null) {
        items.add(s.sankramanaNameEn!);
      }
      if (items.isEmpty && s.isPournami) items.add('Pournami');
      if (items.isEmpty && s.isAmavasya) items.add('Amavasya');
    } else {
      items.addAll(s.allFestivalsTe);
      if (s.hasSankramana && s.sankramanaNameTe != null) {
        items.add(s.sankramanaNameTe!);
      }
      if (items.isEmpty && s.isPournami) items.add('పౌర్ణమి');
      if (items.isEmpty && s.isAmavasya) items.add('అమావాస్య');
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

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final pureTe = mode == LanguageDisplayMode.telugu;

    return GridView.builder(
      padding: padding,
      itemCount: 12,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, idx) {
        final m = idx + 1;
        final isCurrent = year == now.year && m == now.month;
        final daysInMonth = DateTime.utc(year, m + 1, 0).day;
        return Card(
          color: isCurrent ? cs.primaryContainer.withValues(alpha: 0.5) : null,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onSelectMonth(m),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: isCurrent
                            ? cs.primary
                            : cs.surfaceContainerHighest,
                        foregroundColor:
                            isCurrent ? cs.onPrimary : cs.onSurface,
                        child: Text(
                          '$m',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        pureTe ? '$daysInMonth దినములు' : '$daysInMonth days',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                  Text(
                    PanchangamFormatters.monthName(m, mode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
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
      width: 5.5,
      height: 5.5,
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
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}
