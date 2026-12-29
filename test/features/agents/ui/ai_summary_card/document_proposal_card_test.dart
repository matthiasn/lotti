import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/query/query_chat_controller.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_proposal_card.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_writing_controls.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/ui/image_generation/reference_image_selection_widget.dart';
import 'package:lotti/features/ai/ui/inference_profile_thinking_level_field.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/widgets/settings/settings_picker_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../ai/test_utils.dart';
import '../../fake_task_document_source.dart';
import '../../query/query_test_utils.dart';
import '../../test_data/change_set_factories.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final meeting = findDocumentSkillDefault(documentSkillMeetingSummaryId)!;
  final prompt = findDocumentSkillDefault(skillPromptGenId)!;
  final skills = [
    DocumentSkill(skill: meeting, defaultSkill: meeting),
    DocumentSkill(skill: prompt, defaultSkill: prompt),
  ];
  AiConfig model(String id, String name, {String provider = 'p1'}) =>
      AiConfig.model(
        id: id,
        name: name,
        providerModelId: id,
        inferenceProviderId: provider,
        createdAt: DateTime(2026, 12, 13),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: true,
      );
  final writer = model('m-writer', 'Writer Pro');
  final vision = AiConfig.model(
    id: 'm-vision',
    name: 'Lens Pro',
    providerModelId: 'm-vision',
    inferenceProviderId: 'p1',
    createdAt: DateTime(2026, 12, 13),
    inputModalities: const [Modality.text, Modality.image],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
  );
  final poet = model('m-poet', 'Poet Max');
  final llama = model('m-local', 'Igloo Llama', provider: 'p-local');
  final remote = model('m-remote', 'Floe Llama', provider: 'p-remote');
  final remoteOllama = AiTestDataFactory.createTestProvider(
    id: 'p-remote',
    name: 'Floe Ollama',
    type: InferenceProviderType.ollama,
    baseUrl: 'http://floe.lan:11434',
  );
  final cloud = AiTestDataFactory.createTestProvider(
    id: 'p1',
    name: 'Penguin Cloud',
  );
  final local = AiTestDataFactory.createTestProvider(
    id: 'p-local',
    name: 'Igloo Ollama',
    type: InferenceProviderType.ollama,
    baseUrl: 'http://localhost:11434',
  );
  final profile = AiConfig.inferenceProfile(
    id: 'profile-1',
    name: 'Penguin profile',
    createdAt: DateTime(2026, 12, 13),
    thinkingModelId: 'm-fast',
    thinkingHighEndModelId: 'm-writer',
  );

  late MockChangeSetConfirmationService service;
  late MockAiConfigRepository repository;

  setUp(() {
    service = MockChangeSetConfirmationService();
    repository = MockAiConfigRepository();
    when(
      () => service.confirmItem(any(), any(), choices: any(named: 'choices')),
    ).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'ok'),
    );
    when(
      () => service.rejectItem(any(), any()),
    ).thenAnswer((_) async => true);
    when(() => repository.getConfigById(any())).thenAnswer(
      (invocation) async => switch (invocation.positionalArguments.first) {
        'profile-1' => profile,
        'm-writer' => writer,
        'm-vision' => vision,
        'm-poet' => poet,
        'm-local' => llama,
        'm-remote' => remote,
        'p-remote' => remoteOllama,
        'p1' => cloud,
        'p-local' => local,
        _ => null,
      },
    );
    when(
      () => repository.watchConfigsByType(AiConfigType.model),
    ).thenAnswer((_) => Stream.value([writer, poet, vision]));
    when(
      () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer(
      (_) => Stream.value([cloud]),
    );
  });

  final changeSet = makeTestChangeSet(id: 'cs-doc');

  PendingSuggestion proposal({
    String? skillId = documentSkillMeetingSummaryId,
    String? profileId = 'profile-1',
    String? modelId,
    List<String>? sources,
  }) {
    final item = ChangeItem(
      toolName: TaskAgentToolNames.proposeDocument,
      args: {
        'newTitle': 'Colony roll-call notes',
        'request': 'Sum up the roll-call and who is still missing.',
        'skillId': ?skillId,
        'profileId': ?profileId,
        'modelId': ?modelId,
        'sources': ?sources,
      },
      humanSummary: 'Write document "Colony roll-call notes"',
    );
    final set = changeSet.copyWith(items: [item]);
    return PendingSuggestion(
      changeSet: set,
      itemIndex: 0,
      item: item,
      fingerprint: 'fp-doc',
    );
  }

  Future<ProviderContainer> pump(
    WidgetTester tester,
    PendingSuggestion suggestion, {
    bool outcomeUnknown = false,
    Future<bool> Function()? readOutcome,
    Future<bool> Function()? readDraft,
    List<DocumentSkill>? library,
    bool draftSaved = false,
    MockUpdateNotifications? notifications,
    TaskDocumentSource? documents,
    String? taskProfileId,
    List<JournalImage> images = const [],
    bool chat = false,
    MockQueryChatStore? chats,
  }) async {
    await tester.binding.setSurfaceSize(const Size(600, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final harness = makeTestableWidgetWithContainer(
      Scaffold(
        body: SingleChildScrollView(
          child: DocumentProposalCard(suggestion: suggestion),
        ),
      ),
      retry: (_, _) => null,
      overrides: [
        documentSkillsProvider.overrideWith(
          (ref) => Stream.value(library ?? skills),
        ),
        aiConfigRepositoryProvider.overrideWithValue(repository),
        changeSetConfirmationServiceProvider.overrideWithValue(service),
        updateNotificationsProvider.overrideWithValue(
          notifications ?? MockUpdateNotifications(),
        ),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        queryChatEnabledProvider.overrideWithValue(chat),
        if (chats != null) queryChatStoreProvider.overrideWithValue(chats),
        querySourceAccessProvider.overrideWithValue(
          QueryTestBench().crawler.access,
        ),
        queryChatDataProvider.overrideWith((ref, _) => const Stream.empty()),
        queryBuilderFactoryProvider.overrideWithValue(
          (_, _, _) async => throw const QueryInferenceUnavailable(),
        ),
        configFlagProvider.overrideWith((ref, _) => Stream.value(false)),
        taskDocumentSourceProvider.overrideWithValue(documents),
        subjectProfileIdProvider.overrideWith(
          (ref, taskId) async => taskProfileId,
        ),
        taskDocumentImagesProvider.overrideWith((ref, taskId) async => images),
        proposedDocumentOutcomeUnknownProvider.overrideWith(
          (ref, key) => readOutcome?.call() ?? Future.syncValue(outcomeUnknown),
        ),
        proposedDocumentDraftSavedProvider.overrideWith(
          (ref, key) => readDraft?.call() ?? Future.syncValue(draftSaved),
        ),
      ],
    );
    addTearDown(harness.container.dispose);
    await tester.pumpWidget(harness.widget);
    await tester.pumpAndSettle();
    return harness.container;
  }

  DesignSystemChip chip(WidgetTester tester, DocumentSource source) =>
      tester.widget<DesignSystemChip>(
        find.byKey(DocumentProposalCardKeys.source(source)),
      );

  /// The skill and model fields, in that order.
  List<SettingsPickerField> fields(WidgetTester tester) => tester
      .widgetList<SettingsPickerField>(find.byType(SettingsPickerField))
      .toList();

  DesignSystemButton generate(WidgetTester tester) =>
      tester.widget<DesignSystemButton>(
        find.byKey(DocumentProposalCardKeys.generate),
      );

  group('Discuss', () {
    final scope = QueryScope(
      kind: QueryScopeKind.task,
      id: changeSet.taskId,
    );
    final discuss = find.byKey(DocumentProposalCardKeys.discuss);

    testWidgets('opens the task chat about this document and says so there', (
      tester,
    ) async {
      final suggestion = proposal();
      final chats = MockQueryChatStore();
      when(
        () => chats.load(changeSet.agentId),
      ).thenAnswer((_) async => QueryChatProjection(const []));
      when(
        () => chats.create(
          changeSet.agentId,
          scope,
          any(),
          discusses: suggestion.item,
        ),
      ).thenAnswer((_) async => 'chat');
      final container = await pump(
        tester,
        suggestion,
        chat: true,
        chats: chats,
      );
      expect(container.read(queryPaneOpenProvider(scope)), isFalse);

      await tester.tap(discuss);
      await tester.pump();

      expect(container.read(queryPaneOpenProvider(scope)), isTrue);
      verify(
        () => chats.create(
          changeSet.agentId,
          scope,
          'Colony roll-call notes',
          discusses: suggestion.item,
        ),
      ).called(1);
      final session = container.read(
        queryChatControllerProvider((
          agentId: changeSet.agentId,
          scope: scope,
        )),
      );
      expect(session.selectedId, 'chat');
      // No model is set up here: the message was sent and is told as such.
      expect(session.local('chat').status, QueryTurnStatus.unavailable);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tells when the chat cannot be opened', (tester) async {
      final chats = MockQueryChatStore();
      when(() => chats.load(any())).thenThrow(StateError('unreadable'));
      await pump(tester, proposal(), chat: true, chats: chats);

      await tester.tap(discuss);
      await tester.pump();

      expect(find.byType(DesignSystemToast), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('is not there while the chat is off, nor once a draft is '
        'written', (tester) async {
      await pump(tester, proposal());
      expect(discuss, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());

      await pump(tester, proposal(), chat: true, draftSaved: true);
      expect(discuss, findsNothing);
    });
  });

  testWidgets(
    "a proposal that stores no profile, as a chat's, is written on the "
    "task's profile the card shows, not the device's default",
    (tester) async {
      await pump(
        tester,
        proposal(profileId: null),
        taskProfileId: 'profile-1',
      );
      expect(find.text('Writer Pro · default'), findsOneWidget);

      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();

      final choices =
          verify(
                () => service.confirmItem(
                  any(),
                  0,
                  choices: captureAny(named: 'choices'),
                ),
              ).captured.single
              as Map<String, Object?>;
      expect(choices['profileId'], 'profile-1');
      expect(choices['modelId'], 'm-writer');
    },
  );

  testWidgets(
    "shows the proposal with the agent's skill and the profile's high-end "
    'model as the default, and Generate confirms it with those',
    (tester) async {
      await pump(tester, proposal());

      expect(find.text('Colony roll-call notes'), findsOneWidget);
      expect(
        find.text('Sum up the roll-call and who is still missing.'),
        findsOneWidget,
      );
      expect(find.text('Meeting summary'), findsOneWidget);
      expect(find.text('Writer Pro · default'), findsOneWidget);
      expect(find.text('Sent to Penguin Cloud to write'), findsOneWidget);
      // The task itself is always read: said, not offered as a choice.
      expect(find.text('Always reads this task and its log.'), findsOneWidget);
      expect(chip(tester, DocumentSource.linkedTasks).selected, isTrue);
      expect(chip(tester, DocumentSource.categoryKnowledge).selected, isTrue);
      expect(chip(tester, DocumentSource.project).selected, isTrue);
      expect(find.text('Its project'), findsOneWidget);
      // Only a coding prompt reads pull requests.
      expect(
        find.byKey(
          DocumentProposalCardKeys.source(DocumentSource.pullRequests),
        ),
        findsNothing,
      );
      // No cost notice on the card: every call of the feature may cost.
      expect(
        find.text(
          'Generate runs one writing call with this model, which may cost '
          'money.',
        ),
        findsNothing,
      );

      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();

      final choices =
          verify(
                () => service.confirmItem(
                  any(),
                  0,
                  choices: captureAny(named: 'choices'),
                ),
              ).captured.single
              as Map<String, Object?>;
      expect(choices, {
        'skillId': documentSkillMeetingSummaryId,
        'modelId': 'm-writer',
        'profileId': 'profile-1',
        'thinkingMode': null,
        'sources': null,
        'imageIds': null,
      });
      expect(find.text('The document could not be written.'), findsNothing);
    },
  );

  testWidgets(
    'without a skill Generate waits for one, and confirms with the one '
    'chosen; a coding prompt names the pull requests among its sources',
    (tester) async {
      await pump(tester, proposal(skillId: null));

      expect(find.text('Choose a skill'), findsOneWidget);
      expect(generate(tester).onPressed, isNull);

      await tester.tap(find.text('Choose a skill'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coding prompt').last);
      await tester.pumpAndSettle();

      expect(generate(tester).onPressed, isNotNull);
      expect(chip(tester, DocumentSource.pullRequests).selected, isTrue);
      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();
      final choices =
          verify(
                () => service.confirmItem(
                  any(),
                  0,
                  choices: captureAny(named: 'choices'),
                ),
              ).captured.single
              as Map<String, Object?>;
      expect(choices['skillId'], skillPromptGenId);
    },
  );

  testWidgets(
    'with no model to default to, asks for one and holds Generate',
    (tester) async {
      await pump(tester, proposal(profileId: null));

      expect(find.text('Choose a model'), findsOneWidget);
      expect(generate(tester).onPressed, isNull);
      verifyNever(
        () => service.confirmItem(any(), any(), choices: any(named: 'choices')),
      );
    },
  );

  for (final outcome in [true, false]) {
    final marker = outcome ? 'repeat cost' : 'saved draft';
    testWidgets('Generate waits for the $marker read', (tester) async {
      final result = Completer<bool>();
      await pump(
        tester,
        proposal(),
        readOutcome: outcome ? () => result.future : null,
        readDraft: outcome ? null : () => result.future,
      );
      expect(generate(tester).onPressed, isNull);
      result.complete(outcome);
      await tester.pumpAndSettle();
      expect(generate(tester).onPressed, isNotNull);
      if (outcome) {
        expect(find.textContaining('may cost money again'), findsOneWidget);
      }
    });

    testWidgets('a failed $marker read cannot authorize a paid call', (
      tester,
    ) async {
      var fail = true;
      Future<bool> failed() async {
        if (fail) throw StateError('marker read failed');
        return outcome;
      }

      final suggestion = proposal();
      final container = await pump(
        tester,
        suggestion,
        readOutcome: outcome ? failed : null,
        readDraft: outcome ? null : failed,
      );
      final key = suggestion.item.effectKeyIn(suggestion.changeSet.id, 0);
      final state = container.read(
        outcome
            ? proposedDocumentOutcomeUnknownProvider(key)
            : proposedDocumentDraftSavedProvider(key),
      );
      expect(state.hasError, isTrue);
      expect(state.isLoading, isFalse);
      expect(generate(tester).onPressed, isNull);
      fail = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(generate(tester).onPressed, isNotNull);
      expect(find.text('Try again'), findsNothing);
      verifyNever(
        () => service.confirmItem(any(), any(), choices: any(named: 'choices')),
      );
    });
  }

  testWidgets(
    'a customized coding skill discloses pull requests and confirms its public id',
    (tester) async {
      final custom = prompt.copyWith(
        id: documentSkillCustomizationId(skillPromptGenId),
      );
      await pump(
        tester,
        proposal(skillId: skillPromptGenId),
        library: mergeDocumentSkills([custom]),
      );
      expect(chip(tester, DocumentSource.pullRequests).selected, isTrue);
      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();
      final choices = verify(
        () => service.confirmItem(
          any(),
          0,
          choices: captureAny(named: 'choices'),
        ),
      ).captured.single;
      expect(choices, {
        'skillId': skillPromptGenId,
        'modelId': 'm-writer',
        'profileId': 'profile-1',
        'thinkingMode': null,
        'sources': null,
        'imageIds': null,
      });
    },
  );

  testWidgets(
    'warns that generating again may cost again after an attempt stopped '
    'before its text was saved',
    (tester) async {
      await pump(tester, proposal(), outcomeUnknown: true);

      expect(
        find.textContaining('may cost money again'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'a failed Generate says so and leaves the proposal to try again',
    (tester) async {
      when(
        () => service.confirmItem(any(), any(), choices: any(named: 'choices')),
      ).thenAnswer(
        (_) async => const ToolExecutionResult(
          success: false,
          output: 'refused',
          errorMessage: 'refused',
        ),
      );
      await pump(tester, proposal());

      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        find.textContaining('The document could not be written'),
        findsOneWidget,
      );
      expect(generate(tester).onPressed, isNotNull);
    },
  );

  testWidgets('Dismiss rejects the proposal, without a writing call', (
    tester,
  ) async {
    await pump(tester, proposal());

    await tester.tap(find.byKey(DocumentProposalCardKeys.dismiss));
    await tester.pumpAndSettle();

    verify(() => service.rejectItem(any(), 0)).called(1);
    verifyNever(
      () => service.confirmItem(any(), any(), choices: any(named: 'choices')),
    );
  });

  testWidgets(
    'with a draft saved, keeps the skill and model it was written with and '
    'stores it without choices — nothing new to pay for',
    (tester) async {
      await pump(tester, proposal(), draftSaved: true);

      expect(
        find.textContaining('The text is already written'),
        findsOneWidget,
      );
      expect(find.textContaining('may cost money'), findsNothing);
      expect(fields(tester), hasLength(2));
      expect(fields(tester).every((f) => !f.enabled), isTrue);
      expect(fields(tester).first.valueText, 'Meeting summary');
      expect(fields(tester).last.valueText, 'Writer Pro');

      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();

      final choices = verify(
        () => service.confirmItem(
          any(),
          0,
          choices: captureAny(named: 'choices'),
        ),
      ).captured.single;
      expect(choices, isNull);
    },
  );

  testWidgets(
    'leaving the task while the writing runs still tells the agent, '
    'without touching the closed card',
    (tester) async {
      final writing = Completer<ToolExecutionResult>();
      when(
        () => service.confirmItem(any(), any(), choices: any(named: 'choices')),
      ).thenAnswer((_) => writing.future);
      final notifications = MockUpdateNotifications();
      await pump(tester, proposal(), notifications: notifications);

      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      writing.complete(const ToolExecutionResult(success: true, output: 'ok'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      verify(() => notifications.notify({changeSet.agentId})).called(1);
    },
  );

  testWidgets(
    'a model chosen on the card is the one Generate confirms with',
    (tester) async {
      await pump(tester, proposal());

      await tester.tap(find.text('Writer Pro · default'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Poet Max').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();

      final choices =
          verify(
                () => service.confirmItem(
                  any(),
                  0,
                  choices: captureAny(named: 'choices'),
                ),
              ).captured.single
              as Map<String, Object?>;
      expect(choices['modelId'], 'm-poet');
    },
  );

  testWidgets(
    'with a draft saved, names the model the user chose when it was written',
    (tester) async {
      await pump(tester, proposal(modelId: 'm-poet'), draftSaved: true);

      expect(fields(tester).last.valueText, 'Poet Max');
    },
  );

  testWidgets('a Generate that throws is logged and says it failed', (
    tester,
  ) async {
    when(
      () => service.confirmItem(any(), any(), choices: any(named: 'choices')),
    ).thenThrow(StateError('database closed'));
    await pump(tester, proposal());

    await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.textContaining('The document could not be written'),
      findsOneWidget,
    );
    expect(generate(tester).onPressed, isNotNull);
  });

  for (final (name, answer) in [
    ('refused', () async => false),
    ('throws', () async => throw StateError('database closed')),
  ]) {
    testWidgets('a Dismiss that is $name says so and keeps the card', (
      tester,
    ) async {
      when(() => service.rejectItem(any(), any())).thenAnswer((_) => answer());
      await pump(tester, proposal());

      await tester.tap(find.byKey(DocumentProposalCardKeys.dismiss));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Failed to apply change'), findsOneWidget);
      expect(find.byKey(DocumentProposalCardKeys.dismiss), findsOneWidget);
    });
  }

  testWidgets(
    'a source switched off is left out of the writing call',
    (tester) async {
      await pump(tester, proposal());

      await tester.tap(
        find.byKey(DocumentProposalCardKeys.source(DocumentSource.linkedTasks)),
      );
      await tester.pumpAndSettle();
      expect(chip(tester, DocumentSource.linkedTasks).selected, isFalse);
      // Off and on again: back where it was.
      for (var i = 0; i < 2; i++) {
        await tester.tap(
          find.byKey(
            DocumentProposalCardKeys.source(DocumentSource.categoryKnowledge),
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(chip(tester, DocumentSource.categoryKnowledge).selected, isTrue);
      await tester.tap(
        find.byKey(DocumentProposalCardKeys.source(DocumentSource.project)),
      );
      await tester.pumpAndSettle();
      expect(chip(tester, DocumentSource.project).selected, isFalse);

      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();
      final choices =
          verify(
                () => service.confirmItem(
                  any(),
                  0,
                  choices: captureAny(named: 'choices'),
                ),
              ).captured.single
              as Map<String, Object?>;
      expect(
        choices['sources'],
        unorderedEquals(['categoryKnowledge', 'pullRequests']),
      );
    },
  );

  testWidgets(
    'with a draft saved, shows the sources it was read from, locked, and a '
    "local model's line says the task stays on this device",
    (tester) async {
      await pump(
        tester,
        proposal(modelId: 'm-local', sources: const ['categoryKnowledge']),
        draftSaved: true,
      );

      expect(
        find.text('Runs on this device with Igloo Ollama'),
        findsOneWidget,
      );
      expect(chip(tester, DocumentSource.linkedTasks).selected, isFalse);
      expect(chip(tester, DocumentSource.categoryKnowledge).selected, isTrue);
      expect(chip(tester, DocumentSource.linkedTasks).onPressed, isNull);
    },
  );

  testWidgets(
    "once written, the toast's Copy puts the document's text on the "
    'clipboard',
    (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      when(
        () => service.confirmItem(any(), any(), choices: any(named: 'choices')),
      ).thenAnswer(
        (_) async => const ToolExecutionResult(
          success: true,
          output: 'ok',
          mutatedEntityId: 'doc-1',
        ),
      );
      final documents = FakeTaskDocumentSource()
        ..texts = {
          'doc-1': const TaskDocumentText(
            summary: TaskDocumentSummary(
              id: 'doc-1',
              title: 'Colony roll-call notes',
            ),
            markdown: '# Roll-call\n\nEvery penguin answered.',
          ),
        };
      await pump(tester, proposal(), documents: documents);

      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pump();
      await tester.pump();
      expect(find.text('Document written'), findsOneWidget);
      // The toast's entrance, before its action takes a tap.
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Copy markdown'));
      await tester.pump();
      await tester.pump();
      expect(copied, ['# Roll-call\n\nEvery penguin answered.']);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Markdown copied'), findsOneWidget);
    },
  );

  testWidgets(
    'an Ollama on another machine is not said to run on this device',
    (tester) async {
      await pump(tester, proposal(modelId: 'm-remote'), draftSaved: true);

      expect(find.text('Sent to Floe Ollama to write'), findsOneWidget);
      expect(find.textContaining('Runs on this device'), findsNothing);
    },
  );

  group('images', () {
    late Directory documents;
    setUp(() async {
      documents = Directory.systemTemp.createTempSync('proposal_images_');
      await setUpTestGetIt(
        additionalSetup: () => getIt.registerSingleton<Directory>(documents),
      );
    });
    tearDown(() async {
      await tearDownTestGetIt();
      documents.deleteSync(recursive: true);
    });

    // No files behind them: the tiles show their placeholder.
    List<JournalImage> images(int count) => [
      for (var i = 0; i < count; i++)
        JournalImage(
          meta: Metadata(
            id: 'image-$i',
            createdAt: DateTime(2026, 12, 13),
            updatedAt: DateTime(2026, 12, 13),
            dateFrom: DateTime(2026, 12, 13),
            dateTo: DateTime(2026, 12, 13),
          ),
          data: ImageData(
            imageId: 'image-$i',
            imageFile: 'image-$i.png',
            imageDirectory: '/images/',
            capturedAt: DateTime(2026, 12, 13),
          ),
        ),
    ];

    Future<Object?> confirmedImageIds(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();
      final choices =
          verify(
                () => service.confirmItem(
                  any(),
                  0,
                  choices: captureAny(named: 'choices'),
                ),
              ).captured.single
              as Map<String, Object?>;
      return choices['imageIds'];
    }

    testWidgets(
      "a model that takes images offers the task's images, none picked; the "
      'ones picked are confirmed, and no more than five can be',
      (tester) async {
        await pump(tester, proposal(), images: images(6));
        expect(find.byType(ReferenceImageTile), findsNothing);

        await tester.tap(find.text('Writer Pro · default'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lens Pro').last);
        await tester.pumpAndSettle();

        expect(find.byType(ReferenceImageTile), findsNWidgets(6));
        expect(
          find.text('Images to show the model, up to 5'),
          findsOneWidget,
        );
        for (var i = 0; i < 6; i++) {
          final tile = find.byKey(
            DocumentWritingControlsKeys.image('image-$i'),
          );
          await tester.ensureVisible(tile);
          await tester.pumpAndSettle();
          await tester.tap(tile);
          await tester.pumpAndSettle();
        }
        // Picked twice: off again.
        await tester.tap(
          find.byKey(DocumentWritingControlsKeys.image('image-0')),
        );
        await tester.pumpAndSettle();

        expect(
          await confirmedImageIds(tester),
          unorderedEquals(['image-1', 'image-2', 'image-3', 'image-4']),
        );
      },
    );

    testWidgets(
      'a model that cannot see images hides them, and none are confirmed',
      (tester) async {
        await pump(tester, proposal(), images: images(2));

        expect(find.byType(ReferenceImageTile), findsNothing);
        expect(find.textContaining('Images to show the model'), findsNothing);
        expect(await confirmedImageIds(tester), isNull);
      },
    );
  });

  group('thinking level', () {
    final mistral = AiTestDataFactory.createTestProvider(
      id: 'p-mistral',
      name: 'Penguin Mistral',
      type: InferenceProviderType.mistral,
    );
    AiConfigModel mistralModel(
      String id,
      String name,
      String providerModelId, {
      GeminiThinkingMode saved = GeminiThinkingMode.low,
    }) =>
        (model(
          id,
          name,
          provider: 'p-mistral',
        ) as AiConfigModel).copyWith(
          providerModelId: providerModelId,
          geminiThinkingMode: saved,
        );
    // Always reasons: levels low and high, a picker.
    final flash = mistralModel('m-flash', 'Flash Five', 'mistral-5-flash');
    // Off or on: a switch.
    final medium = mistralModel(
      'm-medium',
      'Medium Three',
      'mistral-medium-3-5',
    );
    // Graded: low, medium and high.
    final large = mistralModel(
      'm-large',
      'Large Four',
      'mistral-large-4-0',
      saved: GeminiThinkingMode.medium,
    );
    final thinkingProfile = AiConfig.inferenceProfile(
      id: 'profile-thinking',
      name: 'Thinking profile',
      createdAt: DateTime(2026, 12, 13),
      thinkingModelId: 'm-fast',
      thinkingHighEndModelId: 'm-flash',
      thinkingLevels: const {
        ProfileThinkingSlot.thinkingHighEnd: GeminiThinkingMode.high,
      },
    );

    setUp(() {
      final byId = <String, AiConfig>{
        'profile-thinking': thinkingProfile,
        'm-flash': flash,
        'm-medium': medium,
        'm-large': large,
        'm-writer': writer,
        'p-mistral': mistral,
        'p1': cloud,
      };
      when(() => repository.getConfigById(any())).thenAnswer(
        (invocation) async => byId[invocation.positionalArguments.first],
      );
      when(
        () => repository.watchConfigsByType(AiConfigType.model),
      ).thenAnswer((_) => Stream.value([flash, medium, large, writer]));
      when(
        () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
      ).thenAnswer((_) => Stream.value([mistral, cloud]));
    });

    PendingSuggestion thinkingProposal({
      String? modelId,
      String? thinkingMode,
    }) {
      final base = proposal(profileId: 'profile-thinking', modelId: modelId);
      final item = base.item.copyWith(
        args: {
          ...base.item.args,
          'thinkingMode': ?thinkingMode,
        },
      );
      return PendingSuggestion(
        changeSet: base.changeSet.copyWith(items: [item]),
        itemIndex: 0,
        item: item,
        fingerprint: 'fp-doc',
      );
    }

    Future<Map<String, Object?>> confirmedChoices(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
      await tester.pumpAndSettle();
      return verify(
            () => service.confirmItem(
              any(),
              0,
              choices: captureAny(named: 'choices'),
            ),
          ).captured.single
          as Map<String, Object?>;
    }

    // Two providers: the picker asks for the provider first.
    Future<void> chooseModel(
      WidgetTester tester,
      String providerName,
      String name,
    ) async {
      await tester.tap(find.text('Flash Five · default'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(providerName).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    testWidgets(
      "shows the profile's own level for the default model, and confirms it "
      'although the model is named',
      (tester) async {
        await pump(tester, thinkingProposal());

        expect(find.text('Thinking level'), findsOneWidget);
        expect(find.text('High · default'), findsOneWidget);
        final choices = await confirmedChoices(tester);
        expect(choices['modelId'], 'm-flash');
        expect(choices['thinkingMode'], 'high');
      },
    );

    testWidgets(
      'the card spaces the level as a field of its own, a step4 below the '
      "model's helper line, and the level says what it costs",
      (tester) async {
        await pump(tester, thinkingProposal());

        final tokens = tester
            .element(find.byType(ProfileThinkingLevelField))
            .designTokens;
        final padding = tester.widget<Padding>(
          find
              .ancestor(
                of: find.byType(ProfileThinkingLevelField),
                matching: find.byType(Padding),
              )
              .first,
        );
        expect(padding.padding, EdgeInsets.only(top: tokens.spacing.step4));
        expect(find.byType(AnimatedSize), findsWidgets);
        expect(
          find.text(
            'Higher levels think longer: better answers, but slower and '
            'costlier.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a level picked from the model takes over, and is what is confirmed',
      (tester) async {
        await pump(tester, thinkingProposal());

        await tester.tap(find.text('High · default'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Low').last);
        await tester.pumpAndSettle();

        expect(find.text('Low'), findsOneWidget);
        expect((await confirmedChoices(tester))['thinkingMode'], 'low');
      },
    );

    testWidgets(
      'choosing the default model again keeps the profile level it had',
      (tester) async {
        await pump(tester, thinkingProposal());

        await chooseModel(tester, 'Penguin Mistral', 'Flash Five');

        expect(find.text('High · default'), findsOneWidget);
        final choices = await confirmedChoices(tester);
        expect(choices['modelId'], 'm-flash');
        expect(choices['thinkingMode'], 'high');
      },
    );

    testWidgets(
      'a model that thinks off or on gets a switch, flipped for this '
      'document only',
      (tester) async {
        await pump(tester, thinkingProposal());
        await chooseModel(tester, 'Penguin Mistral', 'Medium Three');

        expect(find.text('Think before answering · default'), findsOneWidget);
        // The model row's saved level: off.
        await tester.tap(find.text('Think before answering · default'));
        await tester.pumpAndSettle();

        expect((await confirmedChoices(tester))['thinkingMode'], 'high');
      },
    );

    testWidgets(
      'a model the row saved a level for shows it where the profile has none',
      (tester) async {
        await pump(tester, thinkingProposal());
        await chooseModel(tester, 'Penguin Mistral', 'Large Four');
        expect(find.text('Medium · default'), findsOneWidget);
        // The row's level, recorded so a saved draft keeps showing it.
        expect((await confirmedChoices(tester))['thinkingMode'], 'medium');
      },
    );

    testWidgets(
      'choosing another model drops the level picked for the first',
      (tester) async {
        await pump(tester, thinkingProposal());
        await tester.tap(find.text('High · default'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Low').last);
        await tester.pumpAndSettle();

        await chooseModel(tester, 'Penguin Mistral', 'Large Four');

        // The saved level of the model row, not the profile's or the pick.
        expect(find.text('Medium · default'), findsOneWidget);
        final choices = await confirmedChoices(tester);
        expect(choices['modelId'], 'm-large');
        expect(choices['thinkingMode'], 'medium');
      },
    );

    testWidgets(
      'choosing another skill drops the level picked for the model',
      (tester) async {
        await pump(tester, thinkingProposal());
        await tester.tap(find.text('High · default'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Low').last);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(DocumentWritingControlsKeys.skillField));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(DocumentWritingControlsKeys.skill(skillPromptGenId)),
        );
        await tester.pumpAndSettle();

        expect(find.text('High · default'), findsOneWidget);
        expect((await confirmedChoices(tester))['thinkingMode'], 'high');
      },
    );

    testWidgets(
      'a model whose thinking Lotti does not set has no level to show or send',
      (tester) async {
        await pump(tester, thinkingProposal());
        await chooseModel(tester, 'Penguin Cloud', 'Writer Pro');

        expect(find.text('Thinking level'), findsNothing);
        expect(find.text('Think before answering · default'), findsNothing);
        expect((await confirmedChoices(tester))['thinkingMode'], isNull);
      },
    );

    testWidgets(
      'a saved draft shows the level it was written with, fixed, and sends '
      'no choices',
      (tester) async {
        await pump(
          tester,
          thinkingProposal(modelId: 'm-large', thinkingMode: 'medium'),
          draftSaved: true,
        );

        expect(find.text('Medium'), findsOneWidget);
        await tester.tap(find.text('Medium'));
        await tester.pumpAndSettle();
        expect(find.text('High · default'), findsNothing);

        await tester.ensureVisible(
          find.byKey(DocumentProposalCardKeys.generate),
        );
        await tester.tap(find.byKey(DocumentProposalCardKeys.generate));
        await tester.pumpAndSettle();
        verify(() => service.confirmItem(any(), 0)).called(1);
      },
    );
  });
}
