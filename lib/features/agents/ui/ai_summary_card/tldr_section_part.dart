import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_report_section.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/agent_report_sections_view.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

/// The summary line a report card shows collapsed: the report's own TLDR,
/// or its full text when the run produced no separate one.
///
/// Shared with [resolveReportAdditional] by every agent report card so the
/// task section, the goal read and the relationship briefing cannot drift
/// into answering "what goes behind Read more" differently.
String resolveReportTldr(AgentReportEntity? report) {
  if (report == null) return '';
  final explicit = report.tldr?.trim();
  if (explicit != null && explicit.isNotEmpty) return explicit;
  return report.content.trim();
}

/// What sits behind Read more, or null when there is nothing further to
/// read: no content, no separate TLDR, or a full text that merely repeats
/// the TLDR — all three would make the disclosure reveal the same paragraph
/// the reader has already read.
String? resolveReportAdditional(AgentReportEntity? report) {
  if (report == null) return null;
  final content = report.content.trim();
  if (content.isEmpty) return null;
  final explicit = report.tldr?.trim();
  if (explicit == null || explicit.isEmpty) return null;
  if (content == explicit) return null;
  return content;
}

/// Calm identity header for an agent report card — the task agent's section
/// on Task Details, the goal agent's read, and the relationship briefing all
/// wear it, so the sparkle badge, the title tier and the tap-to-internals
/// target are defined once.
///
/// Report freshness lives in the strip under the summary, and the schedule,
/// switch and model identity in the agent internals panel; the header keeps
/// only the report identity and the optional chat and playback controls.
///
/// The badge comes in three forms: the sparkle tile (the default, or
/// [icon]), a [figure] inside a grown tile, or none ([badge] false). The
/// badge + title + agent-name block is one tap target that opens the agent
/// internals, so the name needs no oversized touch area of its own — except
/// that a figure stands outside it: she is not a control, and tapping her
/// must mean the same at every width.
class TldrHeader extends StatelessWidget {
  const TldrHeader({
    required this.agentName,
    this.onAgentTap,
    this.title,
    this.subtitle,
    this.trailing,
    this.icon,
    this.figure,
    this.onFigureTap,
    this.figureLabel,
    this.badge = true,
    this.plain = false,
    super.key,
  });

  final String? agentName;
  final VoidCallback? onAgentTap;

  /// A neutral badge tile — surface fill, hairline border, medium-emphasis
  /// glyph — for a card that is not an AI surface yet, so it does not wear
  /// the accent it disclaims.
  final bool plain;

  /// A widget on the second line instead of the [agentName] caption — the
  /// relationship briefing's status line, which carries a glyph and a
  /// semantic colour the plain caption cannot. When set, [agentName] is
  /// neither shown nor announced: the subtitle is its own semantics node,
  /// and a name folded into the header's label would be read twice.
  final Widget? subtitle;

  /// The badge glyph; the sparkle by default. A card that is not an AI
  /// surface — the unenrolled person's plain card — passes its own.
  final IconData? icon;

  /// A figure drawn inside the badge tile in place of its glyph — the
  /// companion's bust on a narrow task card, where she is the agent the
  /// caption names. The tile grows to [ControlSizes.avatar] around her and
  /// keeps its accent fill under a quiet decorative hairline, so she reads
  /// as the card's portrait rather than a sticker beside it — and, standing
  /// outside the tap-to-internals ink, never as a button. Decorative: the
  /// header's label already says who she is.
  final Widget? figure;

  /// Makes the [figure]'s tile a control of its own — the companion's bust
  /// opening her full-screen view — apart from the title's tap-to-internals
  /// ink, announced and tooltipped as [figureLabel]. Null leaves her an
  /// inert portrait.
  final VoidCallback? onFigureTap;

  /// What tapping the [figure] does, for the tooltip and screen readers.
  final String? figureLabel;

  /// False drops the badge tile and its gap, so the title starts on the
  /// header's leading edge — for a card whose identity stands elsewhere,
  /// as the companion does beside a wide task card.
  final bool badge;

  /// The card's own name, when it is not the task/goal agent's
  /// `aiCardTitle`. The relationship briefing is the same panel wearing a
  /// different noun ("Briefing"), so it passes its own title rather than
  /// growing a second header widget beside this one.
  final String? title;

