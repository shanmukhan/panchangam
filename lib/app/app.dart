import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/panchangam_formatters.dart';
import '../core/widgets/telugu_language_glyph.dart';
import '../domain/entities/convention_registry.dart';
import '../domain/entities/geo_location.dart';
import '../features/calendar/presentation/calendar_screen.dart';
import '../features/festivals/presentation/festivals_explorer_screen.dart';
import '../features/home/presentation/home_panchangam_screen.dart';
import '../features/location/presentation/location_picker_sheet.dart';
import '../features/panchangam/application/panchangam_providers.dart';
import '../features/settings/presentation/settings_screen.dart';

/// Root Material 3 application widget for Telugu Panchangam (`తెలుగు పంచాంగం`).
///
/// Uses Flutter's built-in `MaterialApp.router` so every tab and Calendar/Festival
/// date drill-down (`#/`, `#/calendar`, `#/day/YYYY-MM-DD?from=calendar`,
/// `#/festivals`, `#/settings`) pushes clean browser History & Android Back
/// entries — pressing Back from a Calendar date returns to Calendar (and from
/// Calendar returns to `నేఁడు` / Today) instead of exiting the web app.
class TeluguPanchangamApp extends ConsumerStatefulWidget {
  const TeluguPanchangamApp({super.key});

  @override
  ConsumerState<TeluguPanchangamApp> createState() =>
      _TeluguPanchangamAppState();
}

class _TeluguPanchangamAppState extends ConsumerState<TeluguPanchangamApp> {
  late final _PanchangamRouterDelegate _routerDelegate;
  final _routeParser = const _PanchangamRouteInformationParser();

  @override
  void initState() {
    super.initState();
    _routerDelegate = _PanchangamRouterDelegate(ref);
  }

  @override
  void dispose() {
    _routerDelegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'తెలుగు పంచాంగం · Telugu Panchangam',
      debugShowCheckedModeBanner: false,
      theme: PanchangamTheme.light(),
      darkTheme: PanchangamTheme.dark(),
      themeMode: themeMode,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('te'),
      ],
      routerDelegate: _routerDelegate,
      routeInformationParser: _routeParser,
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: PanchangamTheme.systemUiStyle(brightness),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

class _PanchangamRouteInformationParser
    extends RouteInformationParser<AppNavHistoryEntry> {
  const _PanchangamRouteInformationParser();

  @override
  Future<AppNavHistoryEntry> parseRouteInformation(
    RouteInformation routeInformation,
  ) async {
    final uri = routeInformation.uri;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) {
      return const AppNavHistoryEntry(tab: 0);
    }
    if (segments.first == 'day' && segments.length >= 2) {
      final fromParam = uri.queryParameters['from'];
      final fromTab = switch (fromParam) {
        'calendar' => 1,
        'festivals' => 2,
        _ => null,
      };
      return AppNavHistoryEntry(
        tab: 0,
        detailDateIso: segments[1],
        fromTab: fromTab,
      );
    }
    return switch (segments.first) {
      'calendar' => const AppNavHistoryEntry(tab: 1),
      'festivals' => const AppNavHistoryEntry(tab: 2),
      'settings' => const AppNavHistoryEntry(tab: 3),
      _ => const AppNavHistoryEntry(tab: 0),
    };
  }

  @override
  RouteInformation restoreRouteInformation(AppNavHistoryEntry configuration) {
    return RouteInformation(uri: Uri.parse(configuration.toLocation()));
  }
}

class _PanchangamRouterDelegate extends RouterDelegate<AppNavHistoryEntry>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppNavHistoryEntry> {
  _PanchangamRouterDelegate(this._ref) {
    _sub = _ref.listenManual<AppNavHistoryEntry>(
      appNavigationProvider,
      (_, _) => notifyListeners(),
    );
  }

  final WidgetRef _ref;
  late final ProviderSubscription<AppNavHistoryEntry> _sub;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  AppNavHistoryEntry get currentConfiguration =>
      _ref.read(appNavigationProvider);

  @override
  Future<void> setNewRoutePath(AppNavHistoryEntry configuration) async {
    _ref.read(appNavigationProvider.notifier).applyExternalRoute(configuration);
  }

