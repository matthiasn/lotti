import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/ai/helpers/generated_prompt_summary.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';

import 'package:lotti/features/daily_os_next/logic/day_agent_timeline_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/front_agent/model/front_entity_preview.dart';
import 'package:lotti/features/journal/state/linked_ai_responses_controller.dart';
import 'package:lotti/features/relationships/model/relationship_meetings.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/tasks/state/task_preview_provider.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/cache_extension.dart';

/// Which entity a preview is of: its kind and its id.
typedef FrontEntityKey = (FrontEntityKind kind, String id);

/// The live preview of an entity her chat shows a card for, or null when it
/// is gone — deleted, not of the kind named, a day with no plan left.
///
/// Each refreshes when what it reads changes. A task's comes from
/// [taskPreviewProvider], so a new report, a rename or a status change
/// shows; an event's is the event as stored now; a project's is re-read when
/// it or any of its tasks changes, since a task finishing changes its
/// counts; a person's when they or a check-in about them does; a day's is
/// its plan as the Daily OS keeps it ([currentDraftPlanProvider]).
///
/// Held for [entryCacheDuration] after each read, cards or not: a card
/// scrolled out of the chat and back meanwhile comes back drawn, not as its
/// shorter title-only placeholder for the frames a fresh read takes — which
/// made the thread jump.
final FutureProviderFamily<FrontEntityPreview?, FrontEntityKey>
frontEntityPreviewProvider = FutureProvider.autoDispose
    .family<FrontEntityPreview?, FrontEntityKey>(
      frontEntityPreview,
      name: 'frontEntityPreviewProvider',
    );

Future<FrontEntityPreview?> frontEntityPreview(
  Ref ref,
  FrontEntityKey key,
) async {
  ref.cacheFor(entryCacheDuration);
  final (kind, id) = key;
  switch (kind) {
    case FrontEntityKind.task:
      final preview = await ref.watch(taskPreviewProvider(id).future);
      return preview == null ? null : frontTaskPreviewOf(preview);
    case FrontEntityKind.event:
      ref.watch(agentUpdateStreamProvider(id));
      final event = await ref.watch(journalDbProvider).journalEntityById(id);
      if (event is! JournalEvent || event.meta.deletedAt != null) return null;
      return FrontEventPreview(event);
    case FrontEntityKind.dayPlan:
      final day = DateTime.tryParse(id);
      if (day == null) return null;
      final plan = await ref.watch(currentDraftPlanProvider(day).future);
      final blocks = [
        for (final block in plan?.blocks ?? const <TimeBlock>[])
          // What the day holds: never the gaps between, nor what was let go.
          if (block.type != TimeBlockType.buffer &&
              block.state != TimeBlockState.dropped)
            FrontPlanBlock(
              title: block.title,
              start: block.start,
              end: block.end,
              state: block.state,
              taskId: block.taskId,
            ),
      ]..sort((a, b) => a.start.compareTo(b.start));
      if (blocks.isEmpty) return null;
      return FrontDayPlanPreview(day: day, blocks: blocks);
    case FrontEntityKind.project:
      // Listening before the reads: a change that lands while they run is
      // not lost. The project's tasks join once they are known.
      final watched = <String>{id};
      final updates = ref
          .watch(updateNotificationsProvider)
          .updateStream
          .listen((ids) {
            if (ids.any(watched.contains)) ref.invalidateSelf();
          });
      ref.onDispose(updates.cancel);
      final project = await ref.watch(journalDbProvider).journalEntityById(id);
      if (project is! ProjectEntry || project.meta.deletedAt != null) {
        return null;
      }
      final tasks = await ref
          .watch(projectRepositoryProvider)
          .getTasksForProject(id);
      watched.addAll(tasks.map((task) => task.meta.id));
      return FrontProjectPreview(
        project: project,
        totalTaskCount: tasks.length,
        // Done, as the project's own page counts it.
        completedTaskCount: tasks
            .where((task) => task.data.status is TaskDone)
            .length,
      );
    case FrontEntityKind.person:
      // Listening before the reads, as for a project: a check-in about them
      // names them, a hidden private entry changes what shows, and each of
      // their events joins once known — a synced edit notifies only its id.
      final watched = <String>{id, privateToggleNotification};
      final updates = ref
          .watch(updateNotificationsProvider)
          .updateStream
          .listen((ids) {
            if (ids.any(watched.contains)) ref.invalidateSelf();
          });
      ref.onDispose(updates.cancel);
      final db = ref.watch(journalDbProvider);
      final person = await db.journalEntityById(id);
      if (person is! RelationshipEntry || person.meta.deletedAt != null) {
        return null;
      }
      final checkIns = await db.getCheckInsForRelationship(id);
      final eventIds = await personTimelineLinkTargets(db, id);
      watched.addAll(eventIds);
      final events = await db.getLiveEntitiesOfTypesByIds(
        eventIds,
        types: const {'JournalEvent'},
      );
      return FrontPersonPreview(
        person: person,
        lastCheckIn: checkIns.firstOrNull,
        lastMeeting: relationshipLastMeeting(events, clock.now()),
      );
  }
}

