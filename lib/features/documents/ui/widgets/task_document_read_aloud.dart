import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/engine/speech_text.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/ui/playback_failure_toast.dart';
import 'package:lotti/features/tts/ui/tts_model_download_prompt.dart';
import 'package:lotti/features/tts/ui/widgets/tts_source_play_button.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/markdown/markdown_title.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the read-aloud's parts by.
abstract final class TaskDocumentReadAloudKeys {
  static const companion = Key('task-document-read-aloud-companion');
  static const label = Key('task-document-read-aloud-label');
  static const expandBadge = Key('task-document-read-aloud-expand-badge');
  static const barStop = Key('task-document-read-aloud-bar-stop');
}

/// The utterance document [documentId] is read aloud under: its own, so the
/// task summary's control — which speaks under the task's id — never
/// animates for it.
String taskDocumentSpeechSourceId(String documentId) =>
    'task-document:$documentId';

/// The most characters of a document one read speaks. A read is one
/// utterance — one request to a cloud voice, whose shortest limit among the
/// curated models is 10,000 characters, and one clip built whole in memory
/// by the on-device voice — so a document is read up to here, about six
/// minutes of speech, and the reader is told it was cut.
///
/// A read can only be started and stopped: it has no pause, and no way on
/// past this point.
const taskDocumentSpeechMaxLength = 6000;

/// What the voice says for a document: its [title], then its text as a
/// voice should get it — without the heading that only repeats the title
/// ([withoutRepeatedTitle]) and without Markdown's markers and blocks
/// ([withoutDocumentMarkdown]). Empty when the document has neither.
///
/// A text longer than [maxLength] is `cut` to its first part: at the last
/// paragraph break that fits, else the last line break, else the last
/// space, so the voice never stops inside a word. A break counts only in
/// the second half of what fits: one long paragraph under the title is cut
/// at a line or a word, not back to the title alone.
({String text, bool cut}) taskDocumentSpeechText({
  required String title,
  required String markdown,
  int maxLength = taskDocumentSpeechMaxLength,
}) {
  final body = withoutDocumentMarkdown(withoutRepeatedTitle(markdown, title));
  final text = [
    title.trim(),
    body,
  ].where((part) => part.isNotEmpty).join('\n\n');
  if (text.length <= maxLength) return (text: text, cut: false);
  final head = text.substring(0, maxLength);
  for (final boundary in const ['\n\n', '\n', ' ']) {
    final at = head.lastIndexOf(boundary);
    if (at >= maxLength ~/ 2) {
      return (text: head.substring(0, at).trimRight(), cut: true);
    }
  }
  return (text: head, cut: true);
}

/// Reads a task's document aloud, as the task's summary is read: the same
/// control ([TtsSourcePlayButton]), speaking with the voice of the task
/// agent's profile in the task's language — or the on-device voice when it
/// names none — and, while the companion is on, her bust before it in
/// small, mouthing this document's words while they play.
///
/// **She and the control are one thing.** While nothing is read a tap on
/// her starts the read, as a tap on the control does — the first tap on
/// either makes sound; while the voice is still being prepared she waits,
/// and the words and the control cancel. Once the voice is heard a tap on
/// her stands her up full
/// screen ([openCompanionStage]), still reading it — her tile says so with
/// the agent's accent and an expand mark in its corner — and the control
/// is the way to stop. At rest her tile wears the control's own quiet
/// surface. It stays a portrait's size, [ControlSizes.avatarCompact],
/// inside a target as large as the control's.
///
/// [labelled] puts what the control does in words between her and the
/// control — "Read document aloud", "Stop reading" while reading — as a
/// quiet button like the bar's, against the control it names, in a slot as
/// wide as the longer of the two so nothing beside it moves when a read
/// starts or ends, and not said twice to a screen reader.
///
/// It reads the version on show ([title], [markdown]); of a document longer
/// than one read speaks ([taskDocumentSpeechMaxLength]) it reads the first
/// part, and says so in a toast once the voice starts — never for a read
/// that did not start. Nothing shows where the summary's control would not
/// either — read aloud switched off, or no voice to speak with — while the
/// voice is still being worked out, or while there is nothing to read, and then it takes no room either: it leads
/// with its own gap from what it stands beside. A read that fails says so
/// in a toast.
class TaskDocumentReadAloud extends ConsumerWidget {
  const TaskDocumentReadAloud({
    required this.taskId,
    required this.documentId,
    required this.title,
    required this.markdown,
    this.labelled = false,
    super.key,
  });

