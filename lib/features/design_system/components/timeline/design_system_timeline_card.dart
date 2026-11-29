import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The heading of a timeline card — a day of a goal's check-ins, a section
/// of a person's timeline: the [title] on a line of its own, cut short
/// rather than wrapped however long the locale writes it, an optional
/// [subtitle] under it, over a hairline.
class DesignSystemTimelineCardHeader extends StatelessWidget {
  const DesignSystemTimelineCardHeader({
    required this.title,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final subtitle = this.subtitle;
    return Semantics(
      header: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: tokens.colors.decorative.level01),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.cardPadding,
            vertical: tokens.spacing.step4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One slice of a timeline card for a list that builds its rows lazily, one
/// at a time, and so cannot wrap a run of them in one
/// [DesignSystemSectionCard]: the card's surface and hairline drawn behind
/// [child], with the card's rounded top on its [first] slice and its
/// rounded bottom on its [last]. Stacked, the slices read as the one card —
/// the material of [DesignSystemSectionCard.decoration].
class DesignSystemTimelineCardSlice extends StatelessWidget {
  const DesignSystemTimelineCardSlice({
    required this.child,
    this.first = false,
    this.last = false,
    super.key,
  });

  final Widget child;

  /// Whether this slice opens the card: the rounded top.
  final bool first;

  /// Whether this slice closes the card: the rounded bottom.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    _SlicePainter slice({required bool edge}) => _SlicePainter(
      fill: tokens.colors.background.level02,
      line: tokens.colors.decorative.level01,
      radius: tokens.radii.l,
      first: first,
      last: last,
      edge: edge,
    );
    // The hairline in front, so a row's hover fill never hides it.
    return CustomPaint(
      painter: slice(edge: false),
      foregroundPainter: slice(edge: true),
      child: child,
    );
  }
}

class _SlicePainter extends CustomPainter {
  const _SlicePainter({
    required this.fill,
    required this.line,
    required this.radius,
    required this.first,
    required this.last,
    required this.edge,
  });

  /// Whether this paints the hairline (in front) or the surface (behind).
  final bool edge;
  final Color fill;
  final Color line;
  final double radius;
  final bool first;
  final bool last;

  @override
  void paint(Canvas canvas, Size size) {
    if (!edge) {
      final corner = Radius.circular(radius);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: first ? corner : Radius.zero,
          topRight: first ? corner : Radius.zero,
          bottomLeft: last ? corner : Radius.zero,
          bottomRight: last ? corner : Radius.zero,
        ),
        Paint()..color = fill,
      );
      return;
    }
    // The hairline down both sides, round the top only on the first slice
    // and round the bottom only on the last: between slices there is none.
    const stroke = BorderWidths.hairline;
    const half = stroke / 2;
    const left = half;
    final right = size.width - half;
    final top = first ? half : 0.0;
    final bottom = last ? size.height - half : size.height;
    final r = radius - half;
    final outline = Path();
    if (first) {
      outline
        ..moveTo(left, top + r)
        ..arcToPoint(Offset(left + r, top), radius: Radius.circular(r))
        ..lineTo(right - r, top)
        ..arcToPoint(Offset(right, top + r), radius: Radius.circular(r));
    } else {
      outline.moveTo(right, top);
    }
    if (last) {
      outline
        ..lineTo(right, bottom - r)
        ..arcToPoint(Offset(right - r, bottom), radius: Radius.circular(r))
        ..lineTo(left + r, bottom)
        ..arcToPoint(Offset(left, bottom - r), radius: Radius.circular(r))
        ..lineTo(left, first ? top + r : top);
    } else {
      outline
        ..lineTo(right, bottom)
        ..moveTo(left, bottom)
        ..lineTo(left, first ? top + r : top);
    }
    canvas.drawPath(
      outline,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_SlicePainter old) =>
      old.fill != fill ||
      old.line != line ||
      old.radius != radius ||
      old.first != first ||
      old.last != last ||
      old.edge != edge;
}
