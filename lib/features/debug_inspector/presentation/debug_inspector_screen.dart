import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation/astronomy/de440s_engine.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Developer Astronomical Debug Inspector showing exact NASA JPL DE440s values,
/// Ayanamsa provenance, ΔT uncertainty, horizon events, and canonical profileKey.
class DebugInspectorScreen extends ConsumerWidget {
  const DebugInspectorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyAsync = ref.watch(dailyPanchangamProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Astronomical Debug Inspector'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: dailyAsync.when(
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
                padding: const EdgeInsets.all(16),
                children: [
                  _InspectorCard(
                    title: 'Ephemeris & Provenance',
                    rows: [
                      ('Engine ID', '${astro.engineId} v${astro.engineVersion}'),
                      ('Kernel SHA-256', DE440sSpkEngine.expectedDe440sSha256),
                      ('Civil Date', '${day.englishCalendar.isoDate} (EpochDay ${day.englishCalendar.epochDay})'),
                      ('Location', '${loc.cityNameEn} (${loc.latitude}, ${loc.longitude}, elev=${loc.elevationM}m)'),
                      ('IANA Timezone', loc.timezoneId),
                      ('ΔT (TT − UT1)', '${astro.deltaTSeconds.toStringAsFixed(3)} s (±${astro.deltaTUncertaintySeconds.toStringAsFixed(2)} s)'),
                      ('Borderline Bitmask', '0x${day.borderlineFlags.toRadixString(16)} (${day.borderlineFlags})'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InspectorCard(
                    title: 'Ecliptic Positions at Local Sunrise',
                    rows: [
                      ('Ayanamsa Spec', astro.ayanamsaSpecId),
                      ('Ayanamsa Angle', '${astro.ayanamsaDeg.toStringAsFixed(6)}° (${PanchangamFormatters.formatDms(astro.ayanamsaDeg)})'),
                      ('Sun Tropical λ', '${astro.sunTropicalLonDeg.toStringAsFixed(6)}°'),
                      ('Sun Sidereal λ', '${astro.sunSiderealLonDeg.toStringAsFixed(6)}° (${astro.sunRashiEn})'),
                      ('Moon Sidereal λ', '${astro.moonSiderealLonDeg.toStringAsFixed(6)}° (${astro.moonRashiEn})'),
                      ('Moon Illumination', '${astro.moonIlluminationPercent.toStringAsFixed(2)}% (${astro.isWaxingMoon ? 'Waxing' : 'Waning'})'),
                      ('Synodic Age', '${astro.synodicAgeDays.toStringAsFixed(4)} days'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InspectorCard(
                    title: 'Horizon Events (UTC & Local)',
                    rows: [
                      ('Sunrise Status', astro.sunrise.status.name),
                      ('Sunrise UTC', astro.sunrise.utcDateTime?.toIso8601String() ?? 'N/A'),
                      ('Sunset Status', astro.sunset.status.name),
                      ('Sunset UTC', astro.sunset.utcDateTime?.toIso8601String() ?? 'N/A'),
                      ('Moonrise Status', astro.moonrise.status.name),
                      ('Moonrise UTC', astro.moonrise.utcDateTime?.toIso8601String() ?? 'N/A'),
                      ('Moonset Status', astro.moonset.status.name),
                      ('Moonset UTC', astro.moonset.utcDateTime?.toIso8601String() ?? 'N/A'),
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
                            'Canonical Profile Key (Cache Isolation)',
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
