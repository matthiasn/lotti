import 'package:beamer/beamer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/locations/goals_location.dart';
import 'package:lotti/features/goals/ui/pages/create_goal_agent_page.dart';
import 'package:lotti/features/goals/ui/pages/goal_agent_chat_page.dart';
import 'package:lotti/features/goals/ui/pages/goal_agent_detail_page.dart';
import 'package:lotti/features/goals/ui/pages/goal_setup_page.dart';
import 'package:lotti/features/goals/ui/pages/goal_timeline_page.dart';
import 'package:lotti/features/goals/ui/pages/unified_goals_page.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';

import '../../widget_test_utils.dart';

void main() {
  group('GoalsLocation', () {
    Future<List<BeamPage>> pagesFor(
      WidgetTester tester,
      String path, [
      Map<String, String> params = const {},
    ]) async {
      // Titles resolve through localizations, so buildPages needs a real
      // localized context rather than a mock.
      late BuildContext captured;
      await tester.pumpWidget(
        makeTestableWidget(
          Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      final routeInformation = RouteInformation(uri: Uri.parse(path));
      final location = GoalsLocation(routeInformation);
      final state = BeamState.fromRouteInformation(routeInformation);
      return location.buildPages(
        captured,
        state.copyWith(pathParameters: {...state.pathParameters, ...params}),
      );
    }

    test(
      'pathPatterns cover list, create, detail, edit, chat, timeline and a '
      'check-in opened from either',
      () {
        final location = GoalsLocation(
          RouteInformation(uri: Uri.parse('/goals')),
        );
        expect(location.pathPatterns, [
          '/goals',
          '/goals/create',
          '/goals/new',
          '/goals/details/:agentId',
          '/goals/details/:agentId/edit',
          '/goals/details/:agentId/chat',
          '/goals/details/:agentId/timeline',
          '/goals/details/:agentId/entries/:entryId',
          '/goals/details/:agentId/timeline/entries/:entryId',
        ]);
      },
    );

    testWidgets('the root path builds only the list page, localized', (
      tester,
    ) async {
      final pages = await pagesFor(tester, '/goals');
      expect(pages.length, 1);
      expect(pages.single.key, const ValueKey('goals'));
      expect(pages.single.title, 'Goals');
      expect(pages.single.child, isA<UnifiedGoalsPage>());
    });

    testWidgets('an unknown sub-path still renders only the goals root '
        'page', (tester) async {
      // Anything malformed renders the plain list, mirroring the agents tab.
      final pages = await pagesFor(tester, '/goals/unknown');
      expect(pages.length, 1);
      expect(pages.single.key, const ValueKey('goals'));
      expect(pages.single.child, isA<UnifiedGoalsPage>());
    });

    testWidgets('hosts the guided setup under /goals/new, over the list', (
      tester,
    ) async {
      final pages = await pagesFor(tester, goalSetupPath);
      expect(pages.length, 2);
      expect(pages.first.child, isA<UnifiedGoalsPage>());
      expect(pages.last.key, const ValueKey('goals-new'));
      expect(pages.last.child, isA<GoalSetupPage>());
    });

    testWidgets('hosts the creation wizard under /goals/create', (
      tester,
    ) async {
      // The tab's primary actions must work — and Back must return here —
      // even when the independent agents flag is off.
      final pages = await pagesFor(tester, '/goals/create');
      expect(pages.length, 2);
      expect(pages.last.key, const ValueKey('goals-create'));
      expect(pages.last.child, isA<CreateGoalAgentPage>());
      expect(
        (pages.last.child as CreateGoalAgentPage).initialIntention,
        isNull,
      );
    });

    testWidgets('the creation wizard takes an intention said elsewhere from '
        'the route', (tester) async {
      final pages = await pagesFor(
        tester,
        goalCreatePathWith(intention: 'Swim every morning'),
      );
      expect(pages.last.key, const ValueKey('goals-create'));
      expect(
        (pages.last.child as CreateGoalAgentPage).initialIntention,
        'Swim every morning',
      );
    });

    testWidgets('hosts the goal detail, chat, timeline and edit pages under '
        '/goals/details', (tester) async {
      final detail = await pagesFor(
        tester,
        '/goals/details/goal-1',
        {'agentId': 'goal-1'},
      );
      expect(detail.length, 2);
      expect(detail.last.key, const ValueKey('goals-details-goal-1'));
      expect(detail.last.child, isA<GoalAgentDetailPage>());

      final chat = await pagesFor(
        tester,
        '/goals/details/goal-1/chat',
        {'agentId': 'goal-1'},
      );
      expect(chat.length, 3);
      expect(chat.last.key, const ValueKey('goals-details-goal-1-chat'));
      expect(chat.last.child, isA<GoalAgentChatPage>());

      final timeline = await pagesFor(
        tester,
        '/goals/details/goal-1/timeline',
        {'agentId': 'goal-1'},
      );
      // Stacked on the detail page, so back returns to the goal rather than
      // to the goals list.
      expect(timeline.length, 3);
      expect(
        timeline.last.key,
        const ValueKey('goals-details-goal-1-timeline'),
      );
      expect(timeline.last.child, isA<GoalTimelinePage>());

      final edit = await pagesFor(
        tester,
        '/goals/details/goal-1/edit',
        {'agentId': 'goal-1'},
      );
      expect(edit.length, 3);
      expect(edit.last.key, const ValueKey('goals-details-goal-1-edit'));
      final editPage = edit.last.child as CreateGoalAgentPage;
      expect(editPage.agentId, 'goal-1');
    });

    group('a check-in opened from a goal', () {
      const entryId = '22222222-2222-4222-8222-222222222222';

      testWidgets('from the goal page: stacked over the goal, so back '
          'returns to the goal, not the Logbook', (tester) async {
        const path = '/goals/details/goal-1/entries/$entryId';
        final pages = await pagesFor(
          tester,
          path,
          {'agentId': 'goal-1', 'entryId': entryId},
        );

        expect(pages.length, 3);
        expect(pages[1].child, isA<GoalAgentDetailPage>());
        expect(
          pages.last.key,
          const ValueKey('goals-details-goal-1-entry-$entryId'),
        );
        expect(pages.last.popToNamed, '/goals/details/goal-1');
        final entry = pages.last.child as EntryDetailsPage;
        expect(entry.itemId, entryId);
        // Where the entry's action bar holds a take: this page, not the
        // entry's Logbook route.
        expect(entry.route, path);
      });

      testWidgets('from the history: stacked over the history, so back '
          'returns to the history', (tester) async {
        const path = '/goals/details/goal-1/timeline/entries/$entryId';
        final pages = await pagesFor(
          tester,
          path,
          {'agentId': 'goal-1', 'entryId': entryId},
        );

        expect(pages.length, 4);
        expect(pages[1].child, isA<GoalAgentDetailPage>());
        expect(pages[2].child, isA<GoalTimelinePage>());
        expect(pages.last.popToNamed, '/goals/details/goal-1/timeline');
        final entry = pages.last.child as EntryDetailsPage;
        expect(entry.itemId, entryId);
        expect(entry.route, path);
      });

      testWidgets('an entry id that is no uuid leaves the goal page on top', (
        tester,
      ) async {
        final pages = await pagesFor(
          tester,
          '/goals/details/goal-1/entries/nope',
          {'agentId': 'goal-1', 'entryId': 'nope'},
        );
        expect(pages.length, 2);
        expect(pages.last.child, isA<GoalAgentDetailPage>());
      });

      testWidgets('an entry id that is no uuid leaves the history on top', (
        tester,
      ) async {
        final pages = await pagesFor(
          tester,
          '/goals/details/goal-1/timeline/entries/nope',
          {'agentId': 'goal-1', 'entryId': 'nope'},
        );
        expect(pages.length, 3);
        expect(pages.last.child, isA<GoalTimelinePage>());
      });

      testWidgets('an entry id that reads like a goal action opens neither '
          'the chat nor the editor', (tester) async {
        for (final id in ['chat', 'edit']) {
          final overGoal = await pagesFor(
            tester,
            '/goals/details/goal-1/entries/$id',
            {'agentId': 'goal-1', 'entryId': id},
          );
          expect(overGoal.length, 2, reason: id);
          expect(overGoal.last.child, isA<GoalAgentDetailPage>(), reason: id);

          final overHistory = await pagesFor(
            tester,
            '/goals/details/goal-1/timeline/entries/$id',
            {'agentId': 'goal-1', 'entryId': id},
          );
          expect(overHistory.length, 3, reason: id);
          expect(overHistory.last.child, isA<GoalTimelinePage>(), reason: id);
        }
      });

      testWidgets('an empty goal id is no goal: the plain list, no entry '
          'page', (tester) async {
        // Beamer matches `/goals/details//entries/<id>` and hands over an
        // empty agent id rather than none.
        for (final path in [
          '/goals/details//entries/$entryId',
          '/goals/details//timeline/entries/$entryId',
        ]) {
          final pages = await pagesFor(
            tester,
            path,
            {'agentId': '', 'entryId': entryId},
          );
          expect(pages.length, 1, reason: path);
          expect(pages.single.child, isA<UnifiedGoalsPage>(), reason: path);
        }
      });

      testWidgets('a path that carries no goal at all builds the plain '
          'list', (tester) async {
        final pages = await pagesFor(
          tester,
          '/goals/details//entries/$entryId',
          {'entryId': entryId},
        );
        expect(pages.length, 1);
        expect(pages.single.child, isA<UnifiedGoalsPage>());
      });
    });
  });
}
