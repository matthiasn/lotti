import 'dart:io';

import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The cover photo of an event, filling its space. Decoded small: a card is
/// never wider than a few hundred pixels. A photo that is not on this device
/// or cannot be read leaves the space to [missing].
class TunnelPhoto extends StatelessWidget {
  const new({
    required this.path,
    this.missing = const SizedBox.shrink(),
    super.key,
  });

  final String path;

  /// Shows in place of a photo that cannot.
  final Widget missing;

  /// Enough for the opened card on a dense screen.
  static const int _decodeWidth = 1080;

  static ImageProvider providerFor(String path) => ResizeImage(
    FileImage(File(path)),
    width: _decodeWidth,
    policy: ResizeImagePolicy.fit,
    height: _decodeWidth,
  );

  @override
  Widget build(BuildContext context) => Image(
    image: providerFor(path),
    fit: BoxFit.cover,
    excludeFromSemantics: true,
    gaplessPlayback: true,
    frameBuilder: (context, child, frame, wasSynchronous) => wasSynchronous
        ? child
        : AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: MotionDurations.medium4,
            child: child,
          ),
    errorBuilder: (_, _, _) => missing,
  );
}