  final String taskId;
  final String documentId;
  final String title;
  final String markdown;

  /// Whether the pair is led by what it does, in words.
  final bool labelled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final ai = tokens.colors.aiCard;
    final sourceId = taskDocumentSpeechSourceId(documentId);
    final agentAsync = ref.watch(taskAgentProvider(taskId));
    final agent = agentAsync.value;
    final agentId = agent is AgentIdentityEntity ? agent.agentId : null;
    final voice = SummaryReadAloudButton.taskVoice(
      ref,
      context,
      agentId: agentId,
      taskId: taskId,
    );
    // The voice is known only once the task's agent — and, with one, its
    // setup — has been read: a read started before would fall back to the
    // on-device voice where the agent names a cloud one.
    final voiceKnown =
        agentAsync.hasValue &&
        (agentId == null ||
            ref.watch(agentResolvedSetupProvider(agentId)).hasValue);
    final companion =
        ref.watch(configFlagProvider(enableCompanionFlag)).value ?? false;
    final speech = taskDocumentSpeechText(title: title, markdown: markdown);
    final text = speech.text;
    // Only whether this document is being read: the playhead's ticks
    // repaint the control, not this.
    final reading = ref.watch(
      ttsPlaybackControllerProvider.select((s) => s.isActiveFor(sourceId)),
    );
    listenForPlaybackFailure(ref, context, sourceId);
    // Said once the voice is heard, so a read that never started — a
    // download declined — is not announced.
    ref.listen(
      ttsPlaybackControllerProvider.select(
        (s) => s.status == TtsPlaybackStatus.playing && s.sourceId == sourceId,
      ),
      (was, playing) {
        if (playing && speech.cut) {
          context.showToast(
            tone: DesignSystemToastTone.warning,
            title: messages.taskDocumentsReadAloudFirstPart,
          );
        }
      },
    );
    if (!voiceKnown ||
        text.isEmpty ||
        !SummaryReadAloudButton.canSpeak(ref, voice)) {
      return const SizedBox.shrink();
    }

    final controller = ref.read(ttsPlaybackControllerProvider.notifier);
    void play() => controller.speak(
      sourceId: sourceId,
      text: text,
      cloudRoute: voice,
      confirmModelDownload: (model) => confirmTtsModelDownload(context, model),
    );
    void openStage() => openCompanionStage(
      context,
      sourceId: sourceId,
      spokenText: text,
      cloudRoute: voice,
      playLabel: messages.taskDocumentsReadAloud,
    );

