import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/attention_negotiation.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/model/pull_request_link_source.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/service/proposed_document_drafts.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/workflow/task_tool_dispatcher.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../projects/test_utils.dart' show makeTestProject;
import '../fake_task_document_source.dart';
import '../test_utils.dart' show makeTestChecklistApproval;

/// The field-level change handed to `ChecklistRepository.updateChecklistItem`.
typedef ItemChange = ChecklistItemData Function(ChecklistItemData stored);

enum _GeneratedDispatchGuardTool {
  setTaskTitle,
  updateTaskDueDate,
  updateTaskPriority,
  assignTaskLabels,
  addMultipleChecklistItems,
  updateChecklistItems,
  setTaskLanguage,
  setTaskStatus,
}

enum _GeneratedInvalidArgShape {
  missing,
  nullValue,
  number,
  boolean,
  map,
  emptyString,
  plainString,
  emptyList,
}

class _GeneratedDispatchGuardScenario {
  const new({
    required this.tool,
    required this.shapeSeed,
  });

  final _GeneratedDispatchGuardTool tool;
  final int shapeSeed;

  String get toolName => switch (tool) {
    _GeneratedDispatchGuardTool.setTaskTitle => TaskAgentToolNames.setTaskTitle,
    _GeneratedDispatchGuardTool.updateTaskDueDate =>
      TaskAgentToolNames.updateTaskDueDate,
    _GeneratedDispatchGuardTool.updateTaskPriority =>
      TaskAgentToolNames.updateTaskPriority,
    _GeneratedDispatchGuardTool.assignTaskLabels =>
      TaskAgentToolNames.assignTaskLabels,
    _GeneratedDispatchGuardTool.addMultipleChecklistItems =>
      TaskAgentToolNames.addMultipleChecklistItems,
    _GeneratedDispatchGuardTool.updateChecklistItems =>
      TaskAgentToolNames.updateChecklistItems,
    _GeneratedDispatchGuardTool.setTaskLanguage =>
      TaskAgentToolNames.setTaskLanguage,
    _GeneratedDispatchGuardTool.setTaskStatus =>
      TaskAgentToolNames.setTaskStatus,
  };

  String get argKey => switch (tool) {
    _GeneratedDispatchGuardTool.setTaskTitle => 'title',
    _GeneratedDispatchGuardTool.updateTaskDueDate => 'dueDate',
    _GeneratedDispatchGuardTool.updateTaskPriority => 'priority',
    _GeneratedDispatchGuardTool.assignTaskLabels => 'labels',
    _GeneratedDispatchGuardTool.addMultipleChecklistItems => 'items',
    _GeneratedDispatchGuardTool.updateChecklistItems => 'items',
    _GeneratedDispatchGuardTool.setTaskLanguage => 'languageCode',
    _GeneratedDispatchGuardTool.setTaskStatus => 'status',
  };

  String get expectedErrorFragment => 'Type validation failed';

  _GeneratedInvalidArgShape get invalidShape {
    final shapes = switch (tool) {
      _GeneratedDispatchGuardTool.updateTaskDueDate ||
      _GeneratedDispatchGuardTool.updateTaskPriority => const [
        _GeneratedInvalidArgShape.missing,
        _GeneratedInvalidArgShape.nullValue,
        _GeneratedInvalidArgShape.number,
        _GeneratedInvalidArgShape.boolean,
        _GeneratedInvalidArgShape.map,
        _GeneratedInvalidArgShape.emptyString,
      ],
      _GeneratedDispatchGuardTool.assignTaskLabels ||
      _GeneratedDispatchGuardTool.addMultipleChecklistItems ||
      _GeneratedDispatchGuardTool.updateChecklistItems => const [
        _GeneratedInvalidArgShape.missing,
        _GeneratedInvalidArgShape.nullValue,
        _GeneratedInvalidArgShape.number,
        _GeneratedInvalidArgShape.boolean,
        _GeneratedInvalidArgShape.map,
        _GeneratedInvalidArgShape.plainString,
        _GeneratedInvalidArgShape.emptyList,
      ],
      _ => const [
        _GeneratedInvalidArgShape.missing,
        _GeneratedInvalidArgShape.nullValue,
        _GeneratedInvalidArgShape.number,
        _GeneratedInvalidArgShape.boolean,
        _GeneratedInvalidArgShape.map,
        _GeneratedInvalidArgShape.emptyList,
      ],
    };
    return shapes[shapeSeed % shapes.length];
  }

  Map<String, dynamic> get args {
    if (invalidShape == _GeneratedInvalidArgShape.missing) {
      return const {};
    }
    return {argKey: invalidValue};
  }

  Object? get invalidValue => switch (invalidShape) {
    _GeneratedInvalidArgShape.missing => null,
    _GeneratedInvalidArgShape.nullValue => null,
    _GeneratedInvalidArgShape.number => 42,
    _GeneratedInvalidArgShape.boolean => true,
    _GeneratedInvalidArgShape.map => const {'unexpected': 'value'},
    _GeneratedInvalidArgShape.emptyString => '',
    _GeneratedInvalidArgShape.plainString => 'not-a-list',
    _GeneratedInvalidArgShape.emptyList => const <dynamic>[],
  };

  @override
  String toString() {
    return '_GeneratedDispatchGuardScenario('
        'toolName: $toolName, args: $args)';
  }
}

extension _AnyGeneratedDispatchGuardScenario on glados.Any {
  glados.Generator<_GeneratedDispatchGuardTool> get dispatchGuardTool =>
      glados.AnyUtils(this).choose(_GeneratedDispatchGuardTool.values);

  glados.Generator<_GeneratedDispatchGuardScenario> get dispatchGuardScenario =>
      glados.CombinableAny(this).combine2(
        dispatchGuardTool,
        glados.IntAnys(this).intInRange(0, 1000),
        (
          _GeneratedDispatchGuardTool tool,
          int shapeSeed,
        ) => _GeneratedDispatchGuardScenario(
          tool: tool,
          shapeSeed: shapeSeed,
        ),
      );
}

enum _GeneratedValidDispatchTool {
  setTaskTitle,
  updateTaskEstimate,
  updateTaskDueDate,
  updateTaskPriority,
  setTaskLanguage,
  setTaskStatus,
}

class _GeneratedValidDispatchScenario {
  const new({
    required this.tool,
    required this.seed,
    required this.useStringNumber,
    required this.padString,
  });

  final _GeneratedValidDispatchTool tool;
  final int seed;
  final bool useStringNumber;
  final bool padString;

  String get toolName => switch (tool) {
    _GeneratedValidDispatchTool.setTaskTitle => TaskAgentToolNames.setTaskTitle,
    _GeneratedValidDispatchTool.updateTaskEstimate =>
      TaskAgentToolNames.updateTaskEstimate,
    _GeneratedValidDispatchTool.updateTaskDueDate =>
      TaskAgentToolNames.updateTaskDueDate,
    _GeneratedValidDispatchTool.updateTaskPriority =>
      TaskAgentToolNames.updateTaskPriority,
    _GeneratedValidDispatchTool.setTaskLanguage =>
      TaskAgentToolNames.setTaskLanguage,
    _GeneratedValidDispatchTool.setTaskStatus =>
      TaskAgentToolNames.setTaskStatus,
  };

  int get expectedMinutes => seed % 1439 + 1;

  String get expectedDueDate {
    final day = (seed % 28 + 1).toString().padLeft(2, '0');
    return '2026-08-$day';
  }

  TaskPriority get expectedPriority => switch (seed % 3) {
    0 => TaskPriority.p0Urgent,
    1 => TaskPriority.p1High,
    _ => TaskPriority.p3Low,
  };

  String get expectedLanguage => switch (seed % 5) {
    0 => 'en',
    1 => 'de',
    2 => 'fr',
    3 => 'es',
    _ => 'ro',
  };

  String get expectedStatus => switch (seed % 4) {
    0 => 'IN PROGRESS',
    1 => 'GROOMED',
    2 => 'BLOCKED',
    _ => 'ON HOLD',
  };

  String get statusReason => 'Generated status reason $seed';

  String _maybePadded(String value) => padString ? '  $value  ' : value;

  Map<String, dynamic> get args => switch (tool) {
    _GeneratedValidDispatchTool.setTaskTitle => {
      'title': _maybePadded('Generated title $seed'),
    },
    _GeneratedValidDispatchTool.updateTaskEstimate => {
      'minutes': useStringNumber ? '$expectedMinutes' : expectedMinutes,
    },
    _GeneratedValidDispatchTool.updateTaskDueDate => {
      'dueDate': expectedDueDate,
    },
    _GeneratedValidDispatchTool.updateTaskPriority => {
      'priority': _maybePadded(expectedPriority.short.toLowerCase()),
    },
    _GeneratedValidDispatchTool.setTaskLanguage => {
      'languageCode': _maybePadded(expectedLanguage.toUpperCase()),
    },
    _GeneratedValidDispatchTool.setTaskStatus => {
      'status': _maybePadded(expectedStatus.toLowerCase()),
      if (expectedStatus == 'BLOCKED' || expectedStatus == 'ON HOLD')
        'reason': _maybePadded(statusReason),
    },
  };

