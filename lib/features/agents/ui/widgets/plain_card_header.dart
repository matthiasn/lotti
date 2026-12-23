import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Header of a card that stands where an agent's card would, without being
/// one: an event's own summary, the offer to turn on reminders for a person.
///
/// A neutral badge tile, the [title] and an optional second line. No accent,
/// since nothing on the card was written by an agent.
class PlainCardHeader extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.cardPadding,
        vertical: tokens.spacing.step4,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: TapTargets.minimum),
        child: Row(
          spacing: tokens.spacing.step3,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.colors.background.level03,
                borderRadius: BorderRadius.circular(tokens.radii.m),
                border: Border.all(color: tokens.colors.decorative.level01),
              ),
              child: SizedBox.square(
                dimension: ControlSizes.iconChip,
                child: Icon(
                  icon,
                  size: IconSizes.l,
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HeaderTitle(
                    text: title,
                    style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                      color: tokens.colors.aiCard.titleText,
                    ),
                  ),
                  ?subtitle,
                ],
              ),
            ),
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
  const new({required this.text, required this.style});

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