/// What her chat shows of the coding prompt written for a task, before the
/// task is opened: the prompt's own summary, or null when the task has none.
///
/// The newest of the task's documents a Coding Prompt skill wrote, read
/// through its current version's one-liner, else its summary, else — for a
/// version the user edited — its text's summary or first line (ADR 0190):
/// it appears as the version lands. A task with none falls back to the
/// newest coding prompt an older build wrote as a linked AI response, read
/// as the task page's own prompt card reads it: its `## Summary` section,
/// else its first line. A design or research prompt is another skill's and
/// is not shown here.
final FutureProviderFamily<String?, String> frontTaskCodingPromptProvider =
    FutureProvider.autoDispose.family<String?, String>(
      (ref, taskId) async {
        final documents = ref.watch(taskDocumentsProvider(taskId));
        for (final document in documents.reversed) {
          final version = await ref.watch(
            taskDocumentCurrentVersionProvider((
              taskId: taskId,
              documentId: document.id,
            )).future,
          );
          if (version?.data.skillId != skillPromptGenId) continue;
          // A version the user edited has neither: its own text stands in.
          final line =
              (version!.data.oneLiner ??
                      version.data.summary ??
                      generatedPromptSummary(version.data.markdown.trim()))
                  .trim();
          if (line.isNotEmpty) return line;
        }
        final responses = await ref.watch(
          linkedAiResponsesControllerProvider(taskId).future,
        );
        // Newest first, as the controller sorts them.
        final prompt = responses
            .where(
              (response) =>
                  response.data.type == AiResponseType.promptGeneration &&
                  (response.data.skillId ?? skillPromptGenId) ==
                      skillPromptGenId,
            )
            .firstOrNull;
        if (prompt == null) return null;
        final summary = generatedPromptSummary(prompt.data.response);
        return summary.isEmpty ? null : summary;
      },
      name: 'frontTaskCodingPromptProvider',
    );

/// Whether a Coding Prompt proposal waits on the task's card for the user
/// to review and generate (ADR 0190).
final FutureProviderFamily<bool, String> frontTaskCodingPromptProposedProvider =
    FutureProvider.autoDispose.family<bool, String>(
      (ref, taskId) async =>
          (await ref.watch(
            unifiedSuggestionListProvider(taskId).future,
          )).open.any(
            (suggestion) =>
                suggestion.item.toolName ==
                    TaskAgentToolNames.proposeDocument &&
                suggestion.item.args['skillId'] == skillPromptGenId,
          ),
      name: 'frontTaskCodingPromptProposedProvider',
    );

/// The glance-level fields of [preview], as a task's card draws them.
FrontTaskPreview frontTaskPreviewOf(TaskPreview preview) {
  final task = preview.task;
  return FrontTaskPreview(
    entityId: task.meta.id,
    title: task.data.title,
    status: task.data.status,
    oneLiner: preview.oneLiner,
    due: task.data.due,
    estimate: task.data.estimate,
    categoryId: task.meta.categoryId,
    coverArtId: task.data.coverArtId,
    coverArtCropX: task.data.coverArtCropX,
    priority: task.data.priority,
  );
}
