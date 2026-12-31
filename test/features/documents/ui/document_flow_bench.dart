import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_enums.dart';
import 'package:lotti/classes/ai_consumption/ai_consumption_event.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/agents/query/query_chat_controller.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/query/document_chat_slots.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_editing.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_chat_slots.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../test_helper.dart';
import '../../agents/query/query_test_utils.dart';
import '../../agents/test_data/change_set_factories.dart';
import '../../agents/test_data/entity_factories.dart';
import '../../agents/ui/evolution/widgets/evolution_recorder_test_utils.dart';
import '../../ai/test_utils.dart';
import '../../ai_consumption/test_utils.dart';

/// What was asked of the task's chat, instead of asking a model.
class RecordingChatController extends QueryChatController {
  new(super.key, this.bench);

  final DocumentFlowBench bench;

  @override
  Future<String?> aboutDocument(
    String documentId, {
    required String title,
  }) async {
    bench.calls.add('about $documentId');
    select('chat');
    return 'chat';
  }

  @override
  Future<void> aboutTask({required String title}) async =>
      bench.calls.add('task');

  @override
  Future<void> startDocument({required String title}) async =>
      bench.calls.add('start $title');

  @override
  Future<void> discuss(
    ChangeItem item, {
    required String title,
    required String message,
  }) async => bench.calls.add('discuss $title');

  @override
  Future<void> send(String id, {String? retryQuestionId, String? text}) async {
    bench.calls.add('send $text');
    _status(id, QueryTurnStatus.running);
    final status = await bench.answer();
    _status(id, status);
  }

  @override
  void cancel(String id) => bench.calls.add('cancel $id');

  void _status(String id, QueryTurnStatus status) => state = QueryChatSession(
    selectedId: state.selectedId,
    chats: {
      ...state.chats,
      id: state.local(id).copyWith(status: status, requestQuestionId: 'e1'),
    },
  );
}

/// A task with a letter written by a model and a note written by hand, held in
/// memory: what the page, the section and the chat do to them can be seen.
class DocumentFlowBench extends ChangeNotifier {
  new({
    this.showsSection = false,
    this.suggests = false,
    this.hasDocuments = true,
    this.isChatOpen = false,
    this.hasAgent = true,
    this.chat = const [],
    this.actionStatus,
    bool isChanged = false,
  }) {
    _stub();
    if (!hasDocuments) return;
    versions['letter'] = [_letter, if (isChanged) _letterChanged];
    versions['note'] = [_note];
    titles['letter'] = 'Letter to the keeper';
    titles['note'] = 'Fish order for the week';
  }

  static const taskId = 'task-1';
  static const TaskDocumentKey letterKey = (
    taskId: taskId,
    documentId: 'letter',
  );
  static const scope = QueryScope(kind: QueryScopeKind.task, id: taskId);
  static const QueryChatKey chatKey = (agentId: 'agent', scope: scope);

  final bool showsSection;
  final bool suggests;
  final bool hasDocuments;
  final bool isChatOpen;
  final bool hasAgent;
  final List<QueryChatEventData> chat;

  /// How far the last answer's one action has come.
  final ChangeItemStatus? actionStatus;

  final versions = <String, List<TaskDocumentVersionEntry>>{};
  final titles = <String, String>{};

  /// What was asked of the chat, in order.
  final calls = <String>[];

  /// When set, reading who answers in the task's chat fails with it.
  Exception? agentError;

  /// What the chat comes back with once something was sent.
  Future<QueryTurnStatus> Function() answer = () async => QueryTurnStatus.idle;

  final repository = MockTaskDocumentRepository();
  final navService = MockNavService();
  final settings = MockSettingsDb();
  final actions = MockQueryChatActionService();
  final openDocument = ValueNotifier<({String taskId, String documentId})?>(
    null,
  );

  static final TaskDocumentVersionEntry _letter = _by(
    taskDocumentVersionEntry(
      id: 'letter-1',
      documentId: 'letter',
      author: TaskDocumentAuthor.agent,
      markdown:
          'Dear keeper,\n\n'
          'the heater under the north floe has been off since Tuesday. By '
          'morning the water is at 2\u00a0°C.\n\n'
          '## What we ask for\n\n'
          '- A new thermostat before the weekend\n'
          '- **One** spare heater for the nursery\n\n'
          '> [!question] Who lets the electrician in, you or the night '
          'watch?\n\n'
          'Warm regards from the whole colony.',
    ),
    'mistral-large-4',
  );

