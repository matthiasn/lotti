import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/companion/model/companion_gesture.dart';
import 'package:lotti/features/companion/model/companion_mood.dart';
import 'package:lotti/features/companion/rig/stage_painter.dart';
import 'package:lotti/features/companion/state/companion_look_controller.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/buttons/ds_ai_disc_button.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:lotti/widgets/misc/wolt_modal_config.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the companion full screen — the place a narrow summary card's
/// header bust leads, since that bust shows only her head and shoulders —
/// head to toe on her stage.
///
/// She speaks [sourceId]'s utterance as on the card, so a summary being read
/// aloud carries on in her mouth here, and the read-aloud control below her
/// reads [spokenText], the words the card showed when she was opened. A host
/// that poses her ([mood], [holding] — a goal's status pose) passes the pose
/// on, so the figure the bust was tapped on stands up in the same pose. She
/// wears what the card dressed her in: a host that dresses her for another
/// subject than [sourceId] names it as [dressedFor].
///
/// On a window at least [WoltModalConfig.pageBreakpoint] wide — desktop, a
/// tablet — she opens instead in a dialog of at most
/// [ControlSizes.companionStageDialogWidth] by
/// [ControlSizes.companionStageDialogHeight], standing beside [spokenText]
/// so the words she is saying can be read alongside her mouth. Escape, a
/// tap on the barrier and the close control all dismiss it.
Future<void> openCompanionStage(
  BuildContext context, {
  required String sourceId,
  String spokenText = '',
  CompanionMood mood = CompanionMood.calm,
  GestureName? holding,
  TtsCloudRoute? cloudRoute,
  String? dressedFor,
}) {
  CompanionStagePage page({required bool withSummary}) => CompanionStagePage(
    sourceId: sourceId,
    spokenText: spokenText,
    mood: mood,
    holding: holding,
    cloudRoute: cloudRoute,
    dressedFor: dressedFor,
    withSummary: withSummary,
  );
  if (MediaQuery.sizeOf(context).width >= WoltModalConfig.pageBreakpoint) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ControlSizes.companionStageDialogWidth,
            maxHeight: ControlSizes.companionStageDialogHeight,
          ),
          // A dialog sizes to its child: ask for the whole cap, which the
          // loose constraints shrink to what a smaller window leaves.
          child: SizedBox.expand(child: page(withSummary: true)),
        ),
      ),
    );
  }
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => page(withSummary: false),
    ),
  );
}

/// The companion full screen: her `full` framing on the dark stage, which
/// grounds her feet with its floor shadow, a control at the top that
/// changes her outfit for the session ([companionOutfitProvider]) and one that
/// closes the page, and the summary's read-aloud control at her feet.
///
/// The stage is dark whatever the app theme, like the tutorial videos she
/// stands on it in, so the page wears the dark design-system theme for its
/// own controls and light system-bar icons over the stage.
///
/// The read-aloud control follows the same gate as the card's: a synced
/// change that turns read-aloud off, or a voice the device lacks, takes it
/// away here too rather than leaving a control that would start speech the
/// user has switched off.
///
/// [withSummary] stands her in the leading half and [spokenText] in the
/// trailing half, scrolling under the controls — the dialog's layout.
class CompanionStagePage extends ConsumerWidget {
  const new({
    required this.sourceId,
    required this.spokenText,
    this.mood = CompanionMood.calm,
    this.holding,
    this.cloudRoute,
    this.withSummary = false,
    String? dressedFor,
    super.key,
  }) : dressedFor = dressedFor ?? sourceId;

  /// The host's cloud voice, or `null` for the on-device voice.
  final TtsCloudRoute? cloudRoute;

  final String sourceId;
  final String spokenText;

  /// How she carries herself here: the host's pose, calm by default.
  final CompanionMood mood;

  /// A gesture she keeps up here, as on the host card.
  final GestureName? holding;

  /// The subject her outfit is drawn for, as on the host card.
  final String dressedFor;

  /// Whether [spokenText] is shown beside her, as in the desktop dialog.
  final bool withSummary;

  void _nextOutfit(WidgetRef ref) => ref
      .read(companionOutfitProvider.notifier)
      .next(ref.read(companionLookRollProvider).outfitFor(dressedFor));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canReadAloud =
        spokenText.isNotEmpty &&
        (ref.watch(configFlagProvider(enableAiSummaryTtsFlag)).value ??
            false) &&
        (cloudRoute != null || ref.watch(ttsEngineProvider).isSupported);
    return Theme(
      data: DesignSystemTheme.dark(),
      child: Builder(
        builder: (context) {
          final tokens = context.designTokens;
          // Light icons over the dark stage, whatever the app's chrome; and a
          // route name, so a screen reader says where it has arrived.
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: context.messages.aiCardCompanionStageTitle,
              child: Scaffold(
                // The stage's own floor, so the band under her is more of
                // her stage, not a slab of page.
                backgroundColor: CompanionStage.bottom,
                // She stands above, the controls in a band of their own
                // below her, so nothing is ever drawn on her.
                body: Column(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          // Decorative: the close and read-aloud controls carry
                          // the page's meaning, and she says nothing a reader
                          // would miss.
                          Positioned.fill(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: ExcludeSemantics(
                                    child: CompanionSpeaker(
                                      key: const ValueKey(
                                        'companionStageFigure',
                                      ),
                                      sourceId: sourceId,
                                      stage: true,
                                      mood: mood,
                                      holding: holding,
                                      dressedFor: dressedFor,
                                    ),
                                  ),
                                ),
                                if (withSummary && spokenText.isNotEmpty)
                                  Expanded(
                                    child: SingleChildScrollView(
                                      key: const ValueKey(
                                        'companionStageSummary',
                                      ),
                                      // Starts below the close control
                                      // that floats over this half.
                                      padding: EdgeInsets.fromLTRB(
                                        tokens.spacing.cardPadding,
                                        2 * tokens.spacing.cardPadding +
                                            DsAiDiscButton.hitSize,
                                        tokens.spacing.cardPadding,
                                        tokens.spacing.cardPadding,
                                      ),
                                      child: AgentMarkdownView(
                                        spokenText,
                                        style: tokens
                                            .typography
                                            .styles
                                            .body
                                            .bodyLarge
                                            .copyWith(
                                              color: tokens
                                                  .colors
                                                  .text
                                                  .highEmphasis,
                                            ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SafeArea(
                            bottom: false,
                            child: Padding(
                              padding: EdgeInsets.all(
                                tokens.spacing.cardPadding,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  DsAiDiscButton(
                                    key: const ValueKey(
                                      'companionStageOutfit',
                                    ),
                                    icon: LottiIcons.palette,
                                    label: context
                                        .messages
                                        .aiCardCompanionStageNextOutfit,
                                    onPressed: () => _nextOutfit(ref),
                                  ),
                                  DsAiDiscButton(
                                    icon: LottiIcons.close,
                                    label: MaterialLocalizations.of(
                                      context,
                                    ).closeButtonTooltip,
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canReadAloud)
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.all(tokens.spacing.cardPadding),
                          child: Center(
                            child: SummaryReadAloudButton(
                              sourceId: sourceId,
                              text: spokenText,
                              cloudRoute: cloudRoute,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
