import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'package:panchangam/app/app.dart';
import 'package:panchangam/calculation/astronomy/calculation_isolate.dart';
import 'package:panchangam/core/widgets/telugu_language_glyph.dart';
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
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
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
    expect(find.byType(TeluguLanguageGlyph), findsOneWidget);
    expect(find.text('అ'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_cycle_chip')));
    await waitForAsyncRender(tester);
    expect(find.text('తెలుగు'), findsOneWidget);
    expect(find.text('నేఁడు'), findsWidgets);

    await tester.tap(find.byKey(const Key('language_cycle_chip')));
    await waitForAsyncRender(tester);
    expect(find.text('EN'), findsOneWidget);
  });

  testWidgets(
      'Pure Telugu mode has zero English leakage across Home, Wall Calendar, Festivals & Settings, and page-edge scroll works',
      (WidgetTester tester) async {
    // Wide desktop viewport (1600x960) to verify 3-column Bento, Wall Calendar & page-edge scrolling
    tester.view.physicalSize = const Size(1600, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Use 13 Oct 1985 (exact date from user screenshots with Amavasya, +1d spans & Muhurthams)
    await tester.pumpWidget(
      buildApp(initialDate: DateTime.utc(1985, 10, 13)),
    );
    await waitForAsyncRender(tester);

    // Switch Both -> Pure Telugu
    await tester.tap(find.byKey(const Key('language_cycle_chip')));
    await waitForAsyncRender(tester);
    expect(find.text('తెలుగు'), findsOneWidget);

    // NavigationRail uses pure Telugu vocabulary ('నేఁడు' instead of 'ఈ రోజు')
    expect(find.text('నేఁడు'), findsWidgets);
    expect(find.text('ఈ రోజు'), findsNothing);
    expect(find.textContaining('రోజు'), findsNothing);

    // Verify zero English time/span leakage on Home screen in pure Telugu mode
    expect(find.textContaining('From '), findsNothing);
    expect(find.textContaining('(+1d)'), findsNothing);
    expect(find.textContaining(' AM'), findsNothing);
    expect(find.textContaining(' PM'), findsNothing);
    expect(find.textContaining('నుండి'), findsWidgets);
    expect(find.textContaining('(+1ది)'), findsWidgets);

    // Verify Telugu Samasa compound Masam grammar (భాద్రపద మాసం, not భాద్రపదం మాసం)
    // and SelectionArea text selection/copy support
    expect(find.text('భాద్రపద మాసం'), findsOneWidget);
    expect(find.text('భాద్రపదం మాసం'), findsNothing);
    expect(find.byType(SelectionArea), findsOneWidget);

    // Verify Eastern-Horizon North <-> East <-> South solar sunrise position & 6-month travel direction
    expect(find.text('తూర్పు క్షితిజంపై సూర్యోదయ స్థానం'), findsOneWidget);
    expect(find.text('← ఉత్తరం (ఈశాన్యం)'), findsOneWidget);
    expect(find.text('సరిగ్గా తూర్పు'), findsOneWidget);
    expect(find.text('దక్షిణం (ఆగ్నేయం) →'), findsOneWidget);
    // On 13 Oct 1985 (~20 days after Autumnal Equinox), Sun is South of East and moving Southward!
    expect(find.text('దక్షిణం వైపు → (ఉత్తరం → దక్షిణం)'), findsOneWidget);
    expect(find.textContaining('తూర్పుకు'), findsOneWidget);
    expect(find.textContaining('దక్షిణంగా'), findsOneWidget);

    // Test pointer mouse-wheel scrolling near the far right page edge (x = 1585)
    final scrollableFinder = find.byType(Scrollable).first;
    final scrollState = tester.state<ScrollableState>(scrollableFinder);
    expect(scrollState.position.pixels, 0.0);

    final testPointer = TestPointer(1, PointerDeviceKind.mouse);
    testPointer.hover(const Offset(1585, 450));
    await tester.sendEventToBinding(
      testPointer.scroll(const Offset(0, 220)),
    );
    await tester.pumpAndSettle();
    expect(scrollState.position.pixels, greaterThan(0.0));
    expect(tester.takeException(), isNull);

    // Switch to Wall Calendar ('క్యాలెండర్') and verify authentic printed-calendar cells & companion panels
    await tester.tap(find.text('క్యాలెండర్'));
    await waitForAsyncRender(tester);
    expect(find.byKey(const Key('cal_day_1985_10_13')), findsOneWidget);
    expect(find.textContaining('ఈ నెల పండుగలు & విశేషాలు'), findsOneWidget);
    expect(find.textContaining('సూర్యోదయ – సూర్యాస్తమయ పట్టిక'), findsOneWidget);
    expect(find.textContaining('వారపు రాహుకాలం'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Location & Language controls live in left NavigationRail on wide web (1 each, accessible from Calendar too!)
    expect(find.byKey(const Key('location_picker_button')), findsOneWidget);
    expect(find.byKey(const Key('language_cycle_chip')), findsOneWidget);

    // Tap a date in Calendar -> opens detailed Panchangam with Back-to-Calendar button
    await tester.tap(find.byKey(const Key('cal_day_1985_10_13')));
    await waitForAsyncRender(tester);
    expect(find.byKey(const Key('detail_back_button')), findsOneWidget);
    expect(find.byKey(const Key('date_picker_pill')), findsOneWidget);

    // Clicking Back returns cleanly to Calendar (exact month preserved), not exiting app
    await tester.tap(find.byKey(const Key('detail_back_button')));
    await waitForAsyncRender(tester);
    expect(find.byKey(const Key('cal_day_1985_10_13')), findsOneWidget);

    // Switch to Festivals ('పండుగలు') and verify pure Telugu date badges & kala-vyapti windows
    await tester.tap(find.text('పండుగలు'));
    await waitForAsyncRender(tester);
    expect(find.textContaining('Sunrise (Udaya)'), findsNothing);
    expect(find.textContaining('JAN'), findsNothing);
    expect(find.textContaining('రోజు'), findsNothing);
    expect(tester.takeException(), isNull);

    // Switch to Settings ('సెట్టింగ్స్') and verify pure Telugu headings & options
    await tester.tap(find.text('సెట్టింగ్స్'));
    await waitForAsyncRender(tester);
    expect(find.text('భాషా విధానం'), findsOneWidget);
    expect(find.text('రెండూ'), findsOneWidget);
    expect(find.text('ఆంగ్లం'), findsOneWidget);
    expect(find.textContaining('Language Mode'), findsNothing);
    expect(find.textContaining('Regional Holidays Scope'), findsNothing);
    expect(tester.takeException(), isNull);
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
    expect(find.byKey(const Key('calendar_goto_date_button')), findsOneWidget);
    expect(find.byKey(const Key('cal_day_2026_3_19')), findsOneWidget);

    // Tap March 19 cell -> pushes dedicated Date Detail route with Back-to-Calendar
    await tester.tap(find.byKey(const Key('cal_day_2026_3_19')));
    await waitForAsyncRender(tester);
    expect(find.byKey(const Key('date_picker_pill')), findsOneWidget);
    expect(find.byKey(const Key('detail_back_button')), findsOneWidget);

    // Pop back to Calendar -> returns cleanly to Calendar with bottom NavigationBar
    await tester.tap(find.byKey(const Key('detail_back_button')));
    await waitForAsyncRender(tester);
    expect(find.byKey(const Key('cal_day_2026_3_19')), findsOneWidget);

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
