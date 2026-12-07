import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/journal/model/entry_state.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/onboarding/model/onboarding_task_guide_phase.dart';
import 'package:lotti/features/onboarding/state/onboarding_task_guide_providers.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';

import 'package:lotti/get_it.dart';
import 'package:lotti/services/editor_state_service.dart';

import '../../../helpers/fake_entry_controller.dart';
import '../../../helpers/fake_linked_entries_controller.dart';
import '../../../helpers/stub_audio_recorder_controller.dart';
import '../../../helpers/test_get_it.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

const _taskId = 'first-task';

/// An entry that is still loading.
class _PendingEntryController extends EntryController {
  @override
  Future<EntryState?> build() => Completer<EntryState?>().future;
}

/// An entry that has not loaded: the shared fake only serves one that has.
class _UnloadedEntryController extends EntryController {
  @override
  Future<EntryState?> build() async => null;
}

AudioRecorderState _recorder({
  AudioRecorderStatus status = AudioRecorderStatus.stopped,
  String? linkedId,
}) => AudioRecorderState(
  status: status,
  progress: Duration.zero,
  dBFS: -160,
  inlineHostVisible: false,
  linkedId: linkedId,
);

/// The blank task onboarding makes, with whatever a case puts on it.
Task _task({
  String title = '',
  List<String> checklistIds = const [],
  String? body,
}) => testTask.copyWith(
  meta: testTask.meta.copyWith(id: _taskId),
  data: testTask.data.copyWith(title: title, checklistIds: checklistIds),
  entryText: body == null ? null : EntryText(plainText: body),
);

EntryLink _link(String toId) => EntryLink.basic(
  id: 'link-$toId',
  fromId: _taskId,
  toId: toId,
  createdAt: DateTime(2026, 12, 7),
  updatedAt: DateTime(2026, 12, 7),
  vectorClock: null,
);

