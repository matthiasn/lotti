/// Route helpers for the unified Goals surface (`/goals/...`).
///
/// The goal detail, chat and wizard pages are hosted exclusively by
/// `GoalsLocation` under the unified Goals tab, so every goal route is a
/// plain path under [goalsRootPath]. Keeping the paths behind these helpers
/// (rather than inlining string literals at each call site) keeps the route
/// shape a single seam shared by pages, banners and the shell dock.
library;

/// The root path of the unified Goals tab.
const String goalsRootPath = '/goals';

/// The goal-creation wizard route.
const String goalCreatePath = '$goalsRootPath/create';

/// The guided setup: a new goal as a short talk with the coach. The form at
/// [goalCreatePath] stays one tap away from it.
const String goalSetupPath = '$goalsRootPath/new';

/// The goal-creation wizard route, opening with [intention] as the
/// intention statement — the user's own words, from wherever they said it.
String goalCreatePathWith({required String intention}) => Uri(
  path: goalCreatePath,
  queryParameters: {goalIntentionParam: intention},
).toString();

/// The query parameter [goalCreatePathWith] carries the intention in.
const String goalIntentionParam = 'intention';

/// The detail route for [agentId].
String goalDetailPath(String agentId) => '$goalsRootPath/details/$agentId';

/// The chat route for [agentId].
String goalChatPath(String agentId) => '${goalDetailPath(agentId)}/chat';

/// The edit-wizard route for [agentId].
String goalEditPath(String agentId) => '${goalDetailPath(agentId)}/edit';

/// The full check-in timeline for [agentId] — the phone's "see all" route.
String goalTimelinePath(String agentId) =>
    '${goalDetailPath(agentId)}/timeline';

/// A check-in's own entry, opened from [agentId]'s goal.
///
/// The entry stays inside the Goals tab, stacked over the page it was tapped
/// on — the goal page, or its full check-in history when [fromTimeline] — so
/// back returns there rather than switching to the Logbook.
String goalCheckInPath(
  String agentId,
  String entryId, {
  bool fromTimeline = false,
}) {
  final parent = fromTimeline
      ? goalTimelinePath(agentId)
      : goalDetailPath(agentId);
  return '$parent/entries/$entryId';
}
