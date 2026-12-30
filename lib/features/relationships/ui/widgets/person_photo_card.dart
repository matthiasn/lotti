import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/features/relationships/ui/shared/cover_crop_geometry.dart';
import 'package:lotti/features/relationships/ui/shared/persona_avatar.dart';
import 'package:lotti/features/relationships/ui/widgets/person_cover.dart';
import 'package:lotti/features/relationships/ui/widgets/person_photo_actions.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/widgets/media/file_image_size.dart';
import 'package:lotti/widgets/media/thumb_hash_backed_image.dart';
import 'package:material_ui/material_ui.dart';

/// The person form's Photo card (design 2026-09-08 turn 2): the privacy
/// line, then **Face** — the avatar at the import review's size with Change ·
/// Adjust crop · Remove — and **Banner** — a strip the hero's own height,
/// dragged left or right into place, with Add / Change / Remove, and Paste
/// while the clipboard holds an image.
///
/// Its actions write *immediately* through [PersonPhotoActions], the same
/// object the avatar sheet uses, rather than waiting for the form's Save: a
/// picture is chosen the moment the picker returns and an entry already
/// exists, so "commit on Save" would mean tracking orphans to delete on
/// Cancel. Every profile editor treats a photo change as its own act, and so
/// does this one. After each write [onChanged] runs so the host can re-read
/// the person — a form that kept saving from the entry it opened with would
/// write the old photo back over the new one.
class PersonPhotoCard extends ConsumerStatefulWidget {
  const new({
    required this.person,
    required this.actions,
    required this.onChanged,
    this.readImageSize = readImageFileSize,
    super.key,
  });

  /// The person as last read; the host refreshes it after [onChanged].
  final RelationshipEntry person;
  final PersonPhotoActions actions;

  /// Runs after a successful write, before the card settles.
  final Future<void> Function() onChanged;

  /// How the banner preview learns its picture's size, which a drag moves
  /// against. Production reads the file's header; a test hands in the size.
  final ImageFileSizeReader readImageSize;

  @override
  ConsumerState<PersonPhotoCard> createState() => _PersonPhotoCardState();
}

class _PersonPhotoCardState extends ConsumerState<PersonPhotoCard> {
  /// The banner's alignment while a drag is in progress — shown live, written
  /// once when the finger lifts, and forgotten once the host has re-read the
  /// person so the preview never snaps back to the old value for a frame.
  double? _draggingCropX;
  bool _busy = false;

