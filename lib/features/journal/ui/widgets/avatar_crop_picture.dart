import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/widgets/media/thumb_hash_backed_image.dart';
import 'package:material_ui/material_ui.dart';

/// The photograph — or its stand-in — framed by an [AvatarCrop], in a box
/// of [size]: the one composition every avatar and the crop surface draw.
///
/// The crop is applied as `BoxFit.cover` alignment plus a scale about the
/// same point, which is what keeps the circle full for any stored value:
/// a covering image scaled up about a point inside the box still covers the
/// box, so no combination of alignment and zoom in range can show an edge.
/// `CoverCropGeometry` is this arithmetic written out, for the surface
/// that edits the crop; the two must agree, and sharing the widget is what
/// makes the surface's big square and the list's 40 px circle the same
/// framing.
///
/// The decode is bounded to the box at a zoom, not to the box itself: the
/// zoom magnifies whatever was decoded, and a decode capped to the circle
/// would show a zoomed face as a blur of its own pixels. Which zoom is
/// [decodeZoom]'s call. `ResizeImage` never upscales either way, so a small
/// source still decodes at its own size — and its square cap is fitted, so a
/// picture that is not square lands its short side under the cap by its
/// aspect ratio; a phone photo at the deepest zoom is drawn a little
/// under-sampled, the trade `ResizeImagePolicy.fit` makes for never
/// squashing one.
class AvatarCropPicture extends StatelessWidget {
  const new({
    required this.resolved,
    required this.crop,
    required this.size,
    this.decodeZoom,
    super.key,
  });

  final ResolvedJournalImage resolved;
  final AvatarCrop crop;
  final double size;

  /// The zoom the decode is bounded for, as a multiple of [size].
  ///
  /// Null — every persisted renderer — bounds at the crop's own scale,
  /// rounded up to a whole point: a list row at the default zoom holds a
  /// bitmap the size of its slot, not sixteen times it, and the key changes
  /// only when a crop is re-saved. The crop surface passes
  /// [maxAvatarCropScale] instead: its zoom moves live under a pinch, and a
  /// bound fixed at the deepest zoom keeps the key the same throughout, so
  /// zooming never re-decodes.
  final double? decodeZoom;

  /// The square, in points, a slot of [size] decodes its photograph into at
  /// [zoom]: rounded up, so the bound is never a hair under the pixels the
  /// zoom will show. The one formula for the renderer and for anything that
  /// warms its cache ahead of it — the screenshot suite pre-decodes exactly
  /// these keys, and a copy of the arithmetic there drifted once.
  static double decodeBound(double size, double zoom) =>
      (size * zoom).ceilToDouble();

  @override
  Widget build(BuildContext context) {
    final alignment = Alignment(crop.x * 2 - 1, crop.y * 2 - 1);
    final bound = decodeBound(size, decodeZoom ?? crop.scale);
    return Transform.scale(
      scale: crop.scale,
      alignment: alignment,
      child: ThumbHashBackedImage(
        key: ValueKey(resolved.path),
        thumbHash: resolved.thumbHash,
        image: resolved.fileExists
            ? cappedFileImage(
                resolved.path,
                size: bound,
                devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
              )
            : null,
        alignment: alignment,
      ),
    );
  }
}
