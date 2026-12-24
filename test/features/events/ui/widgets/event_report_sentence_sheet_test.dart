import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/events/ui/widgets/event_report_sentence_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../event_report_fixtures.dart';

void main() {
  late List<String> done;

  Future<void> pump(WidgetTester tester, DocumentPassage passage) async {
    done = [];
    final at = DateTime(2026, 3, 15, 10);
    await tester.pumpWidget(
      makeTestableWidget(
        Material(
          child: EventReportSentence(
            eventId: eventReportEventId,
            passage: passage,
            onOpenEntry: (id) => done.add('entry $id'),
            onOpenEvent: () => done.add('event'),
            onKeep: () => done.add('keep'),
            onChange: (text) => done.add('change $text'),
          ),
        ),
        overrides: eventReportOverrides(
          repository: MockTaskDocumentRepository(),
          writer: MockEventReportWriter(),
          documents: const [],
          versions: const [],
          linked: [
            eventReportMemo,
            TestImageFactory.create(id: 'photo', dateFrom: at),
            JournalEntity.journalEntry(
              meta: Metadata(
                id: 'note',
                createdAt: at,
                updatedAt: at,
                dateFrom: at,
                dateTo: at,
              ),
              entryText: const EntryText(plainText: 'Cold.'),
            ),
          ],
        ),
      ),
    );
  }

  testWidgets('names every source, opens each, and says when one is '
      'gone', (tester) async {
    await pump(
      tester,
      DocumentPassage(
        text: 'We lined up.',
        sourceIds: [
          eventReportEventId,
          eventReportMemo.meta.id,
          'photo',
          'note',
          'x',
        ],
      ),
    );
    for (final (label, opens) in [
      ('The event itself', 'event'),
      ('Voice note', 'entry ${eventReportMemo.meta.id}'),
      ('Photo', 'entry photo'),
      ('Note', 'entry note'),
    ]) {
      await tester.tap(find.text(label));
      expect(done.removeLast(), opens);
    }
    await tester.tap(find.byKey(const ValueKey('report-source-x')));
    expect(done, isEmpty);
    // It rests on something, so there is nothing to vouch for.
    expect(find.text('Keep it'), findsNothing);
  });

  testWidgets('one the user stands for says so and asks no more', (
    tester,
  ) async {
    await pump(
      tester,
      const DocumentPassage(text: 'It was cold.', confirmed: true),
    );
    expect(find.text('Keep it'), findsNothing);
    await pump(tester, const DocumentPassage(text: 'It was cold.'));
    await tester.tap(find.text('Keep it'));
    expect(done, ['keep']);
  });

  testWidgets('a change that is called off leaves the sentence as it '
      'was', (tester) async {
    await pump(tester, const DocumentPassage(text: 'It was cold.'));
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(EventReportSentence.fieldKey),
      'It was mild.',
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('It was cold.'), findsOneWidget);
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    expect(find.text('It was mild.'), findsNothing);
    await tester.enterText(
      find.byKey(EventReportSentence.fieldKey),
      'It was icy.',
    );
    await tester.tap(find.text('Save'));
    expect(done, ['change It was icy.']);
  });
}
