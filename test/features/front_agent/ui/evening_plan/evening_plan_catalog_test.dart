import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/front_agent/model/front_reply_surface.dart';
import 'package:lotti/features/front_agent/ui/a2ui/front_reply_catalog.dart';
import 'package:lotti/features/front_agent/ui/a2ui/front_reply_surfaces.dart';
import 'package:lotti/features/front_agent/ui/evening_plan/evening_plan_catalog.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

void main() {
  /// One planning turn drawn on the front chat's surfaces host, each part a
  /// line naming the component and its props; quick replies are the chat's.
  Future<List<String>> pump(
    WidgetTester tester,
    List<Map<String, Object?>> parts, {
    bool canReply = true,
  }) async {
    final said = <String>[];
    await tester.pumpWidget(
      makeTestableWidget(
        FrontReplySurfaces(
          surfaces: {
            'turn': FrontReplySurface(
              composeEveningPlanSurface(eveningPlanSurfaceId(3), parts),
            ),
          },
          catalogs: [eveningPlanCatalog],
          logger: MockDomainLogger(),
          onQuickReply: said.add,
          child: Builder(
            builder: (context) {
              final surface = FrontReplySurfaces.surfaceOf(context, 'turn')!;
              return FrontReplyScope(
                surface: surface,
                prose: Text.new,
                onOpen: (_) {},
                onOpenTask: (_) {},
                canReply: canReply,
                child: EveningPlanPartScope(
                  turn: 3,
                  build: (context, turn, part) => Text(
                    '$turn: ${part['component']} '
                            '${part[EveningPlanParts.itemProp] ?? ''}'
                        .trim(),
                  ),
                  child: A2uiSurface(surface: surface),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    return said;
  }

  testWidgets("draws a turn's parts in order, with their props", (
    tester,
  ) async {
    await pump(tester, [
      eveningPlanPart(EveningPlanParts.dayShape),
      eveningPlanPart(EveningPlanParts.estimate, {
        EveningPlanParts.itemProp: 'tax',
      }),
    ]);

    expect(find.text('3: DayShape'), findsOneWidget);
    expect(find.text('3: Estimate tax'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('3: DayShape')).dy,
      lessThan(tester.getTopLeft(find.text('3: Estimate tax')).dy),
    );
  });

  group('quick replies are the front chat’s own', () {
    final replies = eveningPlanPart(EveningPlanParts.quickReplies, {
      EveningPlanParts.optionsProp: ['An hour', 'Two hours'],
    });

    testWidgets("a tap answers in the reply's words", (tester) async {
      final said = await pump(tester, [replies]);

      await tester.tap(
        find.byKey(const ValueKey('front-quick-reply-Two hours')),
      );
      await tester.pump();

      expect(said, ['Two hours']);
    });

    testWidgets('cannot be tapped where the chat cannot reply', (
      tester,
    ) async {
      await pump(tester, [replies], canReply: false);

      expect(
        tester
            .widgetList<DesignSystemChip>(find.byType(DesignSystemChip))
            .map((chip) => chip.onPressed),
        everyElement(isNull),
      );
    });
  });
}
