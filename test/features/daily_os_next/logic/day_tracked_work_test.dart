import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_tracked_work.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';

final _day = DateTime(2026, 6, 8);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);
  final bench = RealJournalPersistence();
  setUp(bench.setUp);
  tearDown(bench.tearDown);

  Metadata meta(String id, DateTime from, {DateTime? to, String? category}) =>
      Metadata(
        id: id,
        createdAt: from,
        updatedAt: from,
        dateFrom: from,
        dateTo: to ?? from,
        categoryId: category,
      );

  Future<void> time(String id, DateTime from, DateTime to) =>
      bench.journalDb.updateJournalEntity(
        JournalEntity.journalEntry(
          meta: meta(id, from, to: to, category: 'ops'),
          entryText: const EntryText(plainText: 'x'),
        ),
      );

  Future<void> task(String id, DateTime from, {String? category}) =>
      bench.journalDb.updateJournalEntity(
        JournalEntity.task(
          meta: meta(id, from, category: category),
          data: TestTaskFactory.create(id: id, title: id).data,
        ),
      );

  Future<void> link(String from, String to) => bench.journalDb.upsertEntryLink(
    EntryLink.basic(
      id: '$from-$to',
      fromId: from,
      toId: to,
      createdAt: _day,
      updatedAt: _day,
      vectorClock: null,
    ),
  );

  test('a day without time reads nothing more', () async {
    expect(await loadDayTracked(bench.journalDb, _day), isEmpty);
  });

  test('time over midnight counts with the part on the day', () async {
    await time('night', DateTime(2026, 6, 7, 23), DateTime(2026, 6, 8, 1));
    await time('late', DateTime(2026, 6, 8, 23), DateTime(2026, 6, 9, 2));

    final entries = {
      for (final e in await loadDayTracked(bench.journalDb, _day))
        e.entryId: (e.range.start, e.range.end, e.task),
    };
    expect(entries, {
      'night': (_day, DateTime(2026, 6, 8, 1), null),
      'late': (DateTime(2026, 6, 8, 23), DateTime(2026, 6, 9), null),
    });
  });

  test('an entry on several tasks is of the newest with a category', () async {
    await time('e', DateTime(2026, 6, 8, 9), DateTime(2026, 6, 8, 10));
    await task('old', DateTime(2026, 5), category: 'ops');
    await task('new', DateTime(2026, 6), category: 'ops');
    await task('newest-without', DateTime(2026, 6, 5));
    for (final id in ['old', 'new', 'newest-without']) {
      await link(id, 'e');
    }

    final entry = (await loadDayTracked(bench.journalDb, _day)).single;
    expect(entry.task?.meta.id, 'new');
  });
}
