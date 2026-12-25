import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation/data/telugu_master_data.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Monthly & Yearly Telugu Panchangam Calendar Grid ("Calendar" tab).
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

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final prefs = ref.watch(preferencesProvider).value;
    final mode = prefs?.languageMode ?? LanguageDisplayMode.bilingual;
    final selectedDate = ref.watch(selectedDateProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                        icon: const Icon(Icons.event_available_rounded, size: 17),
                        label: Text(
                          mode == LanguageDisplayMode.telugu
                              ? 'తేదీకి వెళ్ళండి'
                              : 'Go to Date',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                            label: Text(
                              mode == LanguageDisplayMode.telugu ? 'నెల' : 'Month',
                            ),
                            icon: const Icon(Icons.calendar_view_month_rounded,
                                size: 16),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            label: Text(
                              mode == LanguageDisplayMode.telugu
                                  ? 'సంవత్సరం'
                                  : 'Year',
                            ),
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
                          const SizedBox(width: 6),
                          Text(
                            _yearMode
                                ? '$_viewYear'
                                : '${PanchangamFormatters.monthName(_viewMonth, LanguageDisplayMode.english).substring(0, 3)} $_viewYear',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 6),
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
                      onSelectMonth: (m) => setState(() {
                        _viewMonth = m;
                        _yearMode = false;
                      }),
                    )
                  : _MonthCalendarBody(
                      year: _viewYear,
                      month: _viewMonth,
                      mode: mode,
                      selectedDate: selectedDate,
                      onTapDay: _openDay,
                      cs: cs,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthCalendarBody extends ConsumerWidget {
  const _MonthCalendarBody({
    required this.year,
    required this.month,
    required this.mode,
    required this.selectedDate,
    required this.onTapDay,
    required this.cs,
  });

  final int year;
  final int month;
  final LanguageDisplayMode mode;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onTapDay;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summariesAsync = ref.watch(monthSummariesProvider((year, month)));
    // Sun..Sat headers (Sun=7, Mon=1, Tue=2 -> 'మం', Wed=3, Thu=4, Fri=5, Sat=6)
    const weekHeadersTe = ['ఆ', 'సో', 'మం', 'బు', 'గు', 'శు', 'శ'];
    const weekHeadersEn = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return summariesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error loading month: $e')),
      data: (summaries) {
        final firstDay = DateTime.utc(year, month, 1);
        final leadingBlanks = firstDay.weekday % 7; // Sunday=0..Saturday=6
        final totalCells = leadingBlanks + summaries.length;

        // Distinct Telugu months spanning this Gregorian month
        final distinctMasas = <String>[];
        for (final s in summaries) {
          final m = TeluguMasterData.teluguMonths[(s.teluguMonthIndex - 1).clamp(0, 11)];
          final label = s.isAdhikaMasam
              ? (mode == LanguageDisplayMode.english
                  ? 'Adhika ${m.$2}'
                  : 'అధిక ${m.$1}')
              : PanchangamFormatters.primaryText(m.$1, m.$2, mode);
          if (!distinctMasas.contains(label)) distinctMasas.add(label);
        }

        final now = DateTime.now();

        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
          children: [
            // Telugu Masa ribbon for this Gregorian month
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_stories_rounded, size: 18, color: cs.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${PanchangamFormatters.monthName(month, mode)} $year · ${distinctMasas.join(' – ')}',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Weekday headers
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: Text(
                        mode == LanguageDisplayMode.english
                            ? weekHeadersEn[i]
                            : mode == LanguageDisplayMode.telugu
                                ? weekHeadersTe[i]
                                : '${weekHeadersTe[i]}\n${weekHeadersEn[i]}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: i == 0
                                  ? PanchangamTheme.kumkuma
                                  : cs.onSurfaceVariant,
                              height: 1.25,
                            ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            // Calendar Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 5,
                crossAxisSpacing: 5,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, idx) {
                if (idx < leadingBlanks) return const SizedBox.shrink();
                final s = summaries[idx - leadingBlanks];
                final isSelected = s.date.year == selectedDate.year &&
                    s.date.month == selectedDate.month &&
                    s.date.day == selectedDate.day;
                final isToday = s.date.year == now.year &&
                    s.date.month == now.month &&
                    s.date.day == now.day;
                final isSunday = s.date.weekday == DateTime.sunday;

                return InkWell(
                  key: Key('cal_day_${s.date.year}_${s.date.month}_${s.date.day}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onTapDay(s.date),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? cs.primary
                          : isToday
                              ? cs.primaryContainer.withValues(alpha: 0.6)
                              : Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? cs.primary
                            : isToday
                                ? cs.primary.withValues(alpha: 0.6)
                                : cs.outlineVariant.withValues(alpha: 0.5),
                        width: isSelected || isToday ? 1.5 : 0.8,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${s.date.day}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? cs.onPrimary
                                    : isSunday
                                        ? PanchangamTheme.kumkuma
                                        : cs.onSurface,
                              ),
                            ),
                            if (s.isPournami)
                              const Text('🌕', style: TextStyle(fontSize: 10))
                            else if (s.isAmavasya)
                              const Text('🌑', style: TextStyle(fontSize: 10)),
                          ],
                        ),
                        Text(
                          s.udayaTithiAbbrevTe,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? cs.onPrimary.withValues(alpha: 0.92)
                                : cs.onSurfaceVariant,
                            height: 1.2,
                          ),
                        ),
                        // Event Indicator Dots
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
              },
            ),
            const SizedBox(height: 14),
            // Legend
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 14,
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
                          ? 'TG / AP సెలవు'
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
            // Monthly Festival Highlights List
            if (summaries.any((s) => s.primaryFestivalEn != null)) ...[
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        PanchangamFormatters.primaryText(
                          'ఈ నెల ముఖ్య పండుగలు',
                          'Key Festivals This Month',
                          mode,
                        ),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      for (final s in summaries
                          .where((x) => x.primaryFestivalEn != null))
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: cs.primaryContainer,
                            child: Text(
                              '${s.date.day}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: cs.onPrimaryContainer,
                              ),
                            ),
                          ),
                          title: Text(
                            PanchangamFormatters.inlineText(
                              s.primaryFestivalTe ?? '',
                              s.primaryFestivalEn ?? '',
                              mode,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded,
                              size: 18),
                          onTap: () => onTapDay(s.date),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _YearOverviewGrid extends StatelessWidget {
  const _YearOverviewGrid({
    required this.year,
    required this.mode,
    required this.onSelectMonth,
  });

  final int year;
  final LanguageDisplayMode mode;
  final ValueChanged<int> onSelectMonth;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      itemCount: 12,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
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
                        '$daysInMonth d',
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
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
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
      width: 5,
      height: 5,
      margin: const EdgeInsets.symmetric(horizontal: 1),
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
