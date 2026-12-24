import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The pills on an agent card's top border: Listen on the leading side, the
/// agent's verdict and the summary's freshness on the trailing side.
///
/// The trailing pills shed words before they shed anything else. When they do
/// not fit beside Listen, "Out of date" goes first and leaves its glyph and
/// the action, then the verdict's word goes and leaves its glyph.
///
/// While the summary is read aloud, a card without the room for everything
/// ([roomyWidth]) gives the edge to the transport: the trailing pills and the
/// speed step aside.
class AgentCardEdgeRow extends StatelessWidget {
  const new({
    required this.leadingInset,
    required this.playing,
    this.listen,
    this.tag,
    this.status,
    this.onUpdate,
    super.key,
  });

  /// Where the first pill starts, past the figure that stands on the edge.
  final double leadingInset;

  /// Whether the card's summary holds the voice.
  final bool playing;

  /// The read-aloud pill, with or without its speed control.
  final Widget Function({required bool showsSpeed})? listen;
  final AgentCardTag? tag;
  final AgentCardStatus? status;
  final VoidCallback? onUpdate;

  /// The narrowest card, at the default text scale, that shows the whole
  /// transport and the trailing pills together.
  static const double roomyWidth = 480;

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    return LayoutBuilder(
      builder: (context, constraints) {
        final crowded =
            playing &&
            constraints.maxWidth <
                MediaQuery.textScalerOf(context).scale(roomyWidth);
        final listen = this.listen?.call(showsSpeed: !crowded);
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: leadingInset,
            end: spacing.step4,
          ),
          child: Row(
            spacing: spacing.step2,
            children: [
              if (listen != null && crowded)
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(fit: BoxFit.scaleDown, child: listen),
                  ),
                )
              else ...[
                ?listen,
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _TrailingPills(
                      tag: tag,
                      status: status,
                      onUpdate: onUpdate,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// The trailing pills in the widest wording that fits.
class _TrailingPills extends StatelessWidget {
  const new({required this.tag, required this.status, required this.onUpdate});

  final AgentCardTag? tag;
  final AgentCardStatus? status;
  final VoidCallback? onUpdate;

  @override
  Widget build(BuildContext context) {
    final gap = context.designTokens.spacing.step2;
    final tag = this.tag;
    final status = this.status;
    if (tag == null && status == null) return const SizedBox.shrink();
    double width({required bool compactStatus, required bool compactTag}) =>
        (tag == null
            ? 0
            : AgentCardTagPill.measure(context, tag, compact: compactTag)) +
        (tag == null || status == null ? 0 : gap) +
        (status == null
            ? 0
            : AgentCardStatusPill.measure(
                context,
                status,
                canUpdate: onUpdate != null,
                compact: compactStatus,
              ));
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactStatus =
            width(compactStatus: false, compactTag: false) >
            constraints.maxWidth;
        final compactTag =
            compactStatus &&
            width(compactStatus: true, compactTag: false) >
                constraints.maxWidth;
        // Every word that can go is gone by now; what still does not fit is
        // drawn smaller rather than cut.
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: [
              if (tag != null)
                AgentCardTagPill(key: tag.key, tag: tag, compact: compactTag),
              if (status != null)
                AgentCardStatusPill(
                  key: const ValueKey('agent-card-status'),
                  status: status,
                  onUpdate: onUpdate,
                  compact: compactStatus,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The same pills in a wrapping row inside the card, for large text: the
/// edge is one line high, and enlarged words do not fit on it.
class AgentCardPillWrap extends StatelessWidget {
  const new({
    this.listen,
    this.tag,
    this.status,
    this.onUpdate,
    super.key,
  });

  final Widget? listen;
  final AgentCardTag? tag;
  final AgentCardStatus? status;
  final VoidCallback? onUpdate;

  @override
  Widget build(BuildContext context) {
    final listen = this.listen;
    final tag = this.tag;
    final status = this.status;
    return Wrap(
      spacing: context.designTokens.spacing.step2,
      children: [
        if (listen != null) FittedBox(fit: BoxFit.scaleDown, child: listen),
        if (tag != null) AgentCardTagPill(key: tag.key, tag: tag),
        if (status != null)
          AgentCardStatusPill(
            key: const ValueKey('agent-card-status'),
            status: status,
            onUpdate: onUpdate,
          ),
      ],
    );
  }
}
