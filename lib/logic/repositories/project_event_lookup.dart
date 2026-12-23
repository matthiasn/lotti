import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/database/database.dart';

/// The finished projects with a task that is linked with an event among
/// [ids], from either side.
Future<Set<String>> finishedProjectsWithEvent(
  Set<String> ids, {
  required JournalDb journalDb,
  required Future<ProjectEntry?> Function(String id) getProjectById,
}) async {
  final links = await journalDb.typedLinksForTaskIds(
    await journalDb.getEventIdsAmong(ids),
    types: {entryLinkTypeDbName(EntryLinkType.basic)},
  );
  final projectIds = await journalDb.getProjectIdsForTaskIds({
    for (final link in links) ...[link.fromId, link.toId],
  });
  return {
    for (final id in projectIds)
      if ((await getProjectById(id))?.data.end != null) id,
  };
}
