import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/goals/repository/goal_repository.dart';
import 'package:lotti/features/goals/service/goal_checkin_notifier.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

void main() {
  tearDown(getIt.reset);

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: withServiceOverrides([
        agentRepositoryProvider.overrideWithValue(MockAgentRepository()),
        agentSyncServiceProvider.overrideWithValue(MockAgentSyncService()),
        agentServiceProvider.overrideWithValue(MockAgentService()),
        cloudInferenceRepositoryProvider.overrideWithValue(
          MockCloudInferenceRepository(),
        ),
        loggingServiceProvider.overrideWithValue(MockLoggingService()),
      ]),
    );
    addTearDown(c.dispose);
    return c;
  }

  void registerJournalStack() {
    getIt
      ..registerSingleton<JournalDb>(MockJournalDb())
      ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
      ..registerSingleton<MetadataService>(MockMetadataService())
      ..registerSingleton<UpdateNotifications>(MockUpdateNotifications());
  }

  group('without the journal stack', () {
    test('the journal-side providers resolve to null, not to a throw', () {
      final c = container();

      // The agent tier is authoritative for evaluation and must not acquire a
      // hard dependency on journal infrastructure: a missing stack means no
      // mirror, not a broken goal runtime.
      expect(c.read(goalRepositoryProvider), isNull);
      expect(c.read(goalMirrorServiceProvider), isNull);
      expect(c.read(goalCheckInNotifierProvider), isNull);
      expect(c.read(goalCheckInSourceReaderProvider), isNull);
      expect(c.read(goalCheckInDayFilerProvider), isNull);
      expect(c.read(goalCriterionNameReaderProvider), isNull);
      expect(c.read(goalCharterReaderProvider), isNull);
    });
  });

  group('with the journal stack registered', () {
    setUp(registerJournalStack);

    test('the repository and the services it feeds are constructed', () {
      final c = container();

      expect(c.read(goalRepositoryProvider), isNotNull);
      expect(c.read(goalMirrorServiceProvider), isNotNull);
      expect(c.read(goalCheckInNotifierProvider), isA<GoalCheckInNotifier>());
      expect(c.read(goalCheckInSourceReaderProvider), isNotNull);
      expect(c.read(goalCriterionNameReaderProvider), isNotNull);
      expect(c.read(goalCharterReaderProvider), isNotNull);
    });

    test('the wake files a recording only where nobody filed it, and only '
        'while it still holds the words and the day the wake read', () async {
      final journal = MockJournalRepository();
      when(
        () => journal.setAudioReferencedDay(
          any(),
          any(),
          onlyIfUnset: any(named: 'onlyIfUnset'),
          onlyIf: any(named: 'onlyIf'),
        ),
      ).thenAnswer((_) async => true);
      final c = ProviderContainer(
        overrides: withServiceOverrides([
          agentRepositoryProvider.overrideWithValue(MockAgentRepository()),
          journalRepositoryProvider.overrideWithValue(journal),
        ]),
      );
      addTearDown(c.dispose);

      // The recording as the wake read it, before the model ran.
      final stored = testAudioEntryWithTranscripts;
      final filed = await c.read(goalCheckInDayFilerProvider)!(
        GoalRepository.checkInSourceOf(stored),
        DateTime(2026, 8, 7),
      );

      expect(filed, isTrue);
      final onlyIf =
          verify(
                () => journal.setAudioReferencedDay(
                  stored.id,
                  DateTime(2026, 8, 7),
                  onlyIfUnset: true,
                  onlyIf: captureAny(named: 'onlyIf'),
                ),
              ).captured.single
              as bool Function(JournalAudio);
      expect(onlyIf(stored), isTrue);
      // Edited while the model ran: the day was worked out from other
      // words, or from another day, so it is not filed from them.
      expect(
        onlyIf(
          stored.copyWith(
            entryText: const EntryText(plainText: 'Said something else.'),
          ),
        ),
        isFalse,
      );
      expect(
        onlyIf(
          stored.copyWith(
            meta: stored.meta.copyWith(
              dateFrom: stored.meta.dateFrom.add(const Duration(days: 1)),
            ),
          ),
        ),
        isFalse,
      );
    });

    test('the compactor is available wherever inference is', () {
      expect(container().read(goalCheckInCompactorProvider), isNotNull);
    });
  });
}
