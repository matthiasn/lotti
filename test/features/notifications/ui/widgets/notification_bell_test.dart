import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_validators/localization/l10n.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/notification_entity.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/notifications/repository/notification_repository.dart';
import 'package:lotti/features/notifications/state/notification_inbox_controller.dart';
import 'package:lotti/features/notifications/state/voice_note_inbox.dart';
import 'package:lotti/features/notifications/state/voice_note_task_maker.dart';
import 'package:lotti/features/notifications/ui/widgets/notification_bell.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';

const _phoneSize = Size(390, 844);
const _desktopSize = Size(1400, 900);

/// Registers a [MockNavService] so a test can prove the bell never reaches
/// for the desktop detail stack directly — every destination goes through
/// the `beamToNamed` seam. The file-level `tearDownTestGetIt` removes it.
MockNavService _registerNavService() {
  final navService = MockNavService();
  getIt.registerSingleton<NavService>(navService);
  return navService;
}

/// Routes the bell's `beamToNamed` calls into the returned list, restoring
/// the real function on teardown.
List<String> _captureBeams() {
  final beamedTo = <String>[];
  beamToNamedOverride = beamedTo.add;
  addTearDown(() => beamToNamedOverride = null);
  return beamedTo;
}

/// Records every route pushed onto the harness navigator, so a phone-sized
/// test can prove the bell no longer pushes a pageless task page.
class _PushRecordingObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushed = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}

