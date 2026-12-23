import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_edge_row.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_menu.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/companion/model/companion_gesture.dart';
import 'package:lotti/features/companion/model/companion_mood.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/ui/playback_failure_toast.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// What an agent card reads aloud, and how the companion carries herself
/// while she does.
@immutable
class AgentCardVoice {
  const new({
    required this.sourceId,
    required this.text,
    this.cloudRoute,
    this.dressedFor,
    this.mood = CompanionMood.calm,
    this.holding,
  });

  /// The utterance's id: what Listen starts and her mouth follows.
  final String sourceId;

  /// The words, as Markdown; empty while there is nothing to read.
  final String text;

  /// The cloud voice, or null for the on-device voice alone.
  final TtsCloudRoute? cloudRoute;

  /// The subject her outfit is drawn for, [sourceId] when null.
  final String? dressedFor;
  final CompanionMood mood;
  final GestureName? holding;
}

/// The card every agent's summary wears — task, goal, person, day, project
/// and event.
///
/// The summary is the card. Everything around it stands on the outline or
/// waits in the menu: the companion's bust and the Listen pill on the leading
/// side of the top border, the agent's verdict and the freshness pill on the
/// trailing side ([AgentCardEdgeRow]), and [AgentCardMenu] in the corner. The
/// card shows no title; [name] is its name for a screen reader.
///
/// [summary] stays in place in every state. [bands] follow below it at full
/// width, suggestions before the opened report, so opening the report moves
/// none of them.
///
/// The figure and the pills reach above the border, and Flutter drops taps
/// outside a widget's box. The room above the border therefore belongs to
/// this widget: the bordered surface is inset below it.
///
/// Above [TextScales.large] the pills move into a wrapping row inside the
/// card, where enlarged words have room.
class AgentCardShell extends ConsumerStatefulWidget {
  const new({
    required this.name,
    required this.voice,
    required this.summary,
    this.bands = const [],
    this.freshness,
    this.tag,
    this.askScope,
    this.onOpenDetails,
    super.key,
  });

  /// "AI summary", "Briefing", "Your coach".
  final String name;
  final AgentCardVoice voice;

  /// The TLDR, and whatever belongs with it: a callout, a blocker.
  final Widget summary;

  /// Full-width bands under the summary, each with its own insets.
  final List<Widget> bands;

  /// Null on a card without an agent to ask.
  final AgentCardFreshness? freshness;
  final AgentCardTag? tag;
  final QueryScope? askScope;
  final VoidCallback? onOpenDetails;

  @override
  ConsumerState<AgentCardShell> createState() => _AgentCardShellState();
}

class _AgentCardShellState extends ConsumerState<AgentCardShell> {
  /// The deadline *Skip next update* was tapped against, so the row withdraws
  /// on the tap rather than on the round trip.
  ///
  /// The deadline rather than a bare flag: an update rescheduled meanwhile
  /// carries a new one, and must not stay hidden behind the skip of the run
  /// before it.
  DateTime? _skippedWakeAt;

  /// Fires once the scheduled update is due.
  Timer? _wakeDue;

  @override
  void initState() {
    super.initState();
    _armWakeDue();
  }

