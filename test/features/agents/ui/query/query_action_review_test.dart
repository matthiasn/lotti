import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_chat_store.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/service/proposed_document_drafts.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_proposal_card.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_writing_controls.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_widgets_part.dart';
import 'package:lotti/features/agents/ui/query/query_action_review.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';
import '../../../ai/test_utils.dart';
import '../../fake_task_document_source.dart';

void main() {
  setUpAll(registerAllFallbackValues);
  const key = (
    agentId: 'agent',
    scope: QueryScope(kind: QueryScopeKind.task, id: 'task'),
  );
  const answer = QueryChatAnswer(
    questionId: 'question',
    text: 'Review these changes.',
    coverage: QueryCoverage(),
    proposedActions: [
      ChangeItem(
        toolName: 'add_checklist_item',
        args: {'title': 'Inspect feeder'},
        humanSummary: 'Wrong model description',
      ),
      ChangeItem(
        toolName: 'create_time_entry',
        args: {
          'startTime': '2026-09-13T10:00:00',
          'endTime': '2026-09-13T10:30:00',
          'summary': 'Habitat maintenance',
        },
        humanSummary: 'Wrong model description',
      ),
    ],
  );
  late MockQueryChatActionService service;
  ChangeSetEntity? saved;
  setUp(() async {
    await setUpTestGetIt();
    service = MockQueryChatActionService();
    saved = null;
  });
  tearDown(tearDownTestGetIt);

  void stub(Future<List<ToolExecutionResult>> Function(bool) callback) {
    when(
      () => service.resolve(
        agentId: 'agent',
        chatId: 'chat',
        questionId: 'question',
        approved: any(named: 'approved'),
      ),
    ).thenAnswer(
      (invocation) => callback(invocation.namedArguments[#approved] as bool),
    );
  }

  void applied({bool partial = false}) {
    saved = AgentDomainEntity.changeSet(
      id: 'query-chat:question:actions',
      agentId: 'agent',
      taskId: 'task',
      threadId: 'chat',
      runKey: 'query-chat:question',
      status: partial
          ? ChangeSetStatus.partiallyResolved
          : ChangeSetStatus.resolved,
      items: [
        answer.proposedActions.first.copyWith(
          status: ChangeItemStatus.confirmed,
        ),
        answer.proposedActions.last.copyWith(
          status: partial
              ? ChangeItemStatus.pending
              : ChangeItemStatus.confirmed,
        ),
      ],
      createdAt: DateTime(2026, 9, 13),
      vectorClock: null,
    ) as ChangeSetEntity;
  }

  Future<void> pump(
    WidgetTester tester, {
    bool? approved,
    QueryChatAnswer response = answer,
    QueryAccessSnapshot? access,
    bool canApply = true,
    bool applying = false,
    Locale? locale,
    bool privateLabel = false,
    List<Override> extraOverrides = const [],
    Stream<ChangeSetEntity?>? savedStream,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        // A Scaffold, for the toasts of a written document.
        Scaffold(
          body: SingleChildScrollView(
            child: QueryActionReview(
              chatKey: key,
              chatId: 'chat',
              answer: response,
              approved: approved,
              access: access,
              canApply: canApply,
              applying: applying,
            ),
          ),
        ),
        locale: locale,
        overrides: [
          labelsStreamProvider.overrideWith(
            (ref) => Stream.value([
              testLabelDefinition1.copyWith(private: privateLabel),
            ]),
          ),
          queryChatActionServiceProvider.overrideWithValue(service),
          queryActionChangeSetProvider((
            agentId: 'agent',
            questionId: 'question',
          )).overrideWith((ref) => savedStream ?? Stream.value(saved)),
          ...extraOverrides,
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets('label preview uses the live name and reader locale', (
    tester,
  ) async {
    await pump(
      tester,
      locale: const Locale('de'),
      response: answer.copyWith(
        proposedActions: [
          ChangeItem(
            toolName: 'assign_task_label',
            args: {'id': testLabelDefinition1.id},
            humanSummary: 'Assign label: stale secret name',
          ),
        ],
      ),
    );
    await tester.pump();
    expect(find.text('Label „Urgent“ zuweisen'), findsOneWidget);
    expect(find.textContaining('stale secret name'), findsNothing);
    expect(find.textContaining('Assign label:'), findsNothing);
  });

  testWidgets('a stale private label cannot be shown after privacy closes', (
    tester,
  ) async {
    await pump(
      tester,
      privateLabel: true,
      locale: const Locale('de'),
      response: answer.copyWith(
        proposedActions: [
          ChangeItem(
            toolName: 'assign_task_label',
            args: {'id': testLabelDefinition1.id},
            humanSummary: 'Assign label: Urgent',
          ),
        ],
      ),
    );
    expect(find.textContaining('Urgent'), findsNothing);
    expect(find.text('Label „label-1“ zuweisen'), findsOneWidget);
  });

  testWidgets('previews actual arguments and applies only on inline Accept', (
    tester,
  ) async {
    stub((approved) async {
      expect(approved, isTrue);
      applied();
      return [const ToolExecutionResult(success: true, output: 'Applied')];
    });
    await pump(tester);
    verifyNever(
      () => service.resolve(
        agentId: any(named: 'agentId'),
        chatId: any(named: 'chatId'),
        questionId: any(named: 'questionId'),
        approved: any(named: 'approved'),
      ),
    );
    expect(find.textContaining('Inspect feeder'), findsOneWidget);
    expect(find.textContaining('Sep 13, 2026'), findsOneWidget);
    expect(find.textContaining('10:00'), findsOneWidget);
    expect(find.textContaining('10:30'), findsOneWidget);
    expect(find.textContaining('Habitat maintenance'), findsOneWidget);
    expect(find.text('Wrong model description'), findsNothing);
    await tester.tap(find.text('Accept all'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Change applied'), findsNWidgets(2));
    expect(find.text('Accept all'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    verify(
      () => service.resolve(
        agentId: 'agent',
        chatId: 'chat',
        questionId: 'question',
        approved: true,
      ),
    ).called(1);
  });

  testWidgets('Dismiss stays in place and never approves', (tester) async {
    stub((approved) async {
      expect(approved, isFalse);
      return [];
    });
    await pump(tester);
    await tester.tap(find.text('Dismiss all'));
    await tester.pump();
    expect(find.text('Dismissed'), findsOneWidget);
    expect(find.text('Accept all'), findsNothing);
    expect(find.textContaining('Inspect feeder'), findsOneWidget);
    verify(
      () => service.resolve(
        agentId: 'agent',
        chatId: 'chat',
        questionId: 'question',
        approved: false,
      ),
    ).called(1);
    verifyNever(
      () => service.resolve(
        agentId: 'agent',
        chatId: 'chat',
        questionId: 'question',
        approved: true,
      ),
    );
  });

  testWidgets('partial failure shows applied items and Retry', (tester) async {
    stub((approved) async {
      applied(partial: true);
      return [
        const ToolExecutionResult(
          success: false,
          output: 'sensitive provider error',
        ),
      ];
    });
    await pump(tester);
    await tester.tap(find.text('Accept all'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Change applied'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Dismiss all'), findsNothing);
    expect(find.textContaining('sensitive'), findsNothing);
    stub((approved) async {
      applied();
      return [const ToolExecutionResult(success: true, output: 'Applied')];
    });
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Change applied'), findsNWidgets(2));
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('busy controls prevent another approval or dismissal', (
    tester,
  ) async {
    final gate = Completer<List<ToolExecutionResult>>();
    stub((_) => gate.future);
    await pump(tester);
    await tester.tap(find.text('Accept all'));
    await tester.pump();
    expect(
      tester
          .widget<DesignSystemButton>(
            find.widgetWithText(DesignSystemButton, 'Accept all'),
          )
          .isLoading,
      isTrue,
    );
    expect(
      tester
          .widget<DesignSystemButton>(
            find.widgetWithText(DesignSystemButton, 'Dismiss all'),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Accept all'));
    await tester.pump();
    applied();
    gate.complete([
      const ToolExecutionResult(success: true, output: 'Applied'),
    ]);
    await tester.pump();
    await tester.pump();
    verify(
      () => service.resolve(
        agentId: 'agent',
        chatId: 'chat',
        questionId: 'question',
        approved: true,
      ),
    ).called(1);
  });

  testWidgets(
    'reopened completed changes stay applied without another dispatch',
    (tester) async {
      applied();
      await pump(tester, approved: true);
      expect(find.text('Change applied'), findsNWidgets(2));
      expect(find.byType(DesignSystemButton), findsNothing);
      verifyZeroInteractions(service);
    },
  );

  testWidgets('archived chat cannot accept or dismiss a proposal', (
    tester,
  ) async {
    await pump(tester, canApply: false);
    for (final button in tester.widgetList<DesignSystemButton>(
      find.byType(DesignSystemButton),
    )) {
      expect(button.onPressed, isNull);
    }
    expect(find.textContaining('Inspect feeder'), findsOneWidget);
    verifyZeroInteractions(service);
  });

  testWidgets(
    'shows follow-up options and every simultaneous checklist change',
    (tester) async {
      final response = answer.copyWith(
        proposedActions: const [
          ChangeItem(
            toolName: 'create_follow_up_task',
            args: {
              'title': 'Feeder repair',
              'description': 'Replace the inlet seal.',
              'dueDate': '2026-09-15',
              'priority': 'P1',
            },
            humanSummary: 'Omitted details',
          ),
          ChangeItem(
            toolName: 'update_checklist_item',
            args: {
              'id': 'item',
              'title': 'Updated feeder check',
              'isChecked': true,
              'isArchived': true,
            },
            humanSummary: 'Omitted details',
          ),
        ],
      );
      await pump(tester, response: response);
      expect(find.textContaining('Replace the inlet seal.'), findsOneWidget);
      expect(find.textContaining('High'), findsOneWidget);
      expect(find.textContaining('2026'), findsOneWidget);
      final proposal = tester.widget<SelectableText>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SelectableText &&
              (widget.data?.contains('Updated feeder check') ?? false),
        ),
      );
      expect(proposal.data!.split('\n'), hasLength(3));
      expect(find.text('Omitted details'), findsNothing);
    },
  );

  testWidgets(
    'restoring and migrating items show current names and all edits',
    (tester) async {
      final checklist = ChecklistItem(
        meta: testTask.meta.copyWith(id: 'item'),
        data: const ChecklistItemData(
          title: 'Inspect feeder',
          isChecked: true,
          linkedChecklists: [],
        ),
      );
      final target = testTask.copyWith(
        data: testTask.data.copyWith(title: 'Feeder repair'),
      );
      await pump(
        tester,
        access: QueryAccessSnapshot(
          showPrivate: false,
          entries: {'item': checklist, 'target': target},
          categories: {},
        ),
        response: answer.copyWith(
          proposedActions: const [
            ChangeItem(
              toolName: 'update_checklist_item',
              args: {'id': 'item', 'isChecked': false, 'isArchived': false},
              humanSummary: 'Wrong text',
            ),
            ChangeItem(
              toolName: 'migrate_checklist_item',
              args: {
                'id': 'item',
                'title': 'Inspect feeder',
                'targetTaskId': 'target',
              },
              humanSummary: 'Wrong target',
            ),
          ],
        ),
      );
      final texts = tester
          .widgetList<SelectableText>(find.byType(SelectableText))
          .map((w) => w.data!)
          .toList();
      expect(texts.first, contains('Uncheck'));
      expect(texts.first, contains('Restore'));
      expect(texts.first, contains('Inspect feeder'));
      expect(texts.last, contains('Feeder repair'));
      expect(find.textContaining('Wrong'), findsNothing);
    },
  );

  testWidgets(
    'retracted items show rejection and unknown shapes retain their fallback',
    (tester) async {
      applied();
      saved = saved!.copyWith(
        items: [
          const ChangeItem(
            toolName: 'unknown_older_tool',
            args: {},
            humanSummary: 'Original proposed change',
            status: ChangeItemStatus.rejected,
          ),
        ],
      );
      await pump(tester, approved: true);
      expect(find.text('Original proposed change'), findsOneWidget);
      expect(find.text('Change rejected'), findsOneWidget);
      expect(find.byType(DesignSystemButton), findsNothing);
      verifyZeroInteractions(service);
    },
  );

  testWidgets('link and time edits identify actual live targets', (
    tester,
  ) async {
    final target = testTask.copyWith(
      data: testTask.data.copyWith(title: 'Feeder supplies'),
    );
    final time = testTextEntry.copyWith(
      meta: testTextEntry.meta.copyWith(
        dateFrom: DateTime(2026, 9, 12, 10),
        dateTo: DateTime(2026, 9, 12, 11),
      ),
    );
    final access = QueryAccessSnapshot(
      showPrivate: false,
      entries: {'target': target, 'time': time},
      categories: {},
    );
    final response = answer.copyWith(
      proposedActions: const [
        ChangeItem(
          toolName: 'link_task',
          args: {'relation': 'blocks', 'targetTaskId': 'target'},
          humanSummary: 'Wrong model target',
        ),
        ChangeItem(
          toolName: 'update_time_entry',
          args: {
            'entryId': 'time',
            'summary': 'Corrected maintenance description',
          },
          humanSummary: 'Wrong model target',
        ),
      ],
    );
    await pump(tester, response: response, access: access);
    expect(find.textContaining('Feeder supplies'), findsOneWidget);
    // Device-formatted now: numeric order, minute precision.
    expect(find.textContaining('9/12/2026'), findsOneWidget);
    expect(
      find.textContaining('Corrected maintenance description'),
      findsOneWidget,
    );
    expect(find.text('Wrong model target'), findsNothing);
  });

  testWidgets('a saved dismissal stays inert after reopening', (tester) async {
    await pump(tester, approved: false);
    expect(find.text('Dismissed'), findsOneWidget);
    expect(find.byType(DesignSystemButton), findsNothing);
    verifyZeroInteractions(service);
  });

  testWidgets(
    'authorization failure hides raw errors and keeps review retryable',
    (tester) async {
      stub((_) async => throw StateError('private title'));
      await pump(tester);
      await tester.tap(find.text('Accept all'));
      await tester.pump();
      expect(
        find.textContaining('Some changes could not be applied'),
        findsOneWidget,
      );
      expect(find.textContaining('private title'), findsNothing);
      expect(find.text('Accept all'), findsOneWidget);
    },
  );

  group('per-item decisions', () {
    void stubItem(
      ToolExecutionResult? Function(int index, {required bool approved})
      callback,
    ) {
      when(
        () => service.resolveItem(
          agentId: 'agent',
          chatId: 'chat',
          questionId: 'question',
          itemIndex: any(named: 'itemIndex'),
          approved: any(named: 'approved'),
        ),
      ).thenAnswer(
        (invocation) async => callback(
          invocation.namedArguments[#itemIndex] as int,
          approved: invocation.namedArguments[#approved] as bool,
        ),
      );
    }

    Finder rowActions() => find.byType(RowActions);

    testWidgets('each pending change takes its own confirm and reject', (
      tester,
    ) async {
      final decided = <(int, bool)>[];
      stubItem((index, {required approved}) {
        decided.add((index, approved));
        return approved
            ? const ToolExecutionResult(success: true, output: 'Applied')
            : null;
      });
      await pump(tester);
      expect(rowActions(), findsNWidgets(2));
      await tester.tap(findMaterialTooltip('Confirm').last);
      await tester.pump();
      await tester.tap(findMaterialTooltip('Reject').first);
      await tester.pump();
      expect(decided, [(1, true), (0, false)]);
      verifyNever(
        () => service.resolve(
          agentId: any(named: 'agentId'),
          chatId: any(named: 'chatId'),
          questionId: any(named: 'questionId'),
          approved: any(named: 'approved'),
        ),
      );
      expect(find.textContaining('Some changes could not'), findsNothing);
    });

    testWidgets('a decided change loses its controls; the rest keep theirs', (
      tester,
    ) async {
      applied(partial: true);
      await pump(tester);
      expect(rowActions(), findsOneWidget);
      expect(find.text('Change applied'), findsOneWidget);
      // The set-level button now resolves only what is still pending.
      expect(find.text('Accept all'), findsOneWidget);
    });

    testWidgets('a status change left pending keeps only its own controls', (
      tester,
    ) async {
      const done = ChangeItem(
        toolName: 'set_task_status',
        args: {'status': 'DONE'},
        humanSummary: 'Set status to DONE',
      );
      saved = AgentDomainEntity.changeSet(
        id: 'query-chat:question:actions',
        agentId: 'agent',
        taskId: 'task',
        threadId: 'chat',
        runKey: 'query-chat:question',
        status: ChangeSetStatus.partiallyResolved,
        items: [
          answer.proposedActions.first.copyWith(
            status: ChangeItemStatus.confirmed,
          ),
          done,
        ],
        createdAt: DateTime(2026, 9, 13),
        vectorClock: null,
      ) as ChangeSetEntity;
      await pump(tester, approved: true);

      expect(find.textContaining('Set status to Done'), findsOneWidget);
      expect(rowActions(), findsOneWidget);
      // Neither Accept all nor its Retry could apply it.
      expect(find.text('Accept all'), findsNothing);
      expect(find.text('Retry'), findsNothing);

      // Its own confirm failing still says so, with no set-level buttons.
      stubItem(
        (_, {required approved}) => const ToolExecutionResult(
          success: false,
          output: 'Storage unavailable',
        ),
      );
      await tester.tap(findMaterialTooltip('Confirm'));
      await tester.pump();
      expect(
        find.textContaining('Some changes could not be applied'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsNothing);
      expect(rowActions(), findsOneWidget);
    });

    testWidgets('a failed confirm keeps the change open and says so', (
      tester,
    ) async {
      stubItem(
        (_, {required approved}) => const ToolExecutionResult(
          success: false,
          output: 'Storage unavailable',
        ),
      );
      await pump(tester);
      await tester.tap(findMaterialTooltip('Confirm').first);
      await tester.pump();
      expect(
        find.textContaining('Some changes could not be applied'),
        findsOneWidget,
      );
      expect(find.textContaining('Storage unavailable'), findsNothing);
      expect(rowActions(), findsNWidgets(2));
    });

    testWidgets('a single change keeps one plain Accept and no row controls', (
      tester,
    ) async {
      await pump(
        tester,
        response: QueryChatAnswer(
          questionId: 'question',
          text: 'Review this change.',
          coverage: const QueryCoverage(),
          proposedActions: [answer.proposedActions.first],
        ),
      );
      expect(rowActions(), findsNothing);
      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Dismiss'), findsOneWidget);
    });

    for (final (label, approved, canApply) in [
      ('dismissed', false, true),
      ('archived', null, false),
    ]) {
      testWidgets('a $label proposal offers no row controls', (tester) async {
        await pump(tester, approved: approved, canApply: canApply);
        expect(rowActions(), findsNothing);
        verifyZeroInteractions(service);
      });
    }
  });

  group('document versions', () {
    const version = ChangeItem(
      toolName: 'write_document_version',
      args: {
        'documentId': 'brief',
        'title': 'Habitat brief',
        'baseVersionId': 'brief-v1',
        'markdown': 'Feed the penguins at noon.',
        'changeSummary': 'Moves feeding to noon.',
      },
      humanSummary: 'New version of "Habitat brief"',
    );
    QueryChatAnswer answerWith(List<ChangeItem> items) => QueryChatAnswer(
      questionId: 'question',
      text: 'Here is a shorter brief.',
      coverage: const QueryCoverage(),
      proposedActions: items,
    );
    void savedWith(List<ChangeItem> items) {
      saved = AgentDomainEntity.changeSet(
        id: 'query-chat:question:actions',
        agentId: 'agent',
        taskId: 'task',
        threadId: 'chat',
        runKey: 'query-chat:question',
        status: ChangeSetStatus.partiallyResolved,
        items: items,
        createdAt: DateTime(2026, 9, 13),
        vectorClock: null,
      ) as ChangeSetEntity;
    }

    testWidgets('a version the chat wrote reads as applied, with the '
        "agent's line on it and nothing left to decide", (tester) async {
      savedWith([version.copyWith(status: ChangeItemStatus.confirmed)]);
      await pump(tester, response: answerWith(const [version]));

      expect(
        find.textContaining('New version of "Habitat brief"'),
        findsOneWidget,
      );
      expect(find.textContaining('Moves feeding to noon.'), findsOneWidget);
      expect(find.text('Change applied'), findsOneWidget);
      // Its text is on the document, not behind a sheet here.
      expect(find.textContaining('Feed the penguins at noon.'), findsNothing);
      expect(find.byType(DesignSystemButton), findsNothing);
    });

    testWidgets('while the chat is writing it, the buttons wait', (
      tester,
    ) async {
      await pump(
        tester,
        response: answerWith(const [version]),
        applying: true,
      );

      final buttons = tester.widgetList<DesignSystemButton>(
        find.byType(DesignSystemButton),
      );
      final dismiss = buttons.firstWhere((b) => b.label == 'Dismiss');
      final accept = buttons.firstWhere((b) => b.label == 'Accept');
      expect(dismiss.onPressed, isNull);
      expect(accept.isLoading, isTrue);
    });

    testWidgets('one that could not be written is applied from here, like '
        'any other change', (tester) async {
      stub((approved) async => const []);
      await pump(tester, response: answerWith(const [version]));

      await tester.tap(find.text('Accept'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      verify(
        () => service.resolve(
          agentId: 'agent',
          chatId: 'chat',
          questionId: 'question',
          approved: true,
        ),
      ).called(1);
    });

    testWidgets('beside other changes, the written version shows applied '
        'while the rest keeps its own verdicts', (tester) async {
      savedWith([
        version.copyWith(status: ChangeItemStatus.confirmed),
        answer.proposedActions.first,
      ]);
      await pump(
        tester,
        response: answerWith([version, answer.proposedActions.first]),
      );

      expect(find.text('Change applied'), findsOneWidget);
      // Only the checklist row is still decided.
      expect(find.byIcon(LottiIcons.confirm), findsOneWidget);
      expect(find.byIcon(LottiIcons.close), findsOneWidget);
    });
  });

  testWidgets('Dismiss comes before Accept, as on the card', (
    tester,
  ) async {
    await pump(tester);
    expect(
      tester.getTopLeft(find.text('Dismiss all')).dx,
      lessThan(tester.getTopLeft(find.text('Accept all')).dx),
    );
  });

  /// A chat answer proposing one document, with a model to pick.
  const proposed = ChangeItem(
    toolName: 'propose_document',
    args: {
      'newTitle': 'Roll-call fix prompt',
      'request': 'Fix the double count.',
      'skillId': skillPromptGenId,
    },
    humanSummary: 'Write document "Roll-call fix prompt"',
  );

  Future<void> pumpProposal(
    WidgetTester tester, {
    List<ChangeItem> items = const [proposed],
    bool draftSaved = false,
    Stream<ChangeSetEntity?>? savedStream,
    List<Override> more = const [],
  }) async {
    final prompt = findDocumentSkillDefault(skillPromptGenId)!;
    final writer = AiConfig.model(
      id: 'm-writer',
      name: 'Writer Pro',
      providerModelId: 'm-writer',
      inferenceProviderId: 'p1',
      createdAt: DateTime(2026, 12, 13),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: true,
    );
    final cloud = AiTestDataFactory.createTestProvider(
      id: 'p1',
      name: 'Penguin Cloud',
    );
    final repository = MockAiConfigRepository();
    when(() => repository.getConfigById(any())).thenAnswer(
      (invocation) async => switch (invocation.positionalArguments.first) {
        'm-writer' => writer,
        'p1' => cloud,
        _ => null,
      },
    );
    when(
      () => repository.watchConfigsByType(AiConfigType.model),
    ).thenAnswer((_) => Stream.value([writer]));
    when(
      () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer((_) => Stream.value([cloud]));
    when(
      () => service.resolveItem(
        agentId: 'agent',
        chatId: 'chat',
        questionId: 'question',
        itemIndex: 0,
        approved: any(named: 'approved'),
        choices: any(named: 'choices'),
      ),
    ).thenAnswer(
      (_) async => const ToolExecutionResult(success: true, output: 'ok'),
    );

    await pump(
      tester,
      response: answer.copyWith(proposedActions: items),
      savedStream: savedStream,
      extraOverrides: [
        ...more,
        documentSkillsProvider.overrideWith(
          (ref) => Stream.value([
            DocumentSkill(skill: prompt, defaultSkill: prompt),
          ]),
        ),
        aiConfigRepositoryProvider.overrideWithValue(repository),
        subjectProfileIdProvider.overrideWith((ref, id) async => null),
        proposedDocumentDraftSavedProvider.overrideWith(
          (ref, key) async => draftSaved,
        ),
        proposedDocumentOutcomeUnknownProvider.overrideWith(
          (ref, key) async => false,
        ),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
      ],
    );
    await tester.pumpAndSettle();
  }

  /// Picks the one model on offer, from the card's row on how it is written.
  Future<void> chooseWriter(WidgetTester tester) async {
    await tester.tap(find.byKey(DocumentWritingControlsKeys.row));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(DocumentWritingControlsKeys.modelField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Writer Pro').last);
    await tester.pumpAndSettle();
    Navigator.of(
      tester.element(find.byType(DocumentWritingControls)),
    ).pop();
    await tester.pumpAndSettle();
  }

  ChangeSetEntity setOf(List<ChangeItem> items) => AgentDomainEntity.changeSet(
    id: 'query-chat:question:actions',
    agentId: 'agent',
    taskId: 'task',
    threadId: 'chat',
    runKey: 'query-chat:question',
    status: ChangeSetStatus.partiallyResolved,
    items: items,
    createdAt: DateTime(2026, 9, 13),
    vectorClock: null,
  ) as ChangeSetEntity;

  testWidgets(
    'a proposed document shows its review card, not an Accept, and its '
    "Generate decides that item with the user's choices",
    (tester) async {
      await pumpProposal(tester);

      expect(find.byType(DocumentProposalCard), findsOneWidget);
      expect(find.text('Roll-call fix prompt'), findsOneWidget);
      expect(find.text('Accept'), findsNothing);

      // The skill names no model and the task resolves no profile: the user
      // picks one first.
      await chooseWriter(tester);
      await tester.tap(find.byKey(DocumentProposalCardKeys.write));
      await tester.pumpAndSettle();

      final choices =
          verify(
                () => service.resolveItem(
                  agentId: 'agent',
                  chatId: 'chat',
                  questionId: 'question',
                  itemIndex: 0,
                  approved: true,
                  choices: captureAny(named: 'choices'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(choices['skillId'], skillPromptGenId);
      expect(choices['modelId'], 'm-writer');
      verifyNever(
        () => service.resolve(
          agentId: any(named: 'agentId'),
          chatId: any(named: 'chatId'),
          questionId: any(named: 'questionId'),
          approved: any(named: 'approved'),
        ),
      );
    },
  );

  testWidgets(
    "a proposed document's Dismiss declines that item and writes nothing",
    (tester) async {
      await pumpProposal(tester);

      await tester.tap(find.byKey(DocumentProposalCardKeys.dismiss));
      await tester.pumpAndSettle();

      verify(
        () => service.resolveItem(
          agentId: 'agent',
          chatId: 'chat',
          questionId: 'question',
          itemIndex: 0,
          approved: false,
          choices: any(named: 'choices'),
        ),
      ).called(1);
      verifyNever(
        () => service.resolveItem(
          agentId: any(named: 'agentId'),
          chatId: any(named: 'chatId'),
          questionId: any(named: 'questionId'),
          itemIndex: any(named: 'itemIndex'),
          approved: true,
          choices: any(named: 'choices'),
        ),
      );
    },
  );

  testWidgets(
    'a proposal claimed by a Generate the app died in comes back, and its '
    'Generate stores the saved text with no new call and no new decision',
    (tester) async {
      final settingsDb = SettingsDb(inMemoryDatabase: true);
      addTearDown(settingsDb.close);
      final drafts = ProposedDocumentDrafts(settingsDb: settingsDb);
      final effectKey = proposed.effectKeyIn(
        QueryChatStore.actionSetId('question'),
        0,
      );
      await drafts.save(
        effectKey,
        const ProposedDocumentDraft(
          draftId: 'draft-1',
          markdown: 'Count each penguin once at the roll-call.',
          summary: 'A prompt for the recount.',
          skillId: skillPromptGenId,
        ),
      );
      final documents = FakeTaskDocumentSource()
        ..applyOutcome = const TaskDocumentApplied(
          documentId: 'doc-roll-call',
          versionId: 'v-1',
        );
      final generator = MockTaskDocumentGenerator();
      final journalDb = MockJournalDb();
      when(
        () => journalDb.journalEntityMapForIdsIncludingDeleted(any()),
      ).thenAnswer((_) async => {});
      saved = setOf([proposed.copyWith(status: ChangeItemStatus.confirmed)]);

      await pumpProposal(
        tester,
        draftSaved: true,
        more: [
          proposedDocumentDraftsProvider.overrideWithValue(drafts),
          proposedDocumentRecoveryProvider.overrideWith(
            (ref, key) async => key == effectKey
                ? ProposedDocumentRecovery.interrupted
                : ProposedDocumentRecovery.none,
          ),
          taskDocumentSourceProvider.overrideWithValue(documents),
          taskDocumentGeneratorProvider.overrideWithValue(generator),
          journalDbProvider.overrideWithValue(journalDb),
        ],
      );
      expect(find.byType(DocumentProposalCard), findsOneWidget);

      await tester.tap(find.byKey(DocumentProposalCardKeys.write));
      await tester.pumpAndSettle();

      expect(documents.applied.single.newTitle, 'Roll-call fix prompt');
      expect(
        documents.applied.single.markdown,
        'Count each penguin once at the roll-call.',
      );
      expect(await drafts.read(effectKey), isNull);
      verifyNever(
        () => generator.generate(
          taskId: any(named: 'taskId'),
          skillId: any(named: 'skillId'),
          modelId: any(named: 'modelId'),
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
        ),
      );
      verifyNever(
        () => service.resolveItem(
          agentId: any(named: 'agentId'),
          chatId: any(named: 'chatId'),
          questionId: any(named: 'questionId'),
          itemIndex: any(named: 'itemIndex'),
          approved: any(named: 'approved'),
          choices: any(named: 'choices'),
        ),
      );
    },
  );

  testWidgets(
    'while Generate runs its card stays, though the item is claimed, and the '
    "set's Dismiss waits; the attempt record is cleared once it settles",
    (tester) async {
      final settingsDb = SettingsDb(inMemoryDatabase: true);
      addTearDown(settingsDb.close);
      final drafts = ProposedDocumentDrafts(settingsDb: settingsDb);
      final effectKey = proposed.effectKeyIn(
        QueryChatStore.actionSetId('question'),
        0,
      );
      final items = [proposed, answer.proposedActions.first];
      final sets = StreamController<ChangeSetEntity?>.broadcast();
      addTearDown(sets.close);
      final writing = Completer<ToolExecutionResult>();

      await pumpProposal(
        tester,
        items: items,
        savedStream: sets.stream,
        more: [
          proposedDocumentDraftsProvider.overrideWithValue(drafts),
          proposedDocumentRecoveryProvider.overrideWith(
            (ref, key) async => ProposedDocumentRecovery.none,
          ),
        ],
      );
      sets.add(setOf(items));
      await tester.pumpAndSettle();
      when(
        () => service.resolveItem(
          agentId: 'agent',
          chatId: 'chat',
          questionId: 'question',
          itemIndex: 0,
          approved: true,
          choices: any(named: 'choices'),
        ),
      ).thenAnswer((_) => writing.future);
      await chooseWriter(tester);

      await tester.tap(find.byKey(DocumentProposalCardKeys.write));
      await tester.pump();
      // The call is on record before it runs: an app dying now finds it.
      expect(await drafts.outcomeUnknown(effectKey), isTrue);
      sets.add(
        setOf([
          proposed.copyWith(status: ChangeItemStatus.confirmed),
          answer.proposedActions.first,
        ]),
      );
      await tester.pump();

      expect(find.byType(DocumentProposalCard), findsOneWidget);
      expect(
        tester
            .widget<DesignSystemButton>(
              find.widgetWithText(DesignSystemButton, 'Dismiss all'),
            )
            .onPressed,
        isNull,
      );

      writing.complete(
        const ToolExecutionResult(success: false, output: 'refused'),
      );
      await tester.pumpAndSettle();
      expect(await drafts.outcomeUnknown(effectKey), isFalse);
    },
  );

  group('an interrupted proposal, read from the device', () {
    late SettingsDb settingsDb;
    late ProposedDocumentDrafts drafts;
    late MockTaskDocumentGenerator generator;
    late FakeTaskDocumentSource documents;
    final effectKey = proposed.effectKeyIn(
      QueryChatStore.actionSetId('question'),
      0,
    );

    Future<void> pumpInterrupted(WidgetTester tester) async {
      settingsDb = SettingsDb(inMemoryDatabase: true);
      addTearDown(settingsDb.close);
      drafts = ProposedDocumentDrafts(settingsDb: settingsDb);
      // The app died in the call, before its text was saved.
      await drafts.markOutcomeUnknown(effectKey);
      generator = MockTaskDocumentGenerator();
      when(
        () => generator.generate(
          taskId: any(named: 'taskId'),
          skillId: any(named: 'skillId'),
          modelId: any(named: 'modelId'),
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
        ),
      ).thenAnswer(
        (_) async => const TaskDocumentGenerationRefused('the model is down'),
      );
      documents = FakeTaskDocumentSource();
      final journalDb = MockJournalDb();
      when(
        () => journalDb.journalEntityMapForIdsIncludingDeleted(any()),
      ).thenAnswer((_) async => {});
      saved = setOf([proposed.copyWith(status: ChangeItemStatus.confirmed)]);
      await pumpProposal(
        tester,
        more: [
          proposedDocumentDraftsProvider.overrideWithValue(drafts),
          taskDocumentSourceProvider.overrideWithValue(documents),
          taskDocumentGeneratorProvider.overrideWithValue(generator),
          journalDbProvider.overrideWithValue(journalDb),
        ],
      );
      await tester.pumpAndSettle();
    }

    Future<void> pickModelAndGenerate(WidgetTester tester) async {
      await chooseWriter(tester);
      await tester.tap(find.byKey(DocumentProposalCardKeys.write));
      await tester.pumpAndSettle();
    }

    testWidgets('a recovered Generate that fails keeps its card and its '
        'record, to try again', (tester) async {
      await pumpInterrupted(tester);
      expect(find.byType(DocumentProposalCard), findsOneWidget);

      await pickModelAndGenerate(tester);

      verify(
        () => generator.generate(
          taskId: 'task',
          skillId: any(named: 'skillId'),
          modelId: 'm-writer',
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
        ),
      ).called(1);
      expect(documents.applied, isEmpty);
      expect(await drafts.outcomeUnknown(effectKey), isTrue);
      expect(find.byType(DocumentProposalCard), findsOneWidget);
      expect(find.text('Change applied'), findsNothing);
    });

    testWidgets('a writing call already running for it starts no second '
        'one', (tester) async {
      await pumpInterrupted(tester);
      // Started from this answer before the user left it and came back.
      ProviderScope.containerOf(tester.element(find.byType(QueryActionReview)))
          .read(proposedDocumentsWritingProvider.notifier)
          .begin(effectKey);
      await tester.pumpAndSettle();

      // Its card is gone while that call runs: nothing to press twice.
      expect(find.byType(DocumentProposalCard), findsNothing);
      verifyNever(
        () => generator.generate(
          taskId: any(named: 'taskId'),
          skillId: any(named: 'skillId'),
          modelId: any(named: 'modelId'),
          profileId: any(named: 'profileId'),
          request: any(named: 'request'),
          versionId: any(named: 'versionId'),
          sources: any(named: 'sources'),
        ),
      );
    });

    testWidgets('its Dismiss is recorded, and the row says rejected, not '
        'applied', (tester) async {
      await pumpInterrupted(tester);

      await tester.tap(find.byKey(DocumentProposalCardKeys.dismiss));
      await tester.pumpAndSettle();

      expect(await drafts.dismissed(effectKey), isTrue);
      expect(find.byType(DocumentProposalCard), findsNothing);
      expect(find.text('Change rejected'), findsOneWidget);
      expect(find.text('Change applied'), findsNothing);
    });
  });

  testWidgets(
    'a settings store that fails before the call releases the proposal, so '
    'the next Generate is not refused as busy',
    (tester) async {
      final drafts = MockProposedDocumentDrafts();
      final effectKey = proposed.effectKeyIn(
        QueryChatStore.actionSetId('question'),
        0,
      );
      when(() => drafts.read(effectKey)).thenAnswer((_) async => null);
      when(
        () => drafts.markOutcomeUnknown(effectKey),
      ).thenThrow(Exception('settings store is locked'));
      await pumpProposal(
        tester,
        more: [
          proposedDocumentDraftsProvider.overrideWithValue(drafts),
          proposedDocumentRecoveryProvider.overrideWith(
            (ref, key) async => ProposedDocumentRecovery.none,
          ),
        ],
      );
      await chooseWriter(tester);

      await tester.tap(find.byKey(DocumentProposalCardKeys.write));
      await tester.pumpAndSettle();

      final writing = ProviderScope.containerOf(
        tester.element(find.byType(QueryActionReview)),
      ).read(proposedDocumentsWritingProvider);
      expect(writing, isNot(contains(effectKey)));
    },
  );
}
