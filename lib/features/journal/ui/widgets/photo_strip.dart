import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/card_image_widget.dart';
import 'package:material_ui/material_ui.dart';

/// A day's photos as a strip of thumbnails on a timeline, each opening its
/// own photo. At most [limit] show, the last saying how many more there are;
/// null shows them all.
class PhotoStrip extends StatelessWidget {
  const new({
    required this.photos,
    required this.onOpen,
    this.limit = previewLimit,
    super.key,
  });

  /// How many show where space is short.
  static const previewLimit = 4;

  final List<JournalImage> photos;
  final void Function(JournalImage photo) onOpen;
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    const size = ControlSizes.mediaThumbnail;
    final shown = photos.take(limit ?? photos.length).toList();
    final more = photos.length - shown.length;
    return Wrap(
      spacing: tokens.spacing.step2,
      runSpacing: tokens.spacing.step2,
      children: [
        for (final (index, photo) in shown.indexed)
          GestureDetector(
            key: ValueKey('timeline-photo-${photo.meta.id}'),
            // The whole square, picture or not: a thumbnail whose file has not
            // arrived yet draws nothing, and a tap there fell through to the
            // row and opened the day's first photo instead.
            behavior: HitTestBehavior.opaque,
            onTap: () => onOpen(photo),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(tokens.radii.s),
              child: SizedBox.square(
                dimension: size,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CardImageWidget(
                      journalImage: photo,
                      height: size.round(),
                      fit: BoxFit.cover,
                    ),
                    if (more > 0 && index == shown.length - 1)
                      // Chrome over a photograph: the photo-neutral glass,
                      // legible on any picture in either theme.
                      ColoredBox(
                        color: PhotoNeutralGlass.fill,
                        child: Center(
                          child: Text(
                            '+$more',
                            style: tokens.typography.styles.others.caption
                                .copyWith(color: PhotoNeutralGlass.glyph),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
