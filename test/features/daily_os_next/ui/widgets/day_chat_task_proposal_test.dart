import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_proposal.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/task_proposal_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/task_preview_provider.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../../../helpers/test_get_it.dart';
import '../../../../mocks/mocks.dart';
import '../../test_utils.dart';

final _day = DateTime(2026, 6, 8);
const _id = 'day_task:legal';

DayTaskProposal _proposal({
  PlanDiffChangeDecision decision = PlanDiffChangeDecision.pending,
  String? createdTaskId,
}) => DayTaskProposal(
  id: _id,
  title: 'Ask Legal whether a penguin is a passenger',
  category: const DayAgentCategory(
    id: 'cat-ops',
    name: 'Logistics & Supply',
    colorHex: 'F59E0B',
  ),
  decision: decision,
  reason: 'Legal answers before the launch.',
  createdTaskId: createdTaskId,
);

void main() {
  late RecordingDayAgent agent;
  late MockEntitiesCacheService cache;

  CategoryDefinition category(String id, String name) => CategoryDefinition(
    id: id,
    name: name,
    color: '#3A7BD5',
    createdAt: DateTime(2026, 6),
    updatedAt: DateTime(2026, 6),
    vectorClock: null,
    private: false,
    active: true,
  );

  setUp(() async {
    cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    when(() => cache.sortedCategories).thenReturn([
      category('cat-ops', 'Logistics & Supply'),
      category('cat-habitat', 'Habitat Engineering'),
    ]);
    await setUpTestGetIt(
      additionalSetup: () =>
          getIt.registerSingleton<EntitiesCacheService>(cache),
    );
  });
  tearDown(tearDownTestGetIt);

  Future<void> pump(
    WidgetTester tester, {
    DayTaskProposal? proposal,
    Error? error,
  }) async {
    agent = RecordingDayAgent(
      taskProposals: {_id: ?proposal},
      taskProposalError: error,
    );
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        DayChatTaskProposal(day: _day, proposalId: _id),
        overrides: [
          dayAgentProvider.overrideWithValue(agent),
          entitiesCacheServiceProvider.overrideWithValue(cache),
          taskPreviewProvider.overrideWith((ref, id) async => null),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  TaskProposalCard row(WidgetTester tester) =>
      tester.widget<TaskProposalCard>(find.byType(TaskProposalCard));

  testWidgets('a pending proposal shows the task, its category and why, and '
      'waits for Create task or Skip — nothing is made yet', (tester) async {
    await pump(tester, proposal: _proposal());

    expect(find.text('New task'), findsOneWidget);
    expect(
      find.text('Ask Legal whether a penguin is a passenger'),
      findsOneWidget,
    );
    expect(find.text('Logistics & Supply'), findsOneWidget);
    expect(find.text('Legal answers before the launch.'), findsOneWidget);
    expect(find.text('Create task'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(agent.taskProposalVerdicts, isEmpty);
  });

  testWidgets('Create task makes it, and the card becomes the task', (
    tester,
  ) async {
    await pump(tester, proposal: _proposal());

    await tester.tap(find.text('Create task'));
    await tester.pumpAndSettle();

    expect(agent.taskProposalVerdicts, [(id: _id, create: true)]);
    expect(find.byType(TaskProposalCard), findsNothing);
    expect(
      tester.widget<DayChatTaskRow>(find.byType(DayChatTaskRow)).taskId,
      'created-$_id',
    );
  });

  testWidgets('Skip makes nothing and the card says it was rejected', (
    tester,
  ) async {
    await pump(tester, proposal: _proposal());

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(agent.taskProposalVerdicts, [(id: _id, create: false)]);
    expect(find.byType(DayChatTaskRow), findsNothing);
    expect(row(tester).proposal.decision, PlanDiffChangeDecision.rejected);
    expect(find.text('Create task'), findsNothing);
  });

  testWidgets('the category is changed before Create, from the picker', (
    tester,
  ) async {
    await pump(tester, proposal: _proposal());

    await tester.tap(find.text('Logistics & Supply'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryPickerSheet), findsOneWidget);
    await tester.tap(find.text('Habitat Engineering'));
    await tester.pumpAndSettle();

    expect(agent.taskProposalCategories, [
      (id: _id, categoryId: 'cat-habitat'),
    ]);
    expect(agent.taskProposalVerdicts, isEmpty);
    // The card reads the proposal again, under its new category.
    expect(row(tester).proposal.category.id, 'cat-habitat');
  });

  testWidgets('the picker offers no Clear: a task needs a category', (
    tester,
  ) async {
    await pump(tester, proposal: _proposal());

    await tester.tap(find.text('Logistics & Supply'));
    await tester.pumpAndSettle();

    final sheet = tester.widget<CategoryPickerSheet>(
      find.byType(CategoryPickerSheet),
    );
    expect(sheet.allowClear, isFalse);
  });

  testWidgets('while a verdict is saved, the category cannot be changed and '
      'a second verdict is not sent', (tester) async {
    final gate = Completer<void>();
    await pump(tester, proposal: _proposal());
    agent.taskProposalGate = gate;

    await tester.tap(find.text('Create task'));
    await tester.pump();

    expect(row(tester).resolving, isTrue);
    // The category is no control while the verdict is saved.
    expect(find.byIcon(LottiIcons.chevronDown), findsNothing);
    await tester.tap(find.text('Logistics & Supply'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(CategoryPickerSheet), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(agent.taskProposalVerdicts, [(id: _id, create: true)]);
  });

  testWidgets('a verdict that fails says so and keeps the proposal offered', (
    tester,
  ) async {
    await pump(tester, proposal: _proposal(), error: StateError('offline'));

    await tester.tap(find.text('Create task'));
    await tester.pumpAndSettle();

    expect(find.text('Failed to apply change'), findsWidgets);
    expect(find.text('Create task'), findsOneWidget);
  });

  testWidgets('a created proposal is its task; a gone one is nothing', (
    tester,
  ) async {
    await pump(
      tester,
      proposal: _proposal(
        decision: PlanDiffChangeDecision.accepted,
        createdTaskId: 'task-legal',
      ),
    );
    expect(
      tester.widget<DayChatTaskRow>(find.byType(DayChatTaskRow)).taskId,
      'task-legal',
    );

    await pump(tester);
    expect(find.byType(DayChatTaskRow), findsNothing);
    expect(find.byType(TaskProposalCard), findsNothing);
  });
}