    final radius = BorderRadius.circular(tokens.radii.m);
    // Heard, not just asked for: the stage is worth opening only once the
    // voice speaks, and her look changes with it.
    final heard = ref.watch(
      ttsPlaybackControllerProvider.select(
        (s) => s.status == TtsPlaybackStatus.playing && s.sourceId == sourceId,
      ),
    );
    // Hers to start a read, and to open her stage once the voice is heard;
    // while it is prepared she waits — cancelling is the words' and the
    // control's, so a tap meant to cancel never lands on her stage.
    final onCompanionTap = heard
        ? openStage
        : reading
        ? null
        : play;
    final companionLabel = heard
        ? messages.aiCardCompanionOpenFullScreen
        : messages.taskDocumentsReadAloud;
    Widget words(String label, VoidCallback onPressed) => DesignSystemButton(
      label: label,
      variant: DesignSystemButtonVariant.quiet,
      onPressed: onPressed,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Its own gap from what it stands beside, so it takes no room at
        // all where it shows nothing.
        SizedBox(width: tokens.spacing.step4),
        // She is the face of the control beside her, so she comes and goes
        // with it.
        if (companion) ...[
          Tooltip(
            message: companionLabel,
            // The tooltip names the action for screen readers; a label on
            // the node as well would be read twice.
            excludeFromSemantics: true,
            child: Semantics(
              button: true,
              label: companionLabel,
              onTap: onCompanionTap,
              excludeSemantics: true,
              child: DsQuietInk(
                key: TaskDocumentReadAloudKeys.companion,
                onTap: onCompanionTap,
                focusRing: true,
                borderRadius: radius,
                // A target as large as the control's around a tile that
                // stays a portrait's size.
                builder: (context, highlighted) => SizedBox.square(
                  dimension: TapTargets.compact,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: ControlSizes.avatarCompact,
                        height: ControlSizes.avatarCompact,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: heard ? ai.accentSoft : ai.subtleWash,
                          borderRadius: radius,
                          // The control's own hairline at rest, firmer under
                          // the pointer; the arc's accent only while she
                          // speaks, when a tap means her stage.
                          border: Border.all(
                            color: heard
                                ? ai.accent
                                : highlighted
                                ? ai.border
                                : ai.subtleBorder,
                          ),
                        ),
                        child: CompanionSpeaker(
                          sourceId: sourceId,
                          framing: CompanionFraming.bust,
                        ),
                      ),
                      // While she speaks, a tap on her opens her stage:
                      // her corner says so.
                      if (heard)
                        PositionedDirectional(
                          end: 0,
                          bottom: 0,
                          child: Container(
                            key: TaskDocumentReadAloudKeys.expandBadge,
                            padding: EdgeInsets.all(tokens.spacing.step1),
                            // One solid dot: legible on her jacket.
                            decoration: BoxDecoration(
                              color: ai.accent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LottiIcons.expandFull,
                              size: IconSizes.xs,
                              color: ai.backgroundRaised,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: tokens.spacing.step3),
        ],
        if (labelled) ...[
          // The words name the control they stand against: the same tap,
          // and the control's own label is the one a screen reader says.
          // Both are laid out, the other kept invisible at its size, so the
          // slot is as wide as the longer and nothing beside it moves when
          // a read starts or ends.
          ExcludeSemantics(
            child: Stack(
              key: TaskDocumentReadAloudKeys.label,
              alignment: AlignmentDirectional.centerEnd,
              children: [
                for (final (shown, label, onPressed) in [
                  (!reading, messages.taskDocumentsReadAloud, play),
                  (
                    reading,
                    messages.taskDocumentsStopReading,
                    controller.stop,
                  ),
                ])
                  Visibility(
                    visible: shown,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: words(label, onPressed),
                  ),
              ],
            ),
          ),
          SizedBox(width: tokens.spacing.step2),
        ],
        TtsSourcePlayButton(
          sourceId: sourceId,
          playLabel: messages.taskDocumentsReadAloud,
          onPlay: (_) => play(),
        ),
      ],
    );
  }
}

/// The way to stop document [documentId]'s read from wherever its own
/// control is out of sight — the page's bar, over a scrolled text or a
/// review — present only while that document is being read, and nothing at
/// all otherwise. In the bar's own neutral voice — the progress and the
/// agent's tint stay on the control by the title, and Edit stays the bar's
/// one accent: on a wide bar a quiet labelled button, "Stop reading", like
/// the bar's other actions; on a [compact] bar an icon action, as they are
/// there. Set further apart from the document's actions than they are from
/// each other.
class TaskDocumentReadingStop extends ConsumerWidget {
  const TaskDocumentReadingStop({
    required this.documentId,
    required this.compact,
    super.key,
  });

  final String documentId;

  /// The bar shows icons rather than words.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final sourceId = taskDocumentSpeechSourceId(documentId);
    final reading = ref.watch(
      ttsPlaybackControllerProvider.select((s) => s.isActiveFor(sourceId)),
    );
    if (!reading) return const SizedBox.shrink();
    final messages = context.messages;
    void stop() => ref
        .read(ttsPlaybackControllerProvider.notifier)
        .stop(sourceId: sourceId);
    // Transport, not one of the document's actions: set further apart
    // from them than they are from each other.
    return Padding(
      padding: EdgeInsetsDirectional.only(end: tokens.spacing.step6),
      child: compact
          ? DesignSystemIconAction(
              key: TaskDocumentReadAloudKeys.barStop,
              icon: LottiIcons.stop,
              tooltip: messages.taskDocumentsStopReading,
              onPressed: stop,
            )
          : DesignSystemButton(
              key: TaskDocumentReadAloudKeys.barStop,
              label: messages.taskDocumentsStopReading,
              leadingIcon: LottiIcons.stop,
              variant: DesignSystemButtonVariant.quiet,
              onPressed: stop,
            ),
    );
  }
}
