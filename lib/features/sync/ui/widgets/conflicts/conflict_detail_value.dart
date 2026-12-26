import 'dart:convert';

import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/avatar_crop_picture.dart';
import 'package:lotti/features/journal/ui/widgets/cover_art_thumbnail.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// A value too long for a pill, or a picture, under the name of its field.
class ConflictLabelledValue extends StatelessWidget {
  const new({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step1,
      children: [
        Text(
          label,
          style: tokens.typography.styles.others.caption.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
        child,
      ],
    );
  }
}

/// The picture a version has as its cover, portrait or banner, cut as it cuts
/// it; [raw] is a value of `entryDetailValue`.
class ConflictPicture extends StatelessWidget {
  const new(this.raw, {super.key});

  final String? raw;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final raw = this.raw;
    if (raw == null) {
      return Text(
        context.messages.conflictValueAbsent,
        style: tokens.typography.styles.body.bodySmall.copyWith(
          color: tokens.colors.text.lowEmphasis,
        ),
      );
    }
    final value = jsonDecode(raw) as Map<String, dynamic>;
    final size = tokens.spacing.step12;
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radii.s),
      child: ColoredBox(
        color: tokens.colors.surface.enabled,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Seen while the picture itself has not reached this device.
            Icon(
              LottiIcons.image,
              size: IconSizes.m,
              color: tokens.colors.text.lowEmphasis,
            ),
            switch (value) {
              {'avatarImageId': final String id} => JournalImageResolver(
                imageId: id,
                builder: (context, resolved) => SizedBox.square(
                  dimension: size,
                  child: resolved == null || resolved.hasNothingToShow
                      ? null
                      : AvatarCropPicture(
                          resolved: resolved,
                          crop:
                              avatarCropFromJson(value['avatarCrop']) ??
                              const AvatarCrop(),
                          size: size,
                        ),
                ),
              ),
              {'coverArtId': final String id, 'coverArtCropX': final num x} ||
              {'bannerImageId': final String id, 'bannerCropX': final num x} =>
                CoverArtThumbnail(imageId: id, size: size, cropX: x.toDouble()),
              _ => SizedBox.square(dimension: size),
            },
          ],
        ),
      ),
    );
  }
}
