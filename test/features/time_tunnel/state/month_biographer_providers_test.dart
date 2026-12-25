import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/service/agent_service.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/service/month_biographer.dart';
import 'package:lotti/features/time_tunnel/state/month_biographer_providers.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../agents/agent_test_device.dart';
import '../biographer_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final month = TunnelMonth(biographerMonth, const [], const []);
  const words = (
    languageCode: 'en',
    monthName: 'November 2026',
    writeNow: 'Write it now',
    shorter: 'Make it shorter',
    ready: 'Ready.',
  );

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(month);
    registerFallbackValue(words);
  });

  group('the conversation', () {
    late MockMonthBiographer biographer;
    late ProviderContainer container;
    final provider = monthBiographerControllerProvider(biographerMonth);

    setUp(() {
      biographer = MockMonthBiographer();
      container = ProviderContainer(
        overrides: [monthBiographerProvider.overrideWithValue(biographer)],
      );
      addTearDown(container.dispose);
    });

    MonthBiographerController controller() => container.read(provider.notifier);
    MonthBiographerState state() => container.read(provider);
    void says(Future<void> Function() answer) => when(
      () => biographer.say(any(), any(), any()),
    ).thenAnswer((_) => answer());

    test('takes the words out of the box as they are sent, once', () async {
      final answer = Completer<void>();
      says(() => answer.future);
      controller().updateDraft('Seals. ');
      final sent = controller().send(month, 'Seals. ', words);
      expect(state().isSending, isTrue);
      expect(state().draft, '');
      await controller().send(month, 'Twice.', words);
      // What is typed meanwhile stays.
      controller().updateDraft('And snow');
      answer.complete();
      await sent;
      expect(state().isSending, isFalse);
      expect(state().draft, 'And snow');
      verify(() => biographer.say(month, 'Seals.', words)).called(1);
      verifyNoMoreInteractions(biographer);
    });

    test(
      'a tapped reply leaves the box alone, and nothing is not sent',
      () async {
        says(() async {});
        controller().updateDraft('Snow');
        await controller().send(month, words.shorter, words);
        await controller().send(month, '  ', words);
        expect(state().draft, 'Snow');
        verify(() => biographer.say(month, words.shorter, words)).called(1);
        verifyNoMoreInteractions(biographer);
      },
    );

    test('words that were not stored come back, and are sent again', () async {
      says(() async => throw StateError('locked'));
      await controller().send(month, 'Seals.', words);
      expect(state().draft, 'Seals.');
      expect(state().failure!.problem, MonthBiographerProblem.failed);
      expect(state().failure!.cause, isA<StateError>());

      says(() async {});
      await controller().retry(month, words);
      expect(state().failure, isNull);
      expect(state().draft, '');
      verify(() => biographer.say(month, 'Seals.', words)).called(2);
    });

    test('words that were stored are answered again, not sent twice', () async {
      says(
        () async => throw const MonthBiographerException(
          MonthBiographerProblem.changed,
          messageId: 'turn',
        ),
      );
      when(
        () => biographer.answer(any(), any(), any()),
      ).thenAnswer((_) async {});
      await controller().send(month, 'Seals.', words);
      expect(state().draft, '');
      // Typing does not take the message away.
      controller().updateDraft('S');
      expect(state().failure!.problem, MonthBiographerProblem.changed);
      await controller().retry(month, words);
      verify(() => biographer.answer(month, 'turn', words)).called(1);
      verify(() => biographer.say(any(), any(), any())).called(1);
    });

    test('a beginning that failed begins again', () async {
      when(() => biographer.open(any(), any())).thenThrow(
        const MonthBiographerException(MonthBiographerProblem.noModel),
      );
      await controller().open(month, words);
      expect(state().failure!.problem, MonthBiographerProblem.noModel);
      when(() => biographer.open(any(), any())).thenAnswer((_) async {});
      await controller().retry(month, words);
      expect(state().failure, isNull);
    });
  });

  test('the biographer runs on the profile of Settings, and tells the app what '
      'was said', () async {
    final harness = RealJournalPersistence();
    await harness.setUp();
    final device = AgentTestDevice('here', background: false);
    addTearDown(() async {
      await device.close();
      await harness.tearDown();
    });
    final config = MockAiConfigRepository();
    when(config.getDefaultProfileId).thenAnswer((_) async => null);
    final container = ProviderContainer(
      overrides: [
        updateNotificationsProvider.overrideWithValue(
          harness.updateNotifications,
        ),
        journalDbProvider.overrideWithValue(harness.journalDb),
        persistenceLogicProvider.overrideWithValue(harness.persistenceLogic),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        agentRepositoryProvider.overrideWithValue(device.repository),
        agentSyncServiceProvider.overrideWithValue(device.sync),
        agentServiceProvider.overrideWithValue(
          AgentService(
            repository: device.repository,
            orchestrator: MockWakeOrchestrator(),
            syncService: device.sync,
            domainLogger: MockDomainLogger(),
          ),
        ),
        taskDocumentRepositoryProvider.overrideWithValue(
          MockTaskDocumentRepository(),
        ),
        cloudInferenceRepositoryProvider.overrideWithValue(
          MockCloudInferenceRepository(),
        ),
        aiConfigRepositoryProvider.overrideWithValue(config),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(monthBiographerProvider).say(month, 'Seals.', words),
      throwsA(
        isA<MonthBiographerException>().having(
          (it) => it.problem,
          'problem',
          MonthBiographerProblem.noModel,
        ),
      ),
    );
    verify(config.getDefaultProfileId).called(1);
    verify(
      () => harness.updateNotifications.notifyUiOnly({
        monthBiographerId(biographerMonth),
        agentNotification,
      }),
    ).called(1);
  });

  test('the chapter shows a version that comes in, and keeps the one there '
      'while it is read', () async {
    final updates = StreamController<Set<String>>.broadcast(sync: true);
    addTearDown(updates.close);
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    final documents = MockTaskDocumentRepository();
    var chapter = penguinChapter('First.');
    when(
      () => documents.chapterOf(tunnelMonthNotesId(biographerMonth)),
    ).thenAnswer((_) async => chapter.document);
    when(
      () => documents.currentVersion(chapter.document),
    ).thenAnswer((_) async => chapter.version);
    final container = ProviderContainer(
      overrides: [
        updateNotificationsProvider.overrideWithValue(notifications),
        taskDocumentRepositoryProvider.overrideWithValue(documents),
      ],
    );
    addTearDown(container.dispose);
    final provider = monthChapterProvider(biographerMonth);
    final sub = container.listen(provider, (_, _) {});
    expect(
      (await container.read(provider.future))!.version.data.markdown,
      'First.',
    );

    chapter = penguinChapter('Second.');
    updates.add({'something else'});
    expect(sub.read().isLoading, isFalse);
    updates.add({taskDocumentNotification});
    expect(sub.read().value!.version.data.markdown, 'First.');
    expect(
      (await container.read(provider.future))!.version.data.markdown,
      'Second.',
    );

    when(
      () => documents.chapterOf(tunnelMonthNotesId(biographerMonth)),
    ).thenAnswer((_) async => null);
    updates.add({taskDocumentNotification});
    expect(await container.read(provider.future), isNull);
  });
}
