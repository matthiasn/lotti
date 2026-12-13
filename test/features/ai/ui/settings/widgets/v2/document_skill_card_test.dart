import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_card_action_menu.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/document_skill_card.dart';
import 'package:lotti/features/design_system/components/badges/design_system_badge.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../widget_test_utils.dart';

void main() {
  final status = findDocumentSkillDefault(documentSkillStatusReportId)!;

  Future<void> pumpCard(
    WidgetTester tester, {
    required DocumentSkill skill,
    String? modelName,
    VoidCallback? onTap,
    List<AiCardMenuAction> menuActions = const [],
  }) => tester.pumpWidget(
    makeTestableWidgetWithScaffold(
      DocumentSkillCard(
        skill: skill,
        modelName: modelName,
        onTap: onTap ?? () {},
        menuActions: menuActions,
      ),
    ),
  );

  testWidgets(
    'a default as shipped shows its localized name and when to use it, and '
    'no badge: the profile model it writes with is the usual case',
    (tester) async {
      var taps = 0;
      await pumpCard(
        tester,
        skill: DocumentSkill(skill: status, defaultSkill: status),
        onTap: () => taps++,
      );

      expect(find.text('Status report'), findsOneWidget);
      expect(
        find.text(
          'Where the task stands for someone outside it: progress, risks and '
          'what comes next.',
        ),
        findsOneWidget,
      );
      expect(find.text("Profile's high-end model"), findsNothing);
      expect(find.byType(DesignSystemBadge), findsNothing);
      // No actions, no menu trigger.
      expect(find.byIcon(LottiIcons.more), findsNothing);

      await tester.tap(find.text('Status report'));
      expect(taps, 1);
    },
  );

  testWidgets('a changed default names its own model and says it was '
      'customized; its menu is offered', (tester) async {
    var edits = 0;
    await pumpCard(
      tester,
      skill: DocumentSkill(
        skill: status.copyWith(
          id: documentSkillCustomizationId(status.id),
          name: 'Weekly update',
          description: '',
          preferredModelId: 'm-writer',
        ),
        defaultSkill: status,
      ),
      modelName: 'Writer Pro',
      menuActions: [
        AiCardMenuAction(
          icon: LottiIcons.edit,
          label: 'Edit',
          onSelected: () => edits++,
        ),
      ],
    );

    expect(find.text('Weekly update'), findsOneWidget);
    expect(find.text('Writer Pro'), findsOneWidget);
    expect(find.text("Profile's high-end model"), findsNothing);
    expect(find.text('Customized'), findsOneWidget);
    // Both are facts, so neither takes a colour.
    expect(
      tester
          .widgetList<DesignSystemBadge>(find.byType(DesignSystemBadge))
          .map((badge) => badge.tone),
      everyElement(DesignSystemBadgeTone.neutral),
    );
    // An empty when-to-use leaves no blank line behind.
    expect(find.byType(Text), findsNWidgets(3));

    await tester.tap(find.byIcon(LottiIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(edits, 1);
  });

  testWidgets(
    'a skill whose own model is gone says so; it does not claim the '
    "profile's model, which it would not write with",
    (tester) async {
      await pumpCard(
        tester,
        skill: DocumentSkill(
          skill: status.copyWith(
            id: documentSkillCustomizationId(status.id),
            preferredModelId: 'm-deleted',
          ),
          defaultSkill: status,
        ),
      );

      expect(find.text('Model unavailable'), findsOneWidget);
      expect(
        tester
            .widget<DesignSystemBadge>(
              find.ancestor(
                of: find.text('Model unavailable'),
                matching: find.byType(DesignSystemBadge),
              ),
            )
            .tone,
        DesignSystemBadgeTone.warning,
      );
      expect(find.text("Profile's high-end model"), findsNothing);
    },
  );
}
