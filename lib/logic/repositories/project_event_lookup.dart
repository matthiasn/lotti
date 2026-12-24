import 'package:collection/collection.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/database/database.dart';

final Set<String> _basic = {entryLinkTypeDbName(EntryLinkType.basic)};

/// The project each of [eventIds] is linked with directly, from either side.
///
/// An event has one project. Of several live links the one with the latest
/// `updatedAt` counts, then the greatest id, so every device finds the same one,
/// as for tasks (ADR 0106, ADR 0218). It can be one the user may not see right
/// now: whoever names it checks that.
Future<Map<String, String>> projectsOfEvents(
  Set<String> eventIds, {
  required JournalDb journalDb,
}) async {
  final links = [
    for (final chunk in eventIds.slices(500))
      ...await journalDb.typedLinksForTaskIds(chunk.toSet(), types: _basic),
  ];
  final projectIds = await journalDb.getExistingProjectIds({
    for (final link in links) ...[link.fromId, link.toId],
  });
  final byEvent = <String, ({EntryLink link, String projectId})>{};
  for (final link in links) {
    for (final (eventId, projectId) in [
      (link.toId, link.fromId),
      (link.fromId, link.toId),
    ]) {
      if (!eventIds.contains(eventId) || !projectIds.contains(projectId)) {
        continue;
      }
      final current = byEvent[eventId]?.link;
      if (current == null || _counts(link, over: current)) {
        byEvent[eventId] = (link: link, projectId: projectId);
      }
    }
  }
  return byEvent.map((id, it) => MapEntry(id, it.projectId));
}

bool _counts(EntryLink link, {required EntryLink over}) {
  final byTime = link.updatedAt.compareTo(over.updatedAt);
  return byTime != 0 ? byTime > 0 : link.id.compareTo(over.id) > 0;
}

/// The finished projects that are linked with an event among [ids], or have a
/// task that is, from either side.
Future<Set<String>> finishedProjectsWithEvent(
  Set<String> ids, {
  required JournalDb journalDb,
  required Future<ProjectEntry?> Function(String id) getProjectById,
}) async {
  final links = await journalDb.typedLinksForTaskIds(
    await journalDb.getEventIdsAmong(ids),
    types: _basic,
  );
  final linked = {
    for (final link in links) ...[link.fromId, link.toId],
  };
  final (direct, throughTasks) = await (
    journalDb.getExistingProjectIds(linked),
    journalDb.getProjectIdsForTaskIds(linked),
  ).wait;
  return {
    for (final id in {...direct, ...throughTasks})
      if ((await getProjectById(id))?.data.end != null) id,
  };
}