  /// Runs one flow with the card held busy, and releases it however the flow
  /// ends. A flow that throws — the permission request or the picker can —
  /// is reported like a refused write, the way the form's own Save treats a
  /// throw, so the buttons come back and the user hears about it.
  ///
  /// The host's re-read is deliberately outside that judgement: once the
  /// flow reports [PersonPhotoOutcome.changed] the write has landed and the
  /// avatar has changed, so a re-read that fails is logged and nothing more
  /// — a toast saying the photo could not be saved would be untrue.
  Future<void> _run(
    Future<PersonPhotoOutcome> Function(RelationshipEntry) flow,
  ) async {
    if (_busy) return;
    final logger = ref.read(domainLoggerProvider);
    setState(() => _busy = true);
    var outcome = PersonPhotoOutcome.cancelled;
    try {
      outcome = await flow(widget.person);
    } catch (e, s) {
      logger.error(
        LogDomain.general,
        e,
        stackTrace: s,
        subDomain: 'PersonPhotoCard',
        message: 'Failed to change a photo',
      );
      outcome = PersonPhotoOutcome.failed;
    }
    if (outcome == PersonPhotoOutcome.changed) await _notifyChanged(logger);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _draggingCropX = null;
    });
    final failure = outcome.failureMessage(context.messages);
    if (failure != null) {
      context.showToast(tone: DesignSystemToastTone.error, title: failure);
    }
  }

  Future<void> _notifyChanged(DomainLogger logger) async {
    try {
      await widget.onChanged();
    } catch (e, s) {
      logger.error(
        LogDomain.general,
        e,
        stackTrace: s,
        subDomain: 'PersonPhotoCard',
        message: 'Failed to re-read the person after a photo change',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final data = widget.person.data;
    final hasAvatar = data.avatarImageId != null;
    final hasBanner = data.bannerImageId != null;
    // Face and Banner are fields of the form, labelled as its text inputs
    // are; the drag hint is a caption.
    final fieldLabelStyle = tokens.typography.styles.subtitle.subtitle2
        .copyWith(color: tokens.colors.text.highEmphasis);
    final labelStyle = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.lowEmphasis,
    );
    Widget gap(double height) => SizedBox(height: height);

    return KeyedSubtree(
      key: const ValueKey('person-form-photo-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(messages.relationshipPhotoFace, style: fieldLabelStyle),
          gap(tokens.spacing.step2),
          Row(
            children: [
              PersonaAvatar(
                key: const ValueKey('person-form-face-preview'),
                initial: personaInitial(data.title),
                id: widget.person.id,
                size: ControlSizes.avatar,
                imageId: data.avatarImageId,
                crop: data.avatarCrop,
              ),
              SizedBox(width: tokens.spacing.step4),
              Expanded(
                child: Wrap(
                  spacing: tokens.spacing.step2,
                  runSpacing: tokens.spacing.step2,
                  children: [
                    DesignSystemButton(
                      key: const ValueKey('person-form-face-change'),
                      label: hasAvatar
                          ? messages.relationshipPhotoChange
                          : messages.relationshipPhotoChoose,
                      variant: DesignSystemButtonVariant.secondary,
                      size: DesignSystemButtonSize.dense,
                      onPressed: _busy
                          ? null
                          : () => _run(widget.actions.chooseAvatar),
                    ),
                    DesignSystemButton(
                      key: const ValueKey('person-form-face-paste'),
                      label: messages.relationshipPhotoPaste,
                      variant: DesignSystemButtonVariant.tertiary,
                      size: DesignSystemButtonSize.dense,
                      onPressed: _busy
                          ? null
                          : () => _run(widget.actions.pasteAvatar),
                    ),
                    if (hasAvatar) ...[
                      DesignSystemButton(
                        key: const ValueKey('person-form-face-crop'),
                        label: messages.relationshipPhotoAdjustCrop,
                        variant: DesignSystemButtonVariant.tertiary,
                        size: DesignSystemButtonSize.dense,
                        onPressed: _busy
                            ? null
                            : () => _run(widget.actions.adjustAvatar),
                      ),
                      DesignSystemButton(
                        key: const ValueKey('person-form-face-remove'),
                        label: messages.relationshipPhotoRemoveAction,
                        variant: DesignSystemButtonVariant.tertiary,
                        size: DesignSystemButtonSize.dense,
                        onPressed: _busy
                            ? null
                            : () => _run(widget.actions.removeAvatar),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          gap(tokens.spacing.step5),
          Text(messages.relationshipPhotoBanner, style: fieldLabelStyle),
          gap(tokens.spacing.step2),
          if (hasBanner)
            _BannerPreview(
              imageId: data.bannerImageId!,
              cropX: _draggingCropX ?? data.bannerCropX,
              enabled: !_busy,
              readImageSize: widget.readImageSize,
              onDrag: (cropX) => setState(() => _draggingCropX = cropX),
              onDragEnd: () {
                final cropX = _draggingCropX;
                if (cropX == null) return;
                _run(
                  (person) => widget.actions.repositionBanner(person, cropX),
                );
              },
            ),
          gap(tokens.spacing.step2),
          // Wraps, so no label is cut on a narrow phone or at large text.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: hasBanner
                  ? WrapAlignment.spaceBetween
                  : WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: tokens.spacing.step2,
              runSpacing: tokens.spacing.step2,
              children: [
                if (hasBanner)
                  Text(
                    messages.relationshipPhotoDragToReposition,
                    key: const ValueKey('person-form-banner-hint'),
                    style: labelStyle,
                  ),
                Wrap(
                  spacing: tokens.spacing.step2,
                  runSpacing: tokens.spacing.step2,
                  children: [
                    DesignSystemButton(
                      key: const ValueKey('person-form-banner-paste'),
                      label: messages.relationshipPhotoPaste,
                      variant: DesignSystemButtonVariant.tertiary,
                      size: DesignSystemButtonSize.dense,
                      onPressed: _busy
                          ? null
                          : () => _run(widget.actions.pasteBanner),
                    ),
                    DesignSystemButton(
                      key: const ValueKey('person-form-banner-change'),
                      label: hasBanner
                          ? messages.relationshipPhotoChange
                          : messages.relationshipPhotoAddBanner,
                      variant: DesignSystemButtonVariant.secondary,
                      size: DesignSystemButtonSize.dense,
                      onPressed: _busy
                          ? null
                          : () => _run(widget.actions.chooseBanner),
                    ),
                    if (hasBanner)
                      DesignSystemButton(
                        key: const ValueKey('person-form-banner-remove'),
                        label: messages.relationshipPhotoRemoveAction,
                        variant: DesignSystemButtonVariant.tertiary,
                        size: DesignSystemButtonSize.dense,
                        onPressed: _busy
                            ? null
                            : () => _run(widget.actions.removeBanner),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The banner as the cover will draw it — its height, the card's width,
/// the same cover alignment — and draggable sideways. A drag moves the
/// picture under the finger by [CoverCropGeometry], the arithmetic the cover
/// renders with, so what the user frames here is what the page shows.
class _BannerPreview extends StatelessWidget {
  const new({
    required this.imageId,
    required this.cropX,
    required this.enabled,
    required this.readImageSize,
    required this.onDrag,
    required this.onDragEnd,
  });

  final String imageId;
  final double cropX;
  final bool enabled;
  final ImageFileSizeReader readImageSize;
  final ValueChanged<double> onDrag;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final height = PersonCover.baseHeight(tokens, hasPicture: true);
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radii.m),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final viewport = Size(constraints.maxWidth, height);
            return JournalImageResolver(
              imageId: imageId,
              builder: (context, resolved) {
                if (resolved == null || resolved.hasNothingToShow) {
                  return ColoredBox(color: tokens.colors.background.level02);
                }
                final picture = ThumbHashBackedImage(
                  key: ValueKey(resolved.path),
                  thumbHash: resolved.thumbHash,
                  image: resolved.fileExists
                      ? boundedFileImage(
                          resolved.path,
                          bounds: PersonCover.decodeBounds(
                            tokens,
                            width: viewport.width,
                          ),
                          devicePixelRatio: MediaQuery.devicePixelRatioOf(
                            context,
                          ),
                        )
                      : null,
                  alignment: Alignment(cropX * 2 - 1, 0),
                );
                if (!resolved.fileExists) return picture;
                return FileImageSize(
                  path: resolved.path,
                  read: readImageSize,
                  builder: (context, imageSize) => GestureDetector(
                    key: const ValueKey('person-form-banner-preview'),
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: !enabled || imageSize == null
                        ? null
                        : (details) {
                            final geometry = CoverCropGeometry(
                              imageSize: imageSize,
                              viewport: viewport,
                            );
                            onDrag(
                              geometry
                                  .panBy(
                                    AvatarCrop(x: cropX),
                                    Offset(details.delta.dx, 0),
                                  )
                                  .x,
                            );
                          },
                    onHorizontalDragEnd: !enabled || imageSize == null
                        ? null
                        : (_) => onDragEnd(),
                    child: picture,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
