import 'package:intl/intl.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_image.dart';
import 'package:lotti/features/events/ui/widgets/event_status_picker.dart';
import 'package:lotti/themes/event_status_colors.dart';
import 'package:material_ui/material_ui.dart';

/// One event in the overview: its title, when it is, and one quiet line of
/// status and category, with a small photo at the end when it has one.
///
/// Every title starts on the same edge, with or without a photo, so the list
/// can be scanned down. An event without a cover gets no stand-in for it.
class EventCard extends StatelessWidget {
  const new({
    required this.data,
    this.onTap,
    this.upcoming = false,
    this.showNote = false,
    super.key,
  });

  final EventCardData data;
  final VoidCallback? onTap;

  /// Whether the card stands among the events still to come, where being
  /// planned goes without saying.
  final bool upcoming;

  /// Whether to show the event's note: a search matches it too, and a hit
  /// should show what it was found by.
  final bool showNote;

  /// The 4:3 most cameras take.
  static const double _coverAspectRatio = 4 / 3;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final quiet = styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final textScaler = MediaQuery.textScalerOf(context);
    // No taller than the three lines beside it, so a card is as tall with a
    // photo as without.
    final coverHeight = tokens.spacing.step10;
    final coverWidth = coverHeight * _coverAspectRatio;
    final note = showNote ? data.summary : null;

    return Material(
      color: dsCardSurface(context),
      borderRadius: BorderRadius.circular(tokens.radii.m),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.step4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      data.title,
                      // Enlarged text needs the more lines.
                      maxLines: textScaler.scale(3).ceil(),
                      overflow: TextOverflow.ellipsis,
                      style: styles.subtitle.subtitle2.copyWith(
                        color: tokens.colors.text.highEmphasis,
                      ),
                    ),
                    SizedBox(height: tokens.spacing.step2),
                    Wrap(
                      spacing: tokens.spacing.step4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          data.dateLabel,
                          // When it is, is the question only while it is ahead.
                          style: upcoming && data.status.tookPlace
                              ? quiet.copyWith(
                                  color: tokens.colors.text.highEmphasis,
                                )
                              : quiet,
                        ),
                        if (!data.isUpcoming && data.stars > 0)
                          _Fact(
                            leading: Icon(
                              LottiIcons.star,
                              size: textScaler.scale(IconSizes.xs),
                              color: quiet.color,
                            ),
                            label: NumberFormat.decimalPattern(
                              Localizations.localeOf(context).toString(),
                            ).format(data.stars),
                            style: styles.others.caption.copyWith(
                              color: quiet.color,
                            ),
                          ),
                      ],
                    ),
                    if (note != null) ...[
                      SizedBox(height: tokens.spacing.step2),
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: quiet,
                      ),
                    ],
                    _Facts(data: data, upcoming: upcoming),
                  ],
                ),
              ),
              if (data.coverImage != null) ...[
                SizedBox(width: tokens.spacing.step4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(tokens.radii.s),
                  child: SizedBox(
                    width: coverWidth,
                    height: coverHeight,
                    child: EventCoverImage(
                      image: data.coverImage,
                      fallbackColor: data.categoryColor,
                      cropX: data.coverCropX,
                      scrim: EventCoverScrim.none,
                      decodeWidth: coverWidth,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// `In 2 days  ⊗ Postponed  ● Category` — whatever of it the event has.
///
/// The status is named unless the event is completed. A planned or tentative
/// one says so only once its day has passed: among the upcoming ones it goes
/// without saying.
class _Facts extends StatelessWidget {
  const new({required this.data, required this.upcoming});

  final EventCardData data;
  final bool upcoming;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final prominent = caption.copyWith(color: tokens.colors.text.highEmphasis);
    final showStatus =
        data.status != EventStatus.completed && !(upcoming && data.isUpcoming);

    final facts = <Widget>[
      if (data.soonLabel case final soon?) Text(soon, style: prominent),
      if (showStatus) EventStatusLabel(status: data.status),
      if (data.categoryName case final name?)
        EventCategoryLabel(name: name, color: data.categoryColor),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step3),
      child: Wrap(
        spacing: tokens.spacing.step4,
        runSpacing: tokens.spacing.step1,
        children: facts,
      ),
    );
  }
}

/// An event's status as its icon and its name, never a colour alone.
class EventStatusLabel extends StatelessWidget {
  const new({required this.status, super.key});

  final EventStatus status;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return _Fact(
      leading: Icon(
        status.icon,
        size: MediaQuery.textScalerOf(context).scale(IconSizes.xs),
        color: status.colorForBrightness(Theme.of(context).brightness),
      ),
      label: eventStatusLabel(context, status),
      style: tokens.typography.styles.others.caption.copyWith(
        color: tokens.colors.text.highEmphasis,
      ),
    );
  }
}

/// An event's category as its coloured dot and its name.
class EventCategoryLabel extends StatelessWidget {
  const new({required this.name, required this.color, super.key});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return _Fact(
      leading: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: SizedBox.square(
          dimension: MediaQuery.textScalerOf(
            context,
          ).scale(tokens.spacing.step3),
        ),
      ),
      label: name,
      style: tokens.typography.styles.others.caption.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const new({required this.leading, required this.label, required this.style});

  final Widget leading;
  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        leading,
        SizedBox(width: context.designTokens.spacing.step2),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}
