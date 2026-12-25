import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../../domain/entities/panchangam_entities.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Festivals & Government Holidays Explorer ("పండుగలు / Festivals" tab).
///
/// Full-bleed edge-to-edge scrolling + 100% pure Telugu words in Telugu mode
/// (Telugu date badges `జన 2 బుధ`, Telugu *Kala-vyapti* labels, Telugu holiday chips).
class FestivalsExplorerScreen extends ConsumerStatefulWidget {
  const FestivalsExplorerScreen({super.key});

  @override
  ConsumerState<FestivalsExplorerScreen> createState() =>
      _FestivalsExplorerScreenState();
}

class _FestivalsExplorerScreenState
    extends ConsumerState<FestivalsExplorerScreen> {
  final _searchCtrl = TextEditingController();
  late int _year;
  bool _showHolidays = false;
  bool _includeMonthlyVratams = false;
  String _holidayFilter = 'ALL'; // ALL | NATIONAL | CENTRAL | TG | AP | BANK
  String _query = '';

  @override
  void initState() {
    super.initState();
    _year = ref.read(selectedDateProvider).year;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _jumpToIsoDate(String iso) {
    final parts = iso.split('-');
    if (parts.length == 3) {
      final d = DateTime.utc(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      ref.read(selectedDateProvider.notifier).setDate(d);
      ref.read(activeTabProvider.notifier).setTab(0);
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
    final cs = Theme.of(context).colorScheme;
    final prefs = ref.watch(preferencesProvider).value;
    final mode = prefs?.languageMode ?? LanguageDisplayMode.bilingual;
    final use24h = prefs?.use24hFormat ?? false;
    final loc = ref.watch(activeLocationProvider).value;
    final pureTe = mode == LanguageDisplayMode.telugu;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final headerPad = _responsivePagePadding(w, top: 12, bottom: 8);
        final listPad = _responsivePagePadding(w, top: 4, bottom: 28);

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
                            'పండుగలు & ప్రభుత్వ సెలవులు',
                            'Festivals & Holidays',
                            mode,
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton.filledTonal(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setState(
                            () => _year = (_year - 1).clamp(1850, 2149)),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '$_year',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      IconButton.filledTonal(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setState(
                            () => _year = (_year + 1).clamp(1850, 2149)),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment<bool>(
                        value: false,
                        icon: const Icon(Icons.celebration_rounded, size: 17),
                        label: Text(pureTe ? 'పండుగలు' : 'Festivals'),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        icon: const Icon(Icons.account_balance_rounded,
                            size: 17),
                        label:
                            Text(pureTe ? 'ప్రభుత్వ సెలవులు' : 'Govt Holidays'),
                      ),
                    ],
                    selected: {_showHolidays},
                    onSelectionChanged: (s) =>
                        setState(() => _showHolidays = s.first),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('festivals_search_field'),
                    controller: _searchCtrl,
                    onChanged: (v) =>
                        setState(() => _query = v.trim().toLowerCase()),
                    decoration: InputDecoration(
                      hintText: pureTe
                          ? 'ఉగాది, దీపావళి, సంక్రాంతి, బోనాలు వెతకండి...'
                          : 'Search Ugadi, Diwali, Sankranti, Bonalu...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              },
                            ),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!_showHolidays)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilterChip(
                        label: Text(
                          pureTe
                              ? 'మాస వ్రతాలు చేర్చండి (ఏకాదశి, ప్రదోషం, సంకష్టి)'
                              : 'Include Monthly Vratams (Ekadashi, Pradosham, Sankashti)',
                        ),
                        selected: _includeMonthlyVratams,
                        onSelected: (v) =>
                            setState(() => _includeMonthlyVratams = v),
                      ),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final opt in const [
                            ('ALL', 'All', 'అన్నీ'),
                            ('NATIONAL', 'National', 'జాతీయ'),
                            ('CENTRAL', 'Central', 'కేంద్ర ప్రభుత్వ'),
                            ('TG', 'Telangana (TG)', 'తెలంగాణ'),
                            ('AP', 'Andhra Pradesh (AP)', 'ఆంధ్రప్రదేశ్'),
                            ('BANK', 'Bank', 'బ్యాంకు'),
                          ]) ...[
                            ChoiceChip(
                              label: Text(pureTe ? opt.$3 : opt.$2),
                              selected: _holidayFilter == opt.$1,
                              onSelected: (_) =>
                                  setState(() => _holidayFilter = opt.$1),
                            ),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _showHolidays
                  ? _HolidaysList(
                      year: _year,
                      filter: _holidayFilter,
                      query: _query,
                      mode: mode,
                      padding: listPad,
                      onTapDate: _jumpToIsoDate,
                      cs: cs,
                    )
                  : _FestivalsList(
                      year: _year,
                      includeMonthly: _includeMonthlyVratams,
                      query: _query,
                      mode: mode,
                      timezoneId: loc?.timezoneId ?? 'Asia/Kolkata',
                      use24h: use24h,
                      padding: listPad,
                      onTapDate: _jumpToIsoDate,
                      cs: cs,
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _FestivalsList extends ConsumerWidget {
  const _FestivalsList({
    required this.year,
    required this.includeMonthly,
    required this.query,
    required this.mode,
    required this.timezoneId,
    required this.use24h,
    required this.padding,
    required this.onTapDate,
    required this.cs,
  });

  final int year;
  final bool includeMonthly;
  final String query;
  final LanguageDisplayMode mode;
  final String timezoneId;
  final bool use24h;
  final EdgeInsets padding;
  final ValueChanged<String> onTapDate;
  final ColorScheme cs;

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(yearlyFestivalsProvider((year, includeMonthly)));
    final pureTe = mode == LanguageDisplayMode.telugu;

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(
          pureTe ? 'పండుగల గణనలో లోపం: $e' : 'Error computing festivals: $e',
        ),
      ),
      data: (all) {
        final filtered = all.where((f) {
          if (query.isEmpty) return true;
          return f.nameEn.toLowerCase().contains(query) ||
              f.nameTe.toLowerCase().contains(query) ||
              f.shortDescEn.toLowerCase().contains(query) ||
              f.shortDescTe.toLowerCase().contains(query) ||
              f.observanceDateIso.contains(query);
        }).toList();

        if (filtered.isEmpty) {
          return Center(
            child: Text(
              pureTe
                  ? '$year సంవత్సరమునకు సరిపోయే పండుగలు లేవు.'
                  : 'No matching festivals for $year.',
            ),
          );
        }

        return ListView.separated(
          padding: padding,
          itemCount: filtered.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, idx) {
            final f = filtered[idx];
            final dt = DateTime.parse(f.observanceDateIso);
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onTapDate(f.observanceDateIso),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DateBadge(date: dt, accent: cs.primary, mode: mode),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    PanchangamFormatters.primaryText(
                                      f.nameTe,
                                      f.nameEn,
                                      mode,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                if (f.regionalApplicability == 'TELANGANA' ||
                                    f.regionalApplicability == 'ANDHRA_PRADESH')
                                  _BadgeChip(
                                    label: f.regionalApplicability ==
                                            'TELANGANA'
                                        ? (pureTe ? 'తెలంగాణ' : 'Telangana')
                                        : (pureTe
                                            ? 'ఆంధ్రప్రదేశ్'
                                            : 'Andhra Pradesh'),
                                    color: PanchangamTheme.stateIndigo,
                                  ),
                              ],
                            ),
                            if (mode == LanguageDisplayMode.bilingual)
                              Text(
                                f.nameEn,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: cs.onSurfaceVariant),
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
                            if (f.pujaStartUtc != null &&
                                f.pujaEndUtc != null) ...[
                              const SizedBox(height: 5),
                              Text(
                                _formatPujaWindow(
                                  f,
                                  timezoneId: timezoneId,
                                  use24h: use24h,
                                  mode: mode,
                                ),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: cs.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 18),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HolidaysList extends ConsumerWidget {
  const _HolidaysList({
    required this.year,
    required this.filter,
    required this.query,
    required this.mode,
    required this.padding,
    required this.onTapDate,
    required this.cs,
  });

  final int year;
  final String filter;
  final String query;
  final LanguageDisplayMode mode;
  final EdgeInsets padding;
  final ValueChanged<String> onTapDate;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(yearlyHolidaysProvider(year));
    final pureTe = mode == LanguageDisplayMode.telugu;

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(
          pureTe ? 'సెలవుల జాబితా లోడ్ కాలేదు: $e' : 'Error loading holidays: $e',
        ),
      ),
      data: (all) {
        final filtered = all.where((h) {
          final matchCat = switch (filter) {
            'NATIONAL' => h.category == 'NATIONAL',
            'CENTRAL' =>
              h.stateCode == null && h.category == 'CENTRAL_GAZETTED',
            'TG' => h.stateCode == 'TG',
            'AP' => h.stateCode == 'AP',
            'BANK' => h.category == 'BANK_NI_ACT',
            _ => true,
          };
          if (!matchCat) return false;
          if (query.isEmpty) return true;
          return h.nameEn.toLowerCase().contains(query) ||
              h.nameTe.toLowerCase().contains(query) ||
              h.regionScope.toLowerCase().contains(query);
        }).toList();

        if (filtered.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                pureTe
                    ? '$year సంవత్సరమునకు ఈ విభాగంలో ప్రభుత్వ సెలవుల ప్రకటనలు లేవు.'
                    : 'No official government holiday notifications bundled for $year in this filter.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.separated(
          padding: padding,
          itemCount: filtered.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, idx) {
            final h = filtered[idx];
            final dt = DateTime.parse(h.holidayDateIso);
            final accent = h.stateCode == null
                ? PanchangamTheme.nationalGreen
                : PanchangamTheme.stateIndigo;
            final scopeLabel = switch (h.stateCode) {
              'TG' => pureTe ? 'తెలంగాణ' : 'TG',
              'AP' => pureTe ? 'ఆంధ్రప్రదేశ్' : 'AP',
              _ => pureTe ? 'భారతదేశం' : 'INDIA',
            };

            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onTapDate(h.holidayDateIso),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DateBadge(date: dt, accent: accent, mode: mode),
                      const SizedBox(width: 12),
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
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _BadgeChip(
                                  label: scopeLabel,
                                  color: accent,
                                ),
                                _BadgeChip(
                                  label: h.verificationStatus ==
                                          'VERIFIED_PRIMARY'
                                      ? (pureTe
                                          ? 'ధృవీకరించబడింది'
                                          : 'Verified Primary')
                                      : (pureTe
                                          ? 'గెజిట్ పెండింగ్'
                                          : 'Pending Gazette'),
                                  color: h.verificationStatus ==
                                          'VERIFIED_PRIMARY'
                                      ? PanchangamTheme.auspiciousGreen
                                      : PanchangamTheme.cautionAmber,
                                ),
                                if (h.isMoonSightingDependent)
                                  _BadgeChip(
                                    label: pureTe
                                        ? 'చంద్ర దర్శనం ఆధారం'
                                        : 'Moon Sighting',
                                    color: Colors.purple,
                                  ),
                              ],
                            ),
                            if (!pureTe) ...[
                              const SizedBox(height: 4),
                              Text(
                                h.notificationSource,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({
    required this.date,
    required this.accent,
    required this.mode,
  });

  final DateTime date;
  final Color accent;
  final LanguageDisplayMode mode;

  @override
  Widget build(BuildContext context) {
    final monthLbl = mode == LanguageDisplayMode.english
        ? PanchangamFormatters.shortMonthName(date.month, mode).toUpperCase()
        : PanchangamFormatters.shortMonthName(date.month, mode);
    final weekdayLbl = PanchangamFormatters.shortWeekdayName(date, mode);

    return Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            monthLbl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: accent,
              height: 1.12,
            ),
          ),
          Text(
            weekdayLbl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: accent.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
