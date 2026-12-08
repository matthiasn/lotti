import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/features/onboarding/services/onboarding_first_task_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/test_data/entity_factories.dart';
import '../../categories/test_utils.dart';

void main() {
  late MockPersistenceLogic persistence;
  late MockCategoryRepository categoryRepository;
  late MockTaskAgentService taskAgentService;
  late MockDomainLogger logger;
  late OnboardingFirstTaskService service;

  const categoryId = 'cat-1';
  final fixedNow = DateTime(2026, 12, 7, 9);

  setUpAll(registerAllFallbackValues);

  void stubCategory(CategoryDefinition? category) {
    when(
      () => categoryRepository.getCategoryById(any()),
    ).thenAnswer((_) async => category);
  }

  void stubCreateTask(Task? task) {
    when(
      () => persistence.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => task);
  }

  void stubCreateTaskAgent() {
    when(
      () => taskAgentService.createTaskAgent(
        taskId: any(named: 'taskId'),
        templateId: any(named: 'templateId'),
        profileId: any(named: 'profileId'),
        setupOrigin: any(named: 'setupOrigin'),
        setupOriginEntityId: any(named: 'setupOriginEntityId'),
        allowedCategoryIds: any(named: 'allowedCategoryIds'),
        awaitContent: any(named: 'awaitContent'),
        automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
      ),
    ).thenAnswer((_) async => makeTestIdentity(agentId: 'agent-1'));
  }

  /// The task persistence hands back: in the area, as it was asked to be.
  Task firstTask() => testTask.copyWith(
    meta: testTask.meta.copyWith(id: 'task-1', categoryId: categoryId),
  );

  /// The category onboarding's area step writes: a profile, Laura as the
  /// default agent, automation on.
  CategoryDefinition area() => CategoryTestUtils.createTestCategory(
    id: categoryId,
    name: 'Work',
    defaultProfileId: 'profile-1',
    defaultTemplateId: 'template-laura',
  );

  setUp(() {
    persistence = MockPersistenceLogic();
    categoryRepository = MockCategoryRepository();
    taskAgentService = MockTaskAgentService();
    logger = MockDomainLogger();
    service = OnboardingFirstTaskService(
      categoryRepository: categoryRepository,
      taskAgentService: taskAgentService,
      persistenceLogic: persistence,
      domainLogger: logger,
      clock: () => fixedNow,
    );
  });

  group('the task', () {
    test("is blank, open and in the area, carrying the area's profile — what "
        "the Tasks page's own create button makes", () async {
      stubCategory(area());
      stubCreateTask(firstTask());
      stubCreateTaskAgent();

      final first = await service.createFirstTask(categoryId: categoryId);

      expect(first?.task.meta.id, 'task-1');
      expect(first?.hasAgent, isTrue);
      final captured = verify(
        () => persistence.createTaskEntry(
          data: captureAny(named: 'data'),
          entryText: captureAny(named: 'entryText'),
          categoryId: categoryId,
        ),
      ).captured;
      final data = captured[0] as TaskData;
      expect(data.title, isEmpty);
      expect(data.status, isA<TaskOpen>());
      expect(data.statusHistory, isEmpty);
      expect(data.dateFrom, fixedNow);
      expect(data.dateTo, fixedNow);
      expect(data.estimate, Duration.zero);
      expect(data.profileId, 'profile-1');
      expect((captured[1] as EntryText).plainText, isEmpty);
    });

    test('is still made, without a profile or an agent, when the area cannot '
        'be read', () async {
      when(
        () => categoryRepository.getCategoryById(any()),
      ).thenThrow(StateError('category db down'));
      stubCreateTask(firstTask());

      final first = await service.createFirstTask(categoryId: categoryId);

      expect(first?.task.meta.id, 'task-1');
      expect(first?.hasAgent, isFalse);
      final data =
          verify(
                () => persistence.createTaskEntry(
                  data: captureAny(named: 'data'),
                  entryText: any(named: 'entryText'),
                  categoryId: categoryId,
                ),
              ).captured.single
              as TaskData;
      expect(data.profileId, isNull);
      verifyZeroInteractions(taskAgentService);
      // Not silently: a plain first task is worth explaining afterwards.
      verify(
        () => logger.error(
          LogDomain.onboarding,
          any<Object>(that: isA<StateError>()),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: 'OnboardingFirstTaskService',
          message: 'Failed to read area $categoryId for the first task',
        ),
      ).called(1);
    });

    test('that persistence declines comes back null, with no agent '
        'attempted', () async {
      stubCategory(area());
      stubCreateTask(null);

      expect(await service.createFirstTask(categoryId: categoryId), isNull);
      verifyZeroInteractions(taskAgentService);
      verifyZeroInteractions(logger);
    });

    test('whose write throws comes back null and is logged with its '
        'trace', () async {
      stubCategory(area());
      final failure = StateError('journal db down');
      when(
        () => persistence.createTaskEntry(
          data: any(named: 'data'),
          entryText: any(named: 'entryText'),
          categoryId: any(named: 'categoryId'),
        ),
      ).thenThrow(failure);

      expect(await service.createFirstTask(categoryId: categoryId), isNull);
      verify(
        () => logger.error(
          LogDomain.onboarding,
          failure,
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'OnboardingFirstTaskService',
          message: 'Failed to create the first task in $categoryId',
        ),
      ).called(1);
      verifyZeroInteractions(taskAgentService);
    });
  });

  group('the agent', () {
    test("is the area's default, following the area, and waits for content "
        "like any new task's", () async {
      stubCategory(area());
      stubCreateTask(
        firstTask(),
      );
      stubCreateTaskAgent();

      await service.createFirstTask(categoryId: categoryId);

      verify(
        () => taskAgentService.createTaskAgent(
          taskId: 'task-1',
          templateId: 'template-laura',
          profileId: 'profile-1',
          setupOrigin: AgentInferenceSetupOrigin.categorySnapshot,
          setupOriginEntityId: categoryId,
          allowedCategoryIds: {categoryId},
          awaitContent: true,
          // On, whatever the area's own default: the first recording is
          // what has to wake it.
          automaticUpdatesEnabled: true,
        ),
      ).called(1);
      verifyZeroInteractions(logger);
    });

    test('is skipped, without complaint, for an area with no default '
        'template', () async {
      stubCategory(
        CategoryTestUtils.createTestCategory(id: categoryId, name: 'Work'),
      );
      stubCreateTask(firstTask());

      final first = await service.createFirstTask(categoryId: categoryId);

      expect(first?.task.meta.id, 'task-1');
      expect(first?.hasAgent, isFalse);
      verifyZeroInteractions(taskAgentService);
      verifyZeroInteractions(logger);
    });

    test('that cannot be assigned is logged with its trace, and the task is '
        'returned as a plain task', () async {
      stubCategory(area());
      stubCreateTask(firstTask());
      final failure = StateError('agent db down');
      when(
        () => taskAgentService.createTaskAgent(
          taskId: any(named: 'taskId'),
          templateId: any(named: 'templateId'),
          profileId: any(named: 'profileId'),
          setupOrigin: any(named: 'setupOrigin'),
          setupOriginEntityId: any(named: 'setupOriginEntityId'),
          allowedCategoryIds: any(named: 'allowedCategoryIds'),
          awaitContent: any(named: 'awaitContent'),
          automaticUpdatesEnabled: any(named: 'automaticUpdatesEnabled'),
        ),
      ).thenThrow(failure);

      final first = await service.createFirstTask(categoryId: categoryId);

      expect(first?.task.meta.id, 'task-1');
      expect(first?.hasAgent, isFalse);
      verify(
        () => logger.error(
          LogDomain.onboarding,
          failure,
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'OnboardingFirstTaskService',
          message: 'Failed to assign an agent to first task task-1',
        ),
      ).called(1);
    });
  });

  test("the provider builds the service from the app's own repositories "
      'and persistence', () async {
    stubCategory(area());
    stubCreateTask(firstTask());
    stubCreateTaskAgent();
    final container = ProviderContainer(
      overrides: [
        categoryRepositoryProvider.overrideWithValue(categoryRepository),
        taskAgentServiceProvider.overrideWithValue(taskAgentService),
        persistenceLogicProvider.overrideWithValue(persistence),
        domainLoggerProvider.overrideWithValue(logger),
      ],
    );
    addTearDown(container.dispose);

    final first = await container
        .read(onboardingFirstTaskServiceProvider)
        .createFirstTask(categoryId: categoryId);

    expect(first?.task.meta.id, 'task-1');
    verify(() => categoryRepository.getCategoryById(categoryId)).called(1);
    verify(
      () => persistence.createTaskEntry(
        data: any(named: 'data'),
        entryText: any(named: 'entryText'),
        categoryId: categoryId,
      ),
    ).called(1);
  });
}