  @override
  void didUpdateWidget(AgentCardShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.freshness?.nextWakeAt != widget.freshness?.nextWakeAt) {
      _armWakeDue();
    }
  }

  @override
  void dispose() {
    _wakeDue?.cancel();
    super.dispose();
  }

  void _armWakeDue() {
    _wakeDue?.cancel();
    _wakeDue = null;
    final at = widget.freshness?.nextWakeAt;
    if (at == null) return;
    final wait = at.difference(clock.now());
    if (wait.isNegative) return;
    _wakeDue = Timer(wait, () {
      if (!mounted) return;
      setState(() {});
      widget.freshness?.onWakeDue?.call();
    });
  }

  bool get _skipPending =>
      _skippedWakeAt != null && _skippedWakeAt == widget.freshness?.nextWakeAt;

  /// Hides the skip row, then asks [skip] to cancel the run.
  ///
  /// The tap cannot await, so both outcomes are handled on the future: a skip
  /// that did not happen — refused or thrown — leaves the update scheduled,
  /// so the row comes back for a retry, and a throw is reported the way any
  /// widget callback's failure is.
  void _skip(Future<bool> Function() skip) {
    final wakeAt = widget.freshness?.nextWakeAt;
    setState(() => _skippedWakeAt = wakeAt);
    void release() {
      if (mounted && _skippedWakeAt == wakeAt) {
        setState(() => _skippedWakeAt = null);
      }
    }

    skip().then(
      (skipped) {
        if (!skipped) release();
      },
      onError: (Object error, StackTrace stackTrace) {
        release();
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'agents',
            context: ErrorDescription('while skipping the scheduled update'),
          ),
        );
      },
    );
  }

  /// What the trailing pill says, null while the summary is current.
  ///
  /// A scheduled update exists because something changed since the summary,
  /// so it counts as out of date before the host's own mark catches up — and
  /// so does one just skipped: skipping saves the run, not the fact that the
  /// summary is behind.
  AgentCardStatus? get _status {
    final freshness = widget.freshness;
    if (freshness == null) return null;
    if (freshness.isRunning) return AgentCardStatus.thinking;
    if (!freshness.hasReport) return AgentCardStatus.update;
    final scheduled = freshness.nextWakeAt?.isAfter(clock.now()) ?? false;
    if (freshness.isStale || scheduled || _skipPending) {
      return AgentCardStatus.outOfDate;
    }
    return freshness.alwaysOffersUpdate ? AgentCardStatus.update : null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final ai = tokens.colors.aiCard;
    final voice = widget.voice;
    final freshness = widget.freshness;

    listenForPlaybackFailure(ref, context, voice.sourceId);
    final readAloud =
        ref.watch(configFlagProvider(enableAiSummaryTtsFlag)).value ?? false;
    // She is the face of the voice, so both switches have to be on; a device
    // without a voice still shows her, only not the Listen pill.
    final showsCompanion =
        readAloud &&
        (ref.watch(configFlagProvider(enableCompanionFlag)).value ?? false);
    final listens =
        voice.text.trim().isNotEmpty &&
        SummaryReadAloudButton.canSpeak(ref, voice.cloudRoute);
    final playing = ref.watch(
      ttsPlaybackControllerProvider.select(
        (playback) => playback.isActiveFor(voice.sourceId),
      ),
    );
    Widget listen({required bool showsSpeed}) => SummaryReadAloudTransport(
      key: const ValueKey('agent-card-listen'),
      sourceId: voice.sourceId,
      text: voice.text,
      cloudRoute: voice.cloudRoute,
      showsSpeed: showsSpeed,
    );

    final status = _status;
    final onSkip = freshness?.onSkip;
    final largeText =
        MediaQuery.textScalerOf(context).scale(1) > TextScales.large;
    final hasPills = listens || widget.tag != null || status != null;

    const sink = DsPill.height / 2;
    // Her head, or the upper half of the pills' tap targets.
    final lift = showsCompanion
        ? ControlSizes.companionEdge - sink
        : TapTargets.compact / 2;
    final contentTop = sink + spacing.step3;
    final firstLine = largeText && hasPills
        ? TapTargets.compact
        : MediaQuery.textScalerOf(
            context,
          ).scale(tokens.typography.lineHeight.bodySmall);
    // Centred on the first line of text.
    final menuTop = contentTop + (firstLine - TapTargets.compact) / 2;
    final radius = BorderRadius.circular(tokens.radii.l);

    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color: dsCardSurface(context),
        borderRadius: radius,
        border: Border.all(color: ai.edge),
        boxShadow: [
          BoxShadow(
            color: ai.edgeHalo,
            // A flat ring, not a glow.
            spreadRadius: spacing.step1 + BorderWidths.hairline,
          ),
        ],
      ),
      // The rows of a band follow the card's corners; the edge row above is
      // outside this clip and stays whole.
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              // A one-line summary is shorter than the menu's tap target,
              // which has to stay inside the card.
              constraints: BoxConstraints(
                minHeight: menuTop + TapTargets.compact,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: spacing.cardPadding,
                  top: contentTop,
                  end: spacing.step1 + TapTargets.compact,
                  bottom: spacing.step4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (largeText && hasPills)
                      AgentCardPillWrap(
                        listen: listens ? listen(showsSpeed: true) : null,
                        tag: widget.tag,
                        status: status,
                        onUpdate: freshness?.onUpdate,
                      ),
                    widget.summary,
                  ],
                ),
              ),
            ),
            ...widget.bands,
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.name,
      child: Stack(
        children: [
          // Read in this order: the summary and its bands, then what stands
          // on the edge, then the menu.
          Semantics(
            sortKey: const OrdinalSortKey(0),
            container: true,
            explicitChildNodes: true,
            child: Padding(
              padding: EdgeInsets.only(top: lift),
              child: surface,
            ),
          ),
          PositionedDirectional(
            start: spacing.step4,
            top: showsCompanion ? 0 : lift - sink,
            child: Semantics(
              sortKey: const OrdinalSortKey(3),
              child: showsCompanion
                  ? _EdgeCompanion(voice: voice)
                  : const _EdgeSparkle(),
            ),
          ),
          if (!largeText && hasPills)
            PositionedDirectional(
              start: 0,
              end: 0,
              top: lift - TapTargets.compact / 2,
              height: TapTargets.compact,
              child: Semantics(
                sortKey: const OrdinalSortKey(1),
                child: AgentCardEdgeRow(
                  // Her frame has air at its sides, which the first pill
                  // moves into.
                  leadingInset: showsCompanion
                      ? ControlSizes.companionEdge
                      : spacing.step4 + DsPill.height + spacing.step2,
                  playing: playing,
                  listen: listens ? listen : null,
                  tag: widget.tag,
                  status: status,
                  onUpdate: freshness?.onUpdate,
                ),
              ),
            ),
          PositionedDirectional(
            end: spacing.step1,
            top: lift + menuTop,
            child: Semantics(
              sortKey: const OrdinalSortKey(2),
              child: AgentCardMenu(
                freshness: freshness,
                skip: onSkip == null || _skipPending
                    ? null
                    : () => _skip(onSkip),
                askScope: widget.askScope,
                onOpenDetails: widget.onOpenDetails,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The companion's bust on the card's edge. A tap stands her up large, still
/// speaking this summary: at this size her mouth cannot be watched.
class _EdgeCompanion extends StatelessWidget {
  const new({required this.voice});

  final AgentCardVoice voice;

  @override
  Widget build(BuildContext context) {
    final label = context.messages.aiCardCompanionOpenFullScreen;
    void open() => openCompanionStage(
      context,
      sourceId: voice.sourceId,
      spokenText: voice.text,
      mood: voice.mood,
      holding: voice.holding,
      cloudRoute: voice.cloudRoute,
      dressedFor: voice.dressedFor,
    );
    return Tooltip(
      message: label,
      // Named once, by the node below.
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: label,
        onTap: open,
        excludeSemantics: true,
        child: DsQuietInk(
          onTap: open,
          focusRing: true,
          borderRadius: BorderRadius.circular(context.designTokens.radii.m),
          builder: (context, _) => SizedBox.square(
            dimension: ControlSizes.companionEdge,
            child: CompanionSpeaker(
              key: const ValueKey('agent-card-companion'),
              sourceId: voice.sourceId,
              framing: CompanionFraming.bust,
              mood: voice.mood,
              holding: voice.holding,
              dressedFor: voice.dressedFor,
            ),
          ),
        ),
      ),
    );
  }
}

/// What stands in the companion's place while she is switched off: the mark
/// that an agent wrote this.
class _EdgeSparkle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final ai = context.designTokens.colors.aiCard;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dsCardSurface(context),
          shape: BoxShape.circle,
          border: Border.all(color: ai.edge),
        ),
        child: SizedBox.square(
          dimension: DsPill.height,
          child: Icon(LottiIcons.aiSpark, size: IconSizes.s, color: ai.accent),
        ),
      ),
    );
  }
}