  void expectMutation(Task updatedTask) {
    switch (tool) {
      case _GeneratedValidDispatchTool.setTaskTitle:
        expect(updatedTask.data.title, 'Generated title $seed');
      case _GeneratedValidDispatchTool.updateTaskEstimate:
        expect(updatedTask.data.estimate, Duration(minutes: expectedMinutes));
      case _GeneratedValidDispatchTool.updateTaskDueDate:
        expect(updatedTask.data.due, DateTime.parse(expectedDueDate));
      case _GeneratedValidDispatchTool.updateTaskPriority:
        expect(updatedTask.data.priority, expectedPriority);
      case _GeneratedValidDispatchTool.setTaskLanguage:
        expect(updatedTask.data.languageCode, expectedLanguage);
        expect(updatedTask.data.languageSource, ChangeSource.agent);
      case _GeneratedValidDispatchTool.setTaskStatus:
        expect(updatedTask.data.status.toDbString, expectedStatus);
        expect(updatedTask.data.statusHistory, hasLength(1));
        if (expectedStatus == 'BLOCKED') {
          expect((updatedTask.data.status as TaskBlocked).reason, statusReason);
        }
        if (expectedStatus == 'ON HOLD') {
          expect((updatedTask.data.status as TaskOnHold).reason, statusReason);
        }
    }
  }

  @override
  String toString() {
    return '_GeneratedValidDispatchScenario('
        'toolName: $toolName, args: $args)';
  }
}

extension _AnyGeneratedValidDispatchScenario on glados.Any {
  glados.Generator<_GeneratedValidDispatchTool> get validDispatchTool =>
      glados.AnyUtils(this).choose(_GeneratedValidDispatchTool.values);

  glados.Generator<_GeneratedValidDispatchScenario> get validDispatchScenario =>
      glados.CombinableAny(this).combine4(
        validDispatchTool,
        glados.IntAnys(this).intInRange(0, 10000),
        glados.AnyUtils(this).choose([false, true]),
        glados.AnyUtils(this).choose([false, true]),
        (
          _GeneratedValidDispatchTool tool,
          int seed,
          bool useStringNumber,
          bool padString,
        ) => _GeneratedValidDispatchScenario(
          tool: tool,
          seed: seed,
          useStringNumber: useStringNumber,
          padString: padString,
        ),
      );
}

