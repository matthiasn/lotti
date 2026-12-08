import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/service/task_agent_assignment.dart';
import 'package:lotti/features/agents/service/task_agent_service.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// The task onboarding ends on, and whether its agent is on it: only then
/// can the guide promise that a recording comes back as a named task.
typedef OnboardingFirstTask = ({Task task, bool hasAgent});

/// Makes the task onboarding ends on: a blank task in one of the areas the
/// user has just chosen, exactly as the Tasks page's own create button makes
/// one — open, untitled, with the area's inference profile and its default
/// agent waiting for content, its automatic updates on so that the first
/// recording is what wakes it.
///
/// Onboarding puts nothing on it. What the user says or types on the task
/// page is what fills it, through the recorder, the transcription and the
/// task agent every other task uses.
class OnboardingFirstTaskService {
  new({
    required this._categoryRepository,
    required this._taskAgentService,
    required this._persistenceLogic,
    required this._domainLogger,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final CategoryRepository _categoryRepository;
  final TaskAgentService _taskAgentService;
  final PersistenceLogic _persistenceLogic;

  /// Receives a failed area read, task write and agent assignment.
  final DomainLogger _domainLogger;
  final DateTime Function() _clock;

  static const _subDomain = 'OnboardingFirstTaskService';

  /// Creates the blank first task in [categoryId] and gives it the area's
  /// default agent. Null when the task could not be written; a task whose
  /// area could not be read or whose agent could not be assigned is still
  /// returned, as a plain task with `hasAgent` false.
  Future<OnboardingFirstTask?> createFirstTask({
    required String categoryId,
  }) async {
    // Read from the repository, not the entities cache the create button
    // uses: the area was written a moment ago in this same flow, and the
    // cache catches up off the notification stream — too late for a task
    // made straight after it, which would land with neither profile nor
    // agent. Best effort: the task is made either way, as a plain one.
    CategoryDefinition? category;
    try {
      category = await _categoryRepository.getCategoryById(categoryId);
    } catch (error, stackTrace) {
      _domainLogger.error(
        LogDomain.onboarding,
        error,
        stackTrace: stackTrace,
        subDomain: _subDomain,
        message: 'Failed to read area $categoryId for the first task',
      );
    }

    final now = _clock();
    final Task? task;
    try {
      task = await _persistenceLogic.createTaskEntry(
        data: TaskData(
          status: taskStatusFromString(''),
          title: '',
          statusHistory: const [],
          dateFrom: now,
          dateTo: now,
          estimate: Duration.zero,
          profileId: category?.defaultProfileId,
        ),
        entryText: const EntryText(plainText: ''),
        categoryId: categoryId,
      );
    } catch (error, stackTrace) {
      _domainLogger.error(
        LogDomain.onboarding,
        error,
        stackTrace: stackTrace,
        subDomain: _subDomain,
        message: 'Failed to create the first task in $categoryId',
      );
      return null;
    }
    if (task == null) return null;

    final assignment = await assignCategoryDefaultTaskAgent(
      service: _taskAgentService,
      task: task,
      category: category,
      // The user is about to speak into this task and has been told it will
      // come back named. An agent with automatic updates off is only marked
      // stale by the transcript, and its creation wake is dropped while the
      // task is blank — so this one starts with them on, whatever the
      // area's default for later tasks. Its switch on the AI card is the
      // user's from then on.
      automaticUpdatesEnabled: true,
    );
    if (assignment.status == TaskAgentAssignmentStatus.failed) {
      _domainLogger.error(
        LogDomain.onboarding,
        assignment.error ?? 'task agent assignment failed',
        stackTrace: assignment.stackTrace,
        subDomain: _subDomain,
        message: 'Failed to assign an agent to first task ${task.meta.id}',
      );
    }
    return (
      task: task,
      hasAgent: assignment.status == TaskAgentAssignmentStatus.assigned,
    );
  }
}

/// Riverpod handle for [OnboardingFirstTaskService].
final onboardingFirstTaskServiceProvider = Provider<OnboardingFirstTaskService>(
  (ref) => OnboardingFirstTaskService(
    categoryRepository: ref.watch(categoryRepositoryProvider),
    taskAgentService: ref.watch(taskAgentServiceProvider),
    persistenceLogic: ref.watch(persistenceLogicProvider),
    domainLogger: ref.watch(domainLoggerProvider),
  ),
);
