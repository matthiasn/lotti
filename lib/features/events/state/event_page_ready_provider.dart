import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_card_ready_provider.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/events/state/event_inference_setting.dart';
import 'package:lotti/features/events/state/event_project_providers.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/relationships/state/entry_people_providers.dart';
import 'package:lotti/utils/async_value_settled.dart';
import 'package:lotti/utils/consts.dart';

/// Whether an event's page can be laid out once and for all: until then "not
/// read yet" and "has none" look alike, and the page would invite the user to
/// add people, a project or a cover the event already has.
final ProviderFamily<bool, String> eventPageReadyProvider = Provider.autoDispose
    .family<bool, String>((ref, eventId) {
      final event = ref.watch(entryControllerProvider(eventId));
      final categoryId = event.value?.entry?.meta.categoryId;
      final agent = ref.watch(eventAgentProvider(eventId));
      final agentId = agent.value?.agentId;
      final report = ref.watch(eventReportProvider(eventId));
      return [
        event.isSettled,
        agent.isSettled,
        ref.watch(linkedEntriesReadyProvider(eventId)),
        ref.watch(peopleOnEntryProvider(eventId)).isSettled,
        ref.watch(projectOfEventProvider(eventId)).isSettled,
        ref.watch(configFlagProvider(enableProjectsFlag)).isSettled,
        ref.watch(eventMaterialProvider(eventId)).isSettled,
        if (agentId != null) ...[
          ref.watch(agentCardReadyProvider(agentId)),
          ref.watch(eventSuggestionListProvider(eventId)).isSettled,
        ],
        if (event.value?.entry is JournalEvent && categoryId != null)
          ref
              .watch(
                eventInferenceWithheldProvider((
                  eventId: eventId,
                  categoryId: categoryId,
                )),
              )
              .isSettled,
        if (report != null)
          ref
              .watch(
                taskDocumentCurrentVersionProvider((
                  taskId: eventId,
                  documentId: report.id,
                )),
              )
              .isSettled,
      ].every((isSettled) => isSettled);
    }, name: 'eventPageReadyProvider');
