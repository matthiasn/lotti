/// The actions a goal agent's reply tells the user about, and the one extra
/// turn a wake gets when it has not taken them (ADR 0199).
///
/// A goal wake is one response. A model that writes "I'm proposing that
/// change" or "I'll remember that" and makes no call leaves the user believing
/// something that did not happen. The reply says, as data, which tools its
/// words announce (`announcedActions` on `reply_to_user`), so the check is a
/// set difference in any language rather than a reading of the prose.
library;

import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';

/// The tools a reply may announce: every goal-agent write.
const List<String> goalAnnounceableToolNames = [
  GoalAgentToolNames.proposeGoalRevision,
  GoalAgentToolNames.createGoalAd,
  GoalAgentToolNames.rerunGoalAd,
  GoalAgentToolNames.retireGoalAd,
  GoalAgentToolNames.snoozeGoalAd,
  GoalAgentToolNames.rememberGoalFact,
  GoalAgentToolNames.recordGoalObservation,
  GoalAgentToolNames.updateGoalReport,
  GoalAgentToolNames.askGoalQuestion,
  GoalAgentToolNames.proposeGoalNextStep,
  GoalAgentToolNames.proposeGoalHabitDone,
];

/// A new banner is either a created ad or a rerun of a retired one, so a
/// reply announcing one is kept by either call.
const Set<String> _bannerTools = {
  GoalAgentToolNames.createGoalAd,
  GoalAgentToolNames.rerunGoalAd,
};

/// The tools [announced] names that this wake has not [made], in the order
/// the reply listed them.
///
/// Only tools in [offered] count: a tool the wake withheld cannot be called,
/// and a turn asking for it would only invite a rejected call. Anything in
/// [announced] that is not a list of announceable tool names is ignored.
List<String> goalUnmadeAnnouncedActions({
  required Object? announced,
  required Set<String> made,
  required Set<String> offered,
}) {
  if (announced is! List) return const [];
  final bannerMade = made.any(_bannerTools.contains);
  return [
    for (final name in {...announced.whereType<String>()})
      if (goalAnnounceableToolNames.contains(name) &&
          offered.contains(name) &&
          !made.contains(name) &&
          !(bannerMade && _bannerTools.contains(name)))
        name,
  ];
}

/// The one continuation turn for [missing], as named by
/// [goalUnmadeAnnouncedActions].
String goalAnnouncedActionsPrompt(List<String> missing) =>
    'Your reply told the user about ${missing.join(', ')}, but this wake has '
    'not made ${missing.length == 1 ? 'that call' : 'those calls'}. Make '
    '${missing.length == 1 ? 'it' : 'them'} now, as the reply describes. '
    'Do not call ${GoalAgentToolNames.replyToUser} again.';

/// One wake's announcements and calls, for its strategy's continuation hook.
class GoalAnnouncedActions {
  /// The tool names this wake put on the wire. Null means every announceable
  /// tool, for a strategy built without a wake (tests).
  Set<String>? offered;

  final _made = <String>{};

  /// The reply's `announcedActions`, as the model wrote it.
  Object? announced;
  var _asked = false;

  /// Records an accepted call.
  void made(String toolName) => _made.add(toolName);

  /// The one continuation turn for announced actions not yet made, or null.
  ///
  /// Asked once a wake: a model that still does not make the call after being
  /// told has decided not to, and the wake ends as it would have.
  String? continuationPrompt() {
    if (_asked) return null;
    final missing = goalUnmadeAnnouncedActions(
      announced: announced,
      made: _made,
      offered: offered ?? {...goalAnnounceableToolNames},
    );
    if (missing.isEmpty) return null;
    _asked = true;
    return goalAnnouncedActionsPrompt(missing);
  }

  /// [prompt] for a turn the wake takes anyway (a memory recall), with the
  /// request for missing calls added: that turn may be the wake's last.
  String withContinuationPrompt(String prompt) =>
      [prompt, ?continuationPrompt()].join('\n\n');
}
