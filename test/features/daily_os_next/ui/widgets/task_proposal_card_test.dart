import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/task_proposal_card.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

DayTaskProposal _proposal({
  PlanDiffChangeDecision decision = PlanDiffChangeDecision.pending,
  String category = 'Work',
  String? reason,
}) => DayTaskProposal(
  id: 'day_task:legal',
  title: 'Ask Legal',
  category: DayAgentCategory(id: 'c', name: category, colorHex: '3366CC'),
  decision: decision,
  reason: reason,
);

void main() {
  late List<String> taps;
  setUp(() => taps = []);

  Future<void> pump(
    WidgetTester tester,
    DayTaskProposal proposal, {
    bool resolving = false,
    double width = 420,
  }) async {
    await tester.pumpWidget(
      makeTestableWidget2(
        Material(
          child: SizedBox(
            width: width,
            child: TaskProposalCard(
              proposal: proposal,
              resolving: resolving,
              onCreate: () => taps.add('create'),
              onSkip: () => taps.add('skip'),
              onCategoryTap: () => taps.add('category'),
            ),
          ),
        ),
        mediaQueryData: const MediaQueryData(size: Size(420, 500)),
      ),
    );
    await tester.pump();
  }

  testWidgets('a waiting task offers Create and Skip and its category to '
      'change; no reason shows no line', (tester) async {
    await pump(tester, _proposal());
    final messages = tester.element(find.byType(TaskProposalCard)).messages;

    expect(find.text(messages.dailyOsNextRefineDiffNewTask), findsOneWidget);
    expect(find.byIcon(LottiIcons.chevronDown), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is Text && (w.data?.isEmpty ?? false)),
      findsNothing,
    );
    await tester.tap(find.text('Work'));
    await tester.tap(find.text(messages.dailyOsPlannerTaskProposalCreate));
    await tester.tap(find.text(messages.dailyOsPlannerTaskProposalSkip));
    expect(taps, ['category', 'create', 'skip']);
  });

  testWidgets("reads on the task cards' tier, with design-system buttons "
      'and its reason', (tester) async {
    await pump(tester, _proposal(reason: 'Before the launch.'));

    final tier = tester
        .element(find.byType(TaskProposalCard))
        .designTokens
        .typography
        .styles
        .subtitle
        .subtitle2;
    final title = tester.widget<Text>(find.text('Ask Legal'));
    expect(title.style?.fontSize, tier.fontSize);
    expect(title.style?.fontWeight, tier.fontWeight);
    expect(find.text('Before the launch.'), findsOneWidget);
    expect(find.byType(DesignSystemButton), findsNWidgets(2));
  });

  testWidgets('decided, a pill says how and nothing is left to tap', (
    tester,
  ) async {
    for (final accepted in [true, false]) {
      await pump(
        tester,
        _proposal(
          decision: accepted
              ? PlanDiffChangeDecision.accepted
              : PlanDiffChangeDecision.rejected,
        ),
      );
      final messages = tester.element(find.byType(TaskProposalCard)).messages;

      expect(
        find.text(
          accepted
              ? messages.changeSetItemConfirmed
              : messages.changeSetItemRejected,
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.text('Ask Legal')).style?.decoration,
        accepted ? null : TextDecoration.lineThrough,
      );
      expect(find.byType(DesignSystemButton), findsNothing);
      expect(find.byIcon(LottiIcons.chevronDown), findsNothing);
      await tester.tap(find.text('Work'), warnIfMissed: false);
      expect(taps, isEmpty);
    }
  });

  testWidgets('while a verdict is saved, a spinner stands in for the '
      'buttons', (tester) async {
    await pump(tester, _proposal(), resolving: true);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(DesignSystemButton), findsNothing);
  });

  testWidgets('a long category stays inside a narrow card', (tester) async {
    const name = 'A category name that is much wider than a compact phone card';
    await pump(tester, _proposal(category: name), width: 280);

    expect(find.text(name), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
