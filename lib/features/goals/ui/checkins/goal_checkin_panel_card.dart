import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/service/goal_agent_service.dart';
import 'package:lotti/features/goals/service/goal_checkin_confirmation.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_day.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_week.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/features/speech/state/app_settings_opener.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/state/recording_start_guard.dart';
import 'package:lotti/features/speech/ui/widgets/recording/inline_recorder.dart';
import 'package:lotti/features/speech/ui/widgets/recording/recording_failure.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:lotti/widgets/transcript/folded_words.dart';
import 'package:lotti/widgets/transcript/recording_transcript.dart';
import 'package:lotti/widgets/transcript/transcript_status.dart';
import 'package:material_ui/material_ui.dart';

part 'goal_checkin_panel_day_part.dart';

/// The daily check-in of a goal that is about checking in ([GoalJournal]):
/// one card with the week to pick a day from and, under it, the one thing
/// that day asks for — record it, stop the take, confirm the recording, or
/// read how it went (ADR 0251).
///
/// The take runs inside the card, under the name of its day. When the page
/// leaves the screen mid-take the app's recording strip takes over, so no
/// take ever runs unseen.
class GoalCheckInPanelCard extends ConsumerStatefulWidget {
  const new({required this.agentId, super.key});

  final String agentId;

  @override
  ConsumerState<GoalCheckInPanelCard> createState() =>
      _GoalCheckInPanelCardState();
}

