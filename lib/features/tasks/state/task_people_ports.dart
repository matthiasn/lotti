import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:material_ui/material_ui.dart';

/// Changes who a task is with: offers the user's people, seeded with
/// [currentIds], and writes only the difference. The person link is the
/// relationships feature's, so tasks only asks for it.
typedef TaskPeopleEditor = Future<void> Function(
  BuildContext context, {
  required String taskId,
  required Set<String> currentIds,
});

/// The people a task is with — those whose timeline holds it, sorted by
/// name. Empty until the composition root wires the relationships feature,
/// and while that feature is off; tasks does not depend on it.
final FutureProviderFamily<List<RelationshipEntry>, String> taskPeopleProvider =
    FutureProvider.autoDispose.family<List<RelationshipEntry>, String>(
      (ref, taskId) async => const [],
      name: 'taskPeopleProvider',
    );

/// The editor behind the task details' People row. Null until the
/// composition root wires the relationships feature, and while that feature
/// is off — which leaves the row out.
final Provider<TaskPeopleEditor?> taskPeopleEditorProvider =
    Provider<TaskPeopleEditor?>(
      (ref) => null,
      name: 'taskPeopleEditorProvider',
    );
