import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Festivals & Government Holidays Explorer ("Festivals" tab).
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

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final prefs = ref.watch(preferencesProvider).value;
    final mode = prefs?.languageMode ?? LanguageDisplayMode.bilingual;
    final use24h = prefs?.use24hFormat ?? false;
    final loc = ref.watch(activeLocationProvider).value;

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
                            'పండుగలు & ప్రభుత్వ సెలవులు',
                            'Festivals & Holidays',
                            mode,
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton.filledTonal(
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            setState(() => _year = (_year - 1).clamp(1850, 2149)),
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
                        onPressed: () =>
                            setState(() => _year = (_year + 1).clamp(1850, 2149)),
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
                        label: Text(
                          mode == LanguageDisplayMode.telugu
                              ? 'పండుగలు'
                              : 'Festivals',
                        ),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        icon: const Icon(Icons.account_balance_rounded,
                            size: 17),
                        label: Text(
                          mode == LanguageDisplayMode.telugu
                              ? 'ప్రభుత్వ సెలవులు'
                              : 'Govt Holidays',
                        ),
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
                      hintText: mode == LanguageDisplayMode.telugu
                          ? 'ఉగాది, దీపావళి, సంక్రాంతి వెతకండి...'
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
                          mode == LanguageDisplayMode.telugu
                              ? 'మాస వ్రతాలు (ఏకాదశి, ప్రదోషం, సంకష్టి)'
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
                            ('ALL', 'All'),
                            ('NATIONAL', 'National'),
                            ('CENTRAL', 'Central'),
                            ('TG', 'Telangana (TG)'),
                            ('AP', 'Andhra Pradesh (AP)'),
                            ('BANK', 'Bank'),
                          ]) ...[
                            ChoiceChip(
                              label: Text(opt.$2),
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
                      onTapDate: _jumpToIsoDate,
                      cs: cs,
                    ),
            ),
          ],
        ),
      ),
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
    required this.onTapDate,
    required this.cs,
  });

  final int year;
  final bool includeMonthly;
  final String query;
  final LanguageDisplayMode mode;
  final String timezoneId;
  final bool use24h;
  final ValueChanged<String> onTapDate;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(yearlyFestivalsProvider((year, includeMonthly)));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error computing festivals: $e')),
      data: (all) {
        final filtered = all.where((f) {
          if (query.isEmpty) return true;
          return f.nameEn.toLowerCase().contains(query) ||
              f.nameTe.toLowerCase().contains(query) ||
              f.shortDescEn.toLowerCase().contains(query) ||
              f.observanceDateIso.contains(query);
        }).toList();

        if (filtered.isEmpty) {
          return Center(
            child: Text(
              mode == LanguageDisplayMode.telugu
                  ? 'సరిపోయే పండుగలు లేవు.'
                  : 'No matching festivals for $year.',
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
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
                      _DateBadge(date: dt, accent: cs.primary),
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
                                    label: f.regionalApplicability == 'TELANGANA'
                                        ? 'Telangana'
                                        : 'Andhra Pradesh',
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
                                '${f.pujaWindowLabelEn ?? 'Puja'}: '
                                '${PanchangamFormatters.formatTime(f.pujaStartUtc!, timezoneId: timezoneId, use24h: use24h)} – '
                                '${PanchangamFormatters.formatTime(f.pujaEndUtc!, timezoneId: timezoneId, use24h: use24h)}',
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
    required this.onTapDate,
    required this.cs,
  });

  final int year;
  final String filter;
  final String query;
  final LanguageDisplayMode mode;
  final ValueChanged<String> onTapDate;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(yearlyHolidaysProvider(year));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error loading holidays: $e')),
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
                'No official government holiday notifications bundled for $year in this filter.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          itemCount: filtered.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, idx) {
            final h = filtered[idx];
            final dt = DateTime.parse(h.holidayDateIso);
            final accent = h.stateCode == null
                ? PanchangamTheme.nationalGreen
                : PanchangamTheme.stateIndigo;
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onTapDate(h.holidayDateIso),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DateBadge(date: dt, accent: accent),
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
                                  label: h.stateCode ?? 'INDIA',
                                  color: accent,
                                ),
                                _BadgeChip(
                                  label: h.verificationStatus ==
                                          'VERIFIED_PRIMARY'
                                      ? 'Verified Primary'
                                      : 'Pending Gazette',
                                  color: h.verificationStatus ==
                                          'VERIFIED_PRIMARY'
                                      ? PanchangamTheme.auspiciousGreen
                                      : PanchangamTheme.cautionAmber,
                                ),
                                if (h.isMoonSightingDependent)
                                  const _BadgeChip(
                                    label: 'Moon Sighting',
                                    color: Colors.purple,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              h.notificationSource,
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
              ),
            );
          },
        );
      },
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date, required this.accent});

  final DateTime date;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            DateFormat('MMM').format(date).toUpperCase(),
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
              fontWeight: FontWeight.w800,
              color: accent,
              height: 1.1,
            ),
          ),
          Text(
            DateFormat('EEE').format(date),
            style: TextStyle(
              fontSize: 10,
              color: accent.withValues(alpha: 0.85),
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