  @override
  Future<bool> popRoute() async {
    final nav = navigatorKey.currentState;
    if (nav != null && nav.canPop()) {
      return nav.maybePop();
    }
    return _ref.read(appNavigationProvider.notifier).handleBack();
  }

  @override
  Widget build(BuildContext context) {
    final navEntry = _ref.read(appNavigationProvider);
    final showDetailPage =
        navEntry.detailDateIso != null && navEntry.fromTab != null;

    return Navigator(
      key: navigatorKey,
      pages: [
        const MaterialPage<void>(
          key: ValueKey('panchangam_shell'),
          name: '/',
          child: PanchangamAdaptiveShell(),
        ),
        if (showDetailPage)
          MaterialPage<void>(
            key: ValueKey('day_detail_${navEntry.fromTab}'),
            name: navEntry.toLocation(),
            child: PanchangamDateDetailPage(
              returnTab: navEntry.fromTab!,
            ),
          ),
      ],
      onDidRemovePage: (Page<Object?> page) {
        if (page.key is ValueKey<String> &&
            (page.key! as ValueKey<String>).value.startsWith('day_detail_')) {
          _ref.read(appNavigationProvider.notifier).onDetailPagePopped();
        }
      },
    );
  }

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

/// Dedicated pushed [MaterialPage] route for viewing a specific date's detailed
/// Panchangam drilled down from Calendar (`returnTab: 1`) or Festivals (`returnTab: 2`).
///
/// Being a genuine Navigator page ensures:
/// - The underlying `CalendarScreen` stays mounted (preserving exact month,
///   selected date, and scroll position).
/// - Android system back gestures, Android back button, iOS interactive
///   left-edge swipe back, and `Navigator.pop()` all work natively without
///   forwarding touch events to the calendar underneath.
class PanchangamDateDetailPage extends ConsumerWidget {
  const PanchangamDateDetailPage({
    super.key,
    required this.returnTab,
  });

  final int returnTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider).value;
    final mode = prefs?.languageMode ?? LanguageDisplayMode.bilingual;
    final location =
        ref.watch(activeLocationProvider).value ?? GeoLocation.hyderabad;
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail =
            constraints.maxWidth >= PanchangamAdaptiveShell.railBreakpoint;

        final detailBody = SelectionArea(
          child: HomePanchangamScreen(
            isPushedDetail: true,
            returnTab: returnTab,
          ),
        );

