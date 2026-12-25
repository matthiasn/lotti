import 'package:gpt_markdown/gpt_markdown.dart' show InlineDirective;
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
/// Shared with [resolveReportAdditional] by every agent card, so they cannot
/// drift into answering "what goes behind Read more" differently.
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

/// The summary of an agent card, always in full, with its Read more after the
/// last word.
///
/// Shared by every agent card, so the Markdown rendering, the reading measure
/// and the disclosure stay one implementation. What Read more opens is the
/// host's [AgentReportDetail], below the card's suggestions: opening it moves
/// neither the summary nor the decisions waiting under it.
class TldrBody extends StatelessWidget {
  const new({
    required this.tldr,
    required this.disclosureKey,
    this.expanded = false,
    this.onToggle,
    super.key,
  });

  final String tldr;
  final bool expanded;

  /// Opens or closes the full report; null when there is nothing more to
  /// read.
  final VoidCallback? onToggle;

  /// Key on the Read more / Show less control. Required rather than
  /// defaulted: a default would hand a fourth surface the task card's key
  /// and make its failures name the wrong screen.
  final Key disclosureKey;

  /// Reading-measure cap for the report prose. The card itself stays
  /// full-width, but body lines must not — unbounded desktop widths produce
  /// 150+ character lines. A fixed layout constraint in the tradition of
  /// `SettingsPageLayout.maxContentWidth` / the Daily OS drafting modal.
  ///
  /// Shared with the maintenance band in the internals panel, whose wake
  /// status and "Automatische Aktualisierungen" switch need this much to
  /// share one line in German.
  static const double maxReadingWidth = 900;

  /// Marks where the inline link stands in the Markdown handed to the
  /// renderer: private-use characters, which no summary contains.
  static const _linkOpen = '\u{E022}';
  static const _linkClose = '\u{E023}';

  @override
  Widget build(BuildContext context) {
    final onToggle = this.onToggle;
    final text = tldr.trim();
    final inline = onToggle != null && endsInProse(text);
    final link = onToggle == null
        ? null
        : _ReadMoreLink(
            key: disclosureKey,
            expanded: expanded,
            onPressed: onToggle,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (text.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxReadingWidth),
            child: SelectionArea(
              child: AgentMarkdownView(
                inline ? '$text $_linkOpen.$_linkClose' : text,
                style: agentReportBodyStyle(context),
                inlineDirectives: inline
                    ? [
                        InlineDirective(
                          open: _linkOpen,
                          close: _linkClose,
                          builder: (context, _, _) => WidgetSpan(
                            alignment: PlaceholderAlignment.baseline,
                            baseline: TextBaseline.alphabetic,
                            // The placeholder already scales its child with
                            // the text around it.
                            child: MediaQuery.withNoTextScaling(
                              child: SelectionContainer.disabled(child: link!),
                            ),
                          ),
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        if (link != null && !inline)
          Padding(
            padding: EdgeInsets.only(
              top: context.designTokens.spacing.step2,
            ),
            child: link,
          ),
      ],
    );
  }
}

/// The prose style of an agent's report: as entry-editor prose and compact
/// card summaries are set.
TextStyle agentReportBodyStyle(BuildContext context) {
  final tokens = context.designTokens;
  return tokens.typography.styles.body.bodySmall.copyWith(
    color: tokens.colors.aiCard.bodyText,
  );
}

/// Whether Markdown [text] ends in a paragraph a link can follow on the same
/// line. After a list, a heading, a quote, a table or a code block it cannot:
/// the link would join the last item or be read as part of the block.
bool endsInProse(String text) {
  final trimmed = text.trimRight();
  if (trimmed.isEmpty || trimmed.endsWith('```') || trimmed.endsWith('~~~')) {
    return false;
  }
  final lastBlock = trimmed.split(RegExp(r'\n\s*\n')).last;
  return !lastBlock
      .split('\n')
      .any(
        (line) => RegExp(
          r'^\s*([-*+•]\s|\d+[.)]\s|#{1,6}\s|>|\||```|~~~|(-{3,}|\*{3,}|_{3,})\s*$)|^(\t| {4})',
        ).hasMatch(line),
      );
}

/// Read more, or Show less once the report is open, set as the next words of
/// the summary, in the theme's primary colour so it stands out from them.
class _ReadMoreLink extends StatelessWidget {
  const new({required this.expanded, required this.onPressed, super.key});

  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final interactive = tokens.colors.interactive;
    final label = expanded
        ? context.messages.aiCardShowLess
        : context.messages.aiCardReadMore;
    return Semantics(
      // A node of its own, or the whole paragraph would become the button.
      container: true,
      button: true,
      expanded: expanded,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: DsQuietInk(
        onTap: onPressed,
        focusRing: true,
        borderRadius: BorderRadius.circular(tokens.radii.xs),
        builder: (context, highlighted) => Text(
          label,
          style: tokens.typography.styles.body.bodySmall.copyWith(
            color: highlighted ? interactive.hover : interactive.enabled,
            fontWeight: tokens.typography.weight.semiBold,
          ),
        ),
      ),
    );
  }
}

/// The band Read more opens at the foot of an agent card, under the
/// suggestions: the full report, then whatever else the host keeps behind the
/// disclosure.
class AgentReportDetail extends StatelessWidget {
  const new({
    this.report,
    this.sections = const [],
    this.openTodoAction,
    this.trailing,
    super.key,
  });

  /// The full report as Markdown, as [resolveReportAdditional] gives it.
  final String? report;

  /// The report as sections, drawn in place of the Markdown when given.
  final List<AgentReportSection> sections;

  /// Passed to [AgentReportSectionsView.openTodoAction].
  final Widget Function(AgentReportSectionItem item)? openTodoAction;

  /// What the host says about the reading — a health verdict's reasons, what
  /// a briefing was written from.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final report = this.report?.trim() ?? '';
    final style = agentReportBodyStyle(context);
    return AgentCardBand(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: context.designTokens.spacing.cardItemSpacing,
        children: [
          if (report.isNotEmpty)
            SelectionArea(
              child: sections.isEmpty
                  ? AgentMarkdownView(report, style: style)
                  : AgentReportSectionsView(
                      sections: sections,
                      bodyStyle: style,
                      openTodoAction: openTodoAction,
                    ),
            ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A band of an agent card below its summary, set off by a hairline like the
/// proposals above it, its prose at the reading measure.
class AgentCardBand extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: tokens.colors.aiCard.borderSoft),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.cardPadding,
          vertical: tokens.spacing.step4,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: TldrBody.maxReadingWidth,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
