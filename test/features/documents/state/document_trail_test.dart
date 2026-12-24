import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/documents/state/document_trail.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/l10n/app_localizations_en.dart';

import '../../../classes/task_document_fixtures.dart';

void main() {
  final messages = AppLocalizationsEn();

  TaskDocumentVersionEntry version(
    int number,
    String markdown, {
    TaskDocumentVersionData Function(TaskDocumentVersionData data)? but,
  }) {
    final entry = taskDocumentVersionEntry(
      number: number,
      markdown: markdown,
      baseVersionId: number == 1 ? null : 'version-${number - 1}',
    );
    return entry.copyWith(data: but?.call(entry.data) ?? entry.data);
  }

  List<String> labels(List<TaskDocumentVersionEntry> versions) => [
    for (final step in documentTrail(versions))
      documentTrailLabel(messages, step),
  ];

  const rain = DocumentPassage(text: 'It rained.');

  test('each version says what it did to the one before it', () {
    final first = version(
      1,
      'We rowed.\n\nIt rained.',
      but: (data) => data.copyWith(
        passages: [rain],
        sourceIds: ['memo'],
      ),
    );
    expect(
      labels([
        first,
        // A sentence confirmed: the text is the same.
        version(
          2,
          'We rowed.\n\nIt rained.',
          but: (data) => data.copyWith(
            passages: [rain.copyWith(confirmed: true)],
            sourceIds: ['memo'],
          ),
        ),
        // Two more recordings, one paragraph for them.
        version(
          3,
          'We rowed.\n\nIt rained.\n\nWe sang.',
          but: (data) => data.copyWith(
            passages: [rain.copyWith(confirmed: true)],
            sourceIds: ['memo', 'late', 'photo'],
          ),
        ),
        version(
          4,
          'We rowed.\n\nIt rained.\n\nWe sang.',
          but: (data) => data.copyWith(title: 'On the lake'),
        ),
        version(
          5,
          'We rowed.\n\nIt rained.',
          but: (data) => data.copyWith(restoredFromVersionId: 'version-1'),
        ),
        version(
          6,
          'We rowed.',
          but: (data) => data.copyWith(changeSummary: 'Took the rain out.'),
        ),
        version(7, 'We rowed.'),
      ]),
      [
        'First version',
        '1 sentence confirmed',
        'Added from 2 entries · 1 paragraph added',
        'Renamed to “On the lake”',
        'Back to v1',
        'Took the rain out.',
        'No changes',
      ],
    );
  });

  test('a version whose base is not on this device claims nothing', () {
    final step = documentTrail([version(2, 'We rowed.')]).single;

    expect(step.stats, isNull);
    expect(step.addedSources, 0);
    expect(step.isFirst, isFalse);
  });
}
