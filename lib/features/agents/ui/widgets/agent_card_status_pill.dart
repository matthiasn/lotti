import 'package:lotti/features/design_system/components/chips/ds_edge_pill.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How current an agent card's summary is, and what can be done about it.
@immutable
class AgentCardFreshness {
  const new({
    required this.hasReport,
    required this.isRunning,
    required this.isStale,
    required this.onUpdate,
    this.alwaysOffersUpdate = false,
    this.updatedAt,
    this.nextWakeAt,
    this.onSkip,
    this.onWakeDue,
  });

  /// Whether there is a summary to be current or out of date.
  final bool hasReport;

  /// The agent is writing.
  final bool isRunning;

  /// The agent's own mark that something changed since the summary. A
  /// scheduled update ([nextWakeAt]) says the same on its own.
  final bool isStale;

  /// Runs the agent now. Null while it cannot run — no model, nothing to
  /// brief — which disables the control instead of removing it.
  final VoidCallback? onUpdate;

  /// Offers the update under a current summary too, for a card that cannot
  /// tell when its summary falls behind (the day's briefing).
  final bool alwaysOffersUpdate;

  /// When the summary was written, for the menu's heading.
  final DateTime? updatedAt;

  /// When the agent runs by itself next.
  final DateTime? nextWakeAt;

  /// Cancels the run at [nextWakeAt], completing with whether it did. Null
  /// where a skip would not stick.
  final Future<bool> Function()? onSkip;

  /// Called once [nextWakeAt] has passed, for a host whose state does not
  /// change by itself then.
  final VoidCallback? onWakeDue;
}

/// What the trailing pill on an agent card's edge says.
enum AgentCardStatus {
  /// The agent is writing; the summary on screen is the one it replaces.
  thinking,

  /// The summary is behind, and one tap updates it.
  outOfDate,

  /// Nothing is behind, or nothing is written yet, and one tap writes it.
  update,
}

/// The trailing pill on an agent card's edge: "Out of date · Update" as one
/// control, a plain "Update", or "Thinking…".
///
/// [compact] drops the words "Out of date" and keeps the warning glyph and
/// the action, for a card too narrow for both. A screen reader hears the full
/// wording either way.
class AgentCardStatusPill extends StatelessWidget {
  const new({
    required this.status,
    required this.onUpdate,
    this.compact = false,
    super.key,
  });

  final AgentCardStatus status;
  final VoidCallback? onUpdate;
  final bool compact;

  /// The pill's width on one line, before layout, so a card can choose the
  /// wording that fits.
  static double measure(
    BuildContext context,
    AgentCardStatus status, {
    required bool canUpdate,
    required bool compact,
  }) => measureEdgePill(
    context,
    _label(context, status, canUpdate: canUpdate, compact: compact),
  );

  static TextSpan _label(
    BuildContext context,
    AgentCardStatus status, {
    required bool canUpdate,
    required bool compact,
  }) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final ai = tokens.colors.aiCard;
    final caption = tokens.typography.styles.others.caption;
    final action = TextSpan(
      text: messages.agentCardUpdate,
      style: caption.copyWith(
        color: canUpdate ? tokens.colors.interactive.enabled : ai.faintMeta,
        fontWeight: tokens.typography.weight.semiBold,
      ),
    );
    return switch (status) {
      AgentCardStatus.thinking => TextSpan(
        text: messages.aiSummaryThinkingLabel,
        style: caption.copyWith(color: ai.metaText),
      ),
      AgentCardStatus.update => TextSpan(style: caption, children: [action]),
      AgentCardStatus.outOfDate => TextSpan(
        style: caption.copyWith(color: ai.bodyText),
        children: [
          if (!compact || !canUpdate)
            TextSpan(text: messages.taskAgentStatusOutOfDate),
          if (!compact && canUpdate)
            TextSpan(
              text: ' · ',
              style: caption.copyWith(color: ai.metaText),
            ),
          if (canUpdate) action,
        ],
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final canUpdate = onUpdate != null;
    return DsEdgePill(
      onTap: status == AgentCardStatus.thinking ? null : onUpdate,
      semanticsLabel: switch (status) {
        AgentCardStatus.thinking => messages.aiSummaryThinkingLabel,
        AgentCardStatus.update => messages.taskAgentUpdateNow,
        AgentCardStatus.outOfDate when canUpdate =>
          '${messages.taskAgentStatusOutOfDate}. '
              '${messages.taskAgentUpdateNow}',
        AgentCardStatus.outOfDate => messages.taskAgentStatusOutOfDate,
      },
      // A summary falling behind, or starting to be rewritten, is news.
      liveRegion: status != AgentCardStatus.update,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.spacing.step2,
        children: [
          switch (status) {
            AgentCardStatus.thinking => const DesignSystemSpinner(
              style: DesignSystemSpinnerStyle.plain,
              size: IconSizes.s,
            ),
            AgentCardStatus.outOfDate => Icon(
              LottiIcons.warning,
              size: IconSizes.s,
              color: tokens.colors.alert.warning.ink,
            ),
            AgentCardStatus.update => Icon(
              LottiIcons.refresh,
              size: IconSizes.s,
              color: canUpdate
                  ? tokens.colors.interactive.enabled
                  : tokens.colors.aiCard.faintMeta,
            ),
          },
          Flexible(
            child: Text.rich(
              _label(
                context,
                status,
                canUpdate: canUpdate,
                compact: compact,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A verdict the agent stands by, on the card's edge before its freshness: a
/// goal's status, a project's health.
@immutable
class AgentCardTag {
  const new({
    required this.icon,
    required this.color,
    required this.label,
    this.key,
  });

  final Key? key;
  final IconData icon;

  /// The glyph's ink; the word stays in reading ink.
  final Color color;
  final String label;
}

/// [tag] as a pill that only informs. [compact] leaves its glyph alone, with
/// the word as tooltip and screen-reader label.
class AgentCardTagPill extends StatelessWidget {
  const new({required this.tag, this.compact = false, super.key});

  final AgentCardTag tag;
  final bool compact;

  static double measure(
    BuildContext context,
    AgentCardTag tag, {
    required bool compact,
  }) => measureEdgePill(context, compact ? null : _label(context, tag));

  static TextSpan _label(BuildContext context, AgentCardTag tag) => TextSpan(
    text: tag.label,
    style: context.designTokens.typography.styles.others.caption.copyWith(
      color: context.designTokens.colors.aiCard.bodyText,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final icon = Icon(tag.icon, size: IconSizes.s, color: tag.color);
    if (compact) {
      return Tooltip(
        message: tag.label,
        excludeFromSemantics: true,
        child: DsEdgePill(semanticsLabel: tag.label, child: icon),
      );
    }
    return DsEdgePill(
      semanticsLabel: tag.label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: context.designTokens.spacing.step2,
        children: [
          icon,
          Flexible(child: Text.rich(_label(context, tag))),
        ],
      ),
    );
  }
}

/// How wide a [DsEdgePill] with a glyph and [label] on one line is.
double measureEdgePill(BuildContext context, InlineSpan? label) {
  final spacing = context.designTokens.spacing;
  final chrome = 2 * spacing.step3 + IconSizes.s;
  if (label == null) return chrome;
  final painter = TextPainter(
    text: label,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return chrome + spacing.step2 + width.ceilToDouble();
}
