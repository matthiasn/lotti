import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/ui/playback_failure_toast.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// The utterance the coach speaks the Goals page under, apart from any one
/// goal's report: her mouth and the play control follow the same playback.
const goalsCoachSpeechSourceId = 'goals-coach';

/// The coach at the top of the Goals page: her one line about today
/// ([goalCoachLine]) and a control that says it aloud with the rows that wait
/// ([goalCoachSpokenText]).
///
/// The page never speaks by itself: she talks when the control, or her
/// figure, is tapped. Her line is counted from [entries] without a model, so
/// it changes in the same frame as a row marked done.
class GoalCoachCard extends ConsumerWidget {
  const new({
    required this.entries,
    required this.today,
    super.key,
  });

  final List<GoalHomeEntry> entries;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final locale = Localizations.localeOf(context);
    final line = goalCoachLine(messages, entries);
    final spoken = goalCoachSpokenText(
      messages,
      entries,
      today: today,
      locale: locale.toLanguageTag(),
    );
    // The page has no profile of its own: she speaks with the voice of the
    // first goal's agent, else the on-device one.
    final voice = TtsCloudRoute.fromProfile(
      entries.isEmpty
          ? null
          : ref
                .watch(goalAgentResolvedSetupProvider(entries.first.agentId))
                .value
                ?.profile,
      languageCode: locale.languageCode,
    );
    return CoachCard(
      key: const ValueKey('goal-coach-card'),
      sourceId: goalsCoachSpeechSourceId,
      line: line,
      spoken: spoken,
      voice: voice,
      action: GoalTodaySessionButton(
        door: GoalTodayDoor.goals,
        entries: entries,
      ),
    );
  }
}

/// The coach's card as Goals and the day page both draw it: her figure, her
/// one [line], what she offers under it ([action]) and a control that says
/// [spoken] aloud under [sourceId] in [voice].
///
/// The card never speaks by itself: she talks when the control, or her
/// figure, is tapped.
class CoachCard extends ConsumerWidget {
  const new({
    required this.sourceId,
    required this.line,
    required this.spoken,
    required this.voice,
    this.dressedFor,
    this.action,
    super.key,
  });

  /// The utterance her mouth and the play control follow.
  final String sourceId;

  /// What her figure is dressed for, when another figure on the page shows
  /// her too; [sourceId] otherwise.
  final String? dressedFor;

  final String line;
  final String spoken;
  final TtsCloudRoute? voice;

  /// Under her line: the session she offers.
  final Widget? action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final canSpeak =
        spoken.isNotEmpty && SummaryReadAloudButton.canSpeak(ref, voice);
    final companionEnabled =
        ref.watch(configFlagProvider(enableCompanionFlag)).value ?? false;
    listenForPlaybackFailure(ref, context, sourceId);

    return DesignSystemSectionCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.spacing.step4,
        children: [
          if (companionEnabled)
            // Too small to watch her mouth: a tap stands her up large,
            // saying the same words.
            Semantics(
              button: true,
              label: messages.aiCardCompanionOpenFullScreen,
              child: GestureDetector(
                key: const ValueKey('goal-coach-figure'),
                onTap: () => openCompanionStage(
                  context,
                  sourceId: sourceId,
                  spokenText: spoken,
                  cloudRoute: voice,
                  dressedFor: dressedFor,
                ),
                child: Container(
                  width: ControlSizes.avatar,
                  height: ControlSizes.avatar,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: tokens.colors.surface.enabled,
                    borderRadius: BorderRadius.circular(tokens.radii.m),
                    border: Border.all(color: tokens.colors.decorative.level01),
                  ),
                  child: ExcludeSemantics(
                    child: CompanionSpeaker(
                      sourceId: sourceId,
                      dressedFor: dressedFor,
                      framing: CompanionFraming.bust,
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: tokens.spacing.step2,
              children: [
                Text(
                  messages.goalCoachTitle,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
                // Announced when it changes: a row marked done is answered
                // here, not only by the row.
                Semantics(
                  liveRegion: true,
                  child: Text(
                    line,
                    key: const ValueKey('goal-coach-line'),
                    style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                ),
                ?action,
              ],
            ),
          ),
          if (canSpeak)
            SummaryReadAloudButton(
              sourceId: sourceId,
              text: spoken,
              cloudRoute: voice,
              playLabel: messages.goalCoachPlayAloud,
            ),
        ],
      ),
    );
  }
}