  /// The header's trailing rail: whatever meta the host card wants beside
  /// its identity — the chat and read-aloud discs on a task, cost and
  /// freshness on a goal. Bounded to half the header, so pass something that
  /// can shrink.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final cardTitle = title ?? messages.aiCardTitle;
    final displayName = agentName?.trim();
    final hasName =
        subtitle == null && displayName != null && displayName.isNotEmpty;
    final tileSize = figure == null
        ? ControlSizes.iconChip
        : ControlSizes.avatar;
    Widget tile({required bool highlighted}) => Container(
      width: tileSize,
      height: tileSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: plain ? tokens.colors.background.level03 : ai.accentSoft,
        borderRadius: BorderRadius.circular(
          tokens.radii.m,
        ),
        // A figure's tile is a portrait: the quiet decorative hairline at
        // rest, firming to the accent only when it answers a tap.
        border: Border.all(
          color: plain
              ? tokens.colors.decorative.level01
              : highlighted
              ? ai.accent
              : figure != null
              ? tokens.colors.decorative.level01
              : ai.border,
        ),
      ),
      clipBehavior: figure == null ? Clip.none : Clip.antiAlias,
      child: ExcludeSemantics(
        child:
            figure ??
            Icon(
              icon ?? LottiIcons.aiSpark,
              size: IconSizes.l,
              color: plain ? tokens.colors.text.mediumEmphasis : ai.accent,
            ),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.cardPadding,
        // The grown figure tile sits in the card's corner: the same inset
        // above it as beside it, or it reads as pushed against the top.
        figure != null && badge
            ? tokens.spacing.cardPadding
            : tokens.spacing.step4,
        tokens.spacing.cardPadding,
        tokens.spacing.step4,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            // A figure is not a control: her tile stands outside the
            // tap-to-internals ink, so tapping her means the same at every
            // width — nothing yet — and the title and name stay the target.
            if (badge && figure != null) ...[
              if (onFigureTap case final onTap?)
                Tooltip(
                  message: figureLabel ?? '',
                  // The tooltip names the action for screen readers; a
                  // label here as well would be read twice.
                  excludeFromSemantics: true,
                  // One node, named, that a screen reader can also press:
                  // excluding the ink's own node drops its tap action, so
                  // the node carries the tap itself.
                  child: Semantics(
                    button: true,
                    label: figureLabel,
                    onTap: onTap,
                    excludeSemantics: true,
                    child: DsQuietInk(
                      onTap: onTap,
                      focusRing: true,
                      borderRadius: BorderRadius.circular(tokens.radii.m),
                      builder: (context, highlighted) =>
                          tile(highlighted: highlighted),
                    ),
                  ),
                )
              else
                tile(highlighted: false),
              SizedBox(width: tokens.spacing.step3),
            ],
            // `Expanded` keeps the slot so the playback control stays pinned to
            // the card's trailing edge, while `Align` hands the button loose
            // constraints — without it the ink target stretches across the whole
            // header instead of hugging the badge and the title.
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                // One node for the badge + title (their visible text may be
                // tiered or truncated), with the subtitle left to speak for
                // itself: it is the card's status line, and its live region
                // must survive here or the running → current change is
                // never announced.
                child: Semantics(
                  button: onAgentTap != null,
                  label: hasName ? '$cardTitle. $displayName' : cardTitle,
                  explicitChildNodes: true,
                  // No hover fill: a rectangle washing over the badge + title
                  // block made the card's identity read as a phantom button.
                  // Hover/focus/press answers on the block's own ink — the
                  // sparkle badge's border firms to the accent and the agent
                  // name brightens a step; without that badge in the ink, the
                  // name takes the accent and the focus ring shows.
                  child: DsQuietInk(
                    onTap: onAgentTap,
                    // Without the badge tile in the ink, its border no longer
                    // answers focus; the ring does instead.
                    focusRing: figure != null || !badge,
                    borderRadius: BorderRadius.circular(tokens.radii.m),
                    builder: (context, highlighted) => ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: TapTargets.minimum,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (badge && figure == null) ...[
                            tile(highlighted: highlighted),
                            SizedBox(width: tokens.spacing.step3),
                          ],
                          // `Flexible` + single-line text is what makes the
                          // shrink-wrap real: text allowed to wrap would
                          // report the full available width straight back and
                          // re-inflate the row.
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ExcludeSemantics(
                                  child: _HeaderTitle(
                                    text: cardTitle,
                                    style: tokens
                                        .typography
                                        .styles
                                        .subtitle
                                        .subtitle1
                                        .copyWith(color: ai.titleText),
                                  ),
                                ),
                                if (subtitle case final subtitle?)
                                  subtitle
                                else if (hasName)
                                  ExcludeSemantics(
                                    child: Text(
                                      displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: tokens
                                          .typography
                                          .styles
                                          .others
                                          .caption
                                          .copyWith(
                                            // With no badge border in the
                                            // ink to answer hover, the name
                                            // takes the accent instead.
                                            color: !highlighted
                                                ? ai.metaText
                                                : figure != null || !badge
                                                ? ai.accent
                                                : ai.bodyText,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (trailing case final control?) ...[
              SizedBox(width: tokens.spacing.step3),
              // Non-flex, so the identity block absorbs the slack and the
              // control stays flush to the trailing edge — but BOUNDED, because
              // a slot that carries text rather than a fixed-size button (a
              // freshness caption, an impact pill) grows with the locale and
              // the text scale, and an unbounded trailing child of a Row
              // overflows instead of shrinking.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
                child: control,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The card's own name — two lines where they help, one where they would not.
///
/// German compounds this title into a single unbreakable token
/// ("KI-Zusammenfassung"), and on a narrow phone at a large text scale that
/// token is wider than the line the header can give it. Flutter's line breaker
/// then falls back to breaking *inside* the word — "KI-Zusammenf / assung" —
/// which reads as a typo rather than as shortening, because nothing marks it
/// as incomplete.
///
/// So the choice is measured rather than declared: if the widest run with no
/// break opportunity in it still fits, two lines are safe and every break will
/// land between words. If it cannot fit, no amount of lines will help, and one
/// line with an ellipsis is the honest form — it at least tells the reader
/// that something was left out.
class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        var widest = 0.0;
        // Flutter may break after whitespace or after a hyphen; whatever sits
        // between two such points has to fit on one line or be split mid-word.
        for (final run in text.split(RegExp(r'[\s\u00AD\u2010-\u2015-]+'))) {
          if (run.isEmpty) continue;
          final painter = TextPainter(
            text: TextSpan(text: run, style: style),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          widest = widest > painter.width ? widest : painter.width;
        }
        return Text(
          text,
          maxLines: widest <= constraints.maxWidth ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      },
    );
  }
}

/// Report body with its disclosure control placed after the content it owns.
///
/// Shared by every agent report surface that shows a summary with more
/// behind it — the task agent's card and the relationship briefing — so the
/// Markdown rendering, the reading-measure cap and the Read more / agent
/// internals pair stay one implementation rather than three lookalikes.
class TldrBody extends StatelessWidget {
  const TldrBody({
    required this.tldr,
    required this.expanded,
    required this.additionalReport,
    required this.onToggle,
    required this.disclosureKey,
    this.onOpenInternals,
    this.trailing,
    this.expandedDetail,
    this.headlineStyle,
    this.sections = const [],
    this.openTodoAction,
    super.key,
  });

  /// Passed to [AgentReportSectionsView.openTodoAction].
  final Widget Function(AgentReportSectionItem item)? openTodoAction;

  /// The report body as sections; when given, the expanded body draws them
  /// instead of rendering [additionalReport] as Markdown.
  final List<AgentReportSection> sections;

  /// What the host says about the reading, after it and above its
  /// disclosure row — the person briefing's band rationale and sources —
  /// shown whenever given; the host decides when.
  final Widget? trailing;

  /// More the host keeps behind the disclosure, drawn after the full report
  /// while expanded — the project card's health reasoning. Its presence
  /// alone earns a Read more, so a reading whose report adds nothing still
  /// has a way to its detail.
  final Widget? expandedDetail;

  /// The summary's style when the host makes it the card's headline — the
  /// project brief, whose summary is its verdict. Defaults to the report
  /// prose style.
  final TextStyle? headlineStyle;

  final String tldr;
  final bool expanded;
  final String? additionalReport;
  final VoidCallback onToggle;
  final VoidCallback? onOpenInternals;

  /// Key on the Read more / Show less control. Required rather than
  /// defaulted: a default would hand a fourth surface the task card's key
  /// and make its failures name the wrong screen.
  final Key disclosureKey;

  /// Reading-measure cap for the report prose. The card itself stays
  /// full-width, but body lines must not — unbounded desktop widths produce
  /// 150+ character lines. A fixed layout constraint in the tradition of
  /// `SettingsPageLayout.maxContentWidth` / the Daily OS drafting modal;
  /// ~75 characters at the bodySmall size. Public so the freshness strip
  /// below the summary can share the same measure instead of stretching the
  /// full card width.
  ///
  /// Widened alongside kDetailContentMaxWidth (760 -> 960): at 720, the
  /// maintenance band's wake status/countdown chip and the "Automatische
  /// Aktualisierungen" label + switch didn't have room to share one line in
  /// German, wrapping into an unbalanced two-row layout. The band now lives
  /// in the internals panel, which shares this measure.
  static const double maxReadingWidth = 900;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    // Match entry-editor prose and compact card summaries; the header and
    // card treatment provide the hierarchy without enlarging report text.
    final bodyStyle = tokens.typography.styles.body.bodySmall.copyWith(
      color: ai.bodyText,
    );
    final hasReport = additionalReport?.trim().isNotEmpty ?? false;
    final hasMore = hasReport || expandedDetail != null;
    final hasDisclosure = hasMore || expanded || onOpenInternals != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tldr.trim().isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxReadingWidth),
            child: SelectionArea(
              child: AgentMarkdownView(tldr, style: headlineStyle ?? bodyStyle),
            ),
          ),
        if (expanded && hasReport) ...[
          SizedBox(height: tokens.spacing.sectionGap),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxReadingWidth),
            child: SelectionArea(
              child: sections.isEmpty
                  ? AgentMarkdownView(additionalReport!, style: bodyStyle)
                  : AgentReportSectionsView(
                      sections: sections,
                      bodyStyle: bodyStyle,
                      openTodoAction: openTodoAction,
                    ),
            ),
          ),
        ],
        if (expanded && expandedDetail != null) ...[
          SizedBox(height: tokens.spacing.sectionGap),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxReadingWidth),
            child: expandedDetail,
          ),
        ],
        ?trailing,
        // No spacer above the disclosure row: its 40-high tap target already
        // carries ~12 px of optical padding on each side, so an explicit gap
        // stacked a second one on top and left a dead band under the prose.
        // The target instead reaches up into the last line's descender area.
        if (hasDisclosure)
          Wrap(
            spacing: tokens.spacing.step4,
            runSpacing: tokens.spacing.step2,
            children: [
              if (hasMore)
                _QuietDisclosureLink(
                  key: disclosureKey,
                  label: expanded
                      ? messages.aiCardShowLess
                      : messages.aiCardReadMore,
                  icon: expanded ? LottiIcons.collapse : LottiIcons.expand,
                  expanded: expanded,
                  onPressed: onToggle,
                ),
              // Not gated on [expanded] any more. It reads as a footnote to
              // the full report, but it is the only door to the agent's
              // schedule, automatic-updates switch and AI setup — everything
              // the card used to pin under the summary. A door you have to
              // expand a report to find is not a door; the one place a
              // reader looks for more about this report is the row that
              // already says "Read more", and it costs no height there.
              if (onOpenInternals != null)
                _QuietDisclosureLink(
                  label: messages.aiInternalsTitle,
                  icon: LottiIcons.tune,
                  onPressed: onOpenInternals!,
                ),
            ],
          ),
        // Without a disclosure row there is no tap target to supply the
        // trailing optical gap, so the body pays for it itself. The card gives
        // this block no bottom padding of its own.
        if (!hasDisclosure) SizedBox(height: tokens.spacing.step3),
      ],
    );
  }
}

/// Quiet text-link disclosure matching the proposals section's History
/// toggle: caption meta-gray with a leading glyph. Disclosures don't spend
/// the accent — the summary they reveal is the hero, not the link.
class _QuietDisclosureLink extends StatelessWidget {
  const _QuietDisclosureLink({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.expanded,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    return MergeSemantics(
      child: Semantics(
        button: true,
        expanded: expanded,
        // A text link changes its own ink on hover/focus/press — no fill
        // behind it, which read as a phantom button around the quiet words.
        child: DsQuietInk(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(tokens.radii.s),
          builder: (context, highlighted) {
            final ink = highlighted ? ai.bodyText : ai.metaText;
            return ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: TapTargets.minimum,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: IconSizes.s, color: ink),
                  SizedBox(width: tokens.spacing.step2),
                  // Flexible: on a 320 px card, a long translation
                  // ("Deschideți componentele interne ale agentului") wraps inside its tap target instead of
                  // overflowing the row.
                  Flexible(
                    child: Text(
                      label,
                      style: tokens.typography.styles.others.caption.copyWith(
                        color: ink,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