  static final TaskDocumentVersionEntry _letterChanged = _by(
    taskDocumentVersionEntry(
      number: 2,
      id: 'letter-2',
      documentId: 'letter',
      author: TaskDocumentAuthor.agent,
      baseVersionId: 'letter-1',
      changeSummary: 'It now asks for two spare heaters, by Friday.',
      writtenSecond: 90 * 60,
      markdown: _letter.data.markdown.replaceFirst(
        '**One** spare heater for the nursery',
        '**Two** spare heaters for the nursery by Friday',
      ),
    ),
    'qwen-local',
    effectKey: 'query-chat:e1:actions:0',
  );

  static final TaskDocumentVersionEntry _note = taskDocumentVersionEntry(
    id: 'note-1',
    documentId: 'note',
    markdown: 'Four crates of herring, two of squid.',
  );

  static TaskDocumentVersionEntry _by(
    TaskDocumentVersionEntry version,
    String modelId, {
    String? effectKey,
  }) => version.copyWith(
    data: version.data.copyWith(modelId: modelId, changeEffectKey: effectKey),
  );

  static const _proposal = ChangeItem(
    toolName: TaskAgentToolNames.proposeDocument,
    args: {
      'newTitle': 'Letter to the keeper',
      'request':
          'A short, friendly letter: the heater under the north floe has been '
          'off since Tuesday, we need a thermostat before the weekend.',
      'skillId': documentSkillGeneralId,
      'openQuestions': ['Who lets the electrician in?'],
    },
    humanSummary: 'Write “Letter to the keeper”',
  );

  static const _created = QueryChatEventData.created(
    scope: scope,
    title: 'A letter to the keeper about the heater',
    discusses: QueryChatHistory.newDocument,
  );

  static const asked = <QueryChatEventData>[
    _created,
    QueryChatEventData.question(
      text: 'A letter to the keeper about the heater',
    ),
    QueryChatEventData.answer(
      questionId: 'e1',
      text: 'Do you want it repaired, or replaced before the weekend?',
      coverage: QueryCoverage(),
      clarification: QueryClarification(
        options: ['Repaired', 'Replaced'],
        forDocument: true,
      ),
    ),
    QueryChatEventData.read(throughEventId: 'e2'),
  ];

  static const proposed = <QueryChatEventData>[
    _created,
    QueryChatEventData.question(
      text: 'A letter to the keeper about the heater',
    ),
    QueryChatEventData.answer(
      questionId: 'e1',
      text: 'I would write this.',
      coverage: QueryCoverage(),
      proposedActions: [_proposal],
    ),
    QueryChatEventData.read(throughEventId: 'e2'),
  ];

  static final changed = <QueryChatEventData>[
    const QueryChatEventData.created(
      scope: scope,
      title: 'Letter to the keeper',
      documentId: 'letter',
    ),
    const QueryChatEventData.question(
      text:
          '“One spare heater for the nursery”\n'
          'Make that two, by Friday',
    ),
    const QueryChatEventData.answer(
      questionId: 'e1',
      text: 'It now asks for two spare heaters, by Friday.',
      coverage: QueryCoverage(),
      proposedActions: [
        ChangeItem(
          toolName: TaskAgentToolNames.writeDocumentVersion,
          args: {
            'documentId': 'letter',
            'markdown': 'x',
            'changeSummary': 'It now asks for two spare heaters, by Friday.',
          },
          humanSummary: 'Change “Letter to the keeper”',
        ),
      ],
    ),
    const QueryChatEventData.read(throughEventId: 'e2'),
  ];

  TaskDocumentEntry? document(String id) => versions.containsKey(id)
      ? taskDocumentEntry(
          clock: {'a': versions[id]!.length},
          id: id,
          title: titles[id]!,
          current: versions[id]!.lastOrNull?.ref,
        )
      : null;

  TaskDocumentVersionEntry? _version(String? id) => versions.values
      .expand((all) => all)
      .where((version) => version.id == id)
      .firstOrNull;

