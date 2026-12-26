import 'dart:convert';

import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/cover_art_thumbnail.dart';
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
    final [id, crop, ...] = (jsonDecode(raw) as Map<String, dynamic>).entries
        .sortedByIdFirst();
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
            CoverArtThumbnail(
              imageId: id! as String,
              size: tokens.spacing.step12,
              cropX: switch (crop) {
                final num x => x.toDouble(),
                {'x': final num x} => x.toDouble(),
                _ => 0.5,
              },
            ),
          ],
        ),
      ),
    );
  }
}

extension on Iterable<MapEntry<String, dynamic>> {
  /// The id of the image, then how it is cut.
  List<Object?> sortedByIdFirst() => [
    for (final entry in this)
      if (entry.key.endsWith('Id')) entry.value,
    for (final entry in this)
      if (!entry.key.endsWith('Id')) entry.value,
  ];
}