class _GoalCheckInPanelCardState extends ConsumerState<GoalCheckInPanelCard>
    with TranscriptGraceRebuild {
  /// Whether the page is the one on screen; null before the first build.
  bool? _onScreen;

  /// Whether another day was tapped during the take: the panel then says
  /// when it can be moved.
  var _askedForOtherDay = false;

  /// The recording being confirmed, moved or discarded: its buttons wait.
  String? _busyWith;

  /// Runs for a moment after a take ended here: Confirm stands where Stop
  /// was, and a double tap must not count what nobody looked at.
  Timer? _confirmGuard;

  /// The check-in whose summary the coach was seen to finish a run without
  /// writing: nothing is promised for it any more.
  String? _noSummaryFor;

  String get _agentId => widget.agentId;

  GoalCheckInPanelController get _panel =>
      ref.read(goalCheckInPanelControllerProvider(_agentId).notifier);

  /// Kept for [dispose], where no provider can be read any more.
  late final GoalCheckInPanelController _attached = _panel;

  @override
  void initState() {
    super.initState();
    _attached.attach();
    // A take that already runs is this card's to see through, up to the
    // review of what it became.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final take = ref.read(goalCheckInTakeProvider(_agentId));
      if (take != null &&
          !ref.read(goalCheckInPanelControllerProvider(_agentId)).recording) {
        _panel.record(take.day);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onScreen = TickerMode.valuesOf(context).enabled;
    final returned = onScreen && _onScreen == false;
    _onScreen = onScreen;
    if (!returned) return;
    // After the frame: a provider may not change while the tree builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // A take stopped from the strip meanwhile left the recorder open.
      if (ref.read(goalCheckInTakeProvider(_agentId)) == null &&
          ref.read(goalCheckInPanelControllerProvider(_agentId)).recording) {
        _panel.ended();
      }
    });
  }

  @override
  void dispose() {
    _confirmGuard?.cancel();
    _attached.detach();
    super.dispose();
  }

  void _guardConfirm() {
    _confirmGuard?.cancel();
    _confirmGuard = Timer(const Duration(milliseconds: 600), () {});
  }

  void _toast(String title) =>
      ScaffoldMessenger.maybeOf(context)?.showDesignSystemToast(
        tone: DesignSystemToastTone.error,
        title: title,
        replaceCurrent: true,
      );

  void _saveFailed() => _toast(context.messages.saveFailedRetry);

  /// Reads the goal's days again once a habit day was written.
  void _refreshDays() => ref
    ..invalidate(goalAgentProgressViewProvider(_agentId))
    ..invalidate(goalAgentProgressViewForSpanProvider);

  Future<void> _record(DateTime day) async {
    final failed = context.messages.goalPageLoadFailed;
    String? goalId;
    try {
      goalId = await ref.read(goalCaptureTargetProvider(_agentId).future);
    } on Object {
      goalId = null;
    }
    if (!mounted) return;
    if (goalId == null) return _toast(failed);
    setState(() => _askedForOtherDay = false);
    _panel.record(day);
  }

  Future<void> _recordingFailed(InlineRecordingFailure failure) async {
    _panel.ended();
    await showRecordingFailure(
      context,
      failure,
      onOpenSettings: ref.read(appSettingsOpenerProvider),
      onStopRunning: ref.read(recordingSessionProvider).stop,
    );
  }

  /// Runs [write] about [checkIn] with its buttons waiting.
  Future<void> _during(
    GoalAudioCheckIn checkIn,
    Future<void> Function() write,
  ) async {
    if (_busyWith != null) return;
    setState(() => _busyWith = checkIn.id);
    try {
      await write();
    } on Object {
      if (mounted) _saveFailed();
    } finally {
      if (mounted) setState(() => _busyWith = null);
    }
  }

  Future<void> _confirm(GoalCheckInPanel panel, GoalAudioCheckIn checkIn) =>
      _during(checkIn, () async {
        final goalId = await ref.read(
          goalCaptureTargetProvider(_agentId).future,
        );
        if (!mounted) return;
        if (goalId == null) return _saveFailed();
        final result = await ref
            .read(goalCheckInConfirmationServiceProvider)
            .confirm(
              agentId: _agentId,
              goalId: goalId,
              journal: panel.journal,
              checkIn: checkIn,
            );
        if (!mounted) return;
        if (!result.saved) return _saveFailed();
        if (result.habit == GoalHabitWriteResult.failed) _saveFailed();
        _panel.confirmed(checkIn.day, (
          id: checkIn.id,
          marked: result.habit == GoalHabitWriteResult.saved,
        ));
        _refreshDays();
      });

  Future<void> _undo(
    GoalCheckInPanel panel,
    GoalAudioCheckIn checkIn, {
    required bool marked,
  }) => _during(checkIn, () async {
    final saved = await ref
        .read(goalCheckInConfirmationServiceProvider)
        .undo(
          agentId: _agentId,
          journal: panel.journal,
          checkIn: checkIn,
          marked: marked,
        );
    if (!mounted) return;
    if (!saved) return _saveFailed();
    _panel.select(checkIn.day, recording: checkIn.id);
    _refreshDays();
  });

  Future<void> _move(GoalAudioCheckIn checkIn, DateTime day) =>
      _during(checkIn, () async {
        final saved = await moveGoalCheckIn(
          ref,
          agentId: _agentId,
          checkIn: checkIn,
          day: day,
        );
        if (!mounted) return;
        if (!saved) return _saveFailed();
        _panel.select(day, recording: checkIn.id);
      });

  Future<void> _changeDay(GoalAudioCheckIn checkIn) async {
    final day = await showGoalPanelDayPicker(
      context: context,
      week: ref.read(goalCheckInDaysProvider(_agentId))?.week ?? const [],
      checkIn: checkIn,
    );
    if (day == null || day == checkIn.day || !mounted) return;
    await _move(checkIn, day);
  }

  Future<void> _discard(GoalAudioCheckIn checkIn) async {
    final messages = context.messages;
    final confirmed = await showConfirmationModal(
      context: context,
      title: messages.audioRecordingDiscardDialogTitle,
      message: messages.goalPanelDiscardBody(
        formatElapsed(checkIn.audio.data.duration),
      ),
      cancelLabel: messages.goalPanelKeep,
      confirmLabel: messages.audioRecordingDiscardDialogConfirm,
    );
    if (!confirmed || !mounted) return;
    await _during(checkIn, () async {
      final deleted = await ref
          .read(journalRepositoryProvider)
          .deleteJournalEntity(checkIn.id);
      if (!mounted) return;
      if (!deleted) return _saveFailed();
      _panel.select(checkIn.day);
    });
  }

  Future<void> _markDone(GoalCheckInPanel panel) async {
    var saved = false;
    try {
      final result = await ref
          .read(goalHabitCompletionServiceProvider)
          .markDoneIfOpen(
            agentId: _agentId,
            habitId: panel.journal.habitId!,
            day: GoalWindow.dayUtc(panel.selected.day),
          );
      saved = result != GoalHabitWriteResult.failed;
    } on Object {
      saved = false;
    }
    if (!mounted) return;
    if (!saved) return _saveFailed();
    _refreshDays();
  }

  /// Whether the coach is about to sum [checkIn] up: it was confirmed here a
  /// moment ago, and the goal has a coach that may run by itself.
  bool _summaryComing(GoalCheckInPanel panel, GoalCheckIn checkIn) {
    if (panel.justConfirmed?.id != checkIn.id ||
        checkIn is! GoalAudioCheckIn ||
        _noSummaryFor == checkIn.id) {
      return false;
    }
    final identity = ref.watch(agentIdentityProvider(_agentId)).value;
    return identity is AgentIdentityEntity &&
        GoalAgentService.automaticUpdatesEnabled(identity) &&
        ref.watch(goalAgentProfileProvider(_agentId)).value != null;
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(goalCheckInTakeProvider(_agentId), (_, take) {
        // Stopped or discarded where the panel is not looking. On screen the
        // panel's own recorder reports how its take ended.
        if (take == null && !(_onScreen ?? true)) _panel.ended();
        // The answer to a tap on another day is over with the next change.
        _askedForOtherDay = false;
      })
      ..listen(agentIsRunningProvider(_agentId), (was, now) {
        // A run that began before the words were there writes nothing about
        // them; the next one does. Only a run that ended with the words in
        // hand settles whether a summary comes.
        if (was?.value != true || now.value != false) return;
        final panel = ref.read(goalCheckInPanelProvider(_agentId));
        final id = panel?.justConfirmed?.id;
        final spoken = panel?.selected.checkIns
            .whereType<GoalAudioCheckIn>()
            .where((it) => it.id == id && it.transcript != null);
        if (spoken?.isNotEmpty ?? false) setState(() => _noSummaryFor = id);
      });
    // Kept while the card is there: it is attached to this one.
    ref.watch(goalCheckInPanelControllerProvider(_agentId));
    final panel = ref.watch(goalCheckInPanelProvider(_agentId));
    if (panel == null) return const SizedBox.shrink();
    final take = ref.watch(goalCheckInTakeProvider(_agentId));
    // Watched so the goal's row is there, and kept, before Record is tapped.
    ref.watch(goalCaptureTargetProvider(_agentId));
    final tokens = context.designTokens;
    final recording = panel.stage == GoalCheckInStage.recording;
    final elsewhere = recording ? null : panel.waitingElsewhere;
    final count = ref.watch(goalHomeRowProvider(_agentId)).row.count;

    return Padding(
      // The gap travels with the card: absent, it leaves no hole.
      padding: EdgeInsets.only(top: tokens.spacing.step1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.spacing.cardItemSpacing,
        children: [
          Text(
            count == null
                ? context.messages.goalPanelLastDays(
                    panel.week.where((day) => day.counted).length,
                    panel.week.length,
                  )
                : goalHomeCountLabel(context.messages, count),
            key: const ValueKey('goal-panel-count'),
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
          DesignSystemSectionCard(
            key: const ValueKey('goal-checkin-panel'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: tokens.spacing.step4,
              children: [
                GoalCheckInWeekStrip(
                  panel: panel,
                  paused: take?.paused ?? false,
                  onSelected: (day) {
                    final another = day != panel.selected.day;
                    if (recording) {
                      setState(() => _askedForOtherDay = another);
                    } else if (another) {
                      _panel.select(day);
                    }
                  },
                ),
                ..._day(panel),
                if (elsewhere != null) _waitingElsewhere(panel, elsewhere),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
