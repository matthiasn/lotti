import 'package:flutter_rating/flutter_rating.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/events/ui/widgets/event_card.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:lotti/features/events/ui/widgets/event_overlay_pill.dart';
import 'package:lotti/themes/colors.dart';
import 'package:material_ui/material_ui.dart';

/// One event as a photo-led tile, the overview's other layout beside the
/// compact `EventCard`: the cover with the category on it, then the title, when
/// it is, its note, and its rating and status.
///
/// An event without a cover gets no cover area at all: its category moves into
/// the words, so no empty tinted box stands where a photo would be.
class EventTile extends StatelessWidget {
  const new({
    required this.data,
    required this.width,
    this.onTap,
    this.upcoming = false,
    super.key,
  });

  final EventCardData data;

  /// About how wide the tile is laid out, which its photo is decoded for.
  final double width;
  final VoidCallback? onTap;

  /// Whether the tile stands among the events still to come, where being
  /// planned goes without saying.
  final bool upcoming;

  static const double _coverAspectRatio = 16 / 9;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final textScaler = MediaQuery.textScalerOf(context);
    final quiet = tokens.colors.text.mediumEmphasis;
    final hasCover = data.coverImage != null;
    final categoryName = data.categoryName;
    final summary = data.summary;
    final showStatus =
        data.status != EventStatus.completed && !(upcoming && data.isUpcoming);
    final showRating = !data.isUpcoming && data.stars > 0;

    return Material(
      color: dsCardSurface(context),
      borderRadius: BorderRadius.circular(tokens.radii.l),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasCover)
              AspectRatio(
                aspectRatio: _coverAspectRatio,
                child: EventCoverImage(
                  image: data.coverImage,
                  fallbackColor: data.categoryColor,
                  cropX: data.coverCropX,
                  decodeWidth: width,
                  child: categoryName == null
                      ? null
                      : Padding(
                          padding: EdgeInsets.all(tokens.spacing.step3),
                          child: Align(
                            alignment: AlignmentDirectional.topStart,
                            child: EventOverlayPill(
                              dotColor: data.categoryColor,
                              label: categoryName,
                            ),
                          ),
                        ),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(tokens.spacing.step4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!hasCover && categoryName != null) ...[
                    EventCategoryLabel(
                      name: categoryName,
                      color: data.categoryColor,
                    ),
                    SizedBox(height: tokens.spacing.step2),
                  ],
                  Text(
                    data.title,
                    maxLines: textScaler.scale(3).ceil(),
                    overflow: TextOverflow.ellipsis,
                    style: styles.subtitle.subtitle1.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                  SizedBox(height: tokens.spacing.step1),
                  Text(
                    [
                      data.dateLabel,
                      // Kept whole where the line wraps.
                      ?data.soonLabel?.replaceAll(' ', '\u00a0'),
                    ].join(' · '),
                    style: styles.body.bodySmall.copyWith(color: quiet),
                  ),
                  if (summary != null) ...[
                    SizedBox(height: tokens.spacing.step2),
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: styles.body.bodySmall.copyWith(color: quiet),
                    ),
                  ],
                  if (showRating || showStatus) ...[
                    SizedBox(height: tokens.spacing.step3),
                    Wrap(
                      spacing: tokens.spacing.step4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (showStatus) EventStatusLabel(status: data.status),
                        if (showRating)
                          StarRating(
                            mainAxisAlignment: MainAxisAlignment.start,
                            rating: data.stars,
                            size: textScaler.scale(IconSizes.s),
                            allowHalfRating: true,
                            color: starredGold,
                            borderColor: starredGold,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
