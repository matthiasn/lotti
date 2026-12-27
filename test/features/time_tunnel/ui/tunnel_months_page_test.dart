import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_goal_reader.dart';
import 'package:lotti/features/time_tunnel/service/tunnel_month_banners.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_notes.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_providers.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/month_biographer_pane.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_covers.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_months_page.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/test_app.dart';
import '../../../mocks/mocks.dart';
import '../biographer_fixtures.dart';
import '../test_utils.dart';

class _MockRepository extends Mock implements TimeTunnelRepository;

class _MockGoals extends Mock implements TunnelGoalReader;

class _MockBanners extends Mock implements TunnelMonthBanners;

void main() {
  late _MockRepository years;
  late _MockBanners banners;
  late MockMonthBiographer biographer;
  late ProviderContainer container;
  late List<Object> asked;

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(TunnelPosts.all);
    registerFallbackValue(TunnelMonth(DateTime(2026), const [], const []));
    registerFallbackValue((
      languageCode: '',
      monthName: '',
      writeNow: '',
      shorter: '',
      ready: '',
    ));
  });

  setUp(() {
    asked = [];
    years = _MockRepository();
    when(() => years.load(any())).thenAnswer(
      (_) async => penguinTunnelSources(
        checkIns: penguinCheckIns(),
        marks: {'snow': TunnelMark.quiet},
      ),
    );
    when(
      () => years.life(any(), posts: any(named: 'posts')),
    ).thenAnswer((_) async => const (first: null, years: <int>[]));
    final goals = _MockGoals();
    when(() => goals.read(any(), any())).thenAnswer(
      (_) async => (goal: const TunnelGoal(), byDay: const <DateTime, num>{}),
    );
    final settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    final notifications = MockUpdateNotifications();
    when(
      () => notifications.updateStream,
    ).thenAnswer((_) => const Stream.empty());
    banners = _MockBanners();
    biographer = MockMonthBiographer();
    when(() => biographer.open(any(), any())).thenAnswer((_) async {});
    when(() => banners.opened(any())).thenAnswer((_) async {});
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        timeTunnelRepositoryProvider.overrideWithValue(years),
        tunnelGoalReaderProvider.overrideWithValue(goals),
        tunnelMonthBannersProvider.overrideWithValue(banners),
        tunnelMonthNotesProvider.overrideWith((ref, month) async => const []),
        ...biographerOverrides(
          biographer: biographer,
          documents: MockTaskDocumentRepository(),
        ),
        settingsDbProvider.overrideWithValue(settings),
        updateNotificationsProvider.overrideWithValue(notifications),
        loggingServiceProvider.overrideWithValue(MockLoggingService()),
      ],
    );
  });
  tearDown(() => container.dispose());

  Future<void> show(
    WidgetTester tester,
    TunnelMonths months, {
    bool isWide = false,
    double textScale = 1,
  }) async {
    final size = isWide ? const Size(1100, 900) : const Size(390, 844);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: makeTestableWidget2(
          TunnelMonthsPage(
            months: months,
            goTo: (path) =>
                () => asked.add(path),
            onMonths: asked.add,
            onFlight: () => asked.add('flight'),
            onFilter: asked.add,
            onClose: isWide ? null : () => asked.add('close'),
          ),
          mediaQueryData: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // A year that comes in after the first frame.
    await tester.pumpAndSettle();
  }

  const all = (year: 2026, month: null);
  const november = (year: 2026, month: 11);
  final before = find.byKey(const ValueKey('tunnelMonthBefore'));
  final after = find.byKey(const ValueKey('tunnelMonthAfter'));

  testWidgets('from all months to one, on to the next, and back', (
    tester,
  ) async {
    await show(tester, all);
    verifyNever(() => banners.opened(any()));
    await tester.tap(find.text('November'));
    await show(tester, november);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byType(TunnelMonthCovers), findsNothing);
    await tester.tap(before);
    await tester.tap(after);
    await tester.tap(find.text('All months'));
    await tester.tap(find.text('Fly through November'));
    await tester.tap(find.text('Flight').last);
    await tester.tap(find.byTooltip('Close'));
    expect(asked, [
      november,
      (year: 2026, month: 10),
      (year: 2026, month: 12),
      all,
      TunnelFilter.month(DateTime(2026, 11)),
      'flight',
      'close',
    ]);
  });

  testWidgets('the first and the last month have nothing beside them', (
    tester,
  ) async {
    await show(tester, (year: 2026, month: 12));
    expect(after.hitTestable(), findsNothing);
    expect(before.hitTestable(), findsOneWidget);
    await show(tester, (year: 2026, month: 1));
    expect(before.hitTestable(), findsNothing);
  });

  testWidgets('a month with nothing in it is not flown through', (
    tester,
  ) async {
    await show(tester, (year: 2026, month: 7));
    expect(find.text('No memories'), findsOneWidget);
    expect(find.byKey(const ValueKey('tunnelMonthFly')), findsNothing);
  });

  testWidgets('its banner goes once the page of the month is looked at', (
    tester,
  ) async {
    await show(tester, november);
    verify(() => banners.opened(DateTime(2026, 11))).called(1);
    await show(tester, (year: 2026, month: 10));
    verify(() => banners.opened(DateTime(2026, 10))).called(1);
  });

  testWidgets('with room the months stand beside the page, which is that of '
      'the latest one with a memory', (tester) async {
    await show(tester, all, isWide: true);
    expect(find.byType(TunnelMonthList), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('All months'), findsNothing);
    expect(find.byTooltip('Close'), findsNothing);
    await tester.tap(find.text('November'));
    expect(asked, [november]);
  });

  testWidgets('shows the whole year, whatever the tunnel was narrowed to, and '
      'nothing that is kept quiet', (tester) async {
    container
      ..listen(tunnelYearControllerProvider, (_, _) {})
      ..read(tunnelYearControllerProvider);
    await tester.pump();
    container.read(tunnelYearControllerProvider.notifier)
      ..narrow(const TunnelFilter(TunnelFilterKind.person, 'pebble'))
      ..showQuiet(value: true);
    await show(tester, november);
    expect(find.text('The far shelf at sunrise'), findsOneWidget);
    expect(find.text('First snow, ridge walk'), findsNothing);
    expect(
      container.read(tunnelYearControllerProvider).value!.isNarrowed,
      isFalse,
    );
  });

  testWidgets('what is typed on a month is still there after a look at '
      'another', (tester) async {
    await show(tester, (year: 2026, month: 7));
    await tester.enterText(find.byType(TextField), 'We rested.');
    await show(tester, (year: 2026, month: 6));
    expect(find.text('We rested.'), findsNothing);
    await show(tester, (year: 2026, month: 7));
    expect(find.text('We rested.'), findsOneWidget);
    // Nor does leaving the pages lose it.
    await tester.pumpWidget(const SizedBox());
    await show(tester, (year: 2026, month: 7));
    expect(find.text('We rested.'), findsOneWidget);
  });

  testWidgets(
    'the conversation covers the page of a month on a phone, and back '
    'uncovers it where it was',
    (tester) async {
      await show(tester, november);
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      final talk = find.byKey(const ValueKey('monthChapterTalk'));
      final where = tester.getTopLeft(talk);
      await tester.tap(talk);
      await tester.pumpAndSettle();
      expect(find.byType(MonthBiographerPane), findsOneWidget);
      expect(find.text('Your notes'), findsNothing);
      // With all the month holds, whatever is shown of it.
      final told =
          verify(() => biographer.open(captureAny(), any())).captured.single
              as TunnelMonth;
      expect(told.month, DateTime(2026, 11));
      expect(told.events, isNotEmpty);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MonthBiographerPane), findsNothing);
      expect(tester.getTopLeft(talk), where);
    },
  );

  testWidgets(
    'with room the conversation stands beside the page, and goes with '
    'it',
    (tester) async {
      await show(tester, november, isWide: true);
      await tester.tap(find.byKey(const ValueKey('monthChapterTalk')));
      await tester.pumpAndSettle();
      expect(find.byType(MonthBiographerPane), findsOneWidget);
      expect(find.text('Your notes'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(MonthBiographerPane)).dx,
        greaterThan(tester.getTopRight(find.text('Your notes')).dx),
      );
      await show(tester, (year: 2026, month: 10), isWide: true);
      expect(find.byType(MonthBiographerPane), findsNothing);
      await show(tester, november, isWide: true);
      await tester.tap(find.byKey(const ValueKey('monthBiographerClose')));
      await tester.pumpAndSettle();
      expect(find.byType(MonthBiographerPane), findsNothing);
    },
  );

  testWidgets('a list that was opened stays open while the conversation comes '
      'and goes', (tester) async {
    when(() => years.load(any())).thenAnswer(
      (_) async => TunnelSources(
        now: penguinTunnelNow,
        events: [
          for (var it = 1; it <= 12; it++)
            TunnelEventSource(
              id: 'event-$it',
              at: DateTime(2026, 11, it, 12),
              title: 'Event $it',
            ),
        ],
      ),
    );
    await show(tester, november, isWide: true);
    await tester.tap(find.textContaining('Show all'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Show all'), findsNothing);
    final talk = find.byKey(const ValueKey('monthChapterTalk'));
    await tester.ensureVisible(talk);
    await tester.pumpAndSettle();
    await tester.tap(talk);
    await tester.pumpAndSettle();
    expect(find.byType(MonthBiographerPane), findsOneWidget);
    expect(find.textContaining('Show all'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('monthBiographerClose')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Show all'), findsNothing);
  });

  testWidgets('the month beside the list is asked for once it is talked about, '
      'so that a narrower window keeps it', (tester) async {
    await show(tester, all, isWide: true);
    await tester.tap(find.byKey(const ValueKey('monthChapterTalk')));
    await tester.pumpAndSettle();
    expect(asked, [(year: 2026, month: 12)]);
    await show(tester, asked.single as TunnelMonths);
    expect(find.byType(MonthBiographerPane), findsOneWidget);
  });

  group('an older year', () {
    late Completer<TunnelSources> older;
    // Something for above and for below the notes.
    final summer = TunnelSources(
      now: penguinTunnelNow.subtract(const Duration(days: 364)),
      daySeconds: {
        DateTime(2025, 9, 8): const {null: 3600},
      },
      events: [
        TunnelEventSource(
          id: 'regatta',
          at: DateTime(2025, 9, 6, 12),
          title: 'Ice floe regatta',
          photoPath: 'regatta.jpg',
        ),
        TunnelEventSource(
          id: 'dive',
          at: DateTime(2025, 9, 9, 12),
          title: 'First dive',
        ),
      ],
    );

    setUp(() {
      when(() => years.life(any(), posts: any(named: 'posts'))).thenAnswer(
        (_) async => (first: DateTime(2025, 3, 4), years: const [2026, 2025]),
      );
      when(
        () => years.load(any(), yearsBack: 1),
      ).thenAnswer((_) => older.future);
    });

    testWidgets('is read when it is asked for, and no sooner', (tester) async {
      older = Completer();
      await show(tester, all);
      verifyNever(() => years.load(any(), yearsBack: 1));
      await show(tester, (year: 2025, month: 9));
      verify(() => years.load(any(), yearsBack: 1)).called(1);
      // Its page is there meanwhile, and does not say that it is empty.
      expect(find.text('September 2025'), findsOneWidget);
      // Nor does what comes in take the keyboard from somebody who types.
      await tester.showKeyboard(find.byType(TextField));
      final typing = tester.state(find.byType(EditableText));
      expect(find.text('No memories'), findsNothing);
      older.complete(
        summer,
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Ice floe regatta'), findsOneWidget);
      expect(find.text('First dive'), findsOneWidget);
      expect(find.textContaining('Where the time went'), findsOneWidget);
      expect(tester.state(find.byType(EditableText)), same(typing));
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).focusNode,
        isA<FocusNode>().having((it) => it.hasFocus, 'hasFocus', isTrue),
      );
    });

    testWidgets('opens at a month once it is known which, and stays there', (
      tester,
    ) async {
      older = Completer();
      await show(tester, (year: 2025, month: null), isWide: true);
      expect(find.byType(TunnelMonthList), findsOneWidget);
      expect(find.byType(TunnelMonthView), findsNothing);
      older.complete(
        summer,
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('September 2025'), findsOneWidget);
    });

    testWidgets('that cannot be read says so, in place of an empty page', (
      tester,
    ) async {
      when(
        () => years.load(any(), yearsBack: 1),
      ).thenAnswer((_) async => throw StateError('damaged'));
      for (final isWide in [false, true]) {
        await show(tester, (year: 2025, month: 9), isWide: isWide);
        expect(find.textContaining('could not be read'), findsOneWidget);
        expect(find.byType(TunnelMonthView), findsNothing);
      }
    });
  });

  testWidgets('in twice the text size nothing runs over', (tester) async {
    for (final months in [all, november]) {
      for (final isWide in [false, true]) {
        await show(tester, months, isWide: isWide, textScale: 2);
        expect(tester.takeException(), isNull, reason: '$months wide: $isWide');
      }
    }
  });
}
