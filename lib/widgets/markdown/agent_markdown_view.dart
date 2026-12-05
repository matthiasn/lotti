// `legacy` is Flutter's own material library, kept on purpose: dependencies
// such as flutter_quill still take its types, and the bridge maps to them.
// ignore_for_file: deprecated_member_use

// Deliberately the legacy library: see lib/themes/legacy_material_bridge.dart.
// ignore: migrate_design_widgets
import 'package:flutter/material.dart' as legacy;
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/widgets/markdown/citation_badge.dart';
import 'package:lotti/widgets/markdown_link_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Renders agent-authored markdown using the same typography and surface
/// styling as the entry text editor: body text in `body.bodySmall`, headings
/// mapped to `heading.heading3` / `subtitle.subtitle1` / `subtitle.subtitle2`,
/// and a compact, non-interactive checkbox style mirroring the checklist row.
class AgentMarkdownView extends StatelessWidget {
  const new(
    this.text, {
    this.style,
    this.maxLines,
    this.overflow,
    this.onLinkTap,
    this.onCitationTap,
    this.subordinateHeadings = false,
    this.imageBuilder,
    this.inlineDirectives,
    super.key,
  });

  final String text;

  /// Optional override for the body text style. When null, uses the
  /// editor-aligned `body.bodySmall` token from the design system.
  final TextStyle? style;

  /// Optional clamp forwarded to the shared Markdown renderer. This lets
  /// compact surfaces preview rich agent output without flattening it back to
  /// plain text.
  final int? maxLines;

  /// Overflow treatment used when [maxLines] clamps the rendered Markdown.
  final TextOverflow? overflow;

  /// Optional owner routing for links such as answer-local evidence citations.
  final void Function(String url, String title)? onLinkTap;

  /// Opens the source a `[n]` citation names, given n. Every citation is
  /// drawn as a [CitationBadge]; without this it names its source but does
  /// not open it.
  final void Function(int number)? onCitationTap;

  /// Keeps every heading at the body's size, set apart by weight alone: for
  /// Markdown shown under a surface's own section labels — a pull request's
  /// description in its details — whose `## Why` would otherwise outrank the
  /// label it sits under.
  final bool subordinateHeadings;

  /// How an image in the text is shown. Null — the default, and the right
  /// one for anything a model wrote — never fetches it
  /// ([buildBlockedMarkdownImage]): a prompt-injected URL would otherwise be
  /// requested the moment the text is shown. A surface whose text comes
  /// from somewhere it trusts to that extent, such as a pull request's own
  /// description, passes a builder that loads the image.
  final ImageBuilder? imageBuilder;

  /// Host-delimited inline regions the Markdown parser leaves alone and
  /// [InlineDirective.builder] draws — a review's marks on the words a
  /// rewrite changed.
  final List<InlineDirective>? inlineDirectives;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final textColor = theme.textTheme.bodyLarge?.color;
    final bodyStyle = style ?? styles.body.bodySmall.copyWith(color: textColor);

    final legacyTheme = legacyMaterialTheme(theme);
    final strongBody = bodyStyle.copyWith(
      fontWeight: tokens.typography.weight.semiBold,
    );
    final markdownTheme = GptMarkdownThemeData(
      brightness: theme.brightness,
      h1: subordinateHeadings
          ? strongBody
          : styles.heading.heading3.copyWith(color: textColor),
      h2: subordinateHeadings
          ? strongBody
          : styles.subtitle.subtitle1.copyWith(color: textColor),
      h3: subordinateHeadings
          ? strongBody
          : styles.subtitle.subtitle2.copyWith(color: textColor),
      h4: strongBody,
      h5: bodyStyle,
      h6: styles.others.caption.copyWith(color: textColor),
    );

    return Theme(
      data: theme.copyWith(
        extensions: [
          ...theme.extensions.values.where(
            (e) => e is! GptMarkdownThemeData,
          ),
          markdownTheme,
        ],
      ),
      child: legacy.Theme(
        data: legacyTheme.copyWith(
          checkboxTheme: legacyTheme.checkboxTheme.copyWith(
            materialTapTargetSize: legacy.MaterialTapTargetSize.shrinkWrap,
            visualDensity: legacy.VisualDensity.compact,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radii.xs),
            ),
            side: BorderSide(
              color: tokens.colors.text.lowEmphasis,
              width: 1.5,
            ),
            fillColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return tokens.colors.interactive.enabled;
              }
              return Colors.transparent;
            }),
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.basic),
          ),
        ),
        child: legacy.Material(
          type: legacy.MaterialType.transparency,
          child: DefaultTextStyle.merge(
            style: bodyStyle,
            child: GptMarkdown(
              text,
              style: bodyStyle,
              maxLines: maxLines,
              overflow: overflow,
              onLinkTap: onLinkTap ?? handleMarkdownLinkTap,
              styleSheet: markdownLinkStyleSheet(theme.colorScheme.primary),
              inlineLinkBuilder: buildFocusableMarkdownLink,
              inlineSourceTagBuilder: (tag) {
                final number = int.tryParse(tag.id);
                final open = onCitationTap;
                return tag.asWidgetSpan(
                  Padding(
                    // Apart from the word before it and from a neighbour in
                    // `[1][2]`.
                    padding: EdgeInsetsDirectional.only(
                      start: tokens.spacing.step1,
                    ),
                    // The placeholder already scales its child with the
                    // surrounding text; scaling the badge too would enlarge
                    // it twice.
                    child: MediaQuery.withNoTextScaling(
                      child: CitationBadge(
                        tag.id,
                        onTap: open == null || number == null
                            ? null
                            : () => open(number),
                      ),
                    ),
                  ),
                );
              },
              imageBuilder: imageBuilder ?? buildBlockedMarkdownImage,
              inlineDirectives: inlineDirectives,
            ),
          ),
        ),
      ),
    );
  }
}
