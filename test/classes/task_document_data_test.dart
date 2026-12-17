import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task_document_data.dart';

import 'task_document_fixtures.dart';

void main() {
  Map<String, dynamic> roundTrip(Object value) =>
      jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

  group('TaskDocumentData -', () {
    test(
      'survives a sync round trip with its current version, and without one '
      'before the first version is written',
      () {
        final withVersion = TaskDocumentData(
          title: 'Client one-pager',
          current: taskDocumentRef(3, second: 7),
        );
        const empty = TaskDocumentData(title: 'Meeting summary');

        expect(
          TaskDocumentData.fromJson(roundTrip(withVersion)),
          withVersion,
        );
        expect(TaskDocumentData.fromJson(roundTrip(empty)), empty);
        expect(TaskDocumentData.fromJson(roundTrip(empty)).current, isNull);
      },
    );

    test('survives a sync round trip with what was said of a hand-written '
        'version, and reads a row stored before there was any', () {
      final described = TaskDocumentData(
        title: 'Client one-pager',
        current: taskDocumentRef(3),
        description: const TaskDocumentDescription(
          versionId: 'version-3',
          oneLiner: 'When the colony is fed.',
          summary: 'The colony is fed at noon.',
        ),
      );
      const bare = TaskDocumentDescription(versionId: 'version-3');

      expect(TaskDocumentData.fromJson(roundTrip(described)), described);
      expect(TaskDocumentDescription.fromJson(roundTrip(bare)), bare);
      expect(
        TaskDocumentData.fromJson(const {'title': 'Older row'}).description,
        isNull,
      );
    });
  });

  group('TaskDocumentVersionData -', () {
    test('survives a sync round trip with its provenance', () {
      const version = TaskDocumentVersionData(
        documentId: 'task-document',
        number: 4,
        markdown: '# Next steps\n\n- Share the rollout plan',
        author: TaskDocumentAuthor.agent,
        baseVersionId: 'version-3',
        changeSummary: 'Adds dated next steps.',
        changeEffectKey: 'change-set-1:0',
      );

      expect(TaskDocumentVersionData.fromJson(roundTrip(version)), version);
    });

    test(
      "a skill's version keeps its one-liner, revision and sources through "
      'a round trip, and a version written before they existed reads '
      'without them',
      () {
        const version = TaskDocumentVersionData(
          documentId: 'task-document',
          number: 1,
          markdown: 'Every penguin answered.',
          author: TaskDocumentAuthor.agent,
          summary: 'Who answered.',
          skillId: 'skill-doc-meeting-summary-001',
          oneLiner: 'Notes from the roll-call.',
          skillRevision: 'a1b2c3d4e5f6',
          sources: ['linkedTasks', 'categoryKnowledge'],
        );
        expect(TaskDocumentVersionData.fromJson(roundTrip(version)), version);

        final older = roundTrip(version)
          ..remove('oneLiner')
          ..remove('skillRevision')
          ..remove('sources');
        final read = TaskDocumentVersionData.fromJson(older);
        expect(read.oneLiner, isNull);
        expect(read.skillRevision, isNull);
        expect(read.sources, isNull);
        expect(read.summary, 'Who answered.');
      },
    );

    test(
      'an author a newer build added reads as the user, so an older device '
      'still shows the version instead of failing to decode it',
      () {
        final json = roundTrip(
          const TaskDocumentVersionData(
            documentId: 'task-document',
            number: 1,
            markdown: 'Text',
            author: TaskDocumentAuthor.agent,
          ),
        )..['author'] = 'someFutureAuthor';

        expect(
          TaskDocumentVersionData.fromJson(json).author,
          TaskDocumentAuthor.user,
        );
      },
    );
  });
}
