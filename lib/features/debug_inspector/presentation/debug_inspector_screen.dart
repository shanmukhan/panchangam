import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation/astronomy/de440s_engine.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Developer Astronomical Debug Inspector showing exact NASA JPL DE440s values,
/// Ayanamsa provenance, ΔT uncertainty, horizon events, and canonical profileKey.
class DebugInspectorScreen extends ConsumerWidget {
  const DebugInspectorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyAsync = ref.watch(dailyPanchangamProvider);
    final mode = ref.watch(preferencesProvider).value?.languageMode ??
        LanguageDisplayMode.bilingual;
    final pureTe = mode == LanguageDisplayMode.telugu;
    final cs = Theme.of(context).colorScheme;

    final dayForCopy = dailyAsync.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          pureTe
              ? 'ఖగోళ సాంకేతిక తనిఖీ (DE440s)'
              : 'Astronomical Debug Inspector',
        ),
        actions: [
          if (dayForCopy != null)
            IconButton(
              tooltip: pureTe ? 'వివరాలు కాపీ చేయండి' : 'Copy Diagnostics',
              icon: const Icon(Icons.copy_all_rounded),
              onPressed: () async {
                await HapticFeedback.selectionClick();
                final astro = dayForCopy.astronomy;
                final loc = dayForCopy.location;
                final profileKey = dayForCopy.config.buildProfileKey(
                  engineId: astro.engineId,
                  engineVersion: astro.engineVersion,
                  latitude: loc.latitude,
                  longitude: loc.longitude,
                  elevationM: loc.elevationM,
                  timezoneId: loc.timezoneId,
                );
                final report = [
                  'Engine: ${astro.engineId} v${astro.engineVersion}',
                  'SHA-256: ${DE440sSpkEngine.expectedDe440sSha256}',
                  'Date: ${dayForCopy.englishCalendar.isoDate} (epochDay=${dayForCopy.englishCalendar.epochDay})',
                  'Location: ${loc.cityNameEn} (${loc.latitude}, ${loc.longitude}, ${loc.elevationM}m, ${loc.timezoneId})',
                  'Ayanamsa: ${astro.ayanamsaSpecId} = ${astro.ayanamsaDeg.toStringAsFixed(6)}°',
                  'Sun Tropical: ${astro.sunTropicalLonDeg.toStringAsFixed(6)}° | Sidereal: ${astro.sunSiderealLonDeg.toStringAsFixed(6)}°',
                  'Moon Sidereal: ${astro.moonSiderealLonDeg.toStringAsFixed(6)}° | Illum: ${astro.moonIlluminationPercent.toStringAsFixed(2)}%',
                  'Sunrise UTC: ${astro.sunrise.utcDateTime?.toIso8601String() ?? '—'}',
                  'Sunset UTC: ${astro.sunset.utcDateTime?.toIso8601String() ?? '—'}',
                  'ProfileKey: $profileKey',
                ].join('\n');
                await Clipboard.setData(ClipboardData(text: report));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        pureTe
                            ? 'ఖగోళ వివరాలు క్లిప్‌బోర్డ్‌కు కాపీ చేయబడ్డాయి'
                            : 'Diagnostics copied to clipboard',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SelectionArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final extra = math.max(0.0, (constraints.maxWidth - 1200.0) / 2.0);
            final pad = EdgeInsets.fromLTRB(16 + extra, 16, 16 + extra, 28);

            return dailyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (day) {
              final astro = day.astronomy;
              final loc = day.location;
              final profileKey = day.config.buildProfileKey(
                engineId: astro.engineId,
                engineVersion: astro.engineVersion,
                latitude: loc.latitude,
                longitude: loc.longitude,
                elevationM: loc.elevationM,
                timezoneId: loc.timezoneId,
              );

              return ListView(
                padding: pad,
                children: [
                  _InspectorCard(
                    title: pureTe
                        ? 'గణన యంత్రం & మూల ప్రమాణాలు'
                        : 'Ephemeris & Provenance',
                    rows: [
                      (
                        pureTe ? 'గణన యంత్రం' : 'Engine ID',
                        '${astro.engineId} v${astro.engineVersion}'
                      ),
                      (
                        pureTe ? 'కెర్నల్ SHA-256' : 'Kernel SHA-256',
                        DE440sSpkEngine.expectedDe440sSha256
                      ),
                      (
                        pureTe ? 'గ్రెగోరియన్ తేదీ' : 'Civil Date',
                        '${day.englishCalendar.isoDate} (${day.englishCalendar.epochDay})'
                      ),
                      (
                        pureTe ? 'ప్రాంతం' : 'Location',
                        '${pureTe ? loc.cityNameTe : loc.cityNameEn} (${loc.latitude}, ${loc.longitude}, ${loc.elevationM}m)'
                      ),
                      (pureTe ? 'సమయ మండలి' : 'IANA Timezone', loc.timezoneId),
                      (
                        'ΔT (TT − UT1)',
                        '${astro.deltaTSeconds.toStringAsFixed(3)} s (±${astro.deltaTUncertaintySeconds.toStringAsFixed(2)} s)'
                      ),
                      (
                        pureTe ? 'సరిహద్దు బిట్‌మాస్క్' : 'Borderline Bitmask',
                        '0x${day.borderlineFlags.toRadixString(16)} (${day.borderlineFlags})'
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InspectorCard(
                    title: pureTe
                        ? 'సూర్యోదయ సమయాన గ్రహ స్థితులు'
                        : 'Ecliptic Positions at Local Sunrise',
                    rows: [
                      (
                        pureTe ? 'అయనాంశ ప్రమాణం' : 'Ayanamsa Spec',
                        astro.ayanamsaSpecId
                      ),
                      (
                        pureTe ? 'అయనాంశ కోణం' : 'Ayanamsa Angle',
                        '${astro.ayanamsaDeg.toStringAsFixed(6)}° (${PanchangamFormatters.formatDms(astro.ayanamsaDeg)})'
                      ),
                      (
                        pureTe ? 'సూర్య సాయన రేఖాంశం' : 'Sun Tropical λ',
                        '${astro.sunTropicalLonDeg.toStringAsFixed(6)}°'
                      ),
                      (
                        pureTe ? 'సూర్య నిరయన రేఖాంశం' : 'Sun Sidereal λ',
                        '${astro.sunSiderealLonDeg.toStringAsFixed(6)}° (${pureTe ? astro.sunRashiTe : astro.sunRashiEn})'
                      ),
                      (
                        pureTe ? 'చంద్ర నిరయన రేఖాంశం' : 'Moon Sidereal λ',
                        '${astro.moonSiderealLonDeg.toStringAsFixed(6)}° (${pureTe ? astro.moonRashiTe : astro.moonRashiEn})'
                      ),
                      (
                        pureTe ? 'చంద్ర ప్రకాశం' : 'Moon Illumination',
                        '${astro.moonIlluminationPercent.toStringAsFixed(2)}%'
                      ),
                      (
                        pureTe ? 'చంద్ర వయస్సు' : 'Synodic Age',
                        astro.synodicAgeDays.toStringAsFixed(4)
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InspectorCard(
                    title: pureTe
                        ? 'క్షితిజ ఉదయ-అస్తమయ సమయాలు (UTC)'
                        : 'Horizon Events (UTC)',
                    rows: [
                      (
                        pureTe ? 'సూర్యోదయం UTC' : 'Sunrise UTC',
                        astro.sunrise.utcDateTime?.toIso8601String() ?? '—'
                      ),
                      (
                        pureTe ? 'సూర్యాస్తమయం UTC' : 'Sunset UTC',
                        astro.sunset.utcDateTime?.toIso8601String() ?? '—'
                      ),
                      (
                        pureTe ? 'చంద్రోదయం UTC' : 'Moonrise UTC',
                        astro.moonrise.utcDateTime?.toIso8601String() ?? '—'
                      ),
                      (
                        pureTe ? 'చంద్రాస్తమయం UTC' : 'Moonset UTC',
                        astro.moonset.utcDateTime?.toIso8601String() ?? '—'
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pureTe
                                ? 'క్యాష్ ప్రొఫైల్ కీ'
                                : 'Canonical Profile Key (Cache Isolation)',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          SelectableText(
                            profileKey,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
          },
        ),
      ),
      ),
    );
  }
}

class _InspectorCard extends StatelessWidget {
  const _InspectorCard({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Divider(height: 16),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        r.$1,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: SelectableText(
                        r.$2,
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              fontFeatures: PanchangamTypography.tabular,
                            ),
                      ),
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
