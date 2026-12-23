import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_task_notes_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_task_notes_writer.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';

final Provider<DayTaskNotesService> dayTaskNotesServiceProvider =
    Provider<DayTaskNotesService>(
      (ref) => DayTaskNotesService(
        db: ref.watch(journalDbProvider),
        agents: ref.watch(agentRepositoryProvider),
        sync: ref.watch(agentSyncServiceProvider),
        checklists: ref.watch(checklistRepositoryProvider),
        allowsAutomaticInference: (taskId) =>
            ref.read(categoryAutomationLookupProvider)(taskId),
        writer: () async {
          final profile = await _plannerProfile(ref);
          if (profile == null) return null;
          return (List<DayTaskFacts> tasks) => writeDayTaskNotes(
            repository: ref.read(cloudInferenceRepositoryProvider),
            profile: profile,
            tasks: tasks,
          );
        },
        logger: ref.watch(domainLoggerProvider),
      ),
      name: 'dayTaskNotesServiceProvider',
    );

/// The models the planner works with. Listened to, not read: unwatched, the
/// setup would be disposed of while it is still being looked up.
Future<ResolvedProfile?> _plannerProfile(Ref ref) async {
  final setup = ref.container.listen(
    agentResolvedSetupProvider(dailyOsPlannerAgentId).future,
    (_, _) {},
  );
  try {
    return (await setup.read())?.profile;
  } finally {
    setup.close();
  }
}

/// What was done on each task on a day, by task id: what is stored at once,
/// then with the missing lines, which are written for a day someone stays on.
/// Lines another device wrote show when they arrive.
final FutureProviderFamily<Map<String, String>, DateTime> dayTaskNotesProvider =
    FutureProvider.autoDispose.family<Map<String, String>, DateTime>((
      ref,
      day,
    ) {
      ref
        ..watch(agentUpdateStreamProvider(dailyOsPlannerAgentId))
        ..watch(_missingLinesProvider(day));
      return ref.watch(dayTaskNotesServiceProvider).stored(day);
    }, name: 'dayTaskNotesProvider');

/// Writes the missing lines of a day, once for as long as it is shown.
final FutureProviderFamily<void, DateTime> _missingLinesProvider =
    FutureProvider.autoDispose.family<void, DateTime>((ref, day) async {
      final service = ref.watch(dayTaskNotesServiceProvider);
      // Passing through a year must not write a line for each of its days.
      await Future<void>.delayed(const Duration(seconds: 1));
      if (ref.mounted) await service.ensure(day);
    }, name: 'missingDayTaskNotesProvider');
