import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation/astronomy/ayanamsa_spec.dart';
import '../../../calculation/astronomy/de440s_engine.dart';
import '../../../calculation/astronomy/horizon_solver.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../debug_inspector/presentation/debug_inspector_screen.dart';
import '../../location/presentation/location_picker_sheet.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Settings, Astronomical Convention Registry & NAIF DE440s Licenses ("Settings" tab).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(preferencesProvider);
    final loc = ref.watch(activeLocationProvider).value;
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: prefsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error loading settings: $e')),
          data: (prefs) {
            final mode = prefs.languageMode;
            final cfg = prefs.calculationConfig;
            final notifier = ref.read(preferencesProvider.notifier);

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Text(
                  PanchangamFormatters.primaryText(
                    'సెట్టింగ్స్ & సంప్రదాయాలు',
                    'Settings & Conventions',
                    mode,
                  ),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                _SectionHeader(
                  PanchangamFormatters.primaryText(
                    'ప్రదర్శన & ప్రాంతం',
                    'Display & Region',
                    mode,
                  ),
                ),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.translate_rounded),
                        title: const Text('Language Mode · భాష'),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: SegmentedButton<LanguageDisplayMode>(
                            segments: const [
                              ButtonSegment(
                                value: LanguageDisplayMode.bilingual,
                                label: Text('Both'),
                              ),
                              ButtonSegment(
                                value: LanguageDisplayMode.telugu,
                                label: Text('తెలుగు'),
                              ),
                              ButtonSegment(
                                value: LanguageDisplayMode.english,
                                label: Text('English'),
                              ),
                            ],
                            selected: {prefs.languageMode},
                            onSelectionChanged: (s) => notifier.updatePrefs(
                              (c) => c.copyWith(languageMode: s.first),
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.brightness_6_rounded),
                        title: const Text('Theme · థీమ్'),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'SYSTEM', label: Text('System')),
                              ButtonSegment(value: 'LIGHT', label: Text('Light')),
                              ButtonSegment(value: 'DARK', label: Text('Dark')),
                            ],
                            selected: {prefs.themeMode},
                            onSelectionChanged: (s) => notifier.updatePrefs(
                              (c) => c.copyWith(themeMode: s.first),
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.access_time_rounded),
                        title: const Text('24-Hour Time Format'),
                        subtitle: const Text('Use 14:30 instead of 02:30 PM'),
                        value: prefs.use24hFormat,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(use24hFormat: v),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.location_on_outlined),
                        title: const Text('Active Location · ప్రాంతం'),
                        subtitle: Text(
                          loc == null
                              ? 'Hyderabad'
                              : '${loc.cityNameTe} · ${loc.cityNameEn} (${loc.timezoneId})',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => showLocationPickerSheet(context),
                      ),
                      const Divider(height: 1),
                      _DropdownTile<StateHolidayScope>(
                        icon: Icons.account_balance_outlined,
                        title: 'Regional Holidays Scope',
                        value: prefs.stateHolidayScope,
                        items: StateHolidayScope.values,
                        labelBuilder: (v) => v.labelEn,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(stateHolidayScope: v),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _SectionHeader(
                        PanchangamFormatters.primaryText(
                          'ఖగోళ & పంచాంగ సంప్రదాయాలు',
                          'Astronomical Convention Registry',
                          mode,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => notifier.updatePrefs(
                        (c) => c.copyWith(
                          calculationConfig: const CalculationConfig(),
                        ),
                      ),
                      child: const Text('Reset Defaults'),
                    ),
                  ],
                ),
                Card(
                  child: Column(
                    children: [
                      _DropdownTile<AyanamsaSpec>(
                        icon: Icons.explore_outlined,
                        title: 'Ayanamsa · అయనాంశం',
                        value: cfg.ayanamsaSpec,
                        items: AyanamsaSpec.all,
                        labelBuilder: (v) => v.displayNameEn,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(
                            calculationConfig:
                                c.calculationConfig.copyWith(ayanamsaSpec: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _DropdownTile<SunriseConvention>(
                        icon: Icons.wb_twilight_rounded,
                        title: 'Sunrise Convention',
                        value: cfg.sunriseConvention,
                        items: SunriseConvention.values,
                        labelBuilder: (v) => switch (v) {
                          SunriseConvention.upperLimbStd =>
                            'Upper Limb Standard (−0°50′)',
                          SunriseConvention.imdRashtriya47 =>
                            'IMD Rashtriya Panchang (−0°47′)',
                          SunriseConvention.centreRefracted =>
                            'Disc Centre Refracted (−0°34′)',
                          SunriseConvention.centreGeometric =>
                            'Geometric Disc Centre (0°00′)',
                        },
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(
                            calculationConfig: c.calculationConfig
                                .copyWith(sunriseConvention: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.terrain_rounded),
                        title: const Text('Apply Observer Elevation Dip'),
                        subtitle: const Text(
                          'Off matches standard almanac sea-level horizon',
                        ),
                        value: cfg.applyElevationDip,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(
                            calculationConfig: c.calculationConfig
                                .copyWith(applyElevationDip: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _DropdownTile<DayLabelPolicy>(
                        icon: Icons.label_outline_rounded,
                        title: 'Day Label Policy',
                        value: cfg.dayLabelPolicy,
                        items: DayLabelPolicy.values,
                        labelBuilder: (v) => v.labelEn,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(
                            calculationConfig: c.calculationConfig
                                .copyWith(dayLabelPolicy: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _DropdownTile<FestivalTradition>(
                        icon: Icons.temple_hindu_outlined,
                        title: 'Festival Sampradaya',
                        value: cfg.festivalTradition,
                        items: FestivalTradition.values,
                        labelBuilder: (v) => v.labelEn,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(
                            calculationConfig: c.calculationConfig
                                .copyWith(festivalTradition: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _DropdownTile<SankrantiRulePack>(
                        icon: Icons.sunny,
                        title: 'Makara Sankranti Rule',
                        value: cfg.sankrantiRulePack,
                        items: SankrantiRulePack.values,
                        labelBuilder: (v) => v.labelEn,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(
                            calculationConfig: c.calculationConfig
                                .copyWith(sankrantiRulePack: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _DropdownTile<AyanaScheme>(
                        icon: Icons.swap_vert_rounded,
                        title: 'Ayana Scheme',
                        value: cfg.ayanaScheme,
                        items: AyanaScheme.values,
                        labelBuilder: (v) => v.labelEn,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(
                            calculationConfig:
                                c.calculationConfig.copyWith(ayanaScheme: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _DropdownTile<RuthuvuScheme>(
                        icon: Icons.eco_outlined,
                        title: 'Ruthuvu (Season) Scheme',
                        value: cfg.ruthuvuScheme,
                        items: RuthuvuScheme.values,
                        labelBuilder: (v) => v.labelEn,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(
                            calculationConfig:
                                c.calculationConfig.copyWith(ruthuvuScheme: v),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const _SectionHeader('Developer & Provenance'),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        key: const Key('open_debug_inspector_tile'),
                        leading: Icon(Icons.science_outlined, color: cs.primary),
                        title: const Text('Astronomical Debug Inspector'),
                        subtitle: const Text(
                          'Inspect raw DE440s longitudes, ΔT, profileKey & horizon timestamps',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DebugInspectorScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.verified_user_outlined),
                        title: const Text('Ephemeris & Open-Source Licenses'),
                        subtitle: const Text(
                          'NASA JPL NAIF DE440s acknowledgement & third-party licenses',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showAttributionDialog(context),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showAttributionDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ephemeris & Open-Source Attributions'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'NASA JPL Planetary & Lunar Ephemeris (DE440s)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 6),
              Text(
                'Planetary and lunar positions are computed offline directly from '
                'the unmodified NASA Jet Propulsion Laboratory (JPL) NAIF DE440s '
                'binary SPK kernel (Park et al., 2021, AJ 161:105; U.S. Government '
                'public domain). Coverage: 1849–2150 CE.',
              ),
              SizedBox(height: 8),
              SelectableText(
                'SHA-256: ${DE440sSpkEngine.expectedDe440sSha256}',
                style: TextStyle(fontFamily: 'monospace', fontSize: 11),
              ),
              SizedBox(height: 12),
              Text(
                'Pure-Dart Astronomical Kernel',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 4),
              Text(
                'IAU 2006 Fukushima–Williams precession, IAU 2000B nutation, '
                'relativistic aberration & solar deflection, and WGS-84 topocentric '
                'horizon solvers — 100% permissive runtime dependencies (zero GPL/AGPL).',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              showLicensePage(
                context: context,
                applicationName: 'తెలుగు పంచాంగం · Telugu Panchangam',
                applicationVersion: '0.1.0+1',
                applicationLegalese:
                    'NASA JPL NAIF DE440s ephemeris kernel (Public Domain). '
                    'All runtime dependencies are BSD/MIT/Apache-2.0 licensed.',
              );
            },
            child: const Text('View Package Licenses'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _DropdownTile<T> extends StatelessWidget {
  const _DropdownTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.titleSmall),
              ),
            ],
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            items: [
              for (final item in items)
                DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    labelBuilder(item),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ],
      ),
    );
  }
}
