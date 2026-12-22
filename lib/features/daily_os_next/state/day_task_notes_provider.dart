import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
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
          final setup = await ref.read(
            agentResolvedSetupProvider(dailyOsPlannerAgentId).future,
          );
          final profile = setup?.profile;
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

/// What was done on each task on a day, by task id: what is stored at once,
/// then with the missing lines, which are written for a day someone stays on.
final StreamProviderFamily<Map<String, String>, DateTime> dayTaskNotesProvider =
    StreamProvider.autoDispose.family<Map<String, String>, DateTime>((
      ref,
      day,
    ) async* {
      final service = ref.watch(dayTaskNotesServiceProvider);
      yield await service.stored(day);
      // Passing through a year must not write a line for each of its days.
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!ref.mounted) return;
      yield await service.ensure(day);
    }, name: 'dayTaskNotesProvider');
