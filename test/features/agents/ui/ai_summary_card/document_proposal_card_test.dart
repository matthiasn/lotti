import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_proposal_card.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/dropdowns/design_system_dropdown.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../ai/test_utils.dart';
import '../../test_data/change_set_factories.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final meeting = findDocumentSkillDefault(documentSkillMeetingSummaryId)!;
  final prompt = findDocumentSkillDefault(skillPromptGenId)!;
  final skills = [
    DocumentSkill(skill: meeting, defaultSkill: meeting),
    DocumentSkill(skill: prompt, defaultSkill: prompt),
  ];
  AiConfig model(String id, String name) => AiConfig.model(
    id: id,
    name: name,
    providerModelId: id,
    inferenceProviderId: 'p1',
    createdAt: DateTime(2026, 12, 13),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
  );
  final writer = model('m-writer', 'Writer Pro');
  final poet = model('m-poet', 'Poet Max');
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
        'm-poet' => poet,
        _ => null,
      },
    );
    when(
      () => repository.watchConfigsByType(AiConfigType.model),
    ).thenAnswer((_) => Stream.value([writer, poet]));
    when(
      () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer(
      (_) => Stream.value([AiTestDataFactory.createTestProvider(id: 'p1')]),
    );
  });

  final changeSet = makeTestChangeSet(id: 'cs-doc');

  PendingSuggestion proposal({
    String? skillId = documentSkillMeetingSummaryId,
    String? profileId = 'profile-1',
    String? modelId,
  }) {
    final item = ChangeItem(
      toolName: TaskAgentToolNames.proposeDocument,
      args: {
        'newTitle': 'Colony roll-call notes',
        'request': 'Sum up the roll-call and who is still missing.',
        'skillId': ?skillId,
        'profileId': ?profileId,
        'modelId': ?modelId,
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

  Future<void> pump(
    WidgetTester tester,
    PendingSuggestion suggestion, {
    bool outcomeUnknown = false,
    bool draftSaved = false,
    MockUpdateNotifications? notifications,
  }) async {
    await tester.binding.setSurfaceSize(const Size(600, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: SingleChildScrollView(
            child: DocumentProposalCard(suggestion: suggestion),
          ),
        ),
        overrides: [
          documentSkillsProvider.overrideWith((ref) => Stream.value(skills)),
          aiConfigRepositoryProvider.overrideWithValue(repository),
          changeSetConfirmationServiceProvider.overrideWithValue(service),
          updateNotificationsProvider.overrideWithValue(
            notifications ?? MockUpdateNotifications(),
          ),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          proposedDocumentOutcomeUnknownProvider.overrideWith(
            (ref, key) async => outcomeUnknown,
          ),
          proposedDocumentDraftSavedProvider.overrideWith(
            (ref, key) async => draftSaved,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  DesignSystemButton generate(WidgetTester tester) =>
      tester.widget<DesignSystemButton>(
        find.byKey(DocumentProposalCardKeys.generate),
      );

  testWidgets(
    "shows the proposal with the agent's skill and the profile's high-end "
    'model as the default, and Generate confirms it with those',
    (tester) async {
      await pump(tester, proposal());

      expect(find.text('Proposed document'), findsOneWidget);
      expect(find.text('Colony roll-call notes'), findsOneWidget);
      expect(
        find.text('Sum up the roll-call and who is still missing.'),
        findsOneWidget,
      );
      expect(find.text('Meeting summary'), findsOneWidget);
      expect(find.text('Writer Pro · default'), findsOneWidget);
      expect(
        find.text(
          "This task with its log, its linked tasks and the category's "
          'knowledge',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('may cost money'), findsOneWidget);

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
        'modelId': null,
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
      expect(find.textContaining('and its pull requests'), findsOneWidget);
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
      final dropdowns = tester
          .widgetList<DesignSystemDropdown>(find.byType(DesignSystemDropdown))
          .toList();
      expect(dropdowns, hasLength(2));
      expect(dropdowns.every((d) => !d.enabled), isTrue);
      expect(dropdowns.last.inputLabel, 'Writer Pro');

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

      final model = tester
          .widgetList<DesignSystemDropdown>(find.byType(DesignSystemDropdown))
          .last;
      expect(model.inputLabel, 'Poet Max');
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
}
