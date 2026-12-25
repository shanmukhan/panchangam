import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'package:panchangam/app/app.dart';
import 'package:panchangam/calculation/astronomy/calculation_isolate.dart';
import 'package:panchangam/data/database/app_database.dart';
import 'package:panchangam/data/repositories/panchangam_repository.dart';
import 'package:panchangam/features/panchangam/application/panchangam_providers.dart';

class _FixedDateNotifier extends SelectedDateNotifier {
  _FixedDateNotifier(this._initial);
  final DateTime _initial;

  @override
  DateTime build() => _initial;
}

void main() {
  late AppDatabase db;
  late CalculationIsolate worker;
  late PanchangamRepository repo;

  setUpAll(() async {
    tzdata.initializeTimeZones();
    worker = await CalculationIsolate.spawn(
      de440sPath: 'assets/ephemeris/de440s.bsp',
    );
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = PanchangamRepository(db: db, worker: worker);
  });

  tearDown(() async {
    await db.close();
  });

  tearDownAll(() {
    worker.dispose();
  });

  Widget buildApp({DateTime? initialDate}) {
    return ProviderScope(
      overrides: [
        panchangamRepositoryProvider.overrideWithValue(repo),
        if (initialDate != null)
          selectedDateProvider.overrideWith(
            () => _FixedDateNotifier(initialDate),
          ),
      ],
      child: const TeluguPanchangamApp(),
    );
  }

  Future<void> waitForAsyncRender(WidgetTester tester) async {
    // Allow real background isolate + Drift SQLite futures to resolve cleanly
    // without timing out on indeterminate CircularProgressIndicator animations.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) {
        break;
      }
    }
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('Home renders Ugadi 2026 Telugu Panchangam, language cycle & date stepping',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildApp(initialDate: DateTime.utc(2026, 3, 19)),
    );
    await waitForAsyncRender(tester);

    // Compact phone layout uses bottom NavigationBar, not NavigationRail.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    // Location & Telugu script header rendered.
    expect(find.textContaining('హైదరాబాద్'), findsWidgets);
    expect(find.textContaining('ఉగాది'), findsWidgets);
    await tester.scrollUntilVisible(
      find.textContaining('పంచాంగం'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('పంచాంగం'), findsWidgets);

    // Next day navigation updates date to 2026-03-20 (Sri Parabhava Chaitram).
    await tester.tap(find.byKey(const Key('next_day_button')));
    await waitForAsyncRender(tester);
    expect(find.textContaining('20 Mar 2026'), findsOneWidget);
    expect(find.textContaining('పరాభవ'), findsWidgets);

    // 1-tap language mode cycle: Both -> Telugu -> English.
    await tester.tap(find.byKey(const Key('language_cycle_chip')));
    await waitForAsyncRender(tester);
    expect(find.text('తెలుగు'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_cycle_chip')));
    await waitForAsyncRender(tester);
    expect(find.text('EN'), findsOneWidget);
  });

  testWidgets('Calendar grid, Festivals search, Settings & Debug Inspector flows work',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildApp(initialDate: DateTime.utc(2026, 3, 19)),
    );
    await waitForAsyncRender(tester);

    // 1. Switch to Calendar tab
    await tester.tap(find.text('Calendar'));
    await waitForAsyncRender(tester);
    expect(find.textContaining('పంచాంగ క్యాలెండర్'), findsOneWidget);
    expect(find.byKey(const Key('cal_day_2026_3_19')), findsOneWidget);

    // Tap March 19 cell -> navigates back to Today tab
    await tester.tap(find.byKey(const Key('cal_day_2026_3_19')));
    await waitForAsyncRender(tester);
    expect(find.byKey(const Key('date_picker_pill')), findsOneWidget);

    // 2. Switch to Festivals tab & search Ugadi
    await tester.tap(find.text('Festivals'));
    await waitForAsyncRender(tester);
    await tester.enterText(
      find.byKey(const Key('festivals_search_field')),
      'Ugadi',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('ఉగాది'), findsWidgets);

    // Toggle to Government Holidays tab
    await tester.tap(find.text('Govt Holidays'));
    await waitForAsyncRender(tester);
    await tester.enterText(
      find.byKey(const Key('festivals_search_field')),
      'Republic',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Republic Day'), findsWidgets);

    // 3. Switch to Settings tab & open Debug Inspector
    await tester.tap(find.text('Settings'));
    await waitForAsyncRender(tester);
    expect(find.textContaining('సెట్టింగ్స్'), findsOneWidget);

    final debugTile = find.byKey(const Key('open_debug_inspector_tile'));
    await tester.scrollUntilVisible(
      debugTile,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(debugTile);
    await tester.pumpAndSettle();
    await tester.tap(debugTile);
    await waitForAsyncRender(tester);
    expect(find.text('Ephemeris & Provenance'), findsOneWidget);
    expect(find.textContaining('DE440S_DART'), findsWidgets);
  });

  testWidgets('Adaptive layout switches to NavigationRail on wide tablet & has zero overflow at 360dp 1.3x text scale',
      (WidgetTester tester) async {
    // 1. Wide Tablet / Desktop viewport (960x1024)
    tester.view.physicalSize = const Size(960, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildApp(initialDate: DateTime.utc(2026, 3, 19)),
    );
    await waitForAsyncRender(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);

    // 2. Small phone (360x800) with 1.3x accessibility text scale
    tester.view.physicalSize = const Size(360, 800);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.3),
        ),
        child: buildApp(initialDate: DateTime.utc(2026, 3, 19)),
      ),
    );
    await waitForAsyncRender(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
