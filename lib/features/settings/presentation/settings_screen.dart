import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation/astronomy/ayanamsa_spec.dart';
import '../../../calculation/astronomy/de440s_engine.dart';
import '../../../calculation/astronomy/horizon_solver.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../core/widgets/telugu_language_glyph.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../debug_inspector/presentation/debug_inspector_screen.dart';
import '../../location/presentation/location_picker_sheet.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Settings, Astronomical Convention Registry & NAIF DE440s Licenses.
///
/// Modernised 2026 progressive-disclosure hierarchy:
/// - Everyday Display & Location controls upfront
/// - Collapsible Astronomical Conventions group with active summary pill
/// - Non-truncating bottom-sheet option selectors (replacing cramped dropdowns)
/// - Crisp Surya-Chandra app identity & diagnostics footer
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

  static String _sunriseLabel(SunriseConvention v, bool pureTe) => switch (v) {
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
      };

  static String _sunriseShort(SunriseConvention v, bool pureTe) => switch (v) {
        SunriseConvention.upperLimbStd => pureTe ? 'పై అంచు' : 'Upper Limb',
        SunriseConvention.imdRashtriya47 => pureTe ? 'రాష్ట్రీయ' : 'IMD −47′',
        SunriseConvention.centreRefracted => pureTe ? 'కేంద్రం' : 'Centre',
        SunriseConvention.centreGeometric => pureTe ? 'జ్యామితీయ' : 'Geometric',
      };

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

            final conventionSummary = pureTe
                ? '${cfg.ayanamsaSpec.displayNameTe} · ${_sunriseShort(cfg.sunriseConvention, true)} · ${cfg.festivalTradition.labelTe}'
                : '${cfg.ayanamsaSpec.displayNameEn} · ${_sunriseShort(cfg.sunriseConvention, false)} · ${cfg.festivalTradition.labelEn}';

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
                            showSelectedIcon: false,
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
                            onSelectionChanged: (s) {
                              HapticFeedback.selectionClick();
                              notifier.updatePrefs(
                                (c) => c.copyWith(languageMode: s.first),
                              );
                            },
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
                            showSelectedIcon: false,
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
                            onSelectionChanged: (s) {
                              HapticFeedback.selectionClick();
                              notifier.updatePrefs(
                                (c) => c.copyWith(themeMode: s.first),
                              );
                            },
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
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          notifier.updatePrefs(
                            (c) => c.copyWith(use24hFormat: v),
                          );
                        },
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
                      _OptionPickerTile<StateHolidayScope>(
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
                _SectionHeader(
                  PanchangamFormatters.primaryText(
                    'ఖగోళ & పంచాంగ సంప్రదాయాలు',
                    'Astronomical Conventions',
                    mode,
                  ),
                ),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      leading: Icon(Icons.explore_outlined, color: cs.primary),
                      title: Text(
                        pureTe
                            ? 'పంచాంగ గణన సంప్రదాయాలు (7)'
                            : 'Panchangam Calculation Rules (7)',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      subtitle: Text(
                        conventionSummary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      children: [
                        const Divider(height: 1),
                        _OptionPickerTile<AyanamsaSpec>(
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
                        _OptionPickerTile<SunriseConvention>(
                          icon: Icons.wb_twilight_rounded,
                          title: pureTe
                              ? 'సూర్యోదయ గణన సంప్రదాయం'
                              : 'Sunrise Convention',
                          value: cfg.sunriseConvention,
                          items: SunriseConvention.values,
                          labelBuilder: (v) => _sunriseLabel(v, pureTe),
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
                                : 'Observer Elevation Dip',
                          ),
                          subtitle: Text(
                            pureTe
                                ? 'ఆఫ్ చేసినప్పుడు ప్రామాణిక పంచాంగ క్షితిజ సమాంతరానికి సరిపోలుతుంది'
                                : 'Off matches standard almanac sea-level horizon',
                          ),
                          value: cfg.applyElevationDip,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            notifier.updatePrefs(
                              (c) => c.copyWith(
                                calculationConfig: c.calculationConfig
                                    .copyWith(applyElevationDip: v),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        _OptionPickerTile<DayLabelPolicy>(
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
                        _OptionPickerTile<FestivalTradition>(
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
                        _OptionPickerTile<SankrantiRulePack>(
                          icon: Icons.wb_sunny_outlined,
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
                        _OptionPickerTile<AyanaScheme>(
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
                        _OptionPickerTile<RuthuvuScheme>(
                          icon: Icons.eco_outlined,
                          title: pureTe
                              ? 'ఋతువు విధానం'
                              : 'Ruthuvu (Season) Scheme',
                          value: cfg.ruthuvuScheme,
                          items: RuthuvuScheme.values,
                          labelBuilder: (v) => pureTe ? v.labelTe : v.labelEn,
                          onChanged: (v) => notifier.updatePrefs(
                            (c) => c.copyWith(
                              calculationConfig: c.calculationConfig
                                  .copyWith(ruthuvuScheme: v),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                notifier.updatePrefs(
                                  (c) => c.copyWith(
                                    calculationConfig:
                                        const CalculationConfig(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.restore_rounded, size: 17),
                              label: Text(
                                pureTe ? 'మూల అమరికలు' : 'Reset Defaults',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _SectionHeader(
                  pureTe
                      ? 'సాంకేతిక తనిఖీ & ప్రమాణాలు'
                      : 'Diagnostics & Provenance',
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
                              ? 'సూర్య చంద్ర రేఖాంశాలు, ΔT, ప్రొఫైల్ కీ & సూర్యోదయ సమయాలు'
                              : 'Raw DE440s longitudes, ΔT, profileKey & UTC horizon times',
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
                        leading: ClipOval(
                          child: Image.asset(
                            'assets/icon/app_icon.png',
                            width: 30,
                            height: 30,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.verified_user_outlined),
                          ),
                        ),
                        title: Text(
                          pureTe
                              ? 'ఖగోళ మూలాలు & సాఫ్ట్‌వేర్ అనుమతులు'
                              : 'Ephemeris & Open-Source Licenses',
                        ),
                        subtitle: Text(
                          pureTe
                              ? 'నాసా జె.పి.ఎల్ DE440s (1849–2150) · 100% ఆఫ్‌లైన్'
                              : 'NASA JPL DE440s (1849–2150) · 100% Offline · v0.1.0',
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
                    'Noto Sans Telugu (SIL OFL 1.1). '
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

/// Non-truncating modern mobile preference row that opens a sleek modal sheet
/// displaying full multi-line Telugu/English labels for every option.
class _OptionPickerTile<T> extends StatelessWidget {
  const _OptionPickerTile({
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

  Future<void> _openSheet(BuildContext context) async {
    unawaited(HapticFeedback.selectionClick());
    final cs = Theme.of(context).colorScheme;
    final selected = await showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, idx) {
                    final item = items[idx];
                    final isActive = item == value;
                    return Material(
                      color: isActive
                          ? cs.primary.withValues(alpha: 0.14)
                          : cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(PanchangamRadii.sm),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(PanchangamRadii.sm),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.of(ctx).pop(item);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(PanchangamRadii.sm),
                            border: Border.all(
                              color: isActive ? cs.primary : cs.outlineVariant,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  labelBuilder(item),
                                  style: Theme.of(ctx)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: isActive
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isActive
                                            ? cs.primary
                                            : cs.onSurface,
                                      ),
                                ),
                              ),
                              if (isActive) ...[
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: cs.primary,
                                  size: 20,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected != null && selected != value) {
      onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, size: 20, color: cs.onSurfaceVariant),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          labelBuilder(value),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
      trailing: Icon(
        Icons.unfold_more_rounded,
        size: 20,
        color: cs.onSurfaceVariant,
      ),
      onTap: () => _openSheet(context),
    );
  }
}
