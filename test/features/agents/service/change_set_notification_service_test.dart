import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/features/agents/service/change_set_notification_service.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../projects/test_utils.dart' as project_test;
import '../test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockNotificationRepository notificationRepository;
  late MockJournalDb journalDb;
  late MockAgentRepository agentRepository;
  late ChangeSetNotificationService service;

  setUp(() {
    notificationRepository = MockNotificationRepository();
    journalDb = MockJournalDb();
    agentRepository = MockAgentRepository();
    when(
      () => agentRepository.getPendingChangeSets(
        any(),
        taskId: any(named: 'taskId'),
        limit: -1,
      ),
    ).thenAnswer((_) async => []);

    when(
      () => notificationRepository.notificationIdForTaskSuggestion(any()),
    ).thenAnswer((invocation) {
      final seed = invocation.positionalArguments.single as String;
      return 'notification-$seed';
    });
    when(
      () => notificationRepository.markTaskSuggestionsActedOn(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => notificationRepository.retract(any()),
    ).thenAnswer((_) async => null);
    when(
      () => notificationRepository.retractTaskSuggestionsForTask(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => notificationRepository.createTaskSuggestion(
        linkedTaskId: any(named: 'linkedTaskId'),
        suggestionCount: any(named: 'suggestionCount'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        scheduledFor: any(named: 'scheduledFor'),
        category: any(named: 'category'),
        reuseOpenRow: true,
        idSeed: any(named: 'idSeed'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => journalDb.journalEntityById(any()),
    ).thenAnswer((_) async => null);

    service = ChangeSetNotificationService(
      notificationRepository: notificationRepository,
      journalDb: journalDb,
      agentRepository: agentRepository,
    );
  });

  test(
    'a wake with no pending suggestions leaves the inbox lifecycle alone',
    () async {
      final resolved = makeTestChangeSet(
        items: const [
          ChangeItem(
            toolName: 'set_task_title',
            args: {'title': 'Done'},
            humanSummary: 'Rename task',
            status: ChangeItemStatus.confirmed,
          ),
        ],
      );
      await service.notifyTaskNeedsAttention(resolved);
      verifyZeroInteractions(notificationRepository);
    },
  );

  for (final userDecision in [true, false]) {
    test(
      'retained group keeps inbox open after ${userDecision ? 'user decision' : 'agent retraction'}',
      () async {
        final retained = makeTestChangeSet(id: 'retained');
        final current = makeTestChangeSet(id: 'current');
        when(
          () => agentRepository.getPendingChangeSets(
            current.agentId,
            taskId: current.taskId,
            limit: -1,
          ),
        ).thenAnswer((_) async => [retained, current]);
        final resolved = current.copyWith(
          items: [
            for (final item in current.items)
              item.copyWith(status: ChangeItemStatus.confirmed),
          ],
        );
        if (userDecision) {
          await service.syncAfterUserDecision(resolved);
        } else {
          await service.syncAfterAgentRetraction(resolved);
        }
        verify(
          () => notificationRepository.createTaskSuggestion(
            linkedTaskId: current.taskId,
            suggestionCount: retained.items.length,
            title: any(named: 'title'),
            body: any(named: 'body'),
            category: any(named: 'category'),
            idSeed: current.id,
            reuseOpenRow: true,
          ),
        ).called(1);
        verifyNever(
          () => notificationRepository.markTaskSuggestionsActedOn(any()),
        );
        verifyNever(
          () => notificationRepository.retractTaskSuggestionsForTask(any()),
        );

        // Only deciding the final retained group clears the task's inbox row.
        when(
          () => agentRepository.getPendingChangeSets(
            current.agentId,
            taskId: current.taskId,
            limit: -1,
          ),
        ).thenAnswer((_) async => []);
        final lastResolved = retained.copyWith(
          items: [
            for (final item in retained.items)
              item.copyWith(status: ChangeItemStatus.confirmed),
          ],
        );
        if (userDecision) {
          await service.syncAfterUserDecision(lastResolved);
          verify(
            () => notificationRepository.markTaskSuggestionsActedOn(
              current.taskId,
            ),
          ).called(1);
        } else {
          await service.syncAfterAgentRetraction(lastResolved);
          verify(
            () => notificationRepository.retractTaskSuggestionsForTask(
              current.taskId,
            ),
          ).called(1);
        }
      },
    );
  }

  test(
    'pending count includes all sets and counts the triggering set once',
    () async {
      final current = makeTestChangeSet(id: 'current');
      final retained = makeTestChangeSet(id: 'retained');
      when(
        () => agentRepository.getPendingChangeSets(
          current.agentId,
          taskId: current.taskId,
          limit: -1,
        ),
      ).thenAnswer((_) async => [current, retained]);
      await service.syncAfterUserDecision(current);
      verify(
        () => notificationRepository.createTaskSuggestion(
          linkedTaskId: current.taskId,
          suggestionCount: current.items.length + retained.items.length,
          title: any(named: 'title'),
          body: any(named: 'body'),
          category: any(named: 'category'),
          idSeed: current.id,
          reuseOpenRow: true,
        ),
      ).called(1);
    },
  );

  test(
    'marks task-suggestion notifications acted-on after user resolution',
    () async {
      final changeSet = makeTestChangeSet(
        id: 'cs-user-done',
        items: const [
          ChangeItem(
            toolName: 'set_task_title',
            args: {'title': 'Done'},
            humanSummary: 'Rename task',
            status: ChangeItemStatus.confirmed,
          ),
        ],
      );

      await service.syncAfterUserDecision(changeSet);

      verify(
        () => notificationRepository.markTaskSuggestionsActedOn('task-001'),
      ).called(1);
      verifyNever(
        () => notificationRepository.createTaskSuggestion(
          linkedTaskId: any(named: 'linkedTaskId'),
          suggestionCount: any(named: 'suggestionCount'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledFor: any(named: 'scheduledFor'),
          category: any(named: 'category'),
          reuseOpenRow: true,
          idSeed: any(named: 'idSeed'),
        ),
      );
    },
  );

  test(
    'retracts task-suggestion notifications after agent retraction',
    () async {
      final changeSet = makeTestChangeSet(
        id: 'cs-agent-gone',
        items: const [
          ChangeItem(
            toolName: 'update_task_estimate',
            args: {'minutes': 30},
            humanSummary: 'Set estimate',
            status: ChangeItemStatus.retracted,
          ),
        ],
      );

      await service.syncAfterAgentRetraction(changeSet);

      verify(
        () => notificationRepository.retractTaskSuggestionsForTask('task-001'),
      ).called(1);
      verifyNever(
        () => notificationRepository.markTaskSuggestionsActedOn(any()),
      );
    },
  );

  test(
    'refreshes the seeded notification with the remaining pending count',
    () async {
      when(() => journalDb.journalEntityById('task-partial')).thenAnswer(
        (_) async => project_test.makeTestTask(
          id: 'task-partial',
          title: 'Design Review for Florian',
        ),
      );

      final changeSet = makeTestChangeSet(
        id: 'cs-partial',
        taskId: 'task-partial',
        items: const [
          ChangeItem(
            toolName: 'set_task_title',
            args: {'title': 'Done'},
            humanSummary: 'Rename task',
            status: ChangeItemStatus.confirmed,
          ),
          ChangeItem(
            toolName: 'update_task_estimate',
            args: {'minutes': 30},
            humanSummary: 'Set estimate',
          ),
          ChangeItem(
            toolName: 'update_task_priority',
            args: {'priority': 'P2'},
            humanSummary: 'Set priority',
            status: ChangeItemStatus.rejected,
          ),
        ],
      );

      await service.syncAfterUserDecision(changeSet);

      final captured = verify(
        () => notificationRepository.createTaskSuggestion(
          linkedTaskId: 'task-partial',
          suggestionCount: 1,
          title: captureAny(named: 'title'),
          body: 'Design Review for Florian',
          category: any(named: 'category'),
          reuseOpenRow: true,
          idSeed: 'cs-partial',
        ),
      ).captured;
      expect(captured.single, isA<String>());
      expect(captured.single as String, isNotEmpty);
      verifyNever(() => notificationRepository.retract(any()));
    },
  );

  group('the alert a pending suggestion raises', () {
    const pending = ChangeItem(
      toolName: 'update_task_estimate',
      args: {'minutes': 30},
      humanSummary: 'Set estimate',
    );

    void taskIs(String title) {
      final task = project_test.makeTestTask(id: 'task-alert', title: title);
      when(() => journalDb.journalEntityById('task-alert')).thenAnswer(
        (_) async => task.copyWith(
          meta: task.meta.copyWith(categoryId: 'category-work'),
        ),
      );
    }

    test('carries the task category', () async {
      taskIs('Plan the offsite');

      await service.syncAfterUserDecision(
        makeTestChangeSet(
          id: 'cs-alert',
          taskId: 'task-alert',
          items: const [pending],
        ),
      );

      verify(
        () => notificationRepository.createTaskSuggestion(
          linkedTaskId: 'task-alert',
          suggestionCount: 1,
          title: any(named: 'title'),
          body: 'Plan the offsite',
          category: 'category-work',
          reuseOpenRow: true,
          idSeed: 'cs-alert',
        ),
      ).called(1);
    });

    test('a task title of only spaces gets the fallback body', () async {
      taskIs('   ');

      await service.syncAfterUserDecision(
        makeTestChangeSet(
          id: 'cs-alert',
          taskId: 'task-alert',
          items: const [pending],
        ),
      );

      verify(
        () => notificationRepository.createTaskSuggestion(
          linkedTaskId: 'task-alert',
          suggestionCount: 1,
          title: any(named: 'title'),
          body: 'Open the task to review.',
          category: 'category-work',
          reuseOpenRow: true,
          idSeed: 'cs-alert',
        ),
      ).called(1);
    });

    test('the end of a wake raises a fresh alert instead of updating the '
        'open one', () async {
      taskIs('Plan the offsite');
      when(
        () => notificationRepository.createTaskSuggestion(
          linkedTaskId: any(named: 'linkedTaskId'),
          suggestionCount: any(named: 'suggestionCount'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledFor: any(named: 'scheduledFor'),
          category: any(named: 'category'),
          // The point of the test: a fresh alert, not the default.
          // ignore: avoid_redundant_argument_values
          reuseOpenRow: false,
          idSeed: any(named: 'idSeed'),
        ),
      ).thenAnswer((_) async => null);

      await service.notifyTaskNeedsAttention(
        makeTestChangeSet(
          id: 'cs-alert',
          taskId: 'task-alert',
          items: const [pending],
        ),
      );

      verify(
        () => notificationRepository.createTaskSuggestion(
          linkedTaskId: 'task-alert',
          suggestionCount: 1,
          title: any(named: 'title'),
          body: 'Plan the offsite',
          category: 'category-work',
          // The point of the test: a fresh alert, not the default.
          // ignore: avoid_redundant_argument_values
          reuseOpenRow: false,
          idSeed: 'cs-alert',
        ),
      ).called(1);
    });
  });

  test(
    'uses fallback body and no category when task metadata is unavailable',
    () async {
      final changeSet = makeTestChangeSet(
        id: 'cs-missing-task',
        taskId: 'task-missing',
        items: const [
          ChangeItem(
            toolName: 'update_task_estimate',
            args: {'minutes': 30},
            humanSummary: 'Set estimate',
          ),
        ],
      );

      await service.syncAfterUserDecision(changeSet);

      final captured = verify(
        () => notificationRepository.createTaskSuggestion(
          linkedTaskId: 'task-missing',
          suggestionCount: 1,
          title: any(named: 'title'),
          body: captureAny(named: 'body'),
          category: captureAny(named: 'category'),
          reuseOpenRow: true,
          idSeed: 'cs-missing-task',
        ),
      ).captured;
      expect(captured, hasLength(2));
      expect(captured[0], isA<String>());
      expect(captured[0] as String, isNotEmpty);
      expect(captured[1], isNull);
    },
  );

  testWidgets(
    'falls back to a supported locale when the platform locale is unsupported',
    (tester) async {
      tester.binding.platformDispatcher.localeTestValue = const ui.Locale('zz');
      addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);

      final changeSet = makeTestChangeSet(
        id: 'cs-unsupported-locale',
        taskId: 'task-unsupported-locale',
        items: const [
          ChangeItem(
            toolName: 'update_task_estimate',
            args: {'minutes': 30},
            humanSummary: 'Set estimate',
          ),
        ],
      );

      await service.syncAfterUserDecision(changeSet);

      final captured = verify(
        () => notificationRepository.createTaskSuggestion(
          linkedTaskId: 'task-unsupported-locale',
          suggestionCount: 1,
          title: captureAny(named: 'title'),
          body: captureAny(named: 'body'),
          category: any(named: 'category'),
          reuseOpenRow: true,
          idSeed: 'cs-unsupported-locale',
        ),
      ).captured;
      expect(captured, hasLength(2));
      expect(captured[0], '1 suggestion needs your attention');
      expect(captured[1], 'Open the task to review.');
    },
  );

  group('resolveSupportedLocale', () {
    test(
      'exact match wins, language-only match follows, fallback is first',
      () {
        // Exact supported locale passes through.
        expect(
          resolveSupportedLocale(const ui.Locale('de')),
          const ui.Locale('de'),
        );
        // Language-code match without country: de-AT → de (not the English
        // fallback) — the second loop in _resolveSupportedLocale.
        expect(
          resolveSupportedLocale(const ui.Locale('de', 'AT')),
          const ui.Locale('de'),
        );
        // Unsupported language falls back to the first supported locale.
        expect(
          resolveSupportedLocale(const ui.Locale('zz')),
          AppLocalizations.supportedLocales.first,
        );
      },
    );

    test(
      'a supported regional variant is kept, not folded into the plain '
      'language that precedes it',
      () {
        // Both `en` and `en_GB` are supported, and `en` comes first: only
        // the exact match on the country keeps British English British.
        expect(
          resolveSupportedLocale(const ui.Locale('en', 'GB')),
          const ui.Locale('en', 'GB'),
        );
        expect(
          resolveSupportedLocale(const ui.Locale('en')),
          const ui.Locale('en'),
        );
        // The script is part of the exact match: British English in a
        // script the app has no variant for is not `en_GB`, so it resolves
        // by language to the first English locale.
        expect(
          resolveSupportedLocale(
            const ui.Locale.fromSubtags(
              languageCode: 'en',
              scriptCode: 'Dsrt',
              countryCode: 'GB',
            ),
          ),
          const ui.Locale('en'),
        );
      },
    );
  });
}