void main() {
  setUpAll(registerAllFallbackValues);

  late MockJournalDb mockJournalDb;
  late MockJournalRepository mockJournalRepository;
  late MockChecklistRepository mockChecklistRepository;
  late MockLabelsRepository mockLabelsRepository;
  late MockPersistenceLogic mockPersistenceLogic;
  late MockTimeService mockTimeService;
  late TaskToolDispatcher dispatcher;

  const taskId = 'task-001';

  setUp(() {
    mockJournalDb = MockJournalDb();
    mockJournalRepository = MockJournalRepository();
    mockChecklistRepository = MockChecklistRepository();
    mockLabelsRepository = MockLabelsRepository();
    mockPersistenceLogic = MockPersistenceLogic();
    mockTimeService = MockTimeService();

    dispatcher = TaskToolDispatcher(
      domainLogger: MockDomainLogger(),
      journalDb: mockJournalDb,
      journalRepository: mockJournalRepository,
      checklistRepository: mockChecklistRepository,
      labelsRepository: mockLabelsRepository,
      persistenceLogic: mockPersistenceLogic,
      timeService: mockTimeService,
    );
  });

  group('trusted chat checklist dispatch', () {
    setUp(() async {
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..unregister<JournalDb>()
            ..registerSingleton<JournalDb>(mockJournalDb);
        },
      );
    });
    tearDown(tearDownTestGetIt);

    for (final approved in [true, false]) {
      test(
        'passes approval outside tool JSON and reports protection: $approved',
        () async {
          final receipt = makeTestChecklistApproval();
          final task = _makeTestTask(taskId);
          final home = task.copyWith(
            data: task.data.copyWith(checklistIds: ['checklist']),
          );
          final item = ChecklistItem(
            meta: task.meta.copyWith(id: 'item'),
            data: ChecklistItemData(
              title: 'Inspect feeder',
              isChecked: true,
              linkedChecklists: ['checklist'],
              checkedAt: receipt.approvedAt,
              approvalHistory: [receipt],
            ),
          );
          when(
            () => mockJournalDb.journalEntityById(taskId),
          ).thenAnswer((_) async => home);
          when(
            () => mockJournalDb.entriesForIds(['item']),
          ).thenReturn(MockSelectable([toDbEntity(item)]));
          when(
            () => mockChecklistRepository.updateChecklistItem(
              checklistItemId: 'item',
              change: any<ItemChange>(named: 'change'),
              taskId: taskId,
            ),
          ).thenAnswer(
            (invocation) async => item.copyWith(
              data: (invocation.namedArguments[#change] as ItemChange)(
                item.data,
              ),
            ),
          );
          final next = receipt.copyWith(
            decisionId: 'next',
            isChecked: null,
            approvedAt: receipt.approvedAt.add(const Duration(minutes: 1)),
          );
          final args = <String, dynamic>{
            'id': 'item',
            'isChecked': false,
            'reason':
                'There is no evidence that the feeder has been inspected.',
            'approval': next.toJson(),
          };
          final result = approved
              ? await dispatcher.dispatchApproved(
                  'update_checklist_item',
                  args,
                  taskId,
                  next,
                )
              : await dispatcher.dispatch(
                  'update_checklist_item',
                  args,
                  taskId,
                );
          expect(result.success, approved);
          expect(result.nonRetryable, !approved);
          if (approved) {
            final written =
                (verify(
                      () => mockChecklistRepository.updateChecklistItem(
                        checklistItemId: 'item',
                        change: captureAny<ItemChange>(named: 'change'),
                        taskId: taskId,
                      ),
                    ).captured.single
                    as ItemChange)(item.data);
            expect(
              written.checkedStateApproval,
              next.copyWith(isChecked: false),
            );
            expect(written.approvalHistory.length, 2);
          } else {
            verifyNever(
              () => mockChecklistRepository.updateChecklistItem(
                checklistItemId: 'item',
                change: any<ItemChange>(named: 'change'),
                taskId: taskId,
              ),
            );
          }
        },
      );
    }
  });

  group('dispatch — set_task_project', () {
    const categoryId = 'category-penguins';
    late MockProjectRepository projectRepository;
    late TaskToolDispatcher projectDispatcher;
    final project = makeTestProject(
      id: 'project-colony',
      title: 'Colony census',
      categoryId: categoryId,
    );

    setUp(() {
      projectRepository = MockProjectRepository();
      projectDispatcher = TaskToolDispatcher(
        domainLogger: MockDomainLogger(),
        journalDb: mockJournalDb,
        journalRepository: mockJournalRepository,
        checklistRepository: mockChecklistRepository,
        labelsRepository: mockLabelsRepository,
        persistenceLogic: mockPersistenceLogic,
        timeService: mockTimeService,
        projectRepository: projectRepository,
      );
      when(() => mockJournalDb.journalEntityById(taskId)).thenAnswer(
        (_) async => _makeTestTask(taskId, categoryId: categoryId),
      );
      when(
        () => projectRepository.getProjectById('project-colony'),
      ).thenAnswer((_) async => project);
    });

    // The confirmed change item reaches the dispatcher with the title the
    // review row showed; only the id decides where the task goes.
    const confirmedArgs = {
      'projectId': 'project-colony',
      'projectTitle': 'Colony census',
    };

    test('links the task to the confirmed project', () async {
      when(
        () => projectRepository.linkTaskToProject(
          projectId: 'project-colony',
          taskId: taskId,
        ),
      ).thenAnswer((_) async => true);

      final result = await projectDispatcher.dispatchApproved(
        TaskAgentToolNames.setTaskProject,
        confirmedArgs,
        taskId,
        null,
      );

      expect(result.success, isTrue);
      expect(result.output, 'Task moved to project "Colony census".');
      expect(result.mutatedEntityId, taskId);
      verify(
        () => projectRepository.linkTaskToProject(
          projectId: 'project-colony',
          taskId: taskId,
        ),
      ).called(1);
    });

    test('a late confirmation keeps a project the user chose since', () async {
      // Proposed while the task had no project; since then it was moved to
      // another one, by the first confirmation or by hand.
      when(
        () => projectRepository.getLinkedProjectForTask(taskId),
      ).thenAnswer(
        (_) async =>
            makeTestProject(id: 'project-other', categoryId: categoryId),
      );

      final result = await projectDispatcher.dispatchApproved(
        TaskAgentToolNames.setTaskProject,
        const ChangeEffect(
          key: 'cs-1:0',
          targetBase: {'projectId': null},
        ).addTo(confirmedArgs),
        taskId,
        null,
      );

      expect(result.success, isTrue);
      expect(result.output, startsWith('Nothing applied'));
      verifyNever(
        () => projectRepository.linkTaskToProject(
          projectId: any(named: 'projectId'),
          taskId: any(named: 'taskId'),
        ),
      );
    });

    test(
      'a late create_task_project confirmation creates nothing once the task '
      'is in another project',
      () async {
        when(
          () => projectRepository.getLinkedProjectForTask(taskId),
        ).thenAnswer(
          (_) async =>
              makeTestProject(id: 'project-other', categoryId: categoryId),
        );

        final result = await projectDispatcher.dispatchApproved(
          TaskAgentToolNames.createTaskProject,
          const ChangeEffect(
            key: 'cs-1:0',
            targetBase: {'projectId': null},
          ).addTo({'title': 'Igloo Repairs'}),
          taskId,
          null,
        );

        expect(result.success, isTrue);
        expect(result.output, startsWith('Nothing applied'));
        verifyNever(
          () => projectRepository.createProject(project: any(named: 'project')),
        );
        verifyNever(
          () => projectRepository.linkTaskToProject(
            projectId: any(named: 'projectId'),
            taskId: any(named: 'taskId'),
          ),
        );
      },
    );

    test(
      'create_task_project fails when no project repository is wired',
      () async {
        final result = await dispatcher.dispatch(
          TaskAgentToolNames.createTaskProject,
          {'title': 'Igloo Repairs'},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.errorMessage, 'create_task_project is not configured');
      },
    );

    test('a confirmation against the unchanged base links the task', () async {
      when(
        () => projectRepository.getLinkedProjectForTask(taskId),
      ).thenAnswer((_) async => null);
      when(
        () => projectRepository.linkTaskToProject(
          projectId: 'project-colony',
          taskId: taskId,
        ),
      ).thenAnswer((_) async => true);

      final result = await projectDispatcher.dispatchApproved(
        TaskAgentToolNames.setTaskProject,
        const ChangeEffect(
          key: 'cs-1:0',
          targetBase: {'projectId': null},
        ).addTo(confirmedArgs),
        taskId,
        null,
      );

      expect(result.success, isTrue);
      expect(result.output, 'Task moved to project "Colony census".');
    });

    test('reports a link the repository rejected as a failure', () async {
      when(
        () => projectRepository.linkTaskToProject(
          projectId: any(named: 'projectId'),
          taskId: any(named: 'taskId'),
        ),
      ).thenAnswer((_) async => false);

      final result = await projectDispatcher.dispatch(
        TaskAgentToolNames.setTaskProject,
        confirmedArgs,
        taskId,
      );

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Project link rejected');
    });

    test('refuses a project of another category without linking', () async {
      when(() => mockJournalDb.journalEntityById(taskId)).thenAnswer(
        (_) async => _makeTestTask(taskId, categoryId: 'category-seals'),
      );

      final result = await projectDispatcher.dispatch(
        TaskAgentToolNames.setTaskProject,
        confirmedArgs,
        taskId,
      );

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Project category mismatch');
      verifyNever(
        () => projectRepository.linkTaskToProject(
          projectId: any(named: 'projectId'),
          taskId: any(named: 'taskId'),
        ),
      );
    });

    test('refuses a project that no longer exists', () async {
      when(
        () => projectRepository.getProjectById('project-gone'),
      ).thenAnswer((_) async => null);

      final result = await projectDispatcher.dispatch(
        TaskAgentToolNames.setTaskProject,
        {'projectId': 'project-gone'},
        taskId,
      );

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Project lookup failed');
    });

    test('rejects a missing projectId before any lookup', () async {
      final result = await projectDispatcher.dispatch(
        TaskAgentToolNames.setTaskProject,
        {'projectId': 42},
        taskId,
      );

      expect(result.success, isFalse);
      expect(result.errorMessage, 'Type validation failed for projectId');
      verifyNever(() => projectRepository.getProjectById(any()));
    });

    test('fails when no project repository is wired', () async {
      final result = await dispatcher.dispatch(
        TaskAgentToolNames.setTaskProject,
        confirmedArgs,
        taskId,
      );

      expect(result.success, isFalse);
      expect(result.errorMessage, 'set_task_project is not configured');
    });
  });

  group('dispatch — link_pull_request', () {
    late _FakePullRequestLinks links;
    late TaskToolDispatcher linkDispatcher;

    // The confirmed change item carries the repository and the title the
    // review row showed.
    const confirmedArgs = {
      'owner': 'penguin',
      'repo': 'colony',
      'number': 7,
      'title': 'Count igloos',
    };

    setUp(() {
      links = _FakePullRequestLinks();
      linkDispatcher = TaskToolDispatcher(
        domainLogger: MockDomainLogger(),
        journalDb: mockJournalDb,
        journalRepository: mockJournalRepository,
        checklistRepository: mockChecklistRepository,
        labelsRepository: mockLabelsRepository,
        persistenceLogic: mockPersistenceLogic,
        timeService: mockTimeService,
        pullRequestLinks: links,
      );
      when(
        () => mockJournalDb.journalEntityById(taskId),
      ).thenAnswer((_) async => _makeTestTask(taskId));
    });

    test('links the confirmed pull request to the task', () async {
      links.answer = const PullRequestLinkSucceeded();

      final result = await linkDispatcher.dispatch(
        TaskAgentToolNames.linkPullRequest,
        confirmedArgs,
        taskId,
      );

      expect(result.success, isTrue);
      expect(result.output, 'Pull request penguin/colony#7 linked.');
      expect(result.mutatedEntityId, taskId);
      expect(links.linked, [(taskId, 'penguin', 'colony', 7)]);
    });

    test('one the task holds already is the outcome wanted, and mutates '
        'nothing', () async {
      links.answer = const PullRequestLinkSucceeded(alreadyLinked: true);

      final result = await linkDispatcher.dispatch(
        TaskAgentToolNames.linkPullRequest,
        confirmedArgs,
        taskId,
      );

      expect(result.success, isTrue);
      expect(
        result.output,
        'Pull request penguin/colony#7 was linked already.',
      );
      expect(result.mutatedEntityId, isNull);
    });

    test('a refused link fails with its reason', () async {
      links.answer = const PullRequestLinkRefused(
        'penguin/colony#7 is linked to another task by now.',
      );

      final result = await linkDispatcher.dispatch(
        TaskAgentToolNames.linkPullRequest,
        confirmedArgs,
        taskId,
      );

      expect(result.success, isFalse);
      expect(
        result.output,
        'Error: penguin/colony#7 is linked to another task by now.',
      );
      expect(result.errorMessage, 'Pull request link refused');
    });

    for (final args in <Map<String, dynamic>>[
      {'owner': 'penguin', 'repo': 'colony', 'number': '7'},
      {'owner': '', 'repo': 'colony', 'number': 7},
      {'owner': 'penguin', 'number': 7},
    ]) {
      test('rejects $args before linking anything', () async {
        final result = await linkDispatcher.dispatch(
          TaskAgentToolNames.linkPullRequest,
          args,
          taskId,
        );

        expect(result.success, isFalse);
        expect(
          result.errorMessage,
          'Type validation failed for the pull request',
        );
        expect(links.linked, isEmpty);
      });
    }

    test('fails when GitHub is not wired', () async {
      final result = await dispatcher.dispatch(
        TaskAgentToolNames.linkPullRequest,
        confirmedArgs,
        taskId,
      );

      expect(result.success, isFalse);
      expect(result.errorMessage, 'link_pull_request is not configured');
    });
  });

  group('dispatch — write_document_version', () {
    late FakeTaskDocumentSource documents;
    late TaskToolDispatcher documentDispatcher;

    setUp(() {
      documents = FakeTaskDocumentSource();
      documentDispatcher = TaskToolDispatcher(
        domainLogger: MockDomainLogger(),
        journalDb: mockJournalDb,
        journalRepository: mockJournalRepository,
        checklistRepository: mockChecklistRepository,
        labelsRepository: mockLabelsRepository,
        persistenceLogic: mockPersistenceLogic,
        timeService: mockTimeService,
        taskDocuments: documents,
      );
      when(
        () => mockJournalDb.journalEntityById(taskId),
      ).thenAnswer((_) async => _makeTestTask(taskId));
    });

    test(
      "applies the confirmed version under the confirmation's effect, "
      'which no handler argument carries',
      () async {
        const effect = ChangeEffect(key: 'change-set-1:0');
        final result = await documentDispatcher.dispatch(
          TaskAgentToolNames.writeDocumentVersion,
          effect.addTo(const {
            'documentId': 'doc-1',
            'markdown': '# Brief',
            'baseVersionId': 'version-1',
          }),
          taskId,
        );

        expect(result.success, isTrue);
        final call = documents.applied.single;
        expect(call.changeEffectKey, 'change-set-1:0');
        expect(call.documentId, 'doc-1');
        expect(call.baseVersionId, 'version-1');
      },
    );

    test(
      "routes a coding prompt to the document write as a skill's draft, with "
      'its summary and skill',
      () async {
        final result = await documentDispatcher.dispatch(
          TaskAgentToolNames.writeDocumentWithSkill,
          const {
            'newTitle': 'Sync fix prompt',
            'markdown': 'You are fixing it.',
            'summary': 'Fix it.',
            'skillId': 'skill-prompt-gen-001',
            'effectKey': 'document-write:own',
          },
          taskId,
        );

        expect(result.success, isTrue);
        final call = documents.applied.single;
        expect(call.newTitle, 'Sync fix prompt');
        expect(call.summary, 'Fix it.');
        expect(call.skillId, 'skill-prompt-gen-001');
      },
    );

    test(
      'a confirmed proposed document reaches its writer, and without one '
      'wired refuses rather than writing anything',
      () async {
        final generator = MockTaskDocumentGenerator();
        when(
          () => generator.generate(
            taskId: any(named: 'taskId'),
            skillId: any(named: 'skillId'),
            modelId: any(named: 'modelId'),
            profileId: any(named: 'profileId'),
            request: any(named: 'request'),
            versionId: any(named: 'versionId'),
          ),
        ).thenAnswer(
          (_) async => const TaskDocumentGenerated(
            markdown: 'Recount.',
            skillId: 'skill-prompt-gen',
            skillRevision: 'rev-1',
          ),
        );
        when(
          () => mockJournalDb.journalEntityMapForIdsIncludingDeleted(any()),
        ).thenAnswer((_) async => {});
        final settingsDb = SettingsDb(inMemoryDatabase: true);
        addTearDown(settingsDb.close);
        TaskToolDispatcher withGenerator(TaskDocumentGenerator? writer) =>
            TaskToolDispatcher(
              domainLogger: MockDomainLogger(),
              journalDb: mockJournalDb,
              journalRepository: mockJournalRepository,
              checklistRepository: mockChecklistRepository,
              labelsRepository: mockLabelsRepository,
              persistenceLogic: mockPersistenceLogic,
              timeService: mockTimeService,
              taskDocuments: documents,
              documentGenerator: writer,
              proposedDocumentDrafts: ProposedDocumentDrafts(
                settingsDb: settingsDb,
              ),
            );
        final args = const ChangeEffect(
          key: 'change-set-1:0',
        ).addTo(const {'newTitle': 'Roll-call prompt', 'request': 'Write it.'});

        final unwired = await withGenerator(null).dispatch(
          TaskAgentToolNames.proposeDocument,
          args,
          taskId,
        );
        expect(unwired.success, isFalse);
        expect(documents.applied, isEmpty);

        final result = await withGenerator(generator).dispatch(
          TaskAgentToolNames.proposeDocument,
          args,
          taskId,
        );
        expect(result.success, isTrue);
        expect(documents.applied.single.newTitle, 'Roll-call prompt');
        expect(documents.applied.single.markdown, 'Recount.');
      },
    );

    test('a stale proposal is withdrawn, not left to fail again', () async {
      documents.applyOutcome = const TaskDocumentApplyRefused(
        reason: 'the document changed after this version was drafted',
        permanent: true,
      );

      final result = await documentDispatcher.dispatch(
        TaskAgentToolNames.writeDocumentVersion,
        const {'documentId': 'doc-1', 'markdown': '# Brief'},
        taskId,
      );

      expect(result.success, isFalse);
      expect(result.nonRetryable, isTrue);
    });
  });

  group('TaskToolDispatcher', () {
    group('dispatch — task lookup', () {
      test('returns a retryable failure when the task is not found', () async {
        when(
          () => mockJournalDb.journalEntityById(taskId),
        ).thenAnswer((_) async => null);
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(taskId),
        ).thenAnswer((_) async => null);

        final result = await dispatcher.dispatch(
          'set_task_title',
          {'title': 'New Title'},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('not found'));
        expect(result.errorMessage, 'Task lookup failed');
        expect(result.nonRetryable, isFalse);
      });

      // A suggestion for a task deleted since can never apply: the failure
      // is final, so the confirmation retracts the item instead of putting
      // it back to pending.
      test('a task restored between the two reads stays retryable', () async {
        when(
          () => mockJournalDb.journalEntityById(taskId),
        ).thenAnswer((_) async => null);
        // The second read finds the task live again.
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(taskId),
        ).thenAnswer((_) async => _makeTestTask(taskId));

        final result = await dispatcher.dispatch(
          'set_task_title',
          {'title': 'New Title'},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.errorMessage, 'Task lookup failed');
        expect(result.nonRetryable, isFalse);
      });

      test('returns a final failure when the task was deleted', () async {
        when(
          () => mockJournalDb.journalEntityById(taskId),
        ).thenAnswer((_) async => null);
        when(
          () => mockJournalDb.journalEntityByIdIncludingDeleted(taskId),
        ).thenAnswer(
          (_) async {
            final task = _makeTestTask(taskId);
            return task.copyWith(
              meta: task.meta.copyWith(deletedAt: DateTime(2026, 3, 17)),
            );
          },
        );

        final result = await dispatcher.dispatch(
          'set_task_title',
          {'title': 'New Title'},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.errorMessage, 'Task deleted');
        expect(result.nonRetryable, isTrue);
      });

      test('returns failure for unknown tool name', () async {
        when(
          () => mockJournalDb.journalEntityById(taskId),
        ).thenAnswer((_) async => _makeTestTask(taskId));

        final result = await dispatcher.dispatch(
          'nonexistent_tool',
          <String, dynamic>{},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('Unknown tool: nonexistent_tool'));
        expect(result.errorMessage, contains('not registered'));
      });
    });

    group('dispatch — type validation guards', () {
      setUp(() {
        when(
          () => mockJournalDb.journalEntityById(taskId),
        ).thenAnswer((_) async => _makeTestTask(taskId));
      });

      test('set_task_title rejects non-string title', () async {
        final result = await dispatcher.dispatch(
          'set_task_title',
          {'title': 42},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"title" must be a string'));
        expect(result.errorMessage, contains('Type validation failed'));
      });

      test('update_task_due_date rejects non-string dueDate', () async {
        final result = await dispatcher.dispatch(
          'update_task_due_date',
          {'dueDate': 123},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"dueDate" must be a non-empty'));
        expect(result.errorMessage, contains('Type validation failed'));
      });

      test('update_task_due_date rejects empty dueDate', () async {
        final result = await dispatcher.dispatch(
          'update_task_due_date',
          {'dueDate': ''},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"dueDate" must be a non-empty'));
      });

      test('update_task_priority rejects non-string priority', () async {
        final result = await dispatcher.dispatch(
          'update_task_priority',
          {'priority': true},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"priority" must be a non-empty'));
      });

      test('update_task_estimate rejects null minutes', () async {
        final result = await dispatcher.dispatch(
          'update_task_estimate',
          <String, dynamic>{},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"minutes" is required'));
        expect(result.errorMessage, 'Missing minutes parameter');
      });

      test('assign_task_labels rejects non-list labels', () async {
        final result = await dispatcher.dispatch(
          'assign_task_labels',
          {'labels': 'not-a-list'},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"labels" must be an array'));
      });

      test('set_task_language rejects non-string languageCode', () async {
        final result = await dispatcher.dispatch(
          'set_task_language',
          {'languageCode': 42},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"languageCode" must be a string'));
      });

      test('set_task_status rejects non-string status', () async {
        final result = await dispatcher.dispatch(
          'set_task_status',
          {'status': 123},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"status" must be a string'));
      });

      test('add_multiple_checklist_items rejects non-list items', () async {
        final result = await dispatcher.dispatch(
          'add_multiple_checklist_items',
          {'items': 'not-a-list'},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"items" must be a non-empty array'));
      });

      test('add_multiple_checklist_items rejects empty list', () async {
        final result = await dispatcher.dispatch(
          'add_multiple_checklist_items',
          {'items': <dynamic>[]},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"items" must be a non-empty array'));
      });

      test('update_checklist_items rejects non-list items', () async {
        final result = await dispatcher.dispatch(
          'update_checklist_items',
          {'items': 'not-a-list'},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"items" must be a non-empty array'));
      });

      test('update_checklist_items rejects empty list', () async {
        final result = await dispatcher.dispatch(
          'update_checklist_items',
          {'items': <dynamic>[]},
          taskId,
        );

        expect(result.success, isFalse);
        expect(result.output, contains('"items" must be a non-empty array'));
      });

      glados.Glados(
        glados.any.dispatchGuardScenario,
        glados.ExploreConfig(numRuns: 180),
      ).test(
        'rejects generated invalid top-level argument shapes before delegation',
        (scenario) async {
          final localJournalDb = MockJournalDb();
          final localDispatcher = TaskToolDispatcher(
            domainLogger: MockDomainLogger(),
            journalDb: localJournalDb,
            journalRepository: MockJournalRepository(),
            checklistRepository: MockChecklistRepository(),
            labelsRepository: MockLabelsRepository(),
            persistenceLogic: MockPersistenceLogic(),
            timeService: MockTimeService(),
          );

          when(
            () => localJournalDb.journalEntityById(taskId),
          ).thenAnswer((_) async => _makeTestTask(taskId));

          final result = await localDispatcher.dispatch(
            scenario.toolName,
            scenario.args,
            taskId,
          );

          expect(result.success, isFalse, reason: '$scenario');
          expect(result.output, contains('"${scenario.argKey}"'));
          expect(
            result.errorMessage,
            contains(scenario.expectedErrorFragment),
            reason: '$scenario',
          );
          expect(result.mutatedEntityId, isNull, reason: '$scenario');
        },
        tags: 'glados',
      );
    });

    group('dispatch — handler delegation', () {
      setUp(() {
        when(
          () => mockJournalDb.journalEntityById(taskId),
        ).thenAnswer((_) async => _makeTestTask(taskId));
      });

      test('set_task_title delegates to TaskTitleHandler', () async {
        // The dispatcher is the single write path for both auto-applied
        // initial titles and user-confirmed renames — it does NOT gate
        // on current title. The "never overwrite a populated title"
        // invariant lives in TaskAgentStrategy._shouldAutoApplyInitialTitle
        // for the auto-apply path; user-confirmed renames are explicit
        // user intent and must write regardless.
        when(
          () => mockJournalRepository.updateJournalEntityDate(
            any(),
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'),
          ),
        ).thenAnswer((_) async => true);
        final row = stubTaskRow(mockJournalRepository, _makeTestTask(taskId));

        final result = await dispatcher.dispatch(
          'set_task_title',
          {'title': 'Updated Title'},
          taskId,
        );

        expect(result.success, isTrue);
        expect(result.output, isNotEmpty);
        expect(row.writes.single.data.title, 'Updated Title');
      });

      // The five scalar mutations share one shape: stub the journal write,
      // dispatch, and expect success. Only (tool, args) vary.
      for (final (toolName, handler, args) in [
        ('set_task_status', 'TaskStatusHandler', {'status': 'IN PROGRESS'}),
        ('set_task_language', 'TaskLanguageHandler', {'languageCode': 'en'}),
        ('update_task_estimate', 'TaskEstimateHandler', {'minutes': 60}),
        (
          'update_task_due_date',
          'TaskDueDateHandler',
          {'dueDate': '2024-12-31'},
        ),
        ('update_task_priority', 'TaskPriorityHandler', {'priority': 'P1'}),
      ]) {
        test('$toolName delegates to $handler', () async {
          final task = _makeTestTask(taskId);
          final row = stubTaskRow(mockJournalRepository, task);

          final result = await dispatcher.dispatch(toolName, args, taskId);

          expect(result.success, isTrue, reason: toolName);
          expect(result.mutatedEntityId, taskId, reason: toolName);
          expect(row.writes, hasLength(1), reason: toolName);
          expect(row.writes.single.data, isNot(task.data), reason: toolName);
        });
      }

      glados.Glados(
        glados.any.validDispatchScenario,
        glados.ExploreConfig(numRuns: 160),
      ).test(
        'applies generated valid scalar task mutations',
        (scenario) async {
          final localJournalDb = MockJournalDb();
          final localJournalRepository = MockJournalRepository();
          final localDispatcher = TaskToolDispatcher(
            domainLogger: MockDomainLogger(),
            journalDb: localJournalDb,
            journalRepository: localJournalRepository,
            checklistRepository: MockChecklistRepository(),
            labelsRepository: MockLabelsRepository(),
            persistenceLogic: MockPersistenceLogic(),
            timeService: MockTimeService(),
          );

          when(
            () => localJournalDb.journalEntityById(taskId),
          ).thenAnswer((_) async => _makeTestTask(taskId));
          final row = stubTaskRow(
            localJournalRepository,
            _makeTestTask(taskId),
          );

          final result = await localDispatcher.dispatch(
            scenario.toolName,
            scenario.args,
            taskId,
          );

          expect(result.success, isTrue, reason: '$scenario');
          expect(result.mutatedEntityId, taskId, reason: '$scenario');

          final captured = row.writes.single;
          expect(captured.id, taskId, reason: '$scenario');
          scenario.expectMutation(captured);
        },
        tags: 'glados',
      );

      group('request_attention', () {
        const requesterAgentId = 'task-agent-001';
        final now = DateTime(2026, 5, 26, 8);
        final args = {
          'title': 'Finish tax packet',
          'requestedMinutes': 90,
          'impact': 5,
          'urgency': 4,
          'energyFit': 'high',
          'earliestStart': '2026-05-27T09:00:00.000',
          'latestEnd': '2026-05-28T17:00:00.000',
          'deadline': '2026-05-29T12:00:00.000',
          'rationale': 'Due soon and still needs a focused block.',
        };

        late MockJournalDb localJournalDb;
        late MockAgentRepository localAgentRepository;
        late MockAgentSyncService localSyncService;
        late TaskToolDispatcher localDispatcher;

        setUp(() {
          localJournalDb = MockJournalDb();
          localAgentRepository = MockAgentRepository();
          localSyncService = MockAgentSyncService();
          localDispatcher = TaskToolDispatcher(
            domainLogger: MockDomainLogger(),
            journalDb: localJournalDb,
            journalRepository: MockJournalRepository(),
            checklistRepository: MockChecklistRepository(),
            labelsRepository: MockLabelsRepository(),
            persistenceLogic: MockPersistenceLogic(),
            timeService: MockTimeService(),
            agentRepository: localAgentRepository,
            syncService: localSyncService,
            requestingAgentId: requesterAgentId,
          );

          when(
            () => localJournalDb.journalEntityById(taskId),
          ).thenAnswer(
            (_) async => _makeTestTask(taskId, categoryId: 'work'),
          );
          when(
            () => localAgentRepository.getAttentionClaimsForTarget(
              targetKind: 'task',
              targetId: taskId,
            ),
          ).thenAnswer((_) async => const []);
          when(
            () => localSyncService.upsertEntity(any()),
          ).thenAnswer((_) async {});
        });

        test('creates a synced task attention request', () async {
          final result = await withClock(Clock.fixed(now), () {
            return localDispatcher.dispatch(
              TaskAgentToolNames.requestAttention,
              args,
              taskId,
            );
          });

          expect(result.success, isTrue);
          expect(result.output, contains('Attention request created'));
          expect(result.mutatedEntityId, isNull);

          final captured =
              verify(
                    () => localSyncService.upsertEntity(captureAny()),
                  ).captured.single
                  as AgentDomainEntity;
          expect(captured, isA<AttentionRequestEntity>());
          final request = captured as AttentionRequestEntity;
          expect(request.agentId, requesterAgentId);
          expect(request.kind, AttentionRequestKind.task);
          expect(request.title, 'Finish tax packet');
          expect(request.categoryId, 'work');
          expect(request.requestedMinutes, 90);
          expect(request.impact, 5);
          expect(request.urgency, 4);
          expect(request.energyFit, AttentionEnergyFit.high);
          expect(request.scopeKind, AttentionClaimScopeKind.dateRange);
          expect(request.earliestStart, DateTime(2026, 5, 27, 9));
          expect(request.latestEnd, DateTime(2026, 5, 28, 17));
          expect(request.deadline, DateTime(2026, 5, 29, 12));
          expect(request.targetId, taskId);
          expect(request.targetKind, 'task');
          expect(
            request.rationale,
            'Due soon and still needs a focused block.',
          );
          expect(request.createdAt, now);
          expect(request.evidenceRefs.single.id, taskId);
        });

        test('does not duplicate an equivalent active request', () async {
          when(
            () => localAgentRepository.getAttentionClaimsForTarget(
              targetKind: 'task',
              targetId: taskId,
            ),
          ).thenAnswer(
            (_) async => [
              _makeAttentionRequest(
                id: 'attention-existing',
                agentId: requesterAgentId,
                taskId: taskId,
                categoryId: 'work',
              ),
            ],
          );

          final result = await withClock(Clock.fixed(now), () {
            return localDispatcher.dispatch(
              TaskAgentToolNames.requestAttention,
              args,
              taskId,
            );
          });

          expect(result.success, isTrue);
          expect(result.output, contains('already active'));
          verifyNever(() => localSyncService.upsertEntity(any()));
        });

        test(
          'supersedes stale active requests before writing the new one',
          () async {
            when(
              () => localAgentRepository.getAttentionClaimsForTarget(
                targetKind: 'task',
                targetId: taskId,
              ),
            ).thenAnswer(
              (_) async => [
                _makeAttentionRequest(
                  id: 'attention-stale',
                  agentId: requesterAgentId,
                  taskId: taskId,
                  categoryId: 'work',
                  requestedMinutes: 30,
                ),
              ],
            );

            final result = await withClock(Clock.fixed(now), () {
              return localDispatcher.dispatch(
                TaskAgentToolNames.requestAttention,
                args,
                taskId,
              );
            });

            expect(result.success, isTrue);

            final captured = verify(
              () => localSyncService.upsertEntity(captureAny()),
            ).captured.cast<AgentDomainEntity>().toList();
            expect(captured, hasLength(2));
            final disposition =
                captured.first as AttentionClaimDispositionEntity;
            expect(disposition.requestId, 'attention-stale');
            expect(disposition.status, AttentionClaimStatus.superseded);
            expect(disposition.createdAt, now);
            expect(captured.last, isA<AttentionRequestEntity>());
          },
        );

        test(
          'does not supersede another agent claim targeting this task',
          () async {
            when(
              () => localAgentRepository.getAttentionClaimsForTarget(
                targetKind: 'task',
                targetId: taskId,
              ),
            ).thenAnswer(
              (_) async => [
                _makeAttentionRequest(
                  id: 'attention-other-agent',
                  agentId: 'project-agent-001',
                  taskId: taskId,
                  categoryId: 'work',
                  requestedMinutes: 30,
                ),
              ],
            );

            final result = await withClock(Clock.fixed(now), () {
              return localDispatcher.dispatch(
                TaskAgentToolNames.requestAttention,
                args,
                taskId,
              );
            });

            expect(result.success, isTrue);

            final captured =
                verify(
                      () => localSyncService.upsertEntity(captureAny()),
                    ).captured.single
                    as AgentDomainEntity;
            expect(captured, isA<AttentionRequestEntity>());
          },
        );

        test('rejects invalid required fields without writing', () async {
          final cases = <Map<String, dynamic>, String>{
            {...args, 'impact': 'high'}: '"impact" must be an integer.',
            {...args, 'impact': 9}: '"impact" must be between 1 and 5.',
            {...args, 'requestedMinutes': 0}:
                '"requestedMinutes" must be between 1 and 1440.',
            ({...args}..remove('energyFit')): '"energyFit" is required.',
            {...args, 'energyFit': ''}:
                '"energyFit" must be a non-empty string.',
            {...args, 'energyFit': 'turbo'}: '"energyFit" must be one of',
            ({...args}..remove('rationale')): '"rationale" is required.',
          };

          for (final entry in cases.entries) {
            final result = await withClock(Clock.fixed(now), () {
              return localDispatcher.dispatch(
                TaskAgentToolNames.requestAttention,
                entry.key,
                taskId,
              );
            });
            expect(result.success, isFalse, reason: entry.value);
            expect(result.output, contains(entry.value), reason: entry.value);
            expect(result.errorMessage, isNotNull, reason: entry.value);
          }
          verifyNever(() => localSyncService.upsertEntity(any()));
        });

        test('rejects malformed optional date/time arguments', () async {
          final cases = <Map<String, dynamic>, String>{
            {...args, 'earliestStart': 5}:
                '"earliestStart" must be an ISO-8601 string.',
            {...args, 'deadline': 'not-a-date'}:
                '"deadline" must be a valid ISO-8601 date/time.',
          };

          for (final entry in cases.entries) {
            final result = await withClock(Clock.fixed(now), () {
              return localDispatcher.dispatch(
                TaskAgentToolNames.requestAttention,
                entry.key,
                taskId,
              );
            });
            expect(result.success, isFalse, reason: entry.value);
            expect(result.output, contains(entry.value), reason: entry.value);
          }
          verifyNever(() => localSyncService.upsertEntity(any()));
        });

        test('rejects latestEnd after the deadline', () async {
          final result = await withClock(Clock.fixed(now), () {
            return localDispatcher.dispatch(
              TaskAgentToolNames.requestAttention,
              {
                ...args,
                'latestEnd': '2026-05-30T17:00:00.000',
                'deadline': '2026-05-29T12:00:00.000',
              },
              taskId,
            );
          });

          expect(result.success, isFalse);
          expect(
            result.output,
            contains('latestEnd cannot be after the deadline.'),
          );
          verifyNever(() => localSyncService.upsertEntity(any()));
        });

        test('rejects an unknown scopeKind', () async {
          final result = await withClock(Clock.fixed(now), () {
            return localDispatcher.dispatch(
              TaskAgentToolNames.requestAttention,
              {...args, 'scopeKind': 'galaxy'},
              taskId,
            );
          });

          expect(result.success, isFalse);
          expect(result.output, contains('"scopeKind" must be one of'));
          verifyNever(() => localSyncService.upsertEntity(any()));
        });

        test('derives the title from the task when none is supplied', () async {
          final result = await withClock(Clock.fixed(now), () {
            return localDispatcher.dispatch(
              TaskAgentToolNames.requestAttention,
              ({...args}..remove('title')),
              taskId,
            );
          });

          expect(result.success, isTrue);
          final request =
              verify(
                    () => localSyncService.upsertEntity(captureAny()),
                  ).captured.single
                  as AttentionRequestEntity;
          expect(request.title, 'Schedule: Test Task');
        });

        test('falls back to a generic title for a blank task title', () async {
          when(
            () => localJournalDb.journalEntityById(taskId),
          ).thenAnswer(
            (_) async => _makeTestTask(taskId, title: '', categoryId: 'work'),
          );

          final result = await withClock(Clock.fixed(now), () {
            return localDispatcher.dispatch(
              TaskAgentToolNames.requestAttention,
              ({...args}..remove('title')),
              taskId,
            );
          });

          expect(result.success, isTrue);
          final request =
              verify(
                    () => localSyncService.upsertEntity(captureAny()),
                  ).captured.single
                  as AttentionRequestEntity;
          expect(request.title, 'Schedule task work');
        });

        test(
          'collapses pre-existing duplicate equivalent claims to one',
          () async {
            when(
              () => localAgentRepository.getAttentionClaimsForTarget(
                targetKind: 'task',
                targetId: taskId,
              ),
            ).thenAnswer(
              (_) async => [
                _makeAttentionRequest(
                  id: 'attention-canonical',
                  agentId: requesterAgentId,
                  taskId: taskId,
                  categoryId: 'work',
                ),
                _makeAttentionRequest(
                  id: 'attention-duplicate',
                  agentId: requesterAgentId,
                  taskId: taskId,
                  categoryId: 'work',
                ),
              ],
            );

            final result = await withClock(Clock.fixed(now), () {
              return localDispatcher.dispatch(
                TaskAgentToolNames.requestAttention,
                args,
                taskId,
              );
            });

            // The first match is kept; the duplicate is superseded, and no
            // fresh request is written.
            expect(result.success, isTrue);
            expect(result.output, contains('attention-canonical'));

            final captured = verify(
              () => localSyncService.upsertEntity(captureAny()),
            ).captured.cast<AgentDomainEntity>().toList();
            expect(captured, hasLength(1));
            final disposition =
                captured.single as AttentionClaimDispositionEntity;
            expect(disposition.requestId, 'attention-duplicate');
            expect(disposition.status, AttentionClaimStatus.superseded);
          },
        );

        test('resolves an own active attention request', () async {
          when(
            () => localAgentRepository.getAttentionClaimsForTarget(
              targetKind: 'task',
              targetId: taskId,
            ),
          ).thenAnswer(
            (_) async => [
              _makeAttentionRequest(
                id: 'attention-own',
                agentId: requesterAgentId,
                taskId: taskId,
                categoryId: 'work',
              ),
            ],
          );

          final result = await withClock(Clock.fixed(now), () {
            return localDispatcher.dispatch(
              TaskAgentToolNames.resolveAttentionRequest,
              {
                'requestId': 'attention-own',
                'status': 'withdrawn',
                'reason': 'Task no longer needs scheduled calendar time.',
                'nextReviewAt': '2026-05-30T09:00:00.000',
              },
              taskId,
            );
          });

          expect(result.success, isTrue);
          expect(result.output, contains('attention-own'));

          final disposition =
              verify(
                    () => localSyncService.upsertEntity(captureAny()),
                  ).captured.single
                  as AttentionClaimDispositionEntity;
          expect(disposition.agentId, requesterAgentId);
          expect(disposition.requestId, 'attention-own');
          expect(disposition.status, AttentionClaimStatus.withdrawn);
          expect(
            disposition.reason,
            'Task no longer needs scheduled calendar time.',
          );
          expect(disposition.nextReviewAt, DateTime(2026, 5, 30, 9));
          expect(disposition.createdAt, now);
        });

        test('rejects resolving another agent attention request', () async {
          when(
            () => localAgentRepository.getAttentionClaimsForTarget(
              targetKind: 'task',
              targetId: taskId,
            ),
          ).thenAnswer(
            (_) async => [
              _makeAttentionRequest(
                id: 'attention-other',
                agentId: 'project-agent-001',
                taskId: taskId,
                categoryId: 'work',
              ),
            ],
          );

          final result = await localDispatcher.dispatch(
            TaskAgentToolNames.resolveAttentionRequest,
            {
              'requestId': 'attention-other',
              'status': 'withdrawn',
              'reason': 'No longer relevant.',
            },
            taskId,
          );

          expect(result.success, isFalse);
          expect(result.errorMessage, 'Attention request not found');
          verifyNever(() => localSyncService.upsertEntity(any()));
        });

        test('rejects invalid attention request resolution fields', () async {
          final cases = <Map<String, dynamic>, String>{
            {
              'status': 'withdrawn',
              'reason': 'No longer relevant.',
            }: '"requestId" is required.',
            {
              'requestId': 'attention-own',
              'reason': 'No longer relevant.',
            }: '"status" is required.',
            {
              'requestId': 'attention-own',
              'status': 'proposed',
              'reason': 'No longer relevant.',
            }: '"status" must be one of',
            {
              'requestId': 'attention-own',
              'status': 'withdrawn',
            }: '"reason" is required.',
            {
              'requestId': 'attention-own',
              'status': 'deferred',
              'reason': 'Review later.',
              'nextReviewAt': 'later',
            }: '"nextReviewAt" must be a valid ISO-8601 date/time.',
          };

          for (final entry in cases.entries) {
            final result = await localDispatcher.dispatch(
              TaskAgentToolNames.resolveAttentionRequest,
              entry.key,
              taskId,
            );
            expect(result.success, isFalse, reason: entry.value);
            expect(result.output, contains(entry.value), reason: entry.value);
          }
          verifyNever(() => localSyncService.upsertEntity(any()));
        });
      });
    });

    group('dispatch — handlers requiring getIt', () {
      late MockDomainLogger mockLoggingService;

      setUp(() {
        mockLoggingService = MockDomainLogger();

        // Register getIt dependencies needed by internal handlers.
        getIt
          ..registerSingleton<JournalDb>(mockJournalDb)
          ..registerSingleton<DomainLogger>(mockLoggingService);

        when(
          () => mockJournalDb.journalEntityById(taskId),
        ).thenAnswer((_) async => _makeTestTask(taskId));

        // Common stubs for logging service.
        when(
          () => mockLoggingService.log(
            any<LogDomain>(),
            any<String>(),
            subDomain: any(named: 'subDomain'),
          ),
        ).thenReturn(null);
        when(
          () => mockLoggingService.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace>(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
          ),
        ).thenAnswer((_) async {});
      });

      tearDown(() async {
        await getIt.reset();
      });

      test(
        'assign_task_labels delegates to TaskLabelHandler '
        '(no-op when all labels low confidence)',
        () async {
          // Provide labels with low confidence — the parser drops them,
          // resulting in an early no-op success in TaskLabelHandler.handle.
          // This covers the dispatcher's processor/handler creation and
          // result conversion code path.
          final result = await dispatcher.dispatch(
            'assign_task_labels',
            {
              'labels': [
                {'id': 'label-a', 'confidence': 'low'},
              ],
            },
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.output, contains('No valid labels'));
        },
      );

      test(
        'assign_task_labels delegates to TaskLabelHandler '
        '(valid labels assigned)',
        () async {
          // Stub label validation: return label as valid.
          when(
            () => mockJournalDb.getLabelDefinitionById('label-a'),
          ).thenAnswer((_) async => _makeLabelDef('label-a'));
          when(
            () => mockJournalDb.getAllLabelDefinitions(),
          ).thenAnswer((_) async => [_makeLabelDef('label-a')]);
          when(
            () => mockLabelsRepository.assignLabels(
              journalEntityId: any(named: 'journalEntityId'),
              labelIds: any(named: 'labelIds'),
            ),
          ).thenAnswer(
            (call) async => {
              ...call.namedArguments[#labelIds]! as List<String>,
            },
          );

          final result = await dispatcher.dispatch(
            'assign_task_labels',
            {
              'labels': [
                {'id': 'label-a', 'confidence': 'very_high'},
              ],
            },
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.output, contains('assign_task_labels'));
        },
      );

      test(
        'add_multiple_checklist_items delegates to '
        'LottiBatchChecklistHandler',
        () async {
          // The task has no checklists, so the handler creates a new one
          // via AutoChecklistService.autoCreateChecklist.
          // autoCreateChecklist calls checklistRepository.createChecklist.
          when(
            () => mockChecklistRepository.createChecklist(
              taskId: any(named: 'taskId'),
              items: any(named: 'items'),
              title: any(named: 'title'),
            ),
          ).thenAnswer(
            (_) async => (
              checklist: null,
              createdItems: <({String id, String title, bool isChecked})>[],
            ),
          );

          final result = await dispatcher.dispatch(
            'add_multiple_checklist_items',
            {
              'items': [
                {'title': 'Buy milk'},
                {'title': 'Walk the dog'},
              ],
            },
            taskId,
          );

          // Parsing succeeded — the handler returns success even if
          // checklist creation yielded no items (no-op).
          expect(result.success, isTrue);
          expect(result.output, isNotEmpty);
        },
      );

      test(
        'update_checklist_items delegates to '
        'LottiChecklistUpdateHandler',
        () async {
          // Task has no checklists → handler skips all items.
          final result = await dispatcher.dispatch(
            'update_checklist_items',
            {
              'items': [
                {'id': 'item-001', 'isChecked': true},
              ],
            },
            taskId,
          );

          // Parsing succeeded — the handler returns success=true even
          // when all items are skipped (no-op).
          expect(result.success, isTrue);
          expect(result.output, isNotEmpty);
        },
      );

      test(
        'add_multiple_checklist_items surfaces handler parse error for '
        'array-of-strings items',
        () async {
          // The dispatcher's own guard accepts a non-empty list, so the
          // call reaches LottiBatchChecklistHandler.processFunctionCall,
          // which rejects string entries (it expects objects with a title).
          // This exercises the dispatcher's parse-failure branch where the
          // non-null handler error is surfaced verbatim in both output and
          // errorMessage, and no entity is mutated.
          final result = await dispatcher.dispatch(
            'add_multiple_checklist_items',
            {
              'items': ['just a string'],
            },
            taskId,
          );

          expect(result.success, isFalse);
          expect(result.output, contains('must be an object with a title'));
          expect(result.errorMessage, result.output);
          expect(result.mutatedEntityId, isNull);
        },
      );

      test(
        'update_checklist_items surfaces handler parse error for '
        'non-object items',
        () async {
          // The dispatcher guard accepts a non-empty list, so the call
          // reaches LottiChecklistUpdateHandler.processFunctionCall, which
          // rejects a non-object entry. This exercises the dispatcher's
          // parse-failure branch, surfacing the non-null handler error
          // verbatim in both output and errorMessage with no mutation.
          final result = await dispatcher.dispatch(
            'update_checklist_items',
            {
              'items': ['not-an-object'],
            },
            taskId,
          );

          expect(result.success, isFalse);
          expect(
            result.output,
            contains('Item at index 0 is not an object'),
          );
          expect(result.errorMessage, result.output);
          expect(result.mutatedEntityId, isNull);
        },
      );

      test(
        'add_checklist_item wraps as single-element batch',
        () async {
          when(
            () => mockChecklistRepository.createChecklist(
              taskId: any(named: 'taskId'),
              items: any(named: 'items'),
              title: any(named: 'title'),
            ),
          ).thenAnswer(
            (_) async => (
              checklist: null,
              createdItems: <({String id, String title, bool isChecked})>[],
            ),
          );

          final result = await dispatcher.dispatch(
            'add_checklist_item',
            {'title': 'Single item'},
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.output, isNotEmpty);
        },
      );

      test(
        'update_checklist_item wraps as single-element batch',
        () async {
          final result = await dispatcher.dispatch(
            'update_checklist_item',
            {'id': 'item-001', 'isChecked': true},
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.output, isNotEmpty);
        },
      );

      test(
        'assign_task_label wraps as single-element labels array',
        () async {
          final labelDef = _makeLabelDef('label-bug');
          when(
            () => mockJournalDb.getLabelDefinitionById('label-bug'),
          ).thenAnswer((_) async => labelDef);

          when(
            () => mockLabelsRepository.assignLabels(
              journalEntityId: any(named: 'journalEntityId'),
              labelIds: any(named: 'labelIds'),
            ),
          ).thenAnswer(
            (call) async => {
              ...call.namedArguments[#labelIds]! as List<String>,
            },
          );

          final result = await dispatcher.dispatch(
            'assign_task_label',
            {'id': 'label-bug', 'confidence': 'high'},
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.output, isNotEmpty);
        },
      );

      test(
        'create_follow_up_task delegates to FollowUpTaskHandler',
        () async {
          final newTask = _makeTestTask('new-task-001');

          // FollowUpTaskHandler needs a source task to inherit category.
          when(
            () => mockPersistenceLogic.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              categoryId: any(named: 'categoryId'),
            ),
          ).thenAnswer((_) async => newTask);

          // Stub verify-lookup after task creation.
          when(
            () => mockJournalDb.journalEntityById('new-task-001'),
          ).thenAnswer((_) async => newTask);

          when(
            () => mockPersistenceLogic.createLink(
              fromId: any(named: 'fromId'),
              toId: any(named: 'toId'),
            ),
          ).thenAnswer((_) async => true);

          final result = await dispatcher.dispatch(
            'create_follow_up_task',
            {'title': 'Follow-Up Task'},
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.output, contains('Follow-Up Task'));
          expect(result.mutatedEntityId, 'new-task-001');

          // The created task carries the requested title (trimmed) and the
          // source task is linked to the new one.
          final capturedData =
              verify(
                    () => mockPersistenceLogic.createTaskEntry(
                      data: captureAny(named: 'data'),
                      entryText: any(named: 'entryText'),
                      categoryId: any(named: 'categoryId'),
                    ),
                  ).captured.single
                  as TaskData;
          expect(capturedData.title, 'Follow-Up Task');
          expect(capturedData.priority, TaskPriority.p2Medium);
          verify(
            () => mockPersistenceLogic.createLink(
              fromId: taskId,
              toId: 'new-task-001',
            ),
          ).called(1);
        },
      );

      test(
        'link_task delegates to TaskLinkHandler and writes the canonical '
        'edge',
        () async {
          final targetTask = _makeTestTask('target-task-001');

          when(
            () => mockJournalDb.journalEntityById('target-task-001'),
          ).thenAnswer((_) async => targetTask);
          when(
            () => mockJournalDb.typedLinksForTaskIds(
              any(),
              types: any(named: 'types'),
            ),
          ).thenAnswer((_) async => []);
          when(
            () => mockPersistenceLogic.createLink(
              fromId: any(named: 'fromId'),
              toId: any(named: 'toId'),
              linkType: any(named: 'linkType'),
            ),
          ).thenAnswer((_) async => true);

          final result = await dispatcher.dispatch(
            'link_task',
            {'relation': 'is_blocked_by', 'targetTaskId': 'target-task-001'},
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.output, contains('is blocked by'));
          expect(result.mutatedEntityId, 'target-task-001');
          // Inverse phrase: the target is the blocker, so it is fromId.
          verify(
            () => mockPersistenceLogic.createLink(
              fromId: 'target-task-001',
              toId: taskId,
              linkType: EntryLinkType.blocks,
            ),
          ).called(1);
        },
      );

      test(
        'create_follow_up_task rejects a missing title without persisting',
        () async {
          final result = await dispatcher.dispatch(
            'create_follow_up_task',
            {'description': 'no title given'},
            taskId,
          );

          expect(result.success, isFalse);
          expect(result.output, contains('"title" must be a non-empty'));
          verifyNever(
            () => mockPersistenceLogic.createTaskEntry(
              data: any(named: 'data'),
              entryText: any(named: 'entryText'),
              categoryId: any(named: 'categoryId'),
            ),
          );
        },
      );

      test(
        'create_time_entry delegates to TimeEntryHandler',
        () async {
          // Dispatcher does a top-level task lookup before routing.
          when(
            () => mockJournalDb.journalEntityById(taskId),
          ).thenAnswer((_) async => _makeTestTask(taskId));

          // Missing summary causes TimeEntryHandler to return early,
          // proving the dispatch route reaches the handler.
          final result = await dispatcher.dispatch(
            'create_time_entry',
            {'startTime': '2026-03-17T14:00:00'},
            taskId,
          );

          expect(result.success, isFalse);
          expect(result.errorMessage, 'Missing, empty, or too-long summary');
        },
      );

      test(
        'a persisted update_running_timer proposal applies as a text update '
        'even though no timer runs on the confirming device',
        () async {
          // The bug this pins: a suggestion written while the timer ran on
          // one device failed with "No active timer" when confirmed on a
          // device (or after a restart) where it was not running.
          const timerId = 'timer-xyz';
          // Synced from the device the timer runs on: started, and as far as
          // this device knows, ended at the same moment.
          final started = DateTime(2024, 3, 15, 14, 10);
          final entry = _makeJournalEntry(timerId).copyWith(
            meta: _makeJournalEntry(
              timerId,
            ).meta.copyWith(dateFrom: started, dateTo: started),
          );
          when(
            () => mockJournalDb.journalEntityById(taskId),
          ).thenAnswer((_) async => _makeTestTask(taskId));
          when(
            () => mockJournalDb.journalEntityById(timerId),
          ).thenAnswer((_) async => entry);
          when(
            () => mockJournalDb.getLinkedEntities(taskId),
          ).thenAnswer((_) async => [entry]);
          when(() => mockTimeService.getCurrent()).thenReturn(null);
          when(
            () => mockPersistenceLogic.updateJournalEntry(
              journalEntityId: any(named: 'journalEntityId'),
              entryText: any(named: 'entryText'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
            ),
          ).thenAnswer((_) async => true);

          final result = await dispatcher.dispatch(
            'update_running_timer',
            {'timerId': timerId, 'summary': 'Refined description'},
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.mutatedEntityId, timerId);
          verify(
            () => mockPersistenceLogic.updateJournalEntry(
              journalEntityId: timerId,
              entryText: const EntryText(
                plainText: 'Refined description [generated]',
              ),
            ),
          ).called(1);
        },
      );

      test(
        'update_time_entry delegates to TimeEntryUpdateHandler',
        () async {
          const entryId = 'entry-xyz';
          final entry = _makeJournalEntry(entryId);
          when(
            () => mockJournalDb.journalEntityById(taskId),
          ).thenAnswer((_) async => _makeTestTask(taskId));
          when(
            () => mockJournalDb.journalEntityById(entryId),
          ).thenAnswer((_) async => entry);
          when(
            () => mockJournalDb.getLinkedEntities(taskId),
          ).thenAnswer((_) async => [entry]);
          when(() => mockTimeService.getCurrent()).thenReturn(null);
          when(
            () => mockPersistenceLogic.updateJournalEntry(
              journalEntityId: any(named: 'journalEntityId'),
              entryText: any(named: 'entryText'),
              dateFrom: any(named: 'dateFrom'),
              dateTo: any(named: 'dateTo'),
            ),
          ).thenAnswer((_) async => true);

          final result = await dispatcher.dispatch(
            'update_time_entry',
            {'entryId': entryId, 'summary': 'Updated notes'},
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.mutatedEntityId, entryId);
        },
      );

      test(
        'migrate_checklist_item delegates to ChecklistMigrationHandler',
        () async {
          // The handler needs the checklist item, source task, and target task.
          // Since the task has no checklists and item won't be found, it
          // will fail at the item lookup step — but this proves dispatch
          // routing works.
          when(
            () => mockJournalDb.journalEntityById('item-x'),
          ).thenAnswer((_) async => null);

          final result = await dispatcher.dispatch(
            'migrate_checklist_item',
            {
              'id': 'item-x',
              'title': 'Migrate me',
              'targetTaskId': 'target-001',
            },
            taskId,
          );

          // Handler returns failure because item is not found.
          expect(result.success, isFalse);
          expect(result.output, contains('checklist item item-x not found'));
        },
      );

      test(
        'migrate_checklist_items (plural) routes to the same migration '
        'handler',
        () async {
          when(
            () => mockJournalDb.journalEntityById('item-y'),
          ).thenAnswer((_) async => null);

          final result = await dispatcher.dispatch(
            'migrate_checklist_items',
            {'id': 'item-y', 'targetTaskId': 'target-001'},
            taskId,
          );

          expect(result.success, isFalse);
          expect(result.output, contains('checklist item item-y not found'));
        },
      );

      test(
        'migrate_checklist_item skips an already-archived item idempotently',
        () async {
          // Replayed migrations must not fail or double-migrate: the
          // handler reports success without touching the checklists.
          when(
            () => mockJournalDb.journalEntityById('item-archived'),
          ).thenAnswer(
            (_) async => _makeChecklistItem('item-archived', isArchived: true),
          );

          final result = await dispatcher.dispatch(
            'migrate_checklist_item',
            {'id': 'item-archived', 'targetTaskId': 'target-001'},
            taskId,
          );

          expect(result.success, isTrue);
          expect(result.output, contains('already archived'));
          expect(result.mutatedEntityId, isNull);
        },
      );
    });
  });
}

/// Creates a minimal [ChecklistItem] entity for migration tests.
ChecklistItem _makeChecklistItem(String id, {bool isArchived = false}) {
  return ChecklistItem(
    meta: Metadata(
      id: id,
      dateFrom: DateTime(2024, 3, 15),
      dateTo: DateTime(2024, 3, 15),
      createdAt: DateTime(2024, 3, 15),
      updatedAt: DateTime(2024, 3, 15),
    ),
    data: ChecklistItemData(
      title: 'Item $id',
      isChecked: false,
      linkedChecklists: const ['checklist-001'],
      isArchived: isArchived,
    ),
  );
}

JournalEntry _makeJournalEntry(String id) {
  return JournalEntry(
    meta: Metadata(
      id: id,
      dateFrom: DateTime(2024, 3, 15, 10),
      dateTo: DateTime(2024, 3, 15, 11),
      createdAt: DateTime(2024, 3, 15, 10),
      updatedAt: DateTime(2024, 3, 15, 10),
    ),
  );
}

/// Creates a minimal [LabelDefinition] for testing.
LabelDefinition _makeLabelDef(String id) {
  return LabelDefinition(
    id: id,
    createdAt: DateTime(2024, 3, 15),
    updatedAt: DateTime(2024, 3, 15),
    name: 'Label $id',
    color: '#FF0000',
    vectorClock: null,
  );
}

/// Creates a minimal [Task] entity for testing dispatch.
Task _makeTestTask(
  String id, {
  String title = 'Test Task',
  String? categoryId,
}) {
  return Task(
    meta: Metadata(
      id: id,
      dateFrom: DateTime(2024, 3, 15),
      dateTo: DateTime(2024, 3, 15),
      createdAt: DateTime(2024, 3, 15),
      updatedAt: DateTime(2024, 3, 15),
      categoryId: categoryId,
    ),
    data: TaskData(
      status: TaskStatus.open(
        id: id,
        createdAt: DateTime(2024, 3, 15),
        utcOffset: 0,
      ),
      dateFrom: DateTime(2024, 3, 15),
      dateTo: DateTime(2024, 3, 15),
      statusHistory: [],
      title: title,
    ),
  );
}

AttentionRequestEntity _makeAttentionRequest({
  required String id,
  required String agentId,
  required String taskId,
  required String categoryId,
  int requestedMinutes = 90,
}) {
  return AgentDomainEntity.attentionRequest(
    id: id,
    agentId: agentId,
    kind: AttentionRequestKind.task,
    title: 'Finish tax packet',
    categoryId: categoryId,
    requestedMinutes: requestedMinutes,
    impact: 5,
    urgency: 4,
    energyFit: AttentionEnergyFit.high,
    evidenceRefs: [
      AttentionEvidenceRef(
        kind: AttentionEvidenceKind.task,
        id: taskId,
        label: 'Test Task',
      ),
    ],
    scopeKind: AttentionClaimScopeKind.dateRange,
    earliestStart: DateTime(2026, 5, 27, 9),
    latestEnd: DateTime(2026, 5, 28, 17),
    deadline: DateTime(2026, 5, 29, 12),
    targetId: taskId,
    targetKind: 'task',
    rationale: 'Due soon and still needs a focused block.',
    createdAt: DateTime(2026, 5, 26, 8),
    vectorClock: null,
  ) as AttentionRequestEntity;
}

/// Records each link and answers with [answer].
class _FakePullRequestLinks implements PullRequestLinkSource {
  PullRequestLinkConfirmation answer = const PullRequestLinkSucceeded();
  final linked = <(String, String, String, int)>[];

  @override
  Future<bool> canListFor(String taskId) async => true;

  @override
  Future<UnlinkedPullRequestsResult> unlinkedFor(String taskId) =>
      throw UnimplementedError();

  @override
  Future<PullRequestLinkConfirmation> link({
    required String taskId,
    required String owner,
    required String repo,
    required int number,
  }) async {
    linked.add((taskId, owner, repo, number));
    return answer;
  }
}