void main() {
  late MockNotificationRepository repository;

  setUpAll(() {
    registerFallbackValue('');
  });

  setUp(() async {
    repository = MockNotificationRepository();
    await setUpTestGetIt(
      additionalSetup: () {
        getIt.registerSingleton<NotificationRepository>(repository);
      },
    );
    when(() => repository.markSeen(any())).thenAnswer((_) async => null);
    when(
      () => repository.markTaskSuggestionsActedOn(any()),
    ).thenAnswer((_) async => const []);
    when(() => repository.retract(any())).thenAnswer((_) async => null);
    when(
      () => repository.retractTaskSuggestionsForTask(any()),
    ).thenAnswer((_) async => const []);
  });

  tearDown(tearDownTestGetIt);

  group('resolvePopoverListHeight', () {
    test('is most of the screen, tall or short', () {
      expect(NotificationBell.resolvePopoverListHeight(1000), 600);
      // No floor: on a short screen the title above still has room.
      expect(NotificationBell.resolvePopoverListHeight(400), 240);
    });
  });

  group('resolvePopoverWidth', () {
    test('returns the preferred width on a roomy desktop window', () {
      expect(
        NotificationBell.resolvePopoverWidth(1400),
        NotificationBell.popoverPreferredWidth,
      );
    });

    test(
      'shrinks to fit a mobile portrait screen with margins on each side',
      () {
        // iPhone 13 mini portrait — should drop below the preferred width
        // but stay above the floor, with the configured margin on each side.
        expect(
          NotificationBell.resolvePopoverWidth(375),
          375 - NotificationBell.popoverScreenMargin * 2,
        );
      },
    );

    test('pins to the floor at the exact lower boundary', () {
      // available == popoverMinWidth exactly → the <= comparison takes the
      // floor branch rather than returning the (equal) available width.
      const exactBoundary =
          NotificationBell.popoverMinWidth +
          NotificationBell.popoverScreenMargin * 2;
      expect(
        NotificationBell.resolvePopoverWidth(exactBoundary),
        NotificationBell.popoverMinWidth,
      );
    });

    test('snaps to the floor on absurdly narrow viewports', () {
      // A 280 px viewport would push the available width below the floor;
      // the resolver pins to popoverMinWidth so the layout stays legible.
      expect(
        NotificationBell.resolvePopoverWidth(280),
        NotificationBell.popoverMinWidth,
      );
    });
  });

  testWidgets(
    'renders the empty bell icon when no unseen notifications are pending',
    (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(_ZeroUnseen.new),
            inboxNotificationsProvider.overrideWith(_EmptyInbox.new),
          ],
        ),
      );
      await tester.pump();

      expect(find.byIcon(LottiIcons.notification), findsOneWidget);
      expect(find.byIcon(LottiIcons.notificationActive), findsNothing);
      // Badge ('2', '9+', etc.) should be absent when count == 0.
      expect(find.textContaining(RegExp(r'^\d')), findsNothing);
    },
  );

  testWidgets(
    'renders the active bell icon and badge when there are unseen alerts',
    (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(() => _CountUnseen(3)),
            inboxNotificationsProvider.overrideWith(_EmptyInbox.new),
          ],
        ),
      );
      await tester.pump();

      expect(find.byIcon(LottiIcons.notificationActive), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    },
  );

  testWidgets(
    'caps the badge at 9+ when unseen count is greater than 9',
    (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(
              () => _CountUnseen(42),
            ),
            inboxNotificationsProvider.overrideWith(_EmptyInbox.new),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('9+'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping the bell opens the popover and shows the inbox rows',
    (tester) async {
      final entity = _makeNotification(
        id: 'first',
        title: 'Two tasks need review',
        body: 'Tap to open',
      );
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
            inboxNotificationsProvider.overrideWith(
              () => _StaticInbox([entity]),
            ),
          ],
        ),
      );
      // Flush the FutureProvider so the bell switches to the active icon.
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();

      expect(find.text('Two tasks need review'), findsOneWidget);
      expect(find.text('Tap to open'), findsOneWidget);
    },
  );

  testWidgets(
    'dismiss icon retracts the row through NotificationRepository',
    (tester) async {
      final entity = _makeNotification(
        id: 'retract-me',
        title: 'Goodbye',
        body: '',
      );
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
            inboxNotificationsProvider.overrideWith(
              () => _StaticInbox([entity]),
            ),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LottiIcons.close));
      await tester.pump();

      verify(
        () => repository.retractTaskSuggestionsForTask('task-retract-me'),
      ).called(1);
    },
  );

  testWidgets(
    'dismiss icon uses row-level retract for non-suggestion notifications',
    (tester) async {
      final entity = _makeOverdueNotification(
        id: 'overdue-retract',
        title: 'Overdue',
        body: '',
      );
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
            inboxNotificationsProvider.overrideWith(
              () => _StaticInbox([entity]),
            ),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LottiIcons.close));
      await tester.pump();

      verify(() => repository.retract('overdue-retract')).called(1);
      verifyNever(() => repository.retractTaskSuggestionsForTask(any()));
    },
  );

  testWidgets(
    'shows the empty-state copy when the inbox is empty',
    (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(_ZeroUnseen.new),
            inboxNotificationsProvider.overrideWith(_EmptyInbox.new),
          ],
        ),
      );

      await tester.tap(find.byIcon(LottiIcons.notification));
      await tester.pumpAndSettle();

      expect(find.text("You're all caught up."), findsOneWidget);
    },
  );

  testWidgets(
    'long-pressing a row also retracts it',
    (tester) async {
      final entity = _makeNotification(
        id: 'long-retract',
        title: 'Hold to dismiss',
        body: '',
      );
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
            inboxNotificationsProvider.overrideWith(
              () => _StaticInbox([entity]),
            ),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.longPress(find.text('Hold to dismiss'));
      await tester.pump();

      verify(
        () => repository.retractTaskSuggestionsForTask('task-long-retract'),
      ).called(1);
    },
  );

  testWidgets(
    'falls back to the error copy when the inbox future fails',
    (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(_ZeroUnseen.new),
            inboxNotificationsProvider.overrideWith(_FailingInbox.new),
          ],
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(LottiIcons.notification));
      await tester.pumpAndSettle();

      expect(
        find.text("Couldn't load notifications."),
        findsOneWidget,
      );
    },
  );

  group('opening a task row', () {
    testWidgets(
      'a suggestion row on a phone beams to the task route and pushes nothing',
      (tester) async {
        // The regression this guards: the row used to push a pageless
        // MaterialPageRoute onto the tab's Beamer navigator on mobile, which
        // NavService.beamBack and the tab-root reset cannot see — so the task
        // had no way out. Beaming lets TasksLocation build it as a real page.
        final navService = _registerNavService();
        final beamedTo = _captureBeams();
        final observer = _PushRecordingObserver();
        await _openInboxWith(
          tester,
          entity: _makeNotification(id: 'act-on-me', title: 'Review', body: ''),
          size: _phoneSize,
          navigatorObservers: [observer],
        );
        observer.pushed.clear();

        await tester.tap(find.text('Review'));
        await tester.pump();

        expect(beamedTo, ['/tasks/task-act-on-me']);
        expect(observer.pushed, isEmpty);
        verifyNever(() => navService.pushDesktopTaskDetail(any()));
      },
    );

    testWidgets(
      'a suggestion row on desktop beams to the same route rather than '
      'layering the desktop detail stack',
      (tester) async {
        // Selecting the task, like the list pane does, keeps the URL and the
        // persisted route on the task the user is looking at — and works
        // from a tab that is not Tasks, where the detail stack is offstage.
        final navService = _registerNavService();
        final beamedTo = _captureBeams();
        await _openInboxWith(
          tester,
          entity: _makeNotification(id: 'act-on-me', title: 'Review', body: ''),
          size: _desktopSize,
        );

        await tester.tap(find.text('Review'));
        await tester.pump();

        expect(beamedTo, ['/tasks/task-act-on-me']);
        verifyNever(() => navService.pushDesktopTaskDetail(any()));
      },
    );

    testWidgets(
      'a suggestion row publishes the suggestions focus intent before the beam',
      (tester) async {
        // Order matters: a detail page mounted by this very beam reads the
        // intent after load, so it has to be there before the route changes.
        _registerNavService();
        late final ProviderContainer container;
        TaskFocusIntent? intentAtBeam;
        beamToNamedOverride = (_) {
          intentAtBeam = container.read(
            taskFocusControllerProvider('task-act-on-me'),
          );
        };
        addTearDown(() => beamToNamedOverride = null);
        container = await _openInboxWith(
          tester,
          entity: _makeNotification(id: 'act-on-me', title: 'Review', body: ''),
          size: _phoneSize,
        );

        await tester.tap(find.text('Review'));
        await tester.pump();

        expect(intentAtBeam, isNotNull);
        expect(intentAtBeam!.taskId, 'task-act-on-me');
        expect(intentAtBeam!.target, TaskFocusTarget.suggestions);
      },
    );

    testWidgets(
      'an overdue row beams to the task without a focus intent',
      (tester) async {
        final navService = _registerNavService();
        final beamedTo = _captureBeams();
        final observer = _PushRecordingObserver();
        final container = await _openInboxWith(
          tester,
          entity: _makeOverdueNotification(
            id: 'overdue-act-on-me',
            title: 'Overdue task',
            body: 'Open task',
          ),
          size: _phoneSize,
          navigatorObservers: [observer],
        );
        observer.pushed.clear();

        await tester.tap(find.text('Overdue task'));
        await tester.pump();

        expect(beamedTo, ['/tasks/task-overdue-act-on-me']);
        expect(observer.pushed, isEmpty);
        verifyNever(() => navService.pushDesktopTaskDetail(any()));
        // An overdue alert is about the task itself, not its suggestions.
        expect(
          container.read(taskFocusControllerProvider('task-overdue-act-on-me')),
          isNull,
        );
      },
    );

    testWidgets(
      'tapping a task row marks it seen and closes the popover',
      (tester) async {
        _registerNavService();
        _captureBeams();
        await _openInboxWith(
          tester,
          entity: _makeNotification(id: 'act-on-me', title: 'Review', body: ''),
          size: _phoneSize,
        );

        await tester.tap(find.text('Review'));
        await tester.pumpAndSettle();

        verify(() => repository.markSeen('act-on-me')).called(1);
        // Opening the target is not acting on the suggestion; the
        // confirmation flow owns that.
        verifyNever(() => repository.markTaskSuggestionsActedOn(any()));
        expect(find.text('Review'), findsNothing);
        expect(find.byType(NotificationBell), findsOneWidget);
      },
    );
  });

  testWidgets(
    'tapping a check-in reminder opens the person, never a task detail',
    (tester) async {
      // Every variant answers `linkedEntityId`, so the row used to hand a
      // relationship id to `openLinkedTaskDetail` and land on a dead task
      // route. Routing switches on the union instead.
      final navService = _registerNavService();
      final beamedTo = _captureBeams();

      final entity = _makeCheckInNotification(
        id: 'anna',
        title: 'Check in with Anna?',
        body: 'A good moment to reach out.',
      );
      final container = ProviderContainer(
        overrides: [
          unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
          inboxNotificationsProvider.overrideWith(
            () => _StaticInbox([entity]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _makeBellHarness(
          container: container,
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check in with Anna?'));
      await tester.pump();

      expect(beamedTo, ['/people/rel-anna']);
      verifyNever(() => navService.pushDesktopTaskDetail(any()));
      // Opening the person still clears the badge, like every other row.
      verify(() => repository.markSeen('anna')).called(1);
    },
  );

  testWidgets(
    "tapping a slipped-goal alert opens the goal's page",
    (tester) async {
      final navService = _registerNavService();
      final beamedTo = _captureBeams();

      final entity = _makeGoalOffTrackNotification(
        id: 'steps',
        title: 'Daily steps is off track',
        body: 'A good moment to get back on it.',
      );
      final container = ProviderContainer(
        overrides: [
          unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
          inboxNotificationsProvider.overrideWith(
            () => _StaticInbox([entity]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _makeBellHarness(
          container: container,
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daily steps is off track'));
      await tester.pump();

      // The goal's page, not its chat, and keyed by the agent id.
      expect(beamedTo, ['/goals/details/goal-steps']);
      verifyNever(() => navService.pushDesktopTaskDetail(any()));
      verify(() => repository.markSeen('steps')).called(1);
    },
  );

  for (final (label, entity, route) in <(String, NotificationEntity, String)>[
    (
      'a plan outcome opens the Daily OS day',
      _makeDayPlanOutcomeNotification(
        id: 'plan',
        title: 'Your day plan is ready',
      ),
      '/calendar',
    ),
    (
      'a sync conflict opens the conflicts list',
      _makeSyncConflictNotification(
        id: 'sync',
        title: 'Sync needs your review',
      ),
      '/settings/advanced/conflicts',
    ),
  ]) {
    testWidgets('tapping $label', (tester) async {
      final navService = _registerNavService();
      final beamedTo = _captureBeams();
      final container = ProviderContainer(
        overrides: [
          unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
          inboxNotificationsProvider.overrideWith(
            () => _StaticInbox([entity]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _makeBellHarness(
          container: container,
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.tap(find.text(entity.title));
      await tester.pump();

      expect(beamedTo, [route]);
      verifyNever(() => navService.pushDesktopTaskDetail(any()));
      verify(() => repository.markSeen(entity.id)).called(1);
    });
  }

  testWidgets(
    'tapping an auto-completion row opens the habits page',
    (tester) async {
      final navService = _registerNavService();
      final beamedTo = _captureBeams();

      final entity = _makeHabitAutoCompletedNotification(
        id: 'auto-sat',
        title: '✓ Walk done',
        body: 'Checked off automatically from Steps · 7412.',
      );
      final container = ProviderContainer(
        overrides: [
          unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
          inboxNotificationsProvider.overrideWith(
            () => _StaticInbox([entity]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _makeBellHarness(
          container: container,
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.tap(find.text('✓ Walk done'));
      await tester.pump();

      expect(beamedTo, ['/habits']);
      verifyNever(() => navService.pushDesktopTaskDetail(any()));
      verify(() => repository.markSeen('auto-sat')).called(1);
    },
  );

  testWidgets(
    'dismissing a check-in reminder retracts only that row',
    (tester) async {
      // The suggestion path retracts every open row for the task; a reminder
      // has no such fan-out and must not borrow it.
      final entity = _makeCheckInNotification(
        id: 'anna',
        title: 'Check in with Anna?',
        body: 'A good moment to reach out.',
      );

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
          overrides: [
            unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
            inboxNotificationsProvider.overrideWith(
              () => _StaticInbox([entity]),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LottiIcons.close));
      await tester.pump();

      verify(() => repository.retract('anna')).called(1);
      verifyNever(() => repository.retractTaskSuggestionsForTask(any()));
    },
  );

  testWidgets(
    'markSeen failure is reported and navigation still proceeds',
    (tester) async {
      final navService = _registerNavService();
      final beamedTo = _captureBeams();

      when(
        () => repository.markSeen(any()),
      ).thenAnswer((_) async => throw StateError('mark-seen-boom'));

      final entity = _makeNotification(
        id: 'mark-failure',
        title: 'Will fail',
        body: '',
      );

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          mediaQueryData: const MediaQueryData(size: Size(1400, 900)),
          overrides: [
            unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
            inboxNotificationsProvider.overrideWith(
              () => _StaticInbox([entity]),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Will fail'));
      await tester.pump();

      verify(
        () => repository.markSeen('mark-failure'),
      ).called(1);
      verifyNever(() => repository.markTaskSuggestionsActedOn(any()));
      // Navigation runs even when markSeen throws.
      expect(beamedTo, ['/tasks/task-mark-failure']);
      verifyNever(() => navService.pushDesktopTaskDetail(any()));
      // FlutterError.reportError should have been called with the exception.
      expect(tester.takeException().toString(), contains('mark-seen-boom'));
    },
  );

  testWidgets(
    'retract failure is reported and the popover stays open',
    (tester) async {
      when(
        () => repository.retractTaskSuggestionsForTask(any()),
      ).thenThrow(StateError('retract-boom'));

      final entity = _makeNotification(
        id: 'retract-failure',
        title: 'Cannot dismiss',
        body: '',
      );

      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
            inboxNotificationsProvider.overrideWith(
              () => _StaticInbox([entity]),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(LottiIcons.notificationActive));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LottiIcons.close));
      await tester.pump();

      verify(
        () => repository.retractTaskSuggestionsForTask('task-retract-failure'),
      ).called(1);
      expect(tester.takeException().toString(), contains('retract-boom'));
      // Popover must still be present — the row text remains findable.
      expect(find.text('Cannot dismiss'), findsOneWidget);
    },
  );

  group('voice notes without a task', () {
    late MockDomainLogger logger;

    setUp(() => logger = MockDomainLogger());

    Future<void> openBell(
      WidgetTester tester, {
      required List<NotificationEntity> alerts,
      required List<JournalAudio> notes,
      Future<Task?> Function(JournalAudio note)? makeTask,
      bool inboxFails = false,
      Set<String>? inFlight,
      _StaticVoiceNotes? inbox,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(_ZeroUnseen.new),
            inboxNotificationsProvider.overrideWith(
              inboxFails ? _FailingInbox.new : () => _StaticInbox(alerts),
            ),
            voiceNoteInboxProvider.overrideWith(
              () => inbox ?? _StaticVoiceNotes(notes),
            ),
            domainLoggerProvider.overrideWithValue(logger),
            if (inFlight != null)
              voiceNoteTasksInFlightProvider.overrideWithValue(inFlight),
            if (makeTask != null)
              voiceNoteTaskMakerProvider.overrideWithValue(makeTask),
          ],
        ),
      );
      await tester.tap(find.byIcon(LottiIcons.notification));
      await tester.pumpAndSettle();
    }

    testWidgets('are listed under the alerts, set apart by a rule', (
      tester,
    ) async {
      await openBell(
        tester,
        alerts: [
          _makeNotification(id: 'alert', title: 'An alert', body: ''),
        ],
        notes: [_voiceNote('note-1', 'Order more herring')],
      );

      expect(find.text('An alert'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Voice notes without a task'), findsOneWidget);
      expect(find.byType(Divider), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Order more herring')).dy,
        greaterThan(tester.getTopLeft(find.text('An alert')).dy),
      );
    });

    testWidgets('put a quiet dot, not a number, on the closed bell', (
      tester,
    ) async {
      Future<void> pumpBell({
        required List<JournalAudio> notes,
        required int unseen,
      }) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const NotificationBell(),
            overrides: [
              unseenNotificationCountProvider.overrideWith(
                () => _CountUnseen(unseen),
              ),
              inboxNotificationsProvider.overrideWith(_EmptyInbox.new),
              voiceNoteInboxProvider.overrideWith(
                () => _StaticVoiceNotes(notes),
              ),
            ],
          ),
        );
        await tester.pump();
      }

      final dot = find.byKey(const ValueKey('bell-voice-notes-dot'));

      await pumpBell(notes: [_voiceNote('n', 'A note')], unseen: 0);
      expect(dot, findsOneWidget);
      expect(find.textContaining(RegExp(r'^\d')), findsNothing);
      // Voice notes are not alerts: the bell keeps its idle glyph.
      expect(find.byIcon(LottiIcons.notification), findsOneWidget);
      // And says so to a screen reader, instead of "no unread alerts".
      expect(
        find.bySemanticsLabel('Notifications, voice notes waiting'),
        findsOneWidget,
      );
    });

    testWidgets('leave the red number alone when alerts are unseen too', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(() => _CountUnseen(3)),
            inboxNotificationsProvider.overrideWith(_EmptyInbox.new),
            voiceNoteInboxProvider.overrideWith(
              () => _StaticVoiceNotes([_voiceNote('n', 'A note')]),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('3'), findsOneWidget);
      expect(find.byKey(const ValueKey('bell-voice-notes-dot')), findsNothing);
    });

    testWidgets('no dot on a bell that holds no voice note', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const NotificationBell(),
          overrides: [
            unseenNotificationCountProvider.overrideWith(_ZeroUnseen.new),
            inboxNotificationsProvider.overrideWith(_EmptyInbox.new),
            voiceNoteInboxProvider.overrideWith(
              () => _StaticVoiceNotes(const []),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('bell-voice-notes-dot')), findsNothing);
    });

    testWidgets('replace "all caught up" when they are all there is', (
      tester,
    ) async {
      await openBell(
        tester,
        alerts: const [],
        notes: [_voiceNote('note-1', 'Order more herring')],
      );

      expect(find.text("You're all caught up."), findsNothing);
      expect(find.text('Order more herring'), findsOneWidget);
      // The popover takes the list's name, said once.
      expect(find.text('Notifications'), findsNothing);
      expect(find.text('Voice notes without a task'), findsOneWidget);
      // No alerts above, so no rule either.
      expect(find.byType(Divider), findsNothing);
    });

    testWidgets('stay listed when the alerts fail to load', (tester) async {
      await openBell(
        tester,
        alerts: const [],
        notes: [_voiceNote('note-1', 'Order more herring')],
        inboxFails: true,
      );

      expect(find.text('Order more herring'), findsOneWidget);
      // The failed alert list keeps the popover's own name.
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Voice notes without a task'), findsOneWidget);
    });

    testWidgets('tapping one closes the bell and opens the recording', (
      tester,
    ) async {
      final beamedTo = _captureBeams();
      await openBell(
        tester,
        alerts: const [],
        notes: [_voiceNote('note-1', 'Order more herring')],
      );

      await tester.tap(find.text('Order more herring'));
      await tester.pumpAndSettle();

      expect(beamedTo, ['/journal/note-1']);
      expect(find.text('Order more herring'), findsNothing);
    });

    testWidgets('"Make it a task" closes the bell and opens the new task', (
      tester,
    ) async {
      final beamedTo = _captureBeams();
      final asked = <String>[];
      await openBell(
        tester,
        alerts: const [],
        notes: [_voiceNote('note-1', 'Order more herring')],
        makeTask: (note) async {
          asked.add(note.meta.id);
          return testTask.copyWith(
            meta: testTask.meta.copyWith(id: 'made-task'),
          );
        },
      );

      await tester.tap(find.text('Make it a task'));
      await tester.pumpAndSettle();

      expect(asked, ['note-1']);
      expect(beamedTo, ['/tasks/made-task']);
      expect(find.text('Order more herring'), findsNothing);
      // Nothing went wrong, so nothing is said.
      expect(find.textContaining("Couldn't make the task"), findsNothing);
    });

    testWidgets('offer no task button while nothing can make a task', (
      tester,
    ) async {
      await openBell(
        tester,
        alerts: const [],
        notes: [_voiceNote('note-1', 'Order more herring')],
      );

      expect(find.text('Order more herring'), findsOneWidget);
      expect(find.text('Make it a task'), findsNothing);
    });

    testWidgets('says so and goes nowhere when the task could not be made', (
      tester,
    ) async {
      final beamedTo = _captureBeams();
      await openBell(
        tester,
        alerts: const [],
        notes: [_voiceNote('note-1', 'Order more herring')],
        makeTask: (_) async => null,
      );

      await tester.tap(find.text('Make it a task'));
      await tester.pumpAndSettle();

      expect(beamedTo, isEmpty);
      expect(find.text("Couldn't make the task"), findsOneWidget);
      expect(find.text('The voice note is still here.'), findsOneWidget);
    });

    testWidgets('takes the note off the list once its task is made, and '
        'leaves it when the task is not', (tester) async {
      _captureBeams();
      final notes = [_voiceNote('note-1', 'Order more herring')];
      final inbox = _StaticVoiceNotes(notes);
      Task? result;
      await openBell(
        tester,
        alerts: const [],
        notes: notes,
        inbox: inbox,
        makeTask: (_) async => result,
      );

      await tester.tap(find.text('Make it a task'));
      await tester.pumpAndSettle();
      expect(inbox.heldIds, isEmpty);

      result = testTask;
      await tester.tap(find.byIcon(LottiIcons.notification));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Make it a task'));
      await tester.pumpAndSettle();
      expect(inbox.heldIds, ['note-1']);

      // And it is no longer offered.
      await tester.tap(find.byIcon(LottiIcons.notification));
      await tester.pumpAndSettle();
      expect(find.text('Order more herring'), findsNothing);
    });

    testWidgets('fits a short screen: nothing overflows and the last row '
        'can be reached', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final beamedTo = _captureBeams();
      await openBell(
        tester,
        alerts: [
          for (var i = 0; i < 4; i++)
            _makeNotification(id: 'alert-$i', title: 'Alert $i', body: ''),
        ],
        notes: [
          for (var i = 0; i < 5; i++) _voiceNote('note-$i', 'Voice note $i'),
        ],
      );
      // A panel taller than the menu's room would report an overflow here.
      expect(tester.takeException(), isNull);

      final last = find.text('Voice note 4');
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Wholly on the screen, not cut at the menu's edge.
      expect(tester.getRect(last).bottom, lessThanOrEqualTo(400));

      await tester.tap(last);
      await tester.pumpAndSettle();
      expect(beamedTo, ['/journal/note-4']);
    });

    testWidgets('reads the list again each time the bell opens', (
      tester,
    ) async {
      final notes = [_voiceNote('note-1', 'Order more herring')];
      final inbox = _StaticVoiceNotes(notes);
      await openBell(tester, alerts: const [], notes: notes, inbox: inbox);

      expect(inbox.refreshes, 1);
    });

    testWidgets('a note another bell is already making a task from makes no '
        'second task, and is free again afterwards', (tester) async {
      // Each page has its own bell; they share what is under way.
      final inFlight = {'note-1'};
      var asked = 0;
      await openBell(
        tester,
        alerts: const [],
        notes: [_voiceNote('note-1', 'Order more herring')],
        inFlight: inFlight,
        makeTask: (_) async {
          asked++;
          return null;
        },
      );

      await tester.tap(find.text('Make it a task'));
      await tester.pumpAndSettle();
      expect(asked, 0);
      // Not this bell's to release.
      expect(inFlight, {'note-1'});

      inFlight.clear();
      await tester.tap(find.byIcon(LottiIcons.notification));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Make it a task'));
      await tester.pumpAndSettle();
      expect(asked, 1);
      expect(inFlight, isEmpty);
    });

    testWidgets('a second tap while the task is being made makes no second '
        'task', (tester) async {
      final beamedTo = _captureBeams();
      final gate = Completer<Task?>();
      var asked = 0;
      await openBell(
        tester,
        alerts: const [],
        notes: [_voiceNote('note-1', 'Order more herring')],
        makeTask: (_) {
          asked++;
          return gate.future;
        },
      );

      await tester.tap(find.text('Make it a task'));
      await tester.pumpAndSettle();
      // The note is still listed until its link lands: open the bell again.
      await tester.tap(find.byIcon(LottiIcons.notification));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Make it a task'));
      await tester.pumpAndSettle();
      expect(asked, 1);

      gate.complete(
        testTask.copyWith(meta: testTask.meta.copyWith(id: 'made-task')),
      );
      await tester.pumpAndSettle();
      expect(beamedTo, ['/tasks/made-task']);
    });

    testWidgets('says so when making the task throws', (tester) async {
      final beamedTo = _captureBeams();
      await openBell(
        tester,
        alerts: const [],
        notes: [_voiceNote('note-1', 'Order more herring')],
        makeTask: (_) async => throw StateError('db gone'),
      );

      await tester.tap(find.text('Make it a task'));
      await tester.pumpAndSettle();

      expect(beamedTo, isEmpty);
      expect(tester.takeException(), isNull);
      verify(
        () => logger.error(
          LogDomain.notifications,
          any<Object>(that: isA<StateError>()),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'voiceNoteInbox',
          message: any(named: 'message', that: contains('note-1')),
        ),
      ).called(1);
      expect(find.text("Couldn't make the task"), findsOneWidget);
      expect(find.text('The voice note is still here.'), findsOneWidget);
    });
  });
}

/// Pumps the bell hosting a single unseen [entity] at [size] and opens the
/// popover, so a test starts with the row on screen. Returns the container
/// so the test can read what the tap published.
Future<ProviderContainer> _openInboxWith(
  WidgetTester tester, {
  required NotificationEntity entity,
  required Size size,
  List<NavigatorObserver> navigatorObservers = const [],
}) async {
  final container = ProviderContainer(
    overrides: [
      unseenNotificationCountProvider.overrideWith(() => _CountUnseen(1)),
      inboxNotificationsProvider.overrideWith(() => _StaticInbox([entity])),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    _makeBellHarness(
      container: container,
      mediaQueryData: MediaQueryData(size: size),
      navigatorObservers: navigatorObservers,
    ),
  );
  await tester.pump();
  await tester.tap(find.byIcon(LottiIcons.notificationActive));
  await tester.pumpAndSettle();
  return container;
}

Widget _makeBellHarness({
  required ProviderContainer container,
  required MediaQueryData mediaQueryData,
  List<NavigatorObserver> navigatorObservers = const [],
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MediaQuery(
      data: mediaQueryData,
      child: MaterialApp(
        builder: LegacyMaterialBridge.builder,
        navigatorObservers: navigatorObservers,
        theme: resolveTestTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          FormBuilderLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: 800,
                maxWidth: 800,
              ),
              child: const NotificationBell(),
            ),
          ),
        ),
      ),
    ),
  );
}

JournalAudio _voiceNote(String id, String text) {
  final at = DateTime(2026, 12, 23, 8, 12);
  return JournalEntity.journalAudio(
    meta: Metadata(
      id: id,
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
    ),
    data: AudioData(
      dateFrom: at,
      dateTo: at,
      audioFile: '$id.m4a',
      audioDirectory: '/audio/',
      duration: const Duration(seconds: 30),
    ),
    entryText: EntryText(plainText: text),
  ) as JournalAudio;
}

class _StaticVoiceNotes extends VoiceNoteInbox {
  new(this._notes);
  final List<JournalAudio> _notes;

  int refreshes = 0;
  final List<String> heldIds = [];

  @override
  Future<void> held(String id) async {
    heldIds.add(id);
    // As the real inbox does: the row goes at once.
    state = AsyncData([
      for (final note in _notes)
        if (note.meta.id != id) note,
    ]);
  }

  @override
  Future<List<JournalAudio>> build() async => _notes;

  @override
  Future<void> refresh() async => refreshes++;
}

NotificationEntity _makeNotification({
  required String id,
  required String title,
  required String body,
}) {
  final now = DateTime.utc(2026, 5, 17, 10);
  return NotificationEntity.taskSuggestion(
    meta: NotificationMeta(
      id: id,
      createdAt: now,
      updatedAt: now,
      scheduledFor: now,
      vectorClock: const VectorClock({'host-A': 1}),
      originatingHostId: 'host-A',
    ),
    linkedTaskId: 'task-$id',
    suggestionCount: 1,
    title: title,
    body: body,
  );
}

NotificationEntity _makeCheckInNotification({
  required String id,
  required String title,
  required String body,
}) {
  final now = DateTime.utc(2026, 5, 17, 10);
  return NotificationEntity.relationshipCheckIn(
    meta: NotificationMeta(
      id: id,
      createdAt: now,
      updatedAt: now,
      scheduledFor: now,
      vectorClock: const VectorClock({'host-A': 1}),
      originatingHostId: 'host-A',
    ),
    linkedRelationshipId: 'rel-$id',
    title: title,
    body: body,
  );
}

NotificationEntity _makeGoalOffTrackNotification({
  required String id,
  required String title,
  required String body,
}) {
  final now = DateTime.utc(2026, 5, 17, 10);
  return NotificationEntity.goalOffTrack(
    meta: NotificationMeta(
      id: id,
      createdAt: now,
      updatedAt: now,
      scheduledFor: now,
      vectorClock: const VectorClock({'host-A': 1}),
      originatingHostId: 'host-A',
    ),
    linkedGoalAgentId: 'goal-$id',
    title: title,
    body: body,
  );
}

NotificationEntity _makeDayPlanOutcomeNotification({
  required String id,
  required String title,
}) {
  final now = DateTime.utc(2026, 5, 17, 10);
  return NotificationEntity.dayPlanOutcome(
    meta: NotificationMeta(
      id: id,
      createdAt: now,
      updatedAt: now,
      scheduledFor: now,
      vectorClock: const VectorClock({'host-A': 1}),
      originatingHostId: 'host-A',
    ),
    dayId: 'dayplan-2026-05-17',
    succeeded: true,
    title: title,
    body: 'The draft is waiting for your review.',
  );
}

NotificationEntity _makeSyncConflictNotification({
  required String id,
  required String title,
}) {
  final now = DateTime.utc(2026, 5, 17, 10);
  return NotificationEntity.syncConflict(
    meta: NotificationMeta(
      id: id,
      createdAt: now,
      updatedAt: now,
      scheduledFor: now,
      vectorClock: const VectorClock({'host-A': 1}),
      originatingHostId: 'host-A',
    ),
    conflictCount: 2,
    title: title,
    body: '2 entries were edited on two devices',
  );
}

NotificationEntity _makeHabitAutoCompletedNotification({
  required String id,
  required String title,
  required String body,
}) {
  final now = DateTime.utc(2026, 5, 17, 10);
  return NotificationEntity.habitAutoCompleted(
    meta: NotificationMeta(
      id: id,
      createdAt: now,
      updatedAt: now,
      scheduledFor: now,
      vectorClock: const VectorClock({'host-A': 1}),
      originatingHostId: 'host-A',
    ),
    linkedHabitIds: ['habit-$id'],
    dayKey: '2026-05-17',
    title: title,
    body: body,
  );
}

NotificationEntity _makeOverdueNotification({
  required String id,
  required String title,
  required String body,
}) {
  final now = DateTime.utc(2026, 5, 17, 10);
  return NotificationEntity.taskOverdue(
    meta: NotificationMeta(
      id: id,
      createdAt: now,
      updatedAt: now,
      scheduledFor: now,
      vectorClock: const VectorClock({'host-A': 1}),
      originatingHostId: 'host-A',
    ),
    linkedTaskId: 'task-$id',
    title: title,
    body: body,
  );
}

class _ZeroUnseen extends UnseenNotificationCount {
  @override
  Future<int> build() async => 0;
}

class _CountUnseen extends UnseenNotificationCount {
  new(this._count);
  final int _count;

  @override
  Future<int> build() async => _count;
}

class _EmptyInbox extends InboxNotifications {
  @override
  Future<List<NotificationEntity>> build() async => const [];
}

class _FailingInbox extends InboxNotifications {
  @override
  Future<List<NotificationEntity>> build() async {
    throw StateError('boom');
  }
}

class _StaticInbox extends InboxNotifications {
  new(this._items);
  final List<NotificationEntity> _items;

  @override
  Future<List<NotificationEntity>> build() async => _items;
}
