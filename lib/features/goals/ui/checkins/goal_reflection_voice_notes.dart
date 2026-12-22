import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the recorder against a goal. Resolves with the created audio
/// entry's id, or null when the recording was discarded.
typedef GoalCheckInRecorderOpener = Future<String?> Function(
  BuildContext context, {
  required String goalEntryId,
  String? categoryId,
});

/// The voice half of the reflection sheet's Note block.
///
/// Recordings are created and linked the moment they exist — the recorder
/// already deletes a discarded partial — so dismissing the sheet can never
/// orphan audio. That is the deliberate trade: a stray recording the user can
/// see and delete beats a saved one that silently vanished.
///
/// The recordings shown here are the goal's own check-ins from today, because
/// that is what they are: a voice note attached to a reflection is a check-in,
/// and giving it a second home would put the same recording on the rail twice.
class GoalReflectionVoiceNotes extends ConsumerWidget {
  const new({
    required this.agentId,
    required this.day,
    this.enabled = true,
    this.openRecorder = openReflectionRecorder,
    super.key,
  });

  /// The recorder, defaulted to the real one and injected because the tap is
  /// behaviour worth testing without standing up the audio stack.
  final GoalCheckInRecorderOpener openRecorder;

  final String agentId;

  /// The day being reflected on — not necessarily today. Reopening
  /// yesterday's reflection must show yesterday's voice notes; showing
  /// today's instead would hide the one the user is looking for and display
  /// unrelated recordings under it.
  final DateTime day;

  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final goalEntryId = ref.watch(goalCaptureTargetProvider(agentId)).value;
    // Watched so the goal's category is loaded, and kept, by the time the
    // user taps record; the tap still awaits it in case it is not.
    ref.watch(goalCategoryIdProvider(agentId));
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
        DateUtils.isSameDay(reflectedDay, clock.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final audio in recordings) ...[
          AudioPlayerWidget(audio),
          SizedBox(height: tokens.spacing.step2),
        ],
        if (canRecord)
          Align(
            alignment: Alignment.centerLeft,
            // A text link, not a button: Material's default hover washed a
            // rectangle over the caption. The link's own ink lifts a step;
            // the fine print beside it stays quiet.
            child: DsQuietInk(
              key: const ValueKey('goal-reflection-add-voice-note'),
              // A voice note on a reflection IS a check-in: the recording is
              // linked to the goal, filed in the goal's category like the
              // composer's check-ins, and the recorder's stop path
              // transcribes it like any other check-in.
              onTap: () async {
                final categoryId = await ref.read(
                  goalCategoryIdProvider(agentId).future,
                );
                if (!context.mounted) return;
                await openRecorder(
                  context,
                  goalEntryId: goalEntryId,
                  categoryId: categoryId,
                );
              },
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

/// The real recorder opener — pure delegation to the recording strip's
/// session, which has its own tests, so it is excluded here. The take's
/// origin is the goal page the reflection is on.
// coverage:ignore-start
Future<String?> openReflectionRecorder(
  BuildContext context, {
  required String goalEntryId,
  String? categoryId,
}) =>
    ProviderScope.containerOf(
          context,
        )
        .read(recordingSessionProvider)
        .start(
          linkedId: goalEntryId,
          categoryId: categoryId,
        );
// coverage:ignore-end