        if (!useRail) {
          final pureTe = mode == LanguageDisplayMode.telugu;
          final returnLabel = switch (returnTab) {
            1 => pureTe ? 'క్యాలెండర్' : 'Calendar',
            2 => pureTe ? 'పండుగలు' : 'Festivals',
            _ => pureTe ? 'నేఁడు' : 'Today',
          };
          final selectedDate = ref.watch(selectedDateProvider);
          final now = DateTime.now();
          final isToday = selectedDate.year == now.year &&
              selectedDate.month == now.month &&
              selectedDate.day == now.day;

          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                key: const Key('detail_back_button'),
                tooltip: returnLabel,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).maybePop();
                },
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              titleSpacing: 0,
              title: Text(
                returnLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              actions: [
                if (!isToday)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: TextButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        ref.read(selectedDateProvider.notifier).goToday();
                      },
                      icon: const Icon(Icons.today_rounded, size: 17),
                      label: Text(pureTe ? 'నేఁడు' : 'Today'),
                    ),
                  ),
              ],
            ),
            body: SafeArea(
              top: false,
              child: detailBody,
            ),
          );
        }

        final labels = [
          mode == LanguageDisplayMode.telugu ? 'నేఁడు' : 'Today',
          mode == LanguageDisplayMode.telugu ? 'క్యాలెండర్' : 'Calendar',
          mode == LanguageDisplayMode.telugu ? 'పండుగలు' : 'Festivals',
          mode == LanguageDisplayMode.telugu ? 'సెట్టింగ్స్' : 'Settings',
        ];
        final langShort = switch (mode) {
          LanguageDisplayMode.bilingual => 'తె+En',
          LanguageDisplayMode.telugu => 'తెలుగు',
          LanguageDisplayMode.english => 'EN',
        };
        final cityShort = PanchangamFormatters.primaryText(
          location.cityNameTe,
          location.cityNameEn,
          mode,
        );

        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                NavigationRail(
                  minWidth: 82,
                  selectedIndex: returnTab,
                  onDestinationSelected: (index) {
                    if (index == 0) {
                      ref.read(selectedDateProvider.notifier).goToday();
                    }
                    ref.read(appNavigationProvider.notifier).selectTab(index);
                  },
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                                PanchangamTheme.kumkuma.withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          width: 46,
                          height: 46,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => CircleAvatar(
                            radius: 23,
                            backgroundColor: cs.primary,
                            foregroundColor: cs.onPrimary,
                            child: const Text(
                              'పం',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.wb_sunny_outlined),
                      selectedIcon: const Icon(Icons.wb_sunny_rounded),
                      label: Text(labels[0]),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.calendar_month_outlined),
                      selectedIcon: const Icon(Icons.calendar_month_rounded),
                      label: Text(labels[1]),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.celebration_outlined),
                      selectedIcon: const Icon(Icons.celebration_rounded),
                      label: Text(labels[2]),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.tune_outlined),
                      selectedIcon: const Icon(Icons.tune_rounded),
                      label: Text(labels[3]),
                    ),
                  ],
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 48,
                              child: Divider(height: 16),
                            ),
                            Tooltip(
                              message: mode == LanguageDisplayMode.telugu
                                  ? 'ప్రాంతం మార్చండి: ${location.cityNameTe}'
                                  : 'Change Location: ${location.cityNameEn}',
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => showLocationPickerSheet(context),
                                child: Container(
                                  width: 72,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHighest
                                        .withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: cs.outlineVariant
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.location_on_rounded,
                                        size: 19,
                                        color: cs.primary,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        cityShort,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: cs.onSurface,
                                          height: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Tooltip(
                              message: mode == LanguageDisplayMode.telugu
                                  ? 'భాష మార్చండి (తెలుగు / ఆంగ్లం / రెండూ)'
                                  : 'Switch Language (Both / Telugu / EN)',
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => ref
                                    .read(preferencesProvider.notifier)
                                    .cycleLanguageMode(),
                                child: Container(
                                  width: 72,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.primaryContainer
                                        .withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: cs.primary.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TeluguLanguageGlyph(
                                        size: 20,
                                        color: cs.primary,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        langShort,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: cs.onSurface,
                                          height: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: detailBody),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Adaptive responsive navigation shell switching cleanly between:
/// - Bottom [NavigationBar] on mobile (`< 720px`)
/// - Left [NavigationRail] on tablet/desktop/WebApp (`>= 720px`) with
///   persistent **Location** & **Language** quick-switchers in the sidebar
///   trailing dock (freeing vertical space on every page!).
class PanchangamAdaptiveShell extends ConsumerWidget {
  const PanchangamAdaptiveShell({super.key});

  static const double railBreakpoint = 720.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(activeTabProvider);
    final prefs = ref.watch(preferencesProvider).value;
    final mode = prefs?.languageMode ?? LanguageDisplayMode.bilingual;
    final location =
        ref.watch(activeLocationProvider).value ?? GeoLocation.hyderabad;
    final cs = Theme.of(context).colorScheme;

    final labels = [
      mode == LanguageDisplayMode.telugu ? 'నేఁడు' : 'Today',
      mode == LanguageDisplayMode.telugu ? 'క్యాలెండర్' : 'Calendar',
      mode == LanguageDisplayMode.telugu ? 'పండుగలు' : 'Festivals',
      mode == LanguageDisplayMode.telugu ? 'సెట్టింగ్స్' : 'Settings',
    ];

    final langShort = switch (mode) {
      LanguageDisplayMode.bilingual => 'తె+En',
      LanguageDisplayMode.telugu => 'తెలుగు',
      LanguageDisplayMode.english => 'EN',
    };

    final cityShort = PanchangamFormatters.primaryText(
      location.cityNameTe,
      location.cityNameEn,
      mode,
    );

    void onSelectTab(int index) {
      HapticFeedback.selectionClick();
      // Tapping నేఁడు/Today while already on a date drill-down clears drill-down
      // and returns directly to today's Panchangam cleanly.
      if (index == 0 && ref.read(detailReturnTabProvider) != null) {
        ref.read(selectedDateProvider.notifier).goToday();
      }
      ref.read(appNavigationProvider.notifier).selectTab(index);
    }

    Widget buildActivePage() => switch (activeTab) {
          0 => const HomePanchangamScreen(),
          1 => const CalendarScreen(),
          2 => const FestivalsExplorerScreen(),
          _ => const SettingsScreen(),
        };

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= railBreakpoint;

        if (useRail) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    minWidth: 82,
                    selectedIndex: activeTab,
                    onDestinationSelected: onSelectTab,
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: PanchangamTheme.kumkuma
                                  .withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/icon/app_icon.png',
                            width: 46,
                            height: 46,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => CircleAvatar(
                              radius: 23,
                              backgroundColor: cs.primary,
                              foregroundColor: cs.onPrimary,
                              child: const Text(
                                'పం',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.wb_sunny_outlined),
                        selectedIcon: const Icon(Icons.wb_sunny_rounded),
                        label: Text(labels[0]),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.calendar_month_outlined),
                        selectedIcon: const Icon(Icons.calendar_month_rounded),
                        label: Text(labels[1]),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.celebration_outlined),
                        selectedIcon: const Icon(Icons.celebration_rounded),
                        label: Text(labels[2]),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.tune_outlined),
                        selectedIcon: const Icon(Icons.tune_rounded),
                        label: Text(labels[3]),
                      ),
                    ],
                    trailing: Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 48,
                                child: Divider(height: 16),
                              ),
                              // Global Location Quick-Switcher in Sidebar
                              Tooltip(
                                message: mode == LanguageDisplayMode.telugu
                                    ? 'ప్రాంతం మార్చండి: ${location.cityNameTe}'
                                    : 'Change Location: ${location.cityNameEn}',
                                child: InkWell(
                                  key: const Key('location_picker_button'),
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => showLocationPickerSheet(context),
                                  child: Container(
                                    width: 72,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.surfaceContainerHighest
                                          .withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: cs.outlineVariant
                                            .withValues(alpha: 0.65),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.location_on_rounded,
                                          size: 19,
                                          color: cs.primary,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          cityShort,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: cs.onSurface,
                                            height: 1.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Global Language Quick-Switcher in Sidebar
                              Tooltip(
                                message: mode == LanguageDisplayMode.telugu
                                    ? 'భాష మార్చండి (తెలుగు / ఆంగ్లం / రెండూ)'
                                    : 'Switch Language (Both / Telugu / EN)',
                                child: InkWell(
                                  key: const Key('language_cycle_chip'),
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => ref
                                      .read(preferencesProvider.notifier)
                                      .cycleLanguageMode(),
                                  child: Container(
                                    width: 72,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.primaryContainer
                                          .withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color:
                                            cs.primary.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TeluguLanguageGlyph(
                                          size: 20,
                                          color: cs.primary,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          langShort,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: cs.onSurface,
                                            height: 1.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: SelectionArea(
                      child: buildActivePage(),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: SelectionArea(
              child: buildActivePage(),
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.7),
                  width: 1,
                ),
              ),
            ),
            child: NavigationBar(
              selectedIndex: activeTab,
              onDestinationSelected: onSelectTab,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.wb_sunny_outlined),
                  selectedIcon: const Icon(Icons.wb_sunny_rounded),
                  label: labels[0],
                ),
                NavigationDestination(
                  icon: const Icon(Icons.calendar_month_outlined),
                  selectedIcon: const Icon(Icons.calendar_month_rounded),
                  label: labels[1],
                ),
                NavigationDestination(
                  icon: const Icon(Icons.celebration_outlined),
                  selectedIcon: const Icon(Icons.celebration_rounded),
                  label: labels[2],
                ),
                NavigationDestination(
                  icon: const Icon(Icons.tune_outlined),
                  selectedIcon: const Icon(Icons.tune_rounded),
                  label: labels[3],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
