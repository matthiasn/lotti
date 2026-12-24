import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/project_event_lookup.dart';
import 'package:lotti/providers/service_providers.dart';

/// Reads and changes the project an event belongs to: a basic link from the
/// project to the event, the one the plus button of a project page writes
/// (ADR 0218).
class EventProjectRepository {
  new({
    required this._journalDb,
    required this._journalRepository,
    required this._persistenceLogic,
  });

  final JournalDb _journalDb;
  final JournalRepository _journalRepository;
  final PersistenceLogic _persistenceLogic;

  /// The project of [eventId], or null without one and while the user may not
  /// see it.
  Future<ProjectEntry?> getProjectOf(String eventId) async {
    final projectId = (await projectsOfEvents({
      eventId,
    }, journalDb: _journalDb))[eventId];
    if (projectId == null) return null;
    return (await _journalDb.getLiveEntitiesOfTypesByIds(
      {projectId},
      types: const {'Project'},
    )).whereType<ProjectEntry>().firstOrNull;
  }

  /// Every project an event can be put into, finished ones included: those of
  /// [categoryId] first, the newest first in both parts.
  Future<List<ProjectEntry>> getChoices(String? categoryId) async {
    final projects = await _journalDb.getVisibleProjects();
    bool isOwn(ProjectEntry project) =>
        categoryId != null && project.meta.categoryId == categoryId;
    return [
      ...projects.where(isOwn),
      ...projects.where((project) => !isOwn(project)),
    ];
  }

  /// Puts [eventId] into the project [projectId], or into none.
  ///
  /// The new link is written before the others are removed, all of them, so the
  /// event is never without a project on the way, and no project underneath
  /// takes the place of one that is left. Returns whether all of it was stored.
  Future<bool> setProjectOf(String eventId, String? projectId) async {
    final type = entryLinkTypeDbName(EntryLinkType.basic);
    final links = await _journalDb.typedLinksForTaskIds(
      {
        eventId,
      },
      types: {type},
    );
    final projectIds = await _journalDb.getExistingProjectIds({
      for (final link in links) ...[link.fromId, link.toId],
    });
    bool isTarget(EntryLink link) =>
        link.fromId == projectId || link.toId == projectId;
    final toProjects = [
      for (final link in links)
        if (projectIds.contains(link.fromId) || projectIds.contains(link.toId))
          link,
    ];
    if (projectId != null &&
        !toProjects.any(isTarget) &&
        !await _persistenceLogic.createLink(fromId: projectId, toId: eventId)) {
      return false;
    }
    var saved = true;
    for (final link in toProjects) {
      if (isTarget(link)) continue;
      final removed = await _journalRepository.removeTypedLink(
        fromId: link.fromId,
        toId: link.toId,
        linkType: type,
      );
      saved = removed > 0 && saved;
    }
    return saved;
  }
}

final eventProjectRepositoryProvider = Provider<EventProjectRepository>(
  (ref) => EventProjectRepository(
    journalDb: ref.read(journalDbProvider),
    journalRepository: ref.watch(journalRepositoryProvider),
    persistenceLogic: ref.read(persistenceLogicProvider),
  ),
  name: 'eventProjectRepositoryProvider',
);
