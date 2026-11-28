import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/nudges/logic/nudge_private_copy.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/features/nudges/state/nudge_banner_providers.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_sheet.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

/// The larger view of a banner (`showNudgeBannerSheet`): what it shows and
/// which shared action each of its buttons hands over to. What those actions
/// then write is `nudge_banner_actions_test.dart`'s.
void main() {
  setUpAll(registerAllFallbackValues);

  NudgeBannerEntry entry({
    String? cta,
    String? tagline,
    String subjectTitle = 'Move more',
    List<NudgeRating> ratings = const [],
    Map<String, String> provenance = const {},
  }) => (
    nudge: NudgeEntityView.of(
      AgentDomainEntity.goalNudge(
        id: 'n1',
        agentId: 'goal-1',
        status: NudgeStatus.active,
        brief: NudgeBrief(
          headline: 'One more walk keeps the week moving.',
          tagline: tagline,
          cta: cta,
          tone: NudgeTone.nudge,
          animation: NudgeBannerAnimation.steady,
        ),
        briefDigest: 'd',
        ratings: ratings,
        provenance: provenance,
        createdAt: DateTime(2026, 8, 9),
        updatedAt: DateTime(2026, 8, 9),
        vectorClock: null,
      ),
    )!,
    subjectTitle: subjectTitle,
    kind: NudgeBannerKind.goal,
    tapRoute: '/goals/details/goal-1',
  );

  late MockNudgeInteractions interactions;
  late List<String> navigated;
  late ValueNotifier<bool> hostMounted;
  late ValueNotifier<bool> privateShown;

  setUp(() {
    interactions = MockNudgeInteractions();
    navigated = [];
    hostMounted = ValueNotifier(true);
    privateShown = ValueNotifier(false);
    beamToNamedOverride = navigated.add;
  });
  tearDown(() {
    beamToNamedOverride = null;
    hostMounted.dispose();
    privateShown.dispose();
  });

  Future<void> openSheet(
    WidgetTester tester,
    NudgeBannerEntry entry, {
    bool showPrivate = false,
  }) async {
    privateShown.value = showPrivate;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: ValueListenableBuilder(
            valueListenable: hostMounted,
            builder: (context, mounted, _) => !mounted
                ? const SizedBox.shrink()
                : Consumer(
                    builder: (context, ref, _) {
                      // Loaded before the sheet reads it, as the strip does.
                      ref.watch(configFlagProvider(privateFlag));
                      return TextButton(
                        onPressed: () =>
                            showNudgeBannerSheet(context, ref, entry),
                        child: const Text('host'),
                      );
                    },
                  ),
          ),
        ),
        overrides: [
          nudgeInteractionsProvider.overrideWithValue(interactions),
          configFlagProvider.overrideWith((ref, flag) {
            if (flag != privateFlag) return Stream.value(false);
            final controller = StreamController<bool>()
              ..add(privateShown.value);
            void emit() => controller.add(privateShown.value);
            privateShown.addListener(emit);
            ref.onDispose(() {
              privateShown.removeListener(emit);
              controller.close();
            });
            return controller.stream;
          }),
        ],
      ),
    );
    await tester.pump();
    await tester.tap(find.text('host'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows whose banner it is, the whole headline and the tagline, '
      'with the CTA words on the primary', (tester) async {
    await openSheet(
      tester,
      entry(cta: 'Log a walk', tagline: 'Ten minutes is plenty.'),
    );

    expect(find.text('Move more'), findsOneWidget);
    expect(find.text('One more walk keeps the week moving.'), findsOneWidget);
    expect(find.text('Ten minutes is plenty.'), findsOneWidget);
    expect(find.text('Log a walk'), findsOneWidget);
    expect(find.text('Open'), findsNothing);
    expect(find.text('Snooze'), findsOneWidget);
    expect(find.text('Rate'), findsOneWidget);
  });

  testWidgets('a headline that opens with the subject is its own byline; the '
      'actions are one row of buttons that hug their labels', (tester) async {
    await openSheet(tester, entry(subjectTitle: 'One'));

    expect(find.text('One'), findsNothing);
    expect(find.text('One more walk keeps the week moving.'), findsOneWidget);
    Rect buttonOf(String label) => tester.getRect(
      find.ancestor(
        of: find.text(label),
        matching: find.byType(DesignSystemButton),
      ),
    );
    final open = buttonOf('Open');
    final snooze = buttonOf('Snooze');
    final rate = buttonOf('Rate');
    expect(snooze.center.dy, open.center.dy);
    expect(rate.center.dy, open.center.dy);
    expect(open.right, lessThanOrEqualTo(snooze.left));
    expect(snooze.right, lessThanOrEqualTo(rate.left));
    final sheetWidth = tester.getSize(find.byType(BottomSheet)).width;
    expect(rate.right, lessThan(sheetWidth * 0.8));
    // Compact pills, full-size targets.
    expect(open.height, greaterThanOrEqualTo(TapTargets.minimum));
  });

  testWidgets('a banner without CTA words still gets a way forward, and one '
      'already rated this activation offers no Rate', (tester) async {
    await openSheet(
      tester,
      entry(
        ratings: [
          NudgeRating(activation: 1, ratedAt: DateTime(2026, 8, 9), rating: 4),
        ],
      ),
    );

    expect(find.text('Rate'), findsNothing);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(navigated, ['/goals/details/goal-1']);
    expect(find.text('Snooze'), findsNothing, reason: 'the sheet closed');
  });

  testWidgets('shows the private words while private entries are shown', (
    tester,
  ) async {
    await openSheet(
      tester,
      entry(
        provenance: const {
          nudgePrivateHeadlineKey: 'Did the physio clear the ridge?',
        },
      ),
      showPrivate: true,
    );

    expect(find.text('Did the physio clear the ridge?'), findsOneWidget);
    expect(find.text('One more walk keeps the week moving.'), findsNothing);

    // Hiding private entries takes the private words off the open sheet.
    privateShown.value = false;
    await tester.pumpAndSettle();
    expect(find.text('Did the physio clear the ridge?'), findsNothing);
    expect(find.text('One more walk keeps the week moving.'), findsOneWidget);
  });

  testWidgets('Snooze hands over to the snooze sheet without navigating', (
    tester,
  ) async {
    await openSheet(tester, entry());
    await tester.tap(find.text('Snooze'));
    await tester.pumpAndSettle();
    expect(find.text('When should it come back?'), findsOneWidget);
    expect(find.text('One more walk keeps the week moving.'), findsNothing);
    expect(navigated, isEmpty);
  });

  testWidgets('Rate hands over to the rating sheet', (tester) async {
    await openSheet(tester, entry());
    await tester.tap(find.text('Rate'));
    await tester.pumpAndSettle();
    expect(find.text('How was this banner?'), findsOneWidget);
    expect(navigated, isEmpty);
  });

  testWidgets('closing the sheet without choosing does nothing', (
    tester,
  ) async {
    await openSheet(tester, entry());
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Snooze'), findsNothing);
    expect(navigated, isEmpty);
    verifyZeroInteractions(interactions);
  });

  testWidgets('nothing runs when the calling widget is gone by the time the '
      'sheet closes', (tester) async {
    await openSheet(tester, entry());
    // The host leaves while the sheet is still up — a tab switch unmounting
    // the dock. The sheet's route lives on the navigator and outlasts it.
    hostMounted.value = false;
    await tester.pump();
    expect(find.text('host'), findsNothing);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(navigated, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
