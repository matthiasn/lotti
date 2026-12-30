import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_style.dart';
import 'package:material_ui/material_ui.dart';

/// Whether [headline] already opens with [subjectTitle], as a relationship
/// reminder's usually does. A surface that would print the subject's name
/// right above such a headline leaves the name out instead of saying it
/// twice.
bool nudgeHeadlineNamesSubject(String headline, String subjectTitle) =>
    headline.toLowerCase().startsWith(subjectTitle.toLowerCase());

/// The monogram identity chip: a letter on a tinted [fill] wash. Typography
/// and colour only — no faces, no imagery (ADR 0058 holds even for
/// identity). Shared by the dock's strip, the banner's larger view and the
/// agents list; the caller supplies the wash (an accent on banners, the health hue on the
/// list row).
class NudgeBannerPersonaChip extends StatelessWidget {
  const new({
    required this.monogram,
    required this.fill,
    super.key,
  });

  /// Convenience: the persona chip for a [NudgeBannerStyle] — the accent's
  /// 22% chip wash.
  new forStyle({
    required this.monogram,
    required NudgeBannerStyle style,
    super.key,
  }) : fill = style.chipFill;

  /// Derives the monogram for a goal/persona title.
  static String monogramFor(String title) =>
      title.isEmpty ? '·' : title.characters.first.toUpperCase();

  final String monogram;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    // The circle grows with the text scale so the monogram never outgrows
    // its bounds at large accessibility sizes (2×–3×) and bleeds into the
    // adjacent headline.
    final size =
        tokens.spacing.step6 * MediaQuery.textScalerOf(context).scale(1);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: Text(
        monogram,
        // High-emphasis, not the raw accent: the accent as 12px text over
        // its own 22% wash drops below the 4.5:1 contrast floor on light
        // accents (e.g. warning). The chip keeps its accent identity
        // through the wash; the glyph stays readable in both themes.
        style: tokens.typography.styles.others.overline.copyWith(
          color: tokens.colors.text.highEmphasis,
        ),
      ),
    );
  }
}
