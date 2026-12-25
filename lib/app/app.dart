import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../domain/entities/convention_registry.dart';
import '../features/calendar/presentation/calendar_screen.dart';
import '../features/festivals/presentation/festivals_explorer_screen.dart';
import '../features/home/presentation/home_panchangam_screen.dart';
import '../features/panchangam/application/panchangam_providers.dart';
import '../features/settings/presentation/settings_screen.dart';

/// Root Material 3 application widget for Telugu Panchangam (`తెలుగు పంచాంగం`).
class TeluguPanchangamApp extends ConsumerWidget {
  const TeluguPanchangamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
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
      home: const PanchangamAdaptiveShell(),
    );
  }
}

/// Adaptive responsive navigation shell switching cleanly between
/// bottom [NavigationBar] (`< 720px`) and left [NavigationRail] (`>= 720px`).
class PanchangamAdaptiveShell extends ConsumerWidget {
  const PanchangamAdaptiveShell({super.key});

  static const double _railBreakpoint = 720.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(activeTabProvider);
    final prefs = ref.watch(preferencesProvider).value;
    final mode = prefs?.languageMode ?? LanguageDisplayMode.bilingual;

    final labels = [
      mode == LanguageDisplayMode.telugu ? 'నేఁడు' : 'Today',
      mode == LanguageDisplayMode.telugu ? 'క్యాలెండర్' : 'Calendar',
      mode == LanguageDisplayMode.telugu ? 'పండుగలు' : 'Festivals',
      mode == LanguageDisplayMode.telugu ? 'సెట్టింగ్స్' : 'Settings',
    ];

    Widget buildActivePage() => switch (activeTab) {
          0 => const HomePanchangamScreen(),
          1 => const CalendarScreen(),
          2 => const FestivalsExplorerScreen(),
          _ => const SettingsScreen(),
        };

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= _railBreakpoint;

        if (useRail) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    selectedIndex: activeTab,
                    onDestinationSelected: (i) =>
                        ref.read(activeTabProvider.notifier).setTab(i),
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Container(
                        width: 44,
                        height: 44,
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
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => CircleAvatar(
                              radius: 22,
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              foregroundColor:
                                  Theme.of(context).colorScheme.onPrimary,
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
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: buildActivePage(),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: buildActivePage(),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: activeTab,
            onDestinationSelected: (i) =>
                ref.read(activeTabProvider.notifier).setTab(i),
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
        );
      },
    );
  }
}
