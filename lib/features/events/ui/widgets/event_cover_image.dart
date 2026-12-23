import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/widgets/media/file_watcher_mixin.dart';
import 'package:material_ui/material_ui.dart';

/// Scrim treatment painted over an event cover photo.
enum EventCoverScrim {
  /// No darkening — for inline thumbnails.
  none,

  /// Light bottom fade so a chip/rating reads over the lower edge.
  card,

  /// Strong bottom fade + a faint top fade, for the detail hero where a white
  /// title and toolbar icons must stay legible over any photo.
  hero,
}

/// Renders an event's cover photo cropped to fill its box, with an optional
/// scrim for overlaid content. When no [image] is provided it falls back to a
/// calm category-tinted gradient with a faint glyph, so a cover-less event
/// still looks deliberate rather than empty. A null [icon] leaves the glyph
/// out, for a box too short to hold it clear of the content laid over it.
///
/// The crop math mirrors the task cover-art treatment: [cropX] in `0..1` maps to
/// a horizontal [Alignment] of `cropX * 2 - 1` under [BoxFit.cover].
///
/// A synced photo's entry can land before its file does. A [FileImage] whose
/// file is still missing shows the fallback and is drawn once the file
/// arrives; decoding it early would park the failed load in the image cache,
/// where every later card for that photo would find it.
class EventCoverImage extends StatefulWidget {
  const new({
    required this.image,
    required this.fallbackColor,
    this.cropX = 0.5,
    this.icon = LottiIcons.calendar,
    this.scrim = EventCoverScrim.card,
    this.decodeWidth,
    this.child,
    super.key,
  });

  final ImageProvider? image;
  final Color fallbackColor;
  final double cropX;

  /// The faint glyph centred on the fallback gradient, or null for none.
  final IconData? icon;
  final EventCoverScrim scrim;

  /// Logical width this cover is displayed at, used to cap how large the photo
  /// is decoded. When null the decode is bounded to the screen width — a safe
  /// ceiling that still keeps a full-resolution photo from blowing up memory.
  /// Callers that know their box (e.g. a small list thumbnail) should pass it so
  /// the decode is no larger than needed.
  final double? decodeWidth;

  /// Overlaid content (chips, title, rating). Positioned by the caller.
  final Widget? child;

  @override
  State<EventCoverImage> createState() => _EventCoverImageState();
}

class _EventCoverImageState extends State<EventCoverImage>
    with FileWatcherMixin {
  @override
  void dispose() {
    disposeFileWatcher();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cropX = widget.cropX;
    final fallbackColor = widget.fallbackColor;
    final icon = widget.icon;
    final scrim = widget.scrim;
    final child = widget.child;

    // Clamp defensively so malformed crop data can't push the cover alignment
    // outside the visible range.
    final alignmentX = (cropX.clamp(0.0, 1.0) * 2) - 1;

    final provider = _fileReady() ? _decodeSized(context) : null;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (provider != null)
          Image(
            image: provider,
            fit: BoxFit.cover,
            alignment: Alignment(alignmentX, 0),
            // A missing or corrupt cover file falls back to the calm gradient
            // instead of throwing an unhandled image-load exception.
            errorBuilder: (context, error, stackTrace) =>
                _Fallback(color: fallbackColor, icon: icon),
          )
        else
          _Fallback(color: fallbackColor, icon: icon),
        if (scrim == EventCoverScrim.hero) ...[
          // Faint global darken so the title holds contrast over any photo,
          // however bright the crop.
          const ColoredBox(color: Color(0x26000000)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.2],
                colors: [Color(0x59000000), Color(0x00000000)],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.15, 1],
                colors: [Color(0x00000000), Color(0xE6000000)],
              ),
            ),
          ),
        ] else if (scrim == EventCoverScrim.card)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.5, 1],
                colors: [Color(0x00000000), Color(0x99000000)],
              ),
            ),
          ),
        ?child,
      ],
    );
  }

  /// Wraps [EventCoverImage.image] in a [ResizeImage] that decodes no wider than this cover is
  /// displayed — the explicit [EventCoverImage.decodeWidth] when given, otherwise the screen
  /// width — so a wall of covers (the overview can hold hundreds) can't decode
  /// full-resolution photos all at once and OOM-kill the app on phones. Uses
  /// [MediaQuery] rather than a [LayoutBuilder] so the widget still reports
  /// intrinsic dimensions (it's placed inside [IntrinsicHeight] rows). Returns
  /// null when there is no image (the caller paints the fallback).
  ImageProvider? _decodeSized(BuildContext context) {
    final source = widget.image;
    if (source == null) return null;
    final logicalWidth = widget.decodeWidth ?? MediaQuery.sizeOf(context).width;
    final cap = (logicalWidth * MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(1, 4096);
    return ResizeImage(source, width: cap, policy: ResizeImagePolicy.fit);
  }

  /// Whether the cover can be decoded now: always for an in-memory provider,
  /// and for a [FileImage] once its file is on disk — watched until then.
  bool _fileReady() {
    final source = widget.image;
    if (source is! FileImage) {
      disposeFileWatcher();
      resetFileWatcher();
      return true;
    }
    setupFileWatcher(source.file.path);
    return fileExists;
  }
}

class _Fallback extends StatelessWidget {
  const new({required this.color, required this.icon});

  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(color.withValues(alpha: 0.55), Colors.black),
            Color.alphaBlend(color.withValues(alpha: 0.18), Colors.black),
          ],
        ),
      ),
      child: icon == null
          ? null
          : Center(
              child: Icon(
                icon,
                size: 56,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
    );
  }
}
