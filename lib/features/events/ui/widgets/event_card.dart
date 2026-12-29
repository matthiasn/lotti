import 'package:flutter_rating/flutter_rating.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:lotti/features/events/ui/widgets/event_overlay_pill.dart';
import 'package:lotti/features/events/ui/widgets/event_status_picker.dart';
import 'package:lotti/themes/colors.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:lotti/themes/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A large, photo-led card representing one event in the overview.
///
/// The cover photo is the hero; a thin scrim carries only the most glanceable
/// signals (category, star rating, or — for upcoming events — the date). The
/// textual identity (title, summary, counts) lives in a clean content block
/// beneath the image so the layout stays legible at a glance.
///
/// An event without a cover gets no cover area at all: the card is the
/// content block alone, led by its category, so no empty tinted box stands
/// where a photo would be.
class EventCard extends StatelessWidget {
  const new({
    required this.data,
    this.onTap,
    this.coverAspect = 3 / 2,
    this.upcoming = false,
    super.key,
  });

  final EventCardData data;
  final VoidCallback? onTap;

  /// Cover aspect ratio (width / height). The featured card uses a shorter
  /// (wider) ratio on phones so the hero doesn't crowd the grid below it.
  final double coverAspect;

  /// Whether the card stands among the events still to come, where being
  /// planned goes without saying.
  final bool upcoming;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final cs = context.colorScheme;
    final styles = tokens.typography.styles;
    final hasCover = data.coverImage != null;
    final categoryName = data.categoryName;

    return Material(
      color: dsCardSurface(context),
      borderRadius: BorderRadius.circular(tokens.radii.l),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasCover)
              AspectRatio(
                aspectRatio: coverAspect,
                child: EventCoverImage(
                  image: data.coverImage,
                  fallbackColor: data.categoryColor,
                  cropX: data.coverCropX,
                  child: EventCoverOverlay(data: data),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(tokens.spacing.step3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!hasCover && categoryName != null) ...[
                    EventCardCategoryLine(
                      name: categoryName,
                      color: data.categoryColor,
                    ),
                    SizedBox(height: tokens.spacing.step2),
                  ],
                  Text(
                    data.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: styles.heading.heading3.copyWith(
                      color: cs.onSurface,
                    ),
                  ),
                  SizedBox(height: tokens.spacing.step1),
                  EventCardMetaLine(
                    dateLabel: data.dateLabel,
                    location: data.location,
                  ),
                  if (data.summary != null) ...[
                    SizedBox(height: tokens.spacing.step2),
                    Text(
                      data.summary!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: styles.body.bodyMedium.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                  EventCardFooter(data: data, upcoming: upcoming),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The category pill overlaid top-left on a cover photo (over the scrim).
class EventCoverOverlay extends StatelessWidget {
  const new({required this.data, super.key});

  final EventCardData data;

  @override
  Widget build(BuildContext context) {
    if (data.categoryName == null) return const SizedBox.shrink();
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.step3),
      child: Align(
        alignment: Alignment.topLeft,
        child: EventOverlayPill(
          dotColor: data.categoryColor,
          label: data.categoryName!,
        ),
      ),
    );
  }
}

/// The category as a coloured dot and its name, heading the content block of
/// a card that has no cover to carry the [EventCoverOverlay] pill.
class EventCardCategoryLine extends StatelessWidget {
  const new({required this.name, required this.color, super.key});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Row(
      children: [
        Container(
          width: tokens.spacing.step3,
          height: tokens.spacing.step3,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: tokens.spacing.step2),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.styles.others.caption.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Date (+ optional location) line shown beneath a card's title.
class EventCardMetaLine extends StatelessWidget {
  const new({required this.dateLabel, this.location, super.key});

  final String dateLabel;
  final String? location;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final cs = context.colorScheme;
    final style = tokens.typography.styles.body.bodySmall.copyWith(
      color: cs.onSurfaceVariant,
    );
    return Row(
      children: [
        Flexible(
          child: Text(
            dateLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        if (location != null) ...[
          Text('  ·  ', style: style),
          Icon(LottiIcons.location, size: 13, color: cs.onSurfaceVariant),
          SizedBox(width: tokens.spacing.step1),
          Flexible(
            child: Text(
              location!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ],
    );
  }
}

/// Footer row with photo/task counts and, unless the event is completed, a
/// small status label. A planned or tentative event says so only once its day
/// has passed: among the [upcoming] ones it goes without saying.
class EventCardFooter extends StatelessWidget {
  const new({required this.data, this.upcoming = false, super.key});

  final EventCardData data;
  final bool upcoming;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final showStatus =
        data.status != EventStatus.completed && !(upcoming && data.isUpcoming);
    final showRating = !data.isUpcoming && data.stars > 0;

    final counts = <Widget>[
      if (data.photoCount > 0)
        _MetaCount(icon: LottiIcons.photoLibrary, value: data.photoCount),
      if (data.taskCount > 0)
        _MetaCount(icon: LottiIcons.confirmCircled, value: data.taskCount),
    ];

    if (counts.isEmpty && !showStatus && !showRating) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step2),
      child: Row(
        children: [
          if (showRating) ...[
            StarRating(
              rating: data.stars,
              size: 13,
              allowHalfRating: true,
              color: starredGold,
              borderColor: starredGold,
            ),
            SizedBox(width: tokens.spacing.step3),
          ],
          for (final c in counts) ...[
            c,
            SizedBox(width: tokens.spacing.step3),
          ],
          const Spacer(),
          if (showStatus)
            Text(
              eventStatusLabel(context, data.status),
              style: tokens.typography.styles.others.caption.copyWith(
                color: data.status.colorForBrightness(
                  Theme.of(context).brightness,
                ),
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

class _MetaCount extends StatelessWidget {
  const new({required this.icon, required this.value});

  final IconData icon;
  final int value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final cs = context.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: cs.onSurfaceVariant),
        SizedBox(width: tokens.spacing.step1),
        Text(
          '$value',
          style: tokens.typography.styles.others.caption.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
