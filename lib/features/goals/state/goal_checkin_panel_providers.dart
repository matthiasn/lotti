import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/model/goal_checkin_summary.dart';
import 'package:lotti/features/goals/service/goal_checkin_compactor.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/providers/agent_repository_providers.dart';

/// The goal's [GoalJournal] while it is one and is active: what decides
/// whether its page has the check-in panel. Null for every other goal.
final ProviderFamily<GoalJournal?, String> goalJournalProvider = Provider
    .autoDispose
    .family<GoalJournal?, String>((ref, agentId) {
      final spec = ref.watch(goalAgentHealthProvider(agentId)).value?.spec;
      final identity = ref.watch(agentIdentityProvider(agentId)).value;
      if (spec == null ||
          identity is! AgentIdentityEntity ||
          identity.lifecycle != AgentLifecycle.active) {
        return null;
      }
      return goalJournalOf(spec);
    }, name: 'goalJournalProvider');

/// The days the check-in panel shows; null for a goal without the panel.
final ProviderFamily<GoalCheckInDays?, String> goalCheckInDaysProvider =
    Provider.autoDispose.family<GoalCheckInDays?, String>((ref, agentId) {
      final journal = ref.watch(goalJournalProvider(agentId));
      if (journal == null) return null;
      return goalCheckInDays(
        // Turns over at midnight with no write to say so.
        today: ref.watch(taskDueDayProvider),
        journal: journal,
        entries: ref.watch(goalCheckInEntriesProvider(agentId)),
        progress: journal.habitId == null
            ? null
            : ref
                  .watch(
                    goalAgentProgressViewForSpanProvider(
                      goalHomeProgressRequest(agentId),
                    ),
                  )
                  .value,
      );
    }, name: 'goalCheckInDaysProvider');

/// The day of the goal's running take, and whether it is paused; null while
/// none runs. A take the goal started without a day is about today.
final ProviderFamily<({DateTime day, bool paused})?, String>
goalCheckInTakeProvider = Provider.autoDispose
    .family<({DateTime day, bool paused})?, String>((ref, agentId) {
      final goalId = ref.watch(goalEntryIdProvider(agentId));
      if (goalId == null) return null;
      final take = ref.watch(
        audioRecorderControllerProvider.select(
          (state) => state.isActiveSessionFor(goalId)
              ? (
                  day: state.checkInDay,
                  paused: state.status == AudioRecorderStatus.paused,
                )
              : null,
        ),
      );
      return take == null
          ? null
          : (
              day: take.day ?? ref.watch(taskDueDayProvider),
              paused: take.paused,
            );
    }, name: 'goalCheckInTakeProvider');

/// What the user did on the panel since the page opened.
typedef GoalCheckInPanelChoice = ({
  /// The day tapped; null before any tap.
  DateTime? day,

  /// Whether a take was asked for and has not ended.
  bool recording,

  /// The recording a take just became, or the one just moved.
  String? saved,
  GoalCheckInConfirmed? confirmed,
});

/// Holds [GoalCheckInPanelChoice] for one goal's page.
class GoalCheckInPanelController extends Notifier<GoalCheckInPanelChoice> {
  new(this._agentId);

  final String _agentId;

  /// How many cards draw the panel. A card's recorder says how its take
  /// ended; without a card nobody would.
  var _cards = 0;

  static const GoalCheckInPanelChoice _none = (
    day: null,
    recording: false,
    saved: null,
    confirmed: null,
  );

  @override
  GoalCheckInPanelChoice build() {
    ref
      ..listen(goalCheckInTakeProvider(_agentId), (_, _) => _settle())
      ..listen(goalCheckInEntriesProvider(_agentId), (was, now) {
        // Deleted elsewhere: it is not one still being saved.
        bool holds(List<JournalEntity>? entries) =>
            entries?.any(
              (it) => it.meta.id == state.saved && !it.isDeleted,
            ) ??
            false;
        if (holds(was) && !holds(now)) ended();
      });
    return _none;
  }

  /// A card draws the panel from now on, until [detach].
  void attach() => _cards++;

  void detach() {
    _cards--;
    // Not while the tree is taken down.
    scheduleMicrotask(() {
      if (ref.mounted) _settle();
    });
  }

  /// Drops a request to record that no card and no take stands behind: the
  /// next card to open would start another take for it, untold.
  void _settle() {
    if (_cards == 0 &&
        state.recording &&
        ref.read(goalCheckInTakeProvider(_agentId)) == null) {
      ended();
    }
  }