  /// Writes the next version of [documentId], as whoever [author] is.
  TaskDocumentVersionEntry write(
    String documentId,
    String markdown, {
    TaskDocumentAuthor author = TaskDocumentAuthor.user,
    String? title,
    String? changeSummary,
    String? restoredFrom,
    String question = 'e1',
  }) {
    final before = versions[documentId]!;
    var version = taskDocumentVersionEntry(
      number: before.length + 1,
      id: '$documentId-${before.length + 1}',
      documentId: documentId,
      author: author,
      baseVersionId: before.lastOrNull?.id,
      changeSummary: changeSummary,
      writtenSecond: 100 * 60 + before.length,
      markdown: markdown,
    );
    version = version.copyWith(
      data: version.data.copyWith(
        title: title,
        restoredFromVersionId: restoredFrom,
        modelId: author == TaskDocumentAuthor.agent ? 'mistral-large-4' : null,
        changeEffectKey: author == TaskDocumentAuthor.agent
            ? 'query-chat:$question:actions:${before.length}'
            : null,
      ),
    );
    versions[documentId] = [...before, version];
    if (title != null) titles[documentId] = title;
    notifyListeners();
    return version;
  }

  void _stub() {
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(() => navService.desktopTaskDocument).thenReturn(openDocument);
    when(() => repository.document(any())).thenAnswer(
      (call) async => document(call.positionalArguments.first as String),
    );
    when(() => repository.version(any())).thenAnswer(
      (call) async => _version(call.positionalArguments.first as String),
    );
    when(() => repository.versions(any())).thenAnswer(
      (call) async => [
        ...?versions[call.positionalArguments.first as String]?.reversed,
      ],
    );
    when(() => repository.currentVersion(any())).thenAnswer(
      (call) async => _version(
        (call.positionalArguments.first as TaskDocumentEntry).data.current?.id,
      ),
    );
    when(() => repository.delete(any())).thenAnswer((call) async {
      versions.remove(call.positionalArguments.first);
      notifyListeners();
      return true;
    });
    when(() => repository.rename(any(), any())).thenAnswer((call) async {
      final id = call.positionalArguments.first as String;
      write(
        id,
        versions[id]!.last.data.markdown,
        title: call.positionalArguments.last as String,
      );
      return TaskDocumentWriteStatus.written;
    });
    when(
      () => repository.create(
        taskId: any(named: 'taskId'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((call) async {
      versions['new'] = [];
      titles['new'] = call.namedArguments[#title] as String;
      notifyListeners();
      return document('new');
    });
    when(
      () => repository.restore(
        versionId: any(named: 'versionId'),
        baseVersionId: any(named: 'baseVersionId'),
      ),
    ).thenAnswer((call) async {
      final from = _version(call.namedArguments[#versionId] as String)!;
      final id = from.data.documentId;
      if (versions[id]!.last.id != call.namedArguments[#baseVersionId]) {
        return (status: TaskDocumentWriteStatus.stale, version: null);
      }
      return (
        status: TaskDocumentWriteStatus.written,
        version: write(id, from.data.markdown, restoredFrom: from.id),
      );
    });
    when(
      () => repository.writeVersion(
        documentId: any(named: 'documentId'),
        markdown: any(named: 'markdown'),
        author: TaskDocumentAuthor.user,
        baseVersionId: any(named: 'baseVersionId'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((call) async {
      final id = call.namedArguments[#documentId] as String;
      if (versions[id] == null) {
        return (status: TaskDocumentWriteStatus.missing, version: null);
      }
      if (versions[id]!.lastOrNull?.id != call.namedArguments[#baseVersionId]) {
        return (status: TaskDocumentWriteStatus.stale, version: null);
      }
      return (
        status: TaskDocumentWriteStatus.written,
        version: write(
          id,
          call.namedArguments[#markdown] as String,
          title: call.namedArguments[#title] as String?,
        ),
      );
    });
  }

  static final AiConfigInferenceProvider _mistral =
      AiTestDataFactory.createTestProvider(
        id: 'p-mistral',
        name: 'Mistral',
        type: InferenceProviderType.mistral,
      );
  static final AiConfigInferenceProvider _ollama =
      AiTestDataFactory.createTestProvider(
        id: 'p-ollama',
        name: 'Ollama',
        baseUrl: 'http://localhost:11434',
        type: InferenceProviderType.ollama,
      );

  static AiConfigModel _model(String id, String name, String providerId) =>
      AiConfig.model(
        id: id,
        name: name,
        providerModelId: id,
        inferenceProviderId: providerId,
        createdAt: taskDocFixtureEpoch,
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: true,
      ) as AiConfigModel;

  static final AiConfigModel _large = _model(
    'mistral-large-4',
    'Mistral Large 4',
    'p-mistral',
  );
  static final List<AiConfigModel> _models = [
    _large,
    _model('mistral-medium-4', 'Mistral Medium 4', 'p-mistral'),
    _model('qwen-local', 'Qwen 4 12B', 'p-ollama'),
  ];

  static final _profile = AiConfig.inferenceProfile(
    id: 'profile-1',
    name: 'Penguin profile',
    createdAt: taskDocFixtureEpoch,
    thinkingModelId: 'mistral-large-4',
    thinkingHighEndModelId: 'mistral-large-4',
  );

  MockAiConfigRepository _aiConfig() {
    final config = MockAiConfigRepository();
    when(() => config.getConfigById(any())).thenAnswer((call) async {
      final id = call.positionalArguments.first;
      return <AiConfig>[
        ..._models,
        _mistral,
        _ollama,
        _profile,
      ].where((it) => it.id == id).firstOrNull;
    });
    when(
      () => config.watchConfigsByType(AiConfigType.model),
    ).thenAnswer((_) => Stream.value(_models));
    when(
      () => config.watchConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer((_) => Stream.value([_mistral, _ollama]));
    return config;
  }

  static MockConsumptionRepository _consumption() {
    final repository = MockConsumptionRepository();
    when(() => repository.getAttributionForArtifact(any())).thenAnswer(
      (_) async => makeAiWorkAttribution(attributionId: 'written'),
    );
    when(() => repository.interactionsForAttribution('written')).thenAnswer(
      (_) async => [
        AiConsumptionEvent(
          id: 'call',
          createdAt: taskDocFixtureEpoch,
          providerType: InferenceProviderType.mistral,
          responseType: AiConsumptionResponseType.textGeneration,
          vectorClock: null,
          providerModelId: 'mistral-large-4',
        ),
      ],
    );
    return repository;
  }

  T _live<T>(Ref ref, T Function() read) {
    addListener(ref.invalidateSelf);
    ref.onDispose(() => removeListener(ref.invalidateSelf));
    return read();
  }

  List<Override> overrides() {
    final category = categoryMindfulness.copyWith(name: 'Penguin Parade');
    final task = testTask.copyWith(
      meta: testTask.meta.copyWith(id: taskId, categoryId: category.id),
      data: testTask.data.copyWith(title: 'Get the north floe warm again'),
    );
    final projection = QueryChatProjection([
      for (final (index, data) in chat.indexed)
        AgentQueryChatEventEntity(
          id: 'e$index',
          agentId: 'agent',
          chatId: 'chat',
          data: data,
          createdAt: taskDocFixtureEpoch.add(Duration(minutes: 90 + index)),
          vectorClock: null,
        ),
    ]);
    final access = QueryAccessSnapshot(
      showPrivate: false,
      categories: {category.id: category},
      entries: {taskId: task},
    );
    final lastActions = chat
        .whereType<QueryChatAnswer>()
        .lastOrNull
        ?.proposedActions;
    return [
      taskDocumentRepositoryProvider.overrideWithValue(repository),
      navServiceProvider.overrideWithValue(navService),
      journalDbProvider.overrideWithValue(MockJournalDb()),
      settingsDbProvider.overrideWithValue(settings),
      consumptionRepositoryProvider.overrideWithValue(_consumption()),
      aiConfigRepositoryProvider.overrideWithValue(_aiConfig()),
      taskDocumentsEnabledProvider.overrideWithValue(true),
      taskDocumentsProvider(taskId).overrideWith(
        (ref) => _live(
          ref,
          () => [
            for (final id in versions.keys) document(id)!,
          ],
        ),
      ),
      taskDocumentProvider.overrideWith(
        (ref, key) => _live(ref, () => document(key.documentId)),
      ),
      taskDocumentGoneProvider.overrideWith(
        (ref, key) => _live(ref, () => !versions.containsKey(key.documentId)),
      ),
      documentChatSlotsProvider.overrideWithValue(
        const TaskDocumentChatSlots(),
      ),
      taskDocumentSourceProvider.overrideWithValue(null),
      taskDocumentImagesProvider(taskId).overrideWith((ref) async => const []),
      documentSkillsProvider.overrideWith(
        (ref) => Stream.value([
          for (final id in [
            documentSkillGeneralId,
            skillPromptGenId,
            documentSkillMeetingSummaryId,
          ])
            if (findDocumentSkillDefault(id) case final skill?)
              DocumentSkill(skill: skill, defaultSkill: skill),
        ]),
      ),
      subjectProfileIdProvider.overrideWith((ref, id) async => 'profile-1'),
      proposedDocumentOutcomeUnknownProvider.overrideWith(
        (ref, key) => Future.syncValue(false),
      ),
      proposedDocumentDraftSavedProvider.overrideWith(
        (ref, key) => Future.syncValue(false),
      ),
      unifiedSuggestionListProvider(taskId).overrideWith((ref) async {
        final changeSet = makeTestChangeSet(
          id: 'cs-doc',
          agentId: 'agent',
          taskId: taskId,
          items: const [_proposal],
        );
        return UnifiedSuggestionList(
          open: [
            if (suggests)
              PendingSuggestion(
                changeSet: changeSet,
                itemIndex: 0,
                item: _proposal,
                fingerprint: 'fp-doc',
              ),
          ],
          activity: const [],
        );
      }),
      queryChatEnabledProvider.overrideWithValue(true),
      queryChatTargetProvider(scope).overrideWith(
        (ref) async => switch (agentError) {
          final error? => throw error,
          null => QueryChatTarget(
            scope: scope,
            label: task.data.title,
            agent: hasAgent
                ? makeTestIdentity(
                    id: 'agent',
                    agentId: 'agent',
                    displayName: 'Task Laura',
                  )
                : null,
            categoryId: category.id,
            categoryLabel: category.name,
          ),
        },
      ),
      queryChatControllerProvider(
        chatKey,
      ).overrideWith(() => RecordingChatController(chatKey, this)),
      queryChatStoreProvider.overrideWithValue(MockQueryChatStore()),
      querySourceAccessProvider.overrideWithValue(
        QueryTestBench().crawler.access,
      ),
      queryProfileProvider(chatKey).overrideWith(
        (ref) async => ResolvedProfile(
          thinkingModelId: 'mistral-large-4',
          thinkingProvider: _mistral,
          thinkingModel: _large,
        ),
      ),
      queryChatDataProvider(chatKey).overrideWith(
        (ref) => Stream.value(
          QueryChatData(projection: projection, access: access),
        ),
      ),
      queryChatActionServiceProvider.overrideWithValue(actions),
      proposedDocumentDraftsProvider.overrideWithValue(
        MockProposedDocumentDrafts(),
      ),
      proposedDocumentRecoveryProvider.overrideWith(
        (ref, key) async => ProposedDocumentRecovery.none,
      ),
      queryActionChangeSetProvider.overrideWith(
        (ref, key) => Stream.value(
          actionStatus == null || lastActions == null
              ? null
              : makeTestChangeSet(
                  id: 'query-chat:${key.questionId}:actions',
                  agentId: 'agent',
                  taskId: taskId,
                  status: actionStatus == ChangeItemStatus.pending
                      ? ChangeSetStatus.pending
                      : ChangeSetStatus.resolved,
                  items: [
                    for (final item in lastActions)
                      item.copyWith(status: actionStatus!),
                  ],
                ),
        ),
      ),
      chatRecorderControllerProvider.overrideWith(
        TranscriptEmittingController.new,
      ),
    ];
  }

  Widget build({
    ThemeData? theme,
    Size size = const Size(402, 874),
    List<Override> extra = const [],
  }) {
    if (!hasDocuments) _stub();
    return RiverpodWidgetTestBench(
      theme: theme,
      mediaQueryData: MediaQueryData(size: size),
      surfaceConstraints: BoxConstraints.tight(size),
      overrides: [...overrides(), ...extra],
      child: Consumer(
        builder: (context, ref, _) {
          if (isChatOpen && !_hasOpened) {
            _hasOpened = true;
            Future.microtask(
              () => ref.read(queryPaneOpenProvider(scope).notifier).open = true,
            );
          }
          return showsSection
              ? QueryCompanion(
                  scope: scope,
                  entryViewBuilder: (_) => const SizedBox.shrink(),
                  child: Scaffold(
                    body: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 730),
                          child: const TaskDocumentsSection(taskId: taskId),
                        ),
                      ),
                    ),
                  ),
                )
              : const TaskDocumentPage(taskId: taskId, documentId: 'letter');
        },
      ),
    );
  }

  bool _hasOpened = false;

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(Navigator, skipOffstage: false).first),
  );

  /// Marks the last change in the letter, as following it from the chat does.
  void showChange(WidgetTester tester) =>
      container(tester).read(documentChangeShownProvider.notifier).show((
        taskId: taskId,
        documentId: 'letter',
        versionId: versions['letter']!.last.id,
      ));
}