void main() {
  setUp(() async {
    // The entry controller looks its editor drafts up on construction.
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<EditorStateService>(
        MockEditorStateService(),
      ),
    );
  });
  tearDown(tearDownTestGetIt);

  /// Resolves the phase of [task] once its entry — and every linked one —
  /// has loaded.
  Future<OnboardingTaskGuidePhase> phaseOf({
    required JournalEntity? task,
    AudioRecorderState? recorder,
    List<JournalEntity> linked = const [],
  }) async {
    final container = ProviderContainer(
      overrides: [
        if (task == null)
          entryControllerProvider(_taskId).overrideWith(
            _UnloadedEntryController.new,
          )
        else
          entryControllerProvider(_taskId).overrideWith(
            () => FakeEntryController(task),
          ),
        for (final entity in linked) createEntryControllerOverride(entity),
        linkedEntriesControllerProvider(_taskId).overrideWith(
          () => FakeLinkedEntriesController(
            links: [for (final entity in linked) _link(entity.meta.id)],
          ),
        ),
        audioRecorderControllerProvider.overrideWith(
          () => StubAudioRecorderController(recorder ?? _recorder()),
        ),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      onboardingTaskGuidePhaseProvider(_taskId),
      (_, _) {},
    );
    addTearDown(subscription.close);
    await container.read(entryControllerProvider(_taskId).future);
    await container.read(linkedEntriesControllerProvider(_taskId).future);
    for (final entity in linked) {
      await container.read(entryControllerProvider(entity.meta.id).future);
    }
    await Future<void>.value();
    return subscription.read();
  }

  group('onboardingTaskGuidePhaseProvider', () {
    test('a blank task invites', () async {
      expect(await phaseOf(task: _task()), OnboardingTaskGuidePhase.invite);
    });

    test('a task that has not loaded reads as empty, like its page', () async {
      expect(await phaseOf(task: null), OnboardingTaskGuidePhase.invite);
    });

    test('an entry that is not a task reads as empty', () async {
      expect(
        await phaseOf(task: testTextEntry),
        OnboardingTaskGuidePhase.invite,
      );
    });

    test('a title that is only whitespace is no title', () async {
      expect(
        await phaseOf(task: _task(title: '   ')),
        OnboardingTaskGuidePhase.invite,
      );
    });

    test(
      'a take running on the task is listening, whatever is on it',
      () async {
        for (final status in [
          AudioRecorderStatus.recording,
          AudioRecorderStatus.paused,
        ]) {
          expect(
            await phaseOf(
              task: _task(title: 'Named already'),
              recorder: _recorder(status: status, linkedId: _taskId),
            ),
            OnboardingTaskGuidePhase.listening,
            reason: status.name,
          );
        }
      },
    );

    test(
      "a take on another task, or a stopped one, is not this task's",
      () async {
        expect(
          await phaseOf(
            task: _task(),
            recorder: _recorder(
              status: AudioRecorderStatus.recording,
              linkedId: 'another-task',
            ),
          ),
          OnboardingTaskGuidePhase.invite,
        );
        expect(
          await phaseOf(
            task: _task(),
            recorder: _recorder(linkedId: _taskId),
          ),
          OnboardingTaskGuidePhase.invite,
        );
      },
    );

    test('a linked recording, with no title yet, is thinking', () async {
      expect(
        await phaseOf(task: _task(), linked: [testAudioEntry]),
        OnboardingTaskGuidePhase.thinking,
      );
    });

    test('a checklist, with no title yet, is thinking', () async {
      expect(
        await phaseOf(task: _task(checklistIds: const ['checklist-1'])),
        OnboardingTaskGuidePhase.thinking,
      );
    });

    test(
      'body text, with no title yet, is thinking — blank text is not',
      () async {
        expect(
          await phaseOf(task: _task(body: 'Call the vet')),
          OnboardingTaskGuidePhase.thinking,
        );
        expect(
          await phaseOf(task: _task(body: '  \n ')),
          OnboardingTaskGuidePhase.invite,
        );
      },
    );

    test('a linked task is not content: the page shows it in a section of '
        'its own', () async {
      final other = testTask.copyWith(
        meta: testTask.meta.copyWith(id: 'other-task'),
      );
      expect(
        await phaseOf(task: _task(), linked: [other]),
        OnboardingTaskGuidePhase.invite,
      );
    });

    test('a title makes it created, with or without anything else', () async {
      expect(
        await phaseOf(task: _task(title: 'Book the vet')),
        OnboardingTaskGuidePhase.created,
      );
      expect(
        await phaseOf(
          task: _task(title: 'Book the vet'),
          linked: [testAudioEntry],
        ),
        OnboardingTaskGuidePhase.created,
      );
    });
  });

  group('onboardingTaskHasTitleProvider', () {
    Future<bool> hasTitle(JournalEntity? task) async {
      final container = ProviderContainer(
        overrides: [
          if (task == null)
            entryControllerProvider(_taskId).overrideWith(
              _UnloadedEntryController.new,
            )
          else
            entryControllerProvider(_taskId).overrideWith(
              () => FakeEntryController(task),
            ),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        onboardingTaskHasTitleProvider(_taskId),
        (_, _) {},
      );
      addTearDown(subscription.close);
      await container.read(entryControllerProvider(_taskId).future);
      return subscription.read();
    }

    test('a titled task has one', () async {
      expect(await hasTitle(_task(title: 'Call the vet')), isTrue);
    });

    test('a blank or whitespace title is none', () async {
      expect(await hasTitle(_task()), isFalse);
      expect(await hasTitle(_task(title: '  ')), isFalse);
    });

    test('a task that has not loaded, or an entry that is no task, has '
        'none', () async {
      expect(await hasTitle(null), isFalse);
      expect(await hasTitle(testTextEntry), isFalse);
    });
  });

  group('onboardingTaskHasRecordingProvider', () {
    /// The provider's answer once [linked] has loaded — or straight away,
    /// with [settle] off.
    Future<bool?> hasRecording(
      List<JournalEntity> linked, {
      List<String> pendingIds = const [],
      bool settle = true,
    }) async {
      final container = ProviderContainer(
        overrides: [
          for (final entity in linked) createEntryControllerOverride(entity),
          for (final id in pendingIds)
            entryControllerProvider(id).overrideWith(
              _PendingEntryController.new,
            ),
          linkedEntriesControllerProvider(_taskId).overrideWith(
            () => FakeLinkedEntriesController(
              links: [
                for (final entity in linked) _link(entity.meta.id),
                for (final id in pendingIds) _link(id),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        onboardingTaskHasRecordingProvider(_taskId),
        (_, _) {},
      );
      addTearDown(subscription.close);
      if (settle) {
        await container.read(linkedEntriesControllerProvider(_taskId).future);
        for (final entity in linked) {
          await container.read(entryControllerProvider(entity.meta.id).future);
        }
        await Future<void>.value();
      }
      return subscription.read();
    }

    test('a task with nothing linked has none', () async {
      expect(await hasRecording(const []), isFalse);
    });

    test('a linked entry that is not a recording does not count', () async {
      expect(await hasRecording([testTextEntry]), isFalse);
    });

    test('a saved recording among the linked entries counts', () async {
      expect(await hasRecording([testAudioEntry]), isTrue);
    });

    // "None" read off a list that has not loaded would be a guess.
    test('is not known while the links are still loading', () async {
      expect(await hasRecording([testAudioEntry], settle: false), isNull);
    });

    test('is not known while a linked entry is still loading, unless a '
        'recording is already there', () async {
      expect(
        await hasRecording([testTextEntry], pendingIds: ['pending']),
        isNull,
      );
      expect(
        await hasRecording([testAudioEntry], pendingIds: ['pending']),
        isTrue,
      );
    });
  });

  group('onboardingTaskGuideFunnelProvider', () {
    test('keeps one funnel per task for the session, so nothing is counted '
        'again when the page comes back', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final funnel = container.read(onboardingTaskGuideFunnelProvider('a'));
      expect(
        funnel.advance(
          OnboardingTaskGuidePhase.created,
          hasTitle: true,
          hasRecording: false,
        ),
        isNotEmpty,
      );

      // Read again with nothing listening in between: the same bookkeeping.
      final again = container.read(onboardingTaskGuideFunnelProvider('a'));
      expect(again, same(funnel));
      expect(
        again.advance(
          OnboardingTaskGuidePhase.created,
          hasTitle: true,
          hasRecording: false,
        ),
        isEmpty,
      );

      // Another task starts from nothing.
      expect(
        container
            .read(onboardingTaskGuideFunnelProvider('b'))
            .advance(
              OnboardingTaskGuidePhase.created,
              hasTitle: true,
              hasRecording: false,
            ),
        isNotEmpty,
      );
    });
  });
}
