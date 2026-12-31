import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../mocks/mocks.dart';

void main() {
  final messages = AppLocalizationsEn();

  test('a version says who wrote it: the user, a model, or a restore by '
      'the user', () {
    expect(
      taskDocumentAuthorship(messages, taskDocumentVersionEntry()),
      'Written by you',
    );
    expect(
      taskDocumentAuthorship(
        messages,
        taskDocumentVersionEntry(author: TaskDocumentAuthor.agent),
      ),
      'Written by a model that was not recorded',
    );
    final restored = taskDocumentVersionEntry(number: 3);
    expect(
      taskDocumentAuthorship(
        messages,
        restored.copyWith(
          data: restored.data.copyWith(restoredFromVersionId: 'version-1'),
        ),
      ),
      'Restored by you',
    );
  });

  test(
    "an agent's document names the skill that wrote it; a hand edit of it is "
    "still the user's",
    () {
      final prompt = taskDocumentVersionEntry(author: TaskDocumentAuthor.agent);
      expect(
        taskDocumentAuthorship(
          messages,
          prompt.copyWith(
            data: prompt.data.copyWith(skillId: 'skill-prompt-gen-001'),
          ),
        ),
        'Spec · Written by a model that was not recorded',
      );
      // Every default skill is named; a skill of the user's own is not
      // looked up here, and is left out.
      for (final (skillId, expected) in [
        (
          'skill-doc-meeting-summary-001',
          'Meeting summary · Written by a model that was not recorded',
        ),
        // Retired skills keep their names on the documents they wrote.
        (
          'skill-design-prompt-001',
          'Design prompt · Written by a model that was not recorded',
        ),
        (
          'skill-research-prompt-001',
          'Research prompt · Written by a model that was not recorded',
        ),
        ('document-skill-own', 'Written by a model that was not recorded'),
      ]) {
        expect(
          taskDocumentAuthorship(
            messages,
            prompt.copyWith(data: prompt.data.copyWith(skillId: skillId)),
          ),
          expected,
        );
      }
      final edited = taskDocumentVersionEntry(number: 2);
      expect(
        taskDocumentAuthorship(
          messages,
          edited.copyWith(
            data: edited.data.copyWith(skillId: 'skill-prompt-gen-001'),
          ),
        ),
        'Written by you',
      );
    },
  );

  test('a version names the model that wrote it, never on what the user '
      'wrote', () {
    final byAgent = taskDocumentVersionEntry(author: TaskDocumentAuthor.agent);
    const model = 'Mistral Large 4';
    expect(
      taskDocumentAuthorship(messages, byAgent, model: model),
      'Written by Mistral Large 4',
    );
    expect(
      taskDocumentAuthorship(
        messages,
        byAgent.copyWith(
          data: byAgent.data.copyWith(skillId: 'skill-prompt-gen-001'),
        ),
        model: model,
      ),
      'Spec · Written by Mistral Large 4',
    );
    expect(
      taskDocumentAuthorship(
        messages,
        taskDocumentVersionEntry(),
        model: model,
      ),
      'Written by you',
    );
  });

  test('the authors are named in the order they wrote: whoever began it, the '
      'last model to change it, and the user', () {
    const large = (name: 'Mistral Large 4', runsOnThisDevice: false);
    const qwen = (name: 'Qwen 4 12B', runsOnThisDevice: true);
    String label({
      TaskDocumentModel? writer,
      TaskDocumentModel? changer,
      bool isWrittenByUser = false,
      bool isChangedByModel = false,
      bool isEditedByUser = false,
    }) => taskDocumentAuthorsLabel(messages, (
      isWrittenByUser: isWrittenByUser,
      writer: writer,
      isChangedByModel: isChangedByModel,
      changer: changer,
      isEditedByUser: isEditedByUser,
      stayedOnThisDevice: null,
    ));

    expect(label(isWrittenByUser: true), 'Written by you');
    expect(label(writer: large), 'Written by Mistral Large 4');
    expect(label(), 'Written by a model that was not recorded');
    expect(
      label(writer: large, isChangedByModel: true, changer: qwen),
      'Written by Mistral Large 4, changed by Qwen 4 12B',
    );
    expect(
      label(writer: large, isEditedByUser: true),
      'Written by Mistral Large 4, edited by you',
    );
    expect(
      label(isWrittenByUser: true, isChangedByModel: true, changer: large),
      'Written by you, changed by Mistral Large 4',
    );
    expect(
      label(
        writer: large,
        isChangedByModel: true,
        changer: qwen,
        isEditedByUser: true,
      ),
      'Written by Mistral Large 4, changed by Qwen 4 12B and you',
    );
  });

  test('the author line is who wrote it and its age, without its number', () {
    expect(
      taskDocumentAuthorLine(
        messages,
        taskDocumentVersionEntry(
          number: 4,
          author: TaskDocumentAuthor.agent,
        ),
        now: taskDocFixtureEpoch.add(const Duration(hours: 3)),
      ),
      'Written by a model that was not recorded · 3 h ago',
    );
  });

  test('the author line of a restore says the user restored it', () {
    final restored = taskDocumentVersionEntry(number: 3);
    expect(
      taskDocumentAuthorLine(
        messages,
        restored.copyWith(
          data: restored.data.copyWith(restoredFromVersionId: 'version-1'),
        ),
        now: taskDocFixtureEpoch.add(const Duration(minutes: 5)),
      ),
      'Restored by you · 5 min ago',
    );
  });

  test("the written summary is the version's own, else what was said of that "
      'very version, and never a blank', () {
    final version = taskDocumentVersionEntry();
    final document = taskDocumentEntry(clock: {'a': 1});
    TaskDocumentVersionEntry own(String summary) =>
        version.copyWith(data: version.data.copyWith(summary: summary));
    TaskDocumentEntry said(String versionId) => document.copyWith(
      data: document.data.copyWith(
        description: TaskDocumentDescription(
          versionId: versionId,
          summary: 'Said afterwards.',
        ),
      ),
    );

    expect(
      taskDocumentWrittenSummary(said(version.id), own(' By the skill. ')),
      'By the skill.',
    );
    expect(
      taskDocumentWrittenSummary(said(version.id), version),
      'Said afterwards.',
    );
    expect(taskDocumentWrittenSummary(said('version-0'), version), isNull);
    expect(taskDocumentWrittenSummary(said(version.id), null), isNull);
    expect(taskDocumentWrittenSummary(document, own('  ')), isNull);
  });

  group('taskDocumentOneLiner', () {
    final document = taskDocumentEntry(clock: {'a': 1}, title: 'Launch brief');
    TaskDocumentVersionEntry withOneLiner(String? oneLiner) {
      final version = taskDocumentVersionEntry();
      return version.copyWith(data: version.data.copyWith(oneLiner: oneLiner));
    }

    test('is what the skill said the text is, trimmed', () {
      expect(
        taskDocumentOneLiner(document, withOneLiner('  Who goes first.  ')),
        'Who goes first.',
      );
    });

    test('is null without a version, a one-liner or any words in it', () {
      expect(taskDocumentOneLiner(document, null), isNull);
      expect(taskDocumentOneLiner(document, withOneLiner(null)), isNull);
      expect(taskDocumentOneLiner(document, withOneLiner('  ')), isNull);
    });

    group('for a version written by hand, described afterwards', () {
      TaskDocumentEntry described(String versionId, String? oneLiner) =>
          document.copyWith(
            data: document.data.copyWith(
              description: TaskDocumentDescription(
                versionId: versionId,
                oneLiner: oneLiner,
              ),
            ),
          );

      test('is what was said of that version', () {
        expect(
          taskDocumentOneLiner(
            described('version-1', ' Who goes first. '),
            withOneLiner(null),
          ),
          'Who goes first.',
        );
      });

      test('is null for another version: what was said of the text before '
          'the edit says nothing of the text now', () {
        expect(
          taskDocumentOneLiner(
            described('version-0', 'Who went first.'),
            withOneLiner(null),
          ),
          isNull,
        );
      });

      test("is the version's own where a skill gave one", () {
        expect(
          taskDocumentOneLiner(
            described('version-1', 'Said afterwards.'),
            withOneLiner('Said by the skill.'),
          ),
          'Said by the skill.',
        );
      });

      test('is null without a version, a one-liner, or when it only gives '
          'the title back', () {
        expect(
          taskDocumentOneLiner(described('version-1', 'Who goes first.'), null),
          isNull,
        );
        expect(
          taskDocumentOneLiner(
            described('version-1', null),
            withOneLiner(null),
          ),
          isNull,
        );
        expect(
          taskDocumentOneLiner(
            described('version-1', 'Launch brief.'),
            withOneLiner(null),
          ),
          isNull,
        );
      });
    });

    test('is null when it only gives the title back, whatever its case and '
        'punctuation', () {
      for (final repeat in [
        'Launch brief',
        'launch brief.',
        '"Launch-Brief"',
      ]) {
        expect(
          taskDocumentOneLiner(document, withOneLiner(repeat)),
          isNull,
          reason: repeat,
        );
      }
      expect(
        taskDocumentOneLiner(
          document,
          withOneLiner('Launch brief for the colony.'),
        ),
        'Launch brief for the colony.',
      );
    });
  });

  group('the line a document shows, read with its version -', () {
    const key = (taskId: 'task-1', documentId: 'doc-1');
    late MockTaskDocumentRepository repository;
    late ProviderContainer container;

    final v1 = taskDocumentVersionEntry(id: 'v1', documentId: 'doc-1');
    final v2 = taskDocumentVersionEntry(
      number: 2,
      id: 'v2',
      documentId: 'doc-1',
    );
    TaskDocumentEntry showing(
      TaskDocumentVersionEntry version,
      String oneLiner, {
      String title = 'Feeding plan',
    }) {
      final document = taskDocumentEntry(
        clock: {'a': version.data.number},
        id: 'doc-1',
        title: title,
        current: version.ref,
      );
      return document.copyWith(
        data: document.data.copyWith(
          description: TaskDocumentDescription(
            versionId: version.id,
            oneLiner: oneLiner,
          ),
        ),
      );
    }

    final atV1 = showing(v1, 'When the colony is fed.');
    final atV2 = showing(v2, 'When and what the colony is fed.');

    setUp(() {
      repository = MockTaskDocumentRepository();
      when(() => repository.currentVersion(atV1)).thenAnswer((_) async => v1);
      container = ProviderContainer(
        overrides: [
          taskDocumentRepositoryProvider.overrideWithValue(repository),
          taskDocumentsProvider(
            'task-1',
          ).overrideWith((ref) => ref.watch(_documentsProvider)),
        ],
      );
      addTearDown(container.dispose);
      container.read(_documentsProvider.notifier).state = [atV1];
    });

    AsyncValue<String?> shown() =>
        container.read(taskDocumentShownOneLinerProvider(key));

    test('a description that arrives before its version is read leaves the '
        'line of the version still shown, and replaces it when the next '
        'version is there', () async {
      container.listen(taskDocumentShownOneLinerProvider(key), (_, _) {});
      await container.read(taskDocumentShownOneLinerProvider(key).future);
      expect(shown().value, 'When the colony is fed.');

      final next = Completer<TaskDocumentVersionEntry?>();
      when(
        () => repository.currentVersion(atV2),
      ).thenAnswer((_) => next.future);
      container.read(_documentsProvider.notifier).state = [atV2];
      await pumpEventQueue();

      // Read beside the version still held, the line would be gone: the
      // description names the next version already.
      expect(taskDocumentOneLiner(atV2, v1), isNull);
      expect(shown().isLoading, isTrue);
      expect(shown().value, 'When the colony is fed.');

      next.complete(v2);
      await pumpEventQueue();

      expect(shown().isLoading, isFalse);
      expect(shown().value, 'When and what the colony is fed.');
    });

    test('follows the document where the version stays: a line that only '
        'repeats the new title is dropped', () async {
      container.listen(taskDocumentShownOneLinerProvider(key), (_, _) {});
      await container.read(taskDocumentShownOneLinerProvider(key).future);

      final renamed = showing(
        v1,
        'When the colony is fed.',
        title: 'When the colony is fed',
      );
      container.read(_documentsProvider.notifier).state = [renamed];
      await pumpEventQueue();

      expect(shown().hasValue, isTrue);
      expect(shown().value, isNull);
    });

    test('is null for a document that is gone', () async {
      container.read(_documentsProvider.notifier).state = const [];

      expect(
        await container.read(taskDocumentShownOneLinerProvider(key).future),
        isNull,
      );
    });

    testWidgets('a first build shows the line with the version it was '
        'handed, before the provider has read anything', (tester) async {
      final never = Completer<TaskDocumentVersionEntry?>();
      when(
        () => repository.currentVersion(atV1),
      ).thenAnswer((_) => never.future);
      String? line;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) {
              line = watchTaskDocumentOneLiner(
                ref,
                key: key,
                document: atV1,
                version: v1,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(shown().hasValue, isFalse);
      expect(line, 'When the colony is fed.');

      never.complete(v1);
      await tester.pump();

      expect(shown().hasValue, isTrue);
      expect(line, 'When the colony is fed.');
    });
  });
}

final _documentsProvider =
    NotifierProvider<_Documents, List<TaskDocumentEntry>>(_Documents.new);

class _Documents extends Notifier<List<TaskDocumentEntry>> {
  @override
  List<TaskDocumentEntry> build() => const [];
}
