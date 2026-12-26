import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/avatar_crop_picture.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:material_ui/material_ui.dart';

/// One accent per person, stable per id (design plan §0.7). Assignment is a
/// deterministic hash of the id, so the same person lands on the same accent
/// on every device and across reloads — the avatar does not reshuffle when
/// the list reorders.
///
/// The ramp is [PersonaAccentHues], which exists for exactly this. It used
/// to be the semantic accents — `alert.warning.ink`, `alert.info.ink`,
/// `alert.success.ink` and `interactive.enabled` — and that made the colour
/// lie: a person who was merely *not enrolled* could wear the same orange
/// the overdue pill wears, and another could wear the teal that means "you
/// can press this". A status colour spent on identity stops being a status
/// colour. The persona ramp is deliberately quieter than the alert ramp so
/// six of them in a column never read as six warnings.
Color personaAccentForId(String id, Brightness brightness) =>
    PersonaAccentHues.forId(id, brightness);

/// A person's face on every People surface: a photograph inside an
/// accent-coloured ring, or — for the many people who will never have one —
/// the persona-tinted circle with their initial (design plan §0.7).
///
/// The accent is derived from [id] when supplied; callers that already
/// hold an accent (e.g. a beat rail reusing the person's accent) pass it
/// directly via [accent]. **The accent never changes because a photo does**:
/// the same hash gives the same colour, so a list mixing faces and initials
/// keeps every person's identity colour, and adding a photo cannot reshuffle
/// anyone.
///
/// Four faces, decided by [imageId] and what its file is doing
/// (design 2026-09-08 turn 2):
///
/// * **No photo** ([imageId] null) — the tinted initial, exactly as before.
/// * **Photo** — the picture, clipped to the circle, cropped by [crop],
///   inside a ring of the accent.
/// * **Arriving** — the id is known but the file has not landed (it syncs
///   after the entry): the ThumbHash stand-in fills the ring until it does.
/// * **Id known, no stand-in** — the ring says a photo exists; the tinted
///   initial sits inside it so the circle is never empty.
class PersonaAvatar extends StatelessWidget {
  const new({
    required this.initial,
    this.id,
    this.accent,
    this.size = ControlSizes.avatarCompact,
    this.imageId,
    this.crop,
    this.decodeZoom,
    super.key,
  }) : assert(
         id != null || accent != null,
         'PersonaAvatar needs either an id (to derive the accent) or an '
         'explicit accent.',
       );

  /// The single character shown (usually the first letter of the name).
  final String initial;

  /// The person's entity id — used to derive a stable accent. Ignored when
  /// [accent] is supplied.
  final String? id;

  /// An explicit accent, overriding the id-derived one.
  final Color? accent;

  /// The avatar diameter in logical pixels — ring included, so a photo never
  /// makes a row taller.
  final double size;

  /// The `JournalImage` behind the person's photograph, or null for the
  /// initial.
  final String? imageId;

  /// Which part of the photograph is the face. Null is the default framing.
  final AvatarCrop? crop;

  /// The zoom the photograph is decoded for — [AvatarCropPicture.decodeZoom].
  /// Null, the crop's own, everywhere but the crop surface's live preview.
  final double? decodeZoom;

  /// The ring around a photograph, in logical pixels. One width at every
  /// size: the design's 3 px at 80 would need a token spacing does not have,
  /// and 2 px reads at 80 as well.
  static double ringWidth(DsTokens tokens) => tokens.spacing.step1;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final accent =
        this.accent ?? personaAccentForId(id!, Theme.of(context).brightness);
    final imageId = this.imageId;
    if (imageId == null) {
      return _TintedInitial(
        initial: initial,
        accent: accent,
        size: size,
        fontSize: size * 0.42,
      );
    }
    final ring = ringWidth(tokens);
    final inner = size - ring * 2;
    return Container(
      key: const ValueKey('persona-avatar-ring'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: accent, width: ring),
      ),
      child: ClipOval(
        child: JournalImageResolver(
          imageId: imageId,
          builder: (context, resolved) {
            if (resolved == null || resolved.hasNothingToShow) {
              return _TintedInitial(
                initial: initial,
                accent: accent,
                size: inner,
                fontSize: size * 0.42,
              );
            }
            return AvatarCropPicture(
              resolved: resolved,
              crop: crop ?? const AvatarCrop(),
              size: inner,
              decodeZoom: decodeZoom,
            );
          },
        ),
      ),
    );
  }
}

/// The persona-tinted circle with the initial: `color-mix(accent 20%,
/// transparent)` fill, the initial in the accent. The whole avatar when
/// there is no photo; the inside of the ring when the photo has nothing to
/// show yet.
class _TintedInitial extends StatelessWidget {
  const new({
    required this.initial,
    required this.accent,
    required this.size,
    required this.fontSize,
  });

  final String initial;
  final Color accent;
  final double size;

  /// From the avatar's *outer* size even inside a ring, so the initial does
  /// not shrink because a photo is on its way.
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: SurfaceAlphas.washChip),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial.isEmpty ? '·' : initial,
        style: tokens.typography.styles.subtitle.subtitle1.copyWith(
          color: accent,
          fontSize: fontSize,
          fontWeight: tokens.typography.weight.semiBold,
          height: 1,
        ),
      ),
    );
  }
}

/// Convenience: the first letter of [name], uppercased, falling back to "·"
/// for the empty/null name (the import list can carry a contact whose
/// display name is blank).
String personaInitial(String? name) {
  final trimmed = name?.trim() ?? '';
  if (trimmed.isEmpty) return '·';
  return trimmed[0].toUpperCase();
}
