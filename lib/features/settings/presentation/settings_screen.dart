import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation/astronomy/ayanamsa_spec.dart';
import '../../../calculation/astronomy/de440s_engine.dart';
import '../../../calculation/astronomy/horizon_solver.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../core/widgets/telugu_language_glyph.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../debug_inspector/presentation/debug_inspector_screen.dart';
import '../../location/presentation/location_picker_sheet.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Settings, Astronomical Convention Registry & NAIF DE440s Licenses ("సెట్టింగ్స్ / Settings" tab).
///
/// Full-bleed edge-to-edge scrolling + 100% pure Telugu localization when
/// `LanguageDisplayMode.telugu` is active + Telugu `'అ'` glyph instead of CJK `文A`.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static EdgeInsets _responsivePagePadding(double viewportWidth) {
    const maxContent = 1360.0;
    final basePad = viewportWidth >= 1200
        ? 28.0
        : viewportWidth >= 760
            ? 20.0
            : 14.0;
    final extra = math.max(0.0, (viewportWidth - maxContent) / 2.0);
    return EdgeInsets.fromLTRB(basePad + extra, 12, basePad + extra, 32);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(preferencesProvider);
    final loc = ref.watch(activeLocationProvider).value;
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = _responsivePagePadding(constraints.maxWidth);

        return prefsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error loading settings: $e')),
          data: (prefs) {
            final mode = prefs.languageMode;
            final pureTe = mode == LanguageDisplayMode.telugu;
            final cfg = prefs.calculationConfig;
            final notifier = ref.read(preferencesProvider.notifier);

            return ListView(
              padding: pad,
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
                        leading: TeluguLanguageGlyph(
                          size: 24,
                          color: cs.primary,
                        ),
                        title: Text(
                          PanchangamFormatters.inlineText(
                            'భాషా విధానం',
                            'Language Mode',
                            mode,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: SegmentedButton<LanguageDisplayMode>(
                            segments: [
                              ButtonSegment(
                                value: LanguageDisplayMode.bilingual,
                                label: Text(pureTe ? 'రెండూ' : 'Both'),
                              ),
                              const ButtonSegment(
                                value: LanguageDisplayMode.telugu,
                                label: Text('తెలుగు'),
                              ),
                              ButtonSegment(
                                value: LanguageDisplayMode.english,
                                label: Text(pureTe ? 'ఆంగ్లం' : 'English'),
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
                        title: Text(
                          PanchangamFormatters.inlineText(
                            'రూప వర్ణం',
                            'Theme',
                            mode,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: SegmentedButton<String>(
                            segments: [
                              ButtonSegment(
                                value: 'SYSTEM',
                                label: Text(pureTe ? 'వ్యవస్థ' : 'System'),
                              ),
                              ButtonSegment(
                                value: 'LIGHT',
                                label: Text(pureTe ? 'వెలుగు' : 'Light'),
                              ),
                              ButtonSegment(
                                value: 'DARK',
                                label: Text(pureTe ? 'చీకటి' : 'Dark'),
                              ),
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
                        title: Text(
                          pureTe
                              ? '24-గంటల సమయ విధానం'
                              : '24-Hour Time Format',
                        ),
                        subtitle: Text(
                          pureTe
                              ? 'మ. 02:30 కు బదులుగా 14:30 చూపుతుంది'
                              : 'Use 14:30 instead of 02:30 PM',
                        ),
                        value: prefs.use24hFormat,
                        onChanged: (v) => notifier.updatePrefs(
                          (c) => c.copyWith(use24hFormat: v),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.location_on_outlined),
                        title: Text(
                          PanchangamFormatters.inlineText(
                            'ఎంచుకున్న ప్రాంతం',
                            'Active Location',
                            mode,
                          ),
                        ),
                        subtitle: Text(
                          loc == null
                              ? (pureTe ? 'హైదరాబాద్' : 'Hyderabad')
                              : pureTe
                                  ? '${loc.cityNameTe} (${loc.stateRegionTe})'
                                  : '${loc.cityNameTe} · ${loc.cityNameEn} (${loc.timezoneId})',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => showLocationPickerSheet(context),
                      ),
                      const Divider(height: 1),
                      _DropdownTile<StateHolidayScope>(
                        icon: Icons.account_balance_outlined,
                        title: pureTe
                            ? 'రాష్ట్ర ప్రభుత్వ సెలవుల పరిధి'
                            : 'Regional Holidays Scope',
                        value: prefs.stateHolidayScope,
                        items: StateHolidayScope.values,
                        labelBuilder: (v) => pureTe ? v.labelTe : v.labelEn,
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
                      child: Text(
                        pureTe ? 'మూల అమరికలు' : 'Reset Defaults',
                      ),
                    ),
                  ],
                ),
                Card(
                  child: Column(
                    children: [
                      _DropdownTile<AyanamsaSpec>(
                        icon: Icons.explore_outlined,
                        title: PanchangamFormatters.inlineText(
                          'అయనాంశం',
                          'Ayanamsa',
                          mode,
                        ),
                        value: cfg.ayanamsaSpec,
                        items: AyanamsaSpec.all,
                        labelBuilder: (v) =>
                            pureTe ? v.displayNameTe : v.displayNameEn,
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
                        title: pureTe
                            ? 'సూర్యోదయ గణన సంప్రదాయం'
                            : 'Sunrise Convention',
                        value: cfg.sunriseConvention,
                        items: SunriseConvention.values,
                        labelBuilder: (v) => switch (v) {
                          SunriseConvention.upperLimbStd => pureTe
                              ? 'సూర్య బింబ పై అంచు ప్రామాణికం (−0°50′)'
                              : 'Upper Limb Standard (−0°50′)',
                          SunriseConvention.imdRashtriya47 => pureTe
                              ? 'రాష్ట్రీయ పంచాంగ ప్రమాణం (−0°47′)'
                              : 'IMD Rashtriya Panchang (−0°47′)',
                          SunriseConvention.centreRefracted => pureTe
                              ? 'సూర్య బింబ కేంద్రం — వక్రీభవనం (−0°34′)'
                              : 'Disc Centre Refracted (−0°34′)',
                          SunriseConvention.centreGeometric => pureTe
                              ? 'సూర్య బింబ జ్యామితీయ కేంద్రం (0°00′)'
                              : 'Geometric Disc Centre (0°00′)',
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
                        title: Text(
                          pureTe
                              ? 'పరిశీలకుని సముద్రమట్ట ఎత్తు సవరణ'
                              : 'Apply Observer Elevation Dip',
                        ),
                        subtitle: Text(
                          pureTe
                              ? 'ఆఫ్ చేసినప్పుడు ప్రామాణిక పంచాంగ క్షితిజ సమాంతరానికి సరిపోలుతుంది'
                              : 'Off matches standard almanac sea-level horizon',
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
                        title: pureTe
                            ? 'దిన తిథి నిర్ణయ విధానం'
                            : 'Day Label Policy',
                        value: cfg.dayLabelPolicy,
                        items: DayLabelPolicy.values,
                        labelBuilder: (v) => pureTe ? v.labelTe : v.labelEn,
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
                        title: pureTe
                            ? 'పండుగల సంప్రదాయం'
                            : 'Festival Sampradaya',
                        value: cfg.festivalTradition,
                        items: FestivalTradition.values,
                        labelBuilder: (v) => pureTe ? v.labelTe : v.labelEn,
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
                        title: pureTe
                            ? 'మకర సంక్రాంతి నిర్ణయ నియమం'
                            : 'Makara Sankranti Rule',
                        value: cfg.sankrantiRulePack,
                        items: SankrantiRulePack.values,
                        labelBuilder: (v) => pureTe ? v.labelTe : v.labelEn,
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
                        title: pureTe ? 'అయన విధానం' : 'Ayana Scheme',
                        value: cfg.ayanaScheme,
                        items: AyanaScheme.values,
                        labelBuilder: (v) => pureTe ? v.labelTe : v.labelEn,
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
                        title: pureTe ? 'ఋతువు విధానం' : 'Ruthuvu (Season) Scheme',
                        value: cfg.ruthuvuScheme,
                        items: RuthuvuScheme.values,
                        labelBuilder: (v) => pureTe ? v.labelTe : v.labelEn,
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
                _SectionHeader(
                  pureTe
                      ? 'సాంకేతిక తనిఖీ & ప్రమాణాలు'
                      : 'Developer & Provenance',
                ),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        key: const Key('open_debug_inspector_tile'),
                        leading:
                            Icon(Icons.science_outlined, color: cs.primary),
                        title: Text(
                          pureTe
                              ? 'ఖగోళ సాంకేతిక తనిఖీ (DE440s)'
                              : 'Astronomical Debug Inspector',
                        ),
                        subtitle: Text(
                          pureTe
                              ? 'సూర్య చంద్ర రేఖాంశాలు, ΔT, ప్రొఫైల్ కీ & సూర్యోదయ సమయాల పరిశీలన'
                              : 'Inspect raw DE440s longitudes, ΔT, profileKey & horizon timestamps',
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
                        title: Text(
                          pureTe
                              ? 'ఖగోళ మూలాలు & సాఫ్ట్‌వేర్ అనుమతులు'
                              : 'Ephemeris & Open-Source Licenses',
                        ),
                        subtitle: Text(
                          pureTe
                              ? 'నాసా జె.పి.ఎల్ DE440s వివరాలు & ఓపెన్ సోర్స్ లైసెన్సులు'
                              : 'NASA JPL NAIF DE440s acknowledgement & third-party licenses',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showAttributionDialog(context, pureTe),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAttributionDialog(BuildContext context, bool pureTe) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          pureTe
              ? 'ఖగోళ మూలాలు & అనుమతులు'
              : 'Ephemeris & Open-Source Attributions',
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                pureTe
                    ? 'నాసా జె.పి.ఎల్ గ్రహ-చంద్ర గణన పట్టిక (DE440s)'
                    : 'NASA JPL Planetary & Lunar Ephemeris (DE440s)',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                pureTe
                    ? 'సూర్య చంద్రుల స్థానములు నాసా జెట్ ప్రొపల్షన్ లాబొరేటరీ (NASA JPL NAIF DE440s) వారి అసలు బైనరీ SPK కెర్నల్ ఆధారంగా ఆఫ్‌లైన్‌లో గణించబడుతున్నాయి (1849–2150 CE).'
                    : 'Planetary and lunar positions are computed offline directly from '
                        'the unmodified NASA Jet Propulsion Laboratory (JPL) NAIF DE440s '
                        'binary SPK kernel (Park et al., 2021, AJ 161:105; U.S. Government '
                        'public domain). Coverage: 1849–2150 CE.',
              ),
              const SizedBox(height: 8),
              const SelectableText(
                'SHA-256: ${DE440sSpkEngine.expectedDe440sSha256}',
                style: TextStyle(fontFamily: 'monospace', fontSize: 11),
              ),
              const SizedBox(height: 12),
              Text(
                pureTe
                    ? 'స్వచ్ఛమైన డార్ట్ ఖగోళ యంత్రం'
                    : 'Pure-Dart Astronomical Kernel',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                pureTe
                    ? 'IAU 2006 అయన చలనం, IAU 2000B అక్ష చలనం, సాపేక్షతా కాంతి వక్రీభవనం మరియు WGS-84 క్షితిజ గణనలతో నిర్మించబడింది.'
                    : 'IAU 2006 Fukushima–Williams precession, IAU 2000B nutation, '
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
            child: Text(
              pureTe ? 'ప్యాకేజీ లైసెన్సులు చూడండి' : 'View Package Licenses',
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(pureTe ? 'మూసివేయండి' : 'Close'),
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
                child:
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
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
