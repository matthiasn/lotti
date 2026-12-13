import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/state/entry_people_providers.dart';
import 'package:lotti/features/relationships/ui/widgets/person_picker_sheet.dart';
import 'package:lotti/features/tasks/state/task_people_ports.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';

/// The relationships feature's people-on-an-entry read behind
/// `taskPeopleProvider`, empty while People is off.
Future<List<RelationshipEntry>> taskPeopleFromRelationships(
  Ref ref,
  String taskId,
) async {
  final enabled = ref.watch(
    configFlagProvider(enableRelationshipsFlag).future,
  );
  final people = ref.watch(peopleOnEntryProvider(taskId).future);
  return await enabled ? people : const [];
}

/// The relationships feature's person picker behind
/// `taskPeopleEditorProvider`, null while People is off.
TaskPeopleEditor? taskPeopleEditorFromRelationships(Ref ref) {
  final enabled =
      ref.watch(configFlagProvider(enableRelationshipsFlag)).value ?? false;
  if (!enabled) return null;
  final timeline = ref.watch(personTimelineRepositoryProvider);
  return (context, {required taskId, required currentIds}) => editPeopleOnEntry(
    context: context,
    timeline: timeline,
    entryId: taskId,
    currentIds: currentIds,
    title: context.messages.taskPeoplePickerTitle,
    saveFailedMessage: context.messages.taskPeopleSaveFailed,
  );
}
