import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/speech/state/app_settings_opener.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/state/recording_start_guard.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/features/speech/ui/widgets/recording/inline_recorder.dart';
import 'package:lotti/features/speech/ui/widgets/recording/recording_failure.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The voice half of the reflection sheet's Note block.
///
/// Recordings are created and linked the moment they exist — the recorder
/// already deletes a discarded partial — so dismissing the sheet can never
/// orphan audio. That is the deliberate trade: a stray recording the user can
/// see and delete beats a saved one that silently vanished.
///
/// The take runs in the sheet, in the recorder every check-in shares: the
/// recording strip is under the sheet, where nobody would see it.
///
/// The recordings shown here are the goal's own check-ins from today, because
/// that is what they are: a voice note attached to a reflection is a check-in,
/// and giving it a second home would put the same recording on the rail twice.
class GoalReflectionVoiceNotes extends ConsumerStatefulWidget {
  const new({
    required this.agentId,
    required this.day,
    this.enabled = true,
    super.key,
  });

  final String agentId;

  /// The day being reflected on — not necessarily today. Reopening
  /// yesterday's reflection must show yesterday's voice notes; showing
  /// today's instead would hide the one the user is looking for and display
  /// unrelated recordings under it.
  final DateTime day;

  final bool enabled;

  @override
  ConsumerState<GoalReflectionVoiceNotes> createState() =>
      _GoalReflectionVoiceNotesState();
}

class _GoalReflectionVoiceNotesState
    extends ConsumerState<GoalReflectionVoiceNotes> {
  /// Whether a take was asked for here and has not ended.
  bool _recording = false;

  void _ended() => setState(() => _recording = false);

  Future<void> _failed(InlineRecordingFailure failure) async {
    _ended();
    await showRecordingFailure(
      context,
      failure,
      onOpenSettings: ref.read(appSettingsOpenerProvider),
      onStopRunning: ref.read(recordingSessionProvider).stop,
    );
  }

  @override
  Widget build(BuildContext context) {
    final GoalReflectionVoiceNotes(:agentId, :day, :enabled) = widget;
    final tokens = context.designTokens;
    final goalEntryId = ref.watch(goalCaptureTargetProvider(agentId)).value;
    final category = ref.watch(goalCategoryIdProvider(agentId));
    final reflectedDay = day.toLocal();
    final recordings = [
      for (final entity in ref.watch(goalCheckInEntriesProvider(agentId)))
        if (entity is JournalAudio &&
            !entity.isDeleted &&
            // The day it is about: a note recorded later for this day is
            // this day's note.
            DateUtils.isSameDay(GoalAudioCheckIn(entity).day, reflectedDay))
          entity,
    ]..sort((a, b) => b.meta.dateFrom.compareTo(a.meta.dateFrom));

    // Recording always lands on the moment it happens, so offering it under a
    // past day would file today's words as yesterday's. Past reflections stay
    // readable; only capture is withheld.
    final canRecord =
        enabled &&
        goalEntryId != null &&
        DateUtils.isSameDay(reflectedDay, clock.now()) &&
        // Its check-in panel records, under the name of the day.
        ref.watch(goalJournalProvider(agentId)) == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final audio in recordings) ...[
          AudioPlayerWidget(audio),
          SizedBox(height: tokens.spacing.step2),
        ],
        // A take runs on past midnight: only starting one is for today.
        if (_recording && goalEntryId != null)
          InlineRecorder(
            linkedId: goalEntryId,
            // The goal's category, like the composer's check-ins.
            categoryId: category.value,
            showStatus: true,
            transcriptionHandledByCaller: false,
            onRecorded: (_, _) => _ended(),
            onDiscarded: _ended,
            onFailed: _failed,
          )
        else if (canRecord)
          Align(
            alignment: Alignment.centerLeft,
            // A text link, not a button: Material's default hover washed a
            // rectangle over the caption. The link's own ink lifts a step;
            // the fine print beside it stays quiet.
            child: DsQuietInk(
              key: const ValueKey('goal-reflection-add-voice-note'),
              // Not before the category is known: the recorder files the take
              // the moment it starts.
              onTap: category.isLoading && !category.hasValue
                  ? null
                  : () => setState(() => _recording = true),
              borderRadius: BorderRadius.circular(tokens.radii.s),
              builder: (context, highlighted) {
                final ink = highlighted
                    ? tokens.colors.interactive.hover
                    : tokens.colors.interactive.enabled;
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LottiIcons.mic,
                        size: IconSizes.xs,
                        color: ink,
                      ),
                      SizedBox(width: tokens.spacing.step2),
                      Text(
                        context.messages.goalCheckInAddVoiceNote,
                        style: tokens.typography.styles.body.bodySmall.copyWith(
                          color: ink,
                        ),
                      ),
                      SizedBox(width: tokens.spacing.step2),
                      Flexible(
                        child: Text(
                          context.messages.goalCheckInNoteKeptSeparate,
                          style: tokens.typography.styles.others.caption
                              .copyWith(
                                color: tokens.colors.text.lowEmphasis,
                              ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
