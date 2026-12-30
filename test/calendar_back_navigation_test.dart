import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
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

  Widget buildApp(
    ProviderContainer container, {
    EdgeInsets systemGestureInsets = const EdgeInsets.symmetric(horizontal: 24),
  }) {
    return UncontrolledProviderScope(
      container: container,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(412, 915),
          devicePixelRatio: 1.0,
          systemGestureInsets: systemGestureInsets,
        ),
        child: const TeluguPanchangamApp(),
      ),
    );
  }

  ProviderContainer createContainer({required DateTime initialDate}) {
    return ProviderContainer(
      overrides: [
        panchangamRepositoryProvider.overrideWithValue(repo),
        selectedDateProvider.overrideWith(() => _FixedDateNotifier(initialDate)),
      ],
    );
  }

  /// Drains real background isolate + Drift futures and settles route transitions
  /// cleanly without timing out on indeterminate loading spinners.
  Future<void> waitForAsyncRender(WidgetTester tester) async {
    for (var i = 0; i < 24; i++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) {
        break;
      }
    }
    // Finish any Material (300ms) or Cupertino (500ms) route transition cleanly.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Dispatches a touch drag across the viewport using PointerDeviceKind.touch.
  Future<void> touchSwipe(
    WidgetTester tester, {
    required Offset start,
    required Offset end,
    Duration duration = const Duration(milliseconds: 140),
    int steps = 10,
  }) async {
    final gesture = await tester.startGesture(
      start,
      kind: PointerDeviceKind.touch,
    );
    final stepDelta = (end - start) / steps.toDouble();
    final stepDuration = Duration(
      microseconds: duration.inMicroseconds ~/ steps,
    );
    for (var i = 0; i < steps; i++) {
      await gesture.moveBy(stepDelta, timeStamp: stepDuration * (i + 1));
      await tester.pump(stepDuration);
    }
    await gesture.up();
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('Calendar Back-Navigation & Gesture Regression Suite', () {
    testWidgets(
      '1 & 2. Android left-edge & right-edge back swipe from Detail never mutates selectedDate and preserves month & scroll position',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final container = createContainer(initialDate: DateTime.utc(2026, 3, 10));
        addTearDown(container.dispose);

        await tester.pumpWidget(buildApp(container));
        await waitForAsyncRender(tester);

        // Open monthly calendar
        await tester.tap(find.text('Calendar'));
        await waitForAsyncRender(tester);
        expect(find.byKey(const Key('cal_day_2026_3_19')), findsOneWidget);

        // Scroll calendar down slightly to verify scroll position retention
        final calListFinder =
            find.byKey(const PageStorageKey<String>('calendar_month_scroll'));
        final calScrollState = tester.state<ScrollableState>(
          find
              .descendant(
                of: calListFinder,
                matching: find.byType(Scrollable),
              )
              .first,
        );
        calScrollState.position.jumpTo(140.0);
        await tester.pump();
        final scrollBefore = calScrollState.position.pixels;
        expect(scrollBefore, greaterThan(100.0));

        // Tap March 19 -> navigates to pushed Detail screen
        await tester.tap(find.byKey(const Key('cal_day_2026_3_19')));
        await waitForAsyncRender(tester);
        expect(find.byType(PanchangamDateDetailPage), findsOneWidget);
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 19));

        // Simulate Android left-edge swipe (pointer reaches Flutter before OS invokes back)
        await touchSwipe(
          tester,
          start: const Offset(8, 450),
          end: const Offset(280, 450),
        );
        // Selected date MUST NOT have shifted to March 18!
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 19));

        // Also simulate Android right-edge swipe (must NOT shift to March 20!)
        await touchSwipe(
          tester,
          start: const Offset(404, 450),
          end: const Offset(130, 450),
        );
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 19));

        // Even a center horizontal drag on pushed Detail must NOT mutate Calendar's selected date
        await touchSwipe(
          tester,
          start: const Offset(300, 450),
          end: const Offset(90, 450),
        );
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 19));

        // Now Android system completes back gesture -> handlePopRoute()
        final handled = await tester.binding.handlePopRoute();
        await waitForAsyncRender(tester);
        expect(handled, isTrue);

        // Returned to Calendar with exact same selected date, month & scroll position!
        expect(find.byType(PanchangamDateDetailPage), findsNothing);
        expect(find.byKey(const Key('cal_day_2026_3_19')), findsOneWidget);
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 19));
        expect(container.read(calendarViewMonthProvider), (2026, 3));
        expect(calScrollState.position.pixels, closeTo(scrollBefore, 1.0));
      },
    );

    testWidgets(
      '3 & 4. Return via Android back button and Flutter Navigator.pop preserve exact selected date',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final container = createContainer(initialDate: DateTime.utc(2026, 3, 19));
        addTearDown(container.dispose);

        await tester.pumpWidget(buildApp(container));
        await waitForAsyncRender(tester);

        await tester.tap(find.text('Calendar'));
        await waitForAsyncRender(tester);

        // Case A: Return using Android system back button (handlePopRoute)
        await tester.tap(find.byKey(const Key('cal_day_2026_3_15')));
        await waitForAsyncRender(tester);
        expect(find.byType(PanchangamDateDetailPage), findsOneWidget);
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 15));

        final popped = await tester.binding.handlePopRoute();
        await waitForAsyncRender(tester);
        expect(popped, isTrue);
        expect(find.byType(PanchangamDateDetailPage), findsNothing);
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 15));
        expect(container.read(calendarViewMonthProvider), (2026, 3));

        // Case B: Return using direct Flutter Navigator.pop()
        await tester.tap(find.byKey(const Key('cal_day_2026_3_22')));
        await waitForAsyncRender(tester);
        expect(find.byType(PanchangamDateDetailPage), findsOneWidget);
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 22));

        final detailCtx = tester.element(find.byType(PanchangamDateDetailPage));
        expect(Navigator.of(detailCtx).canPop(), isTrue);
        Navigator.of(detailCtx).pop();
        await waitForAsyncRender(tester);

        expect(find.byType(PanchangamDateDetailPage), findsNothing);
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 22));
        expect(container.read(calendarViewMonthProvider), (2026, 3));
      },
    );

    testWidgets(
      '5. Return using iOS interactive left-edge swipe pops Detail route cleanly without mutating selectedDate',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final container = createContainer(initialDate: DateTime.utc(2026, 3, 19));
        addTearDown(container.dispose);

        await tester.pumpWidget(
          buildApp(container, systemGestureInsets: EdgeInsets.zero),
        );
        await waitForAsyncRender(tester);

        await tester.tap(find.text('Calendar'));
        await waitForAsyncRender(tester);

        await tester.tap(find.byKey(const Key('cal_day_2026_3_18')));
        await waitForAsyncRender(tester);
        expect(find.byType(PanchangamDateDetailPage), findsOneWidget);
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 18));

        // Real iOS left-edge interactive swipe back (x = 5 -> x = 350)
        await touchSwipe(
          tester,
          start: const Offset(5, 450),
          end: const Offset(350, 450),
          duration: const Duration(milliseconds: 220),
          steps: 14,
        );
        await waitForAsyncRender(tester);

        // Native Cupertino back gesture must have popped the Detail route!
        expect(find.byType(PanchangamDateDetailPage), findsNothing);
        expect(find.byKey(const Key('cal_day_2026_3_18')), findsOneWidget);
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 3, 18));
        expect(container.read(calendarViewMonthProvider), (2026, 3));
      },
    );

    testWidgets(
      '6. Horizontal swipe inside Calendar changes months while left-edge swipe is ignored',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final container = createContainer(initialDate: DateTime.utc(2026, 3, 19));
        addTearDown(container.dispose);

        await tester.pumpWidget(buildApp(container));
        await waitForAsyncRender(tester);

        await tester.tap(find.text('Calendar'));
        await waitForAsyncRender(tester);
        expect(container.read(calendarViewMonthProvider), (2026, 3));

        // Center swipe right-to-left -> next month (April 2026)
        await touchSwipe(
          tester,
          start: const Offset(310, 380),
          end: const Offset(90, 380),
        );
        await waitForAsyncRender(tester);
        expect(container.read(calendarViewMonthProvider), (2026, 4));
        expect(find.byKey(const Key('cal_day_2026_4_14')), findsOneWidget);

        // Left-edge swipe (x = 8 -> 260) must NOT trigger month change!
        await touchSwipe(
          tester,
          start: const Offset(8, 380),
          end: const Offset(260, 380),
        );
        await waitForAsyncRender(tester);
        expect(container.read(calendarViewMonthProvider), (2026, 4));

        // Center swipe left-to-right -> previous month (back to March 2026)
        await touchSwipe(
          tester,
          start: const Offset(90, 380),
          end: const Offset(310, 380),
        );
        await waitForAsyncRender(tester);
        expect(container.read(calendarViewMonthProvider), (2026, 3));
        expect(find.byKey(const Key('cal_day_2026_3_19')), findsOneWidget);
      },
    );

    testWidgets(
      '7 & 8. Repeated navigation across multiple dates & months never triggers unintended date selection during transitions',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final container = createContainer(initialDate: DateTime.utc(2026, 3, 19));
        addTearDown(container.dispose);

        await tester.pumpWidget(buildApp(container));
        await waitForAsyncRender(tester);

        await tester.tap(find.text('Calendar'));
        await waitForAsyncRender(tester);

        // Track every selectedDateProvider change to guarantee zero spurious mutations
        final dateChanges = <DateTime>[];
        final sub = container.listen<DateTime>(
          selectedDateProvider,
          (_, next) => dateChanges.add(next),
        );
        addTearDown(sub.close);

        final datesToVisit = [
          DateTime.utc(2026, 3, 5),
          DateTime.utc(2026, 3, 19),
          DateTime.utc(2026, 3, 27),
        ];

        for (final target in datesToVisit) {
          final key = Key('cal_day_${target.year}_${target.month}_${target.day}');
          await tester.tap(find.byKey(key));
          await waitForAsyncRender(tester);
          expect(container.read(selectedDateProvider), target);

          // Trigger pop and inject a stray tap mid-transition on a different cell
          final detailCtx =
              tester.element(find.byType(PanchangamDateDetailPage));
          Navigator.of(detailCtx).pop();
          await tester.pump(const Duration(milliseconds: 50)); // mid-transition
          await tester.tapAt(const Offset(200, 320));
          await waitForAsyncRender(tester);

          // Must remain cleanly on Calendar with exact target date selected
          expect(find.byType(PanchangamDateDetailPage), findsNothing);
          expect(container.read(selectedDateProvider), target);
        }

        // Only the 3 intentional date selections occurred—zero unintended selections!
        expect(dateChanges, equals(datesToVisit));

        // Swipe to April, open April 14, return via back button -> still April & April 14
        await touchSwipe(
          tester,
          start: const Offset(310, 380),
          end: const Offset(90, 380),
        );
        await waitForAsyncRender(tester);
        await tester.tap(find.byKey(const Key('cal_day_2026_4_14')));
        await waitForAsyncRender(tester);
        await tester.binding.handlePopRoute();
        await waitForAsyncRender(tester);

        expect(container.read(calendarViewMonthProvider), (2026, 4));
        expect(container.read(selectedDateProvider), DateTime.utc(2026, 4, 14));
        expect(
          dateChanges,
          equals([...datesToVisit, DateTime.utc(2026, 4, 14)]),
        );
      },
    );
  });
}
