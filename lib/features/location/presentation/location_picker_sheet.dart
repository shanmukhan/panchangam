import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/panchangam_formatters.dart';
import '../../../domain/entities/convention_registry.dart';
import '../../../domain/entities/geo_location.dart';
import '../../panchangam/application/panchangam_providers.dart';

/// Opens the searchable Location Picker bottom sheet (Built-in cities,
/// Favorites, GPS detection, and Custom Location creation).
Future<void> showLocationPickerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const LocationPickerSheet(),
  );
}

class LocationPickerSheet extends ConsumerStatefulWidget {
  const LocationPickerSheet({super.key});

  @override
  ConsumerState<LocationPickerSheet> createState() =>
      _LocationPickerSheetState();
}

class _LocationPickerSheetState extends ConsumerState<LocationPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';
  String _regionFilter = 'ALL'; // ALL | TG | AP | IN | GLOBAL
  bool _detectingGps = false;
  String? _gpsMessage;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectLocation(GeoLocation loc) async {
    await HapticFeedback.selectionClick();
    await ref
        .read(preferencesProvider.notifier)
        .updatePrefs((c) => c.copyWith(activeLocationId: loc.id));
    if (mounted) Navigator.of(context).pop();
  }

  static String _shortTzLabel(String tzId) {
    if (tzId == 'Asia/Kolkata') return 'IST';
    final slash = tzId.lastIndexOf('/');
    return (slash >= 0 ? tzId.substring(slash + 1) : tzId).replaceAll('_', ' ');
  }

  static String _compactCoords(double lat, double lon) {
    final ns = lat >= 0 ? 'N' : 'S';
    final ew = lon >= 0 ? 'E' : 'W';
    return '${lat.abs().toStringAsFixed(2)}°$ns, ${lon.abs().toStringAsFixed(2)}°$ew';
  }

  Future<void> _detectGpsLocation() async {
    setState(() {
      _detectingGps = true;
      _gpsMessage = null;
    });
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        setState(() => _gpsMessage = 'Location services are disabled.');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        setState(
          () => _gpsMessage =
              'Location permission denied. Choose a city or add custom coordinates.',
        );
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 8),
        ),
      );
      var tzId = 'Asia/Kolkata';
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        final candidate = info.identifier;
        tz.getLocation(candidate); // validate against tzdata
        tzId = candidate;
      } catch (_) {
        // Fallback to IST if platform timezone cannot be resolved
      }
      final repo = ref.read(panchangamRepositoryProvider);
      final added = await repo.addCustomLocation(
        cityNameEn:
            'GPS (${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)})',
        cityNameTe:
            'జీపీఎస్ (${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)})',
        stateRegionEn: tzId,
        countryCode: 'GPS',
        latitude: pos.latitude,
        longitude: pos.longitude,
        elevationM: pos.altitude.isFinite ? pos.altitude.clamp(0.0, 6000.0) : 0.0,
        timezoneId: tzId,
      );
      ref.invalidate(locationsProvider);
      await _selectLocation(added);
    } catch (e) {
      if (mounted) {
        setState(() => _gpsMessage = 'Could not detect GPS: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _detectingGps = false);
      }
    }
  }

  Future<void> _openAddCustomDialog(bool pureTe) async {
    final added = await showDialog<GeoLocation>(
      context: context,
      builder: (_) => _AddCustomLocationDialog(pureTe: pureTe),
    );
    if (added != null) {
      ref.invalidate(locationsProvider);
      await _selectLocation(added);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final prefs = ref.watch(preferencesProvider).value;
    final mode = prefs?.languageMode ?? LanguageDisplayMode.bilingual;
    final activeId = prefs?.activeLocationId ?? GeoLocation.hyderabad.id;
    final locationsAsync = ref.watch(locationsProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          PanchangamFormatters.primaryText(
                            'ప్రాంతం ఎంచుకోండి',
                            'Select Location',
                            mode,
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (mode == LanguageDisplayMode.bilingual)
                          Text(
                            'Select Location · Offline global coordinates',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _openAddCustomDialog(
                      mode == LanguageDisplayMode.telugu,
                    ),
                    icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                    label: Text(
                      mode == LanguageDisplayMode.telugu ? 'కొత్తది' : 'Custom',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: mode == LanguageDisplayMode.telugu
                      ? 'నగరం లేదా రాష్ట్రం వెతకండి...'
                      : 'Search city, Telugu name, or state...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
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
              const SizedBox(height: 10),
              // Quick GPS Action + Region Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ActionChip(
                      avatar: _detectingGps
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location_rounded, size: 16),
                      label: Text(
                        mode == LanguageDisplayMode.telugu
                            ? 'జీపీఎస్ వాడండి'
                            : 'Use GPS',
                      ),
                      onPressed: _detectingGps ? null : _detectGpsLocation,
                    ),
                    const SizedBox(width: 8),
                    for (final entry in const [
                      ('ALL', 'All', 'అన్నీ'),
                      ('TG', 'Telangana', 'తెలంగాణ'),
                      ('AP', 'Andhra Pradesh', 'ఆంధ్రప్రదేశ్'),
                      ('IN', 'India', 'భారతదేశం'),
                      ('GLOBAL', 'Global', 'విదేశాలు'),
                    ]) ...[
                      ChoiceChip(
                        label: Text(
                          mode == LanguageDisplayMode.telugu
                              ? entry.$3
                              : entry.$2,
                        ),
                        selected: _regionFilter == entry.$1,
                        onSelected: (_) =>
                            setState(() => _regionFilter = entry.$1),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              if (_gpsMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _gpsMessage!,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: cs.error),
                ),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: locationsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (locations) {
                    final filtered = locations.where((loc) {
                      final matchesRegion = switch (_regionFilter) {
                        'TG' => loc.stateRegionEn == 'Telangana',
                        'AP' => loc.stateRegionEn == 'Andhra Pradesh',
                        'IN' => loc.countryCode == 'IN',
                        'GLOBAL' => loc.countryCode != 'IN',
                        _ => true,
                      };
                      if (!matchesRegion) return false;
                      if (_query.isEmpty) return true;
                      return loc.cityNameEn.toLowerCase().contains(_query) ||
                          loc.cityNameTe.toLowerCase().contains(_query) ||
                          loc.stateRegionEn.toLowerCase().contains(_query) ||
                          loc.stateRegionTe.toLowerCase().contains(_query) ||
                          loc.timezoneId.toLowerCase().contains(_query);
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Text(
                          mode == LanguageDisplayMode.telugu
                              ? 'సరిపోయే నగరాలు లేవు. కొత్త ప్రాంతాన్ని జోడించండి.'
                              : 'No matching cities. Tap Custom to add any coordinates.',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return ListView.separated(
                      controller: scrollController,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final loc = filtered[index];
                        final isSelected = loc.id == activeId;
                        return Card(
                          color: isSelected
                              ? cs.primary.withValues(alpha: 0.14)
                              : cs.surfaceContainerLow,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(PanchangamRadii.md),
                            side: BorderSide(
                              color: isSelected ? cs.primary : cs.outlineVariant,
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(PanchangamRadii.md),
                            ),
                            onTap: () => _selectLocation(loc),
                            leading: CircleAvatar(
                              backgroundColor: isSelected
                                  ? cs.primary
                                  : cs.surfaceContainerHigh,
                              foregroundColor: isSelected
                                  ? cs.onPrimary
                                  : cs.onSurfaceVariant,
                              child: Icon(
                                isSelected
                                    ? Icons.check_rounded
                                    : (loc.isBuiltin
                                        ? Icons.location_city_rounded
                                        : Icons.pin_drop_rounded),
                                size: 20,
                              ),
                            ),
                            title: Text(
                              PanchangamFormatters.inlineText(
                                loc.cityNameTe,
                                loc.cityNameEn,
                                mode,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${PanchangamFormatters.primaryText(loc.stateRegionTe, loc.stateRegionEn, mode)} · '
                              '${_compactCoords(loc.latitude, loc.longitude)} · ${_shortTzLabel(loc.timezoneId)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                                fontFeatures: PanchangamTypography.tabular,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Favorite',
                                  icon: Icon(
                                    loc.isFavorite
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: loc.isFavorite
                                        ? const Color(0xFFD4941A)
                                        : cs.onSurfaceVariant,
                                  ),
                                  onPressed: () async {
                                    await ref
                                        .read(panchangamRepositoryProvider)
                                        .toggleFavoriteLocation(
                                          loc.id,
                                          !loc.isFavorite,
                                        );
                                    ref.invalidate(locationsProvider);
                                  },
                                ),
                                if (!loc.isBuiltin)
                                  IconButton(
                                    tooltip: 'Delete custom location',
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: cs.error,
                                    ),
                                    onPressed: () async {
                                      await ref
                                          .read(panchangamRepositoryProvider)
                                          .deleteCustomLocation(loc.id);
                                      if (loc.id == activeId) {
                                        await ref
                                            .read(preferencesProvider.notifier)
                                            .updatePrefs(
                                              (c) => c.copyWith(
                                                activeLocationId:
                                                    GeoLocation.hyderabad.id,
                                              ),
                                            );
                                      }
                                      ref.invalidate(locationsProvider);
                                    },
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AddCustomLocationDialog extends ConsumerStatefulWidget {
  const _AddCustomLocationDialog({this.pureTe = false});

  final bool pureTe;

  @override
  ConsumerState<_AddCustomLocationDialog> createState() =>
      _AddCustomLocationDialogState();
}

class _AddCustomLocationDialogState
    extends ConsumerState<_AddCustomLocationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameEn = TextEditingController();
  final _nameTe = TextEditingController();
  final _stateEn = TextEditingController(text: 'Custom');
  final _lat = TextEditingController();
  final _lon = TextEditingController();
  final _elev = TextEditingController(text: '0');
  String _tzId = 'Asia/Kolkata';

  static const _commonTimezones = [
    'Asia/Kolkata',
    'America/New_York',
    'America/Chicago',
    'America/Denver',
    'America/Los_Angeles',
    'America/Toronto',
    'Europe/London',
    'Europe/Berlin',
    'Asia/Dubai',
    'Asia/Singapore',
    'Australia/Sydney',
    'Pacific/Auckland',
    'UTC',
  ];

  @override
  void dispose() {
    _nameEn.dispose();
    _nameTe.dispose();
    _stateEn.dispose();
    _lat.dispose();
    _lon.dispose();
    _elev.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(panchangamRepositoryProvider);
    final loc = await repo.addCustomLocation(
      cityNameEn: _nameEn.text.trim(),
      cityNameTe: _nameTe.text.trim(),
      stateRegionEn: _stateEn.text.trim(),
      countryCode: 'CUSTOM',
      latitude: double.parse(_lat.text.trim()),
      longitude: double.parse(_lon.text.trim()),
      elevationM: double.tryParse(_elev.text.trim()) ?? 0.0,
      timezoneId: _tzId,
    );
    if (mounted) Navigator.of(context).pop(loc);
  }

  @override
  Widget build(BuildContext context) {
    final te = widget.pureTe;
    return AlertDialog(
      title: Text(te ? 'కొత్త ప్రాంతాన్ని జోడించండి' : 'Add Custom Location'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameEn,
                decoration: InputDecoration(
                  labelText:
                      te ? 'నగరం పేరు (ఆంగ్లం / తెలుగు) *' : 'City Name (English) *',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? (te ? 'తప్పనిసరి' : 'Required')
                    : null,
              ),
              TextFormField(
                controller: _nameTe,
                decoration: InputDecoration(
                  labelText: te
                      ? 'నగరం పేరు (తెలుగులో)'
                      : 'నగరం పేరు (Telugu, optional)',
                ),
              ),
              TextFormField(
                controller: _stateEn,
                decoration: InputDecoration(
                  labelText: te ? 'రాష్ట్రం / ప్రాంతం' : 'State / Region',
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _lat,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: te ? 'అక్షాంశం (Lat) *' : 'Latitude *',
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n < -89.9 || n > 89.9) {
                          return '-89.9..89.9';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _lon,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: te ? 'రేఖాంశం (Lon) *' : 'Longitude *',
                      ),
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n < -180.0 || n > 180.0) {
                          return '-180..180';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: _elev,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: te ? 'సముద్రమట్ట ఎత్తు (మీటర్లు)' : 'Elevation (meters)',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _tzId,
                decoration: InputDecoration(
                  labelText: te ? 'సమయ మండలి (Timezone)' : 'IANA Timezone',
                ),
                items: [
                  for (final z in _commonTimezones)
                    DropdownMenuItem(value: z, child: Text(z)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _tzId = v);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(te ? 'రద్దు' : 'Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(te ? 'భద్రపరచండి' : 'Save'),
        ),
      ],
    );
  }
}
