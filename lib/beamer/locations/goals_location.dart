import 'package:beamer/beamer.dart';
import 'package:lotti/features/goals/ui/pages/create_goal_agent_page.dart';
import 'package:lotti/features/goals/ui/pages/goal_agent_chat_page.dart';
import 'package:lotti/features/goals/ui/pages/goal_agent_detail_page.dart';
import 'package:lotti/features/goals/ui/pages/goal_setup_page.dart';
import 'package:lotti/features/goals/ui/pages/goal_timeline_page.dart';
import 'package:lotti/features/goals/ui/pages/unified_goals_page.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/utils/uuid.dart';
import 'package:material_ui/material_ui.dart';

/// The unified Goals tab (flag: `enable_unified_goals`): goals at the top
/// level with their habits inside.
///
/// The sole host of the goal detail, chat and wizard pages, all under
/// `/goals/...` paths. Anything malformed renders the plain list.
///
/// A check-in opened from the goal (`.../entries/:entryId`) or from its full
/// history (`.../timeline/entries/:entryId`) stays inside the Goals tab,
/// stacked over the page it was tapped on, so back returns there rather than
/// switching to the Logbook.
class GoalsLocation extends BeamLocation<BeamState> {
  new(RouteInformation super.routeInformation);

  @override
  List<String> get pathPatterns => [
    '/goals',
    '/goals/create',
    '/goals/new',
    '/goals/details/:agentId',
    '/goals/details/:agentId/edit',
    '/goals/details/:agentId/chat',
    '/goals/details/:agentId/timeline',
    '/goals/details/:agentId/entries/:entryId',
    '/goals/details/:agentId/timeline/entries/:entryId',
  ];

  @override
  List<BeamPage> buildPages(BuildContext context, BeamState state) {
    // Beamer hands `/goals/details//...` an empty id rather than none: that
    // is no goal, and renders the plain list like anything else malformed.
    final rawAgentId = state.pathParameters['agentId'];
    final agentId = rawAgentId == null || rawAgentId.isEmpty
        ? null
        : rawAgentId;
    final messages = context.messages;
    final segments = state.uri.pathSegments;
    // The history page is on the stack for its own route and under a
    // check-in opened from it.
    final onTimeline = segments.length > 3 && segments[3] == 'timeline';
    // Only a uuid is an entry: anything else leaves the page beneath on top.
    final entryId = state.pathParameters['entryId'];
    // The goal's own actions, by their whole shape: an entry route whose id
    // happens to read `chat` or `edit` is neither.
    final action = segments.length == 4 ? segments[3] : null;
    return [
      BeamPage(
        key: const ValueKey('goals'),
        title: messages.navTabTitleGoals,
        child: const UnifiedGoalsPage(),
      ),
      if (state.uri.path == goalSetupPath)
        BeamPage(
          key: const ValueKey('goals-new'),
          title: messages.goalSetupTitle,
          child: const GoalSetupPage(),
        ),
      if (state.uri.path == '/goals/create')
        BeamPage(
          key: const ValueKey('goals-create'),
          title: messages.agentsCreateGoal,
          child: CreateGoalAgentPage(
            initialIntention: state.uri.queryParameters[goalIntentionParam],
          ),
        ),
      if (agentId != null)
        BeamPage(
          key: ValueKey('goals-details-$agentId'),
          title: messages.navTabTitleGoals,
          child: GoalAgentDetailPage(agentId: agentId),
        ),
      if (agentId != null && action == 'chat')
        BeamPage(
          key: ValueKey('goals-details-$agentId-chat'),
          title: messages.goalChatPageTitle,
          child: GoalAgentChatPage(agentId: agentId),
        ),
      if (agentId != null && onTimeline)
        BeamPage(
          key: ValueKey('goals-details-$agentId-timeline'),
          title: messages.goalCheckInsTitle,
          child: GoalTimelinePage(agentId: agentId),
        ),
      if (agentId != null && isUuid(entryId))
        BeamPage(
          key: ValueKey('goals-details-$agentId-entry-$entryId'),
          popToNamed: onTimeline
              ? goalTimelinePath(agentId)
              : goalDetailPath(agentId),
          child: EntryDetailsPage(
            itemId: entryId!,
            route: goalCheckInPath(
              agentId,
              entryId,
              fromTimeline: onTimeline,
            ),
          ),
        ),
      if (agentId != null && action == 'edit')
        BeamPage(
          key: ValueKey('goals-details-$agentId-edit'),
          title: messages.goalFormEditTitle,
          child: CreateGoalAgentPage(agentId: agentId),
        ),
    ];
  }
}