  /// Shows [day], and of its recordings [recording] when that one was just
  /// moved there or stopped counting.
  void select(DateTime day, {String? recording}) =>
      state = (day: day, recording: false, saved: recording, confirmed: null);

  /// Starts a take for [day]: the panel's recorder starts it when it shows.
  void record(DateTime day) =>
      state = (day: day, recording: true, saved: null, confirmed: null);

  /// [record] once the goal has the row a take is linked to; false when it
  /// has none, and the take would be lost to the goal.
  Future<bool> recordWhenReady(DateTime day) async {
    String? goalId;
    try {
      goalId = await ref.read(goalCaptureTargetProvider(_agentId).future);
    } on Object {
      goalId = null;
    }
    // Asked for on a page that is gone by now, nothing starts.
    if (ref.mounted && _cards > 0 && goalId != null) record(day);
    return goalId != null;
  }

  /// The take for the day ended as [entryId], or as nothing.
  void ended([String? entryId]) => state = (
    day: state.day,
    recording: false,
    saved: entryId,
    confirmed: null,
  );

  void confirmed(DateTime day, GoalCheckInConfirmed confirmed) =>
      state = (day: day, recording: false, saved: null, confirmed: confirmed);
}

final NotifierProviderFamily<
  GoalCheckInPanelController,
  GoalCheckInPanelChoice,
  String
>
goalCheckInPanelControllerProvider = NotifierProvider.autoDispose
    .family<GoalCheckInPanelController, GoalCheckInPanelChoice, String>(
      GoalCheckInPanelController.new,
      name: 'goalCheckInPanelControllerProvider',
    );

/// The check-in panel as the page draws it; null for a goal without one.
///
/// It opens on the day of a running take, else on the newest day with a
/// recording still to confirm, else on today.
final ProviderFamily<GoalCheckInPanel?, String> goalCheckInPanelProvider =
    Provider.autoDispose.family<GoalCheckInPanel?, String>((ref, agentId) {
      final journal = ref.watch(goalJournalProvider(agentId));
      final days = ref.watch(goalCheckInDaysProvider(agentId));
      if (journal == null || days == null) return null;
      final (:week, :older) = days;
      final all = [...older, ...week];
      final choice = ref.watch(goalCheckInPanelControllerProvider(agentId));
      final take = ref.watch(goalCheckInTakeProvider(agentId));
      final day =
          take?.day ??
          choice.day ??
          all.reversed.where((day) => day.waiting.isNotEmpty).firstOrNull?.day;
      final selected =
          all.where((entry) => entry.day == day).firstOrNull ??
          (take != null || choice.recording
              // A take that ran past the week's edge keeps its day.
              ? GoalCheckInDay(day: day!)
              : week.last);
      final justSaved =
          choice.saved != null &&
          !all.any(
            (day) =>
                day.waiting.any((it) => it.id == choice.saved) ||
                day.checkIns.any((it) => it.id == choice.saved),
          );
      return GoalCheckInPanel(
        journal: journal,
        week: week,
        older: older,
        saved: choice.saved,
        selected: selected,
        stage: take != null || choice.recording
            ? GoalCheckInStage.recording
            : justSaved || selected.waiting.isNotEmpty
            ? GoalCheckInStage.review
            : selected.counted || selected.checkIns.isNotEmpty
            ? GoalCheckInStage.read
            : GoalCheckInStage.record,
        justSaved: justSaved,
        justConfirmed: choice.confirmed,
      );
    }, name: 'goalCheckInPanelProvider');

/// What the coach wrote down about a check-in, as one paragraph; null while
/// there is nothing. Read again when the coach has run.
final FutureProviderFamily<String?, ({String agentId, String entryId})>
goalCheckInSummaryTextProvider = FutureProvider.autoDispose
    .family<String?, ({String agentId, String entryId})>((ref, key) async {
      ref.watch(agentUpdateStreamProvider(key.agentId));
      final payload = await ref
          .watch(agentRepositoryProvider)
          .getEntity(
            '${goalCheckInSummaryId(key.agentId, key.entryId)}:payload',
          );
      if (payload is! AgentMessagePayloadEntity) return null;
      final text = GoalCheckInSummary.fromContent(
        payload.id,
        payload.content,
      )?.whatHappened.replaceAll(RegExp(r'\s+'), ' ').trim();
      return text == null || text.isEmpty ? null : text;
    }, name: 'goalCheckInSummaryTextProvider');
