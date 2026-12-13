import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/state/reference_image_selection_controller.dart';
import 'package:lotti/features/ai/util/image_processing_utils.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:material_ui/material_ui.dart';

const _maxThumbnailDecodeDimension = 4096;

/// Widget for selecting task images as AI reference inputs.
///
/// Displays a grid of images linked to a task and allows the user to
/// select up to [kMaxReferenceImages] images as visual references.
class ReferenceImageSelectionWidget extends ConsumerStatefulWidget {
  const new({
    required this.taskId,
    required this.onContinue,
    required this.onSkip,
    super.key,
  });

  final String taskId;
  final void Function(List<ProcessedReferenceImage> images) onContinue;
  final VoidCallback onSkip;

  @override
  ConsumerState<ReferenceImageSelectionWidget> createState() =>
      _ReferenceImageSelectionWidgetState();
}

class _ReferenceImageSelectionWidgetState
    extends ConsumerState<ReferenceImageSelectionWidget> {
  bool _hasAutoSkipped = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final state = ref.watch(
      referenceImageSelectionControllerProvider(widget.taskId),
    );
    final controller = ref.read(
      referenceImageSelectionControllerProvider(widget.taskId).notifier,
    );

    if (state.isLoading) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(spacing.step8),
          child: const CircularProgressIndicator(),
        ),
      );
    }

    // Handle error state
    if (state.errorCode != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(spacing.step8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LottiIcons.error,
                size: IconSizes.xxxl,
                color: context.colorScheme.error,
              ),
              SizedBox(height: spacing.step5),
              Text(
                _getLocalizedError(context, state.errorCode!),
                textAlign: TextAlign.center,
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
              SizedBox(height: spacing.step5),
              DesignSystemButton(
                label: context.messages.referenceImageSkip,
                onPressed: widget.onSkip,
                size: DesignSystemButtonSize.large,
              ),
            ],
          ),
        ),
      );
    }

    if (state.availableImages.isEmpty) {
      // No images available, skip this step automatically (only once)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_hasAutoSkipped) {
          _hasAutoSkipped = true;
          widget.onSkip();
        }
      });
      return const SizedBox.shrink();
    }

    final colorScheme = context.colorScheme;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with count
          Padding(
            padding: EdgeInsets.all(spacing.step5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.messages.referenceImageSelectionTitle,
                    style: tokens.typography.styles.subtitle.subtitle2,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.step3,
                    vertical: spacing.step1,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(
                      tokens.radii.badgesPills,
                    ),
                  ),
                  child: Text(
                    '${state.selectionCount}/$kMaxReferenceImages',
                    style: tokens.typography.styles.body.bodyMedium.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: tokens.typography.weight.semiBold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Subtitle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.step5),
            child: Text(
              context.messages.referenceImageSelectionSubtitle(
                kMaxReferenceImages,
              ),
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ),
          SizedBox(height: spacing.step5),

          // Image grid — shrinkWrap so it works in unbounded height contexts
          // (e.g., inside modal sheets with scrollable content)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.step5),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: spacing.step3,
                mainAxisSpacing: spacing.step3,
              ),
              itemCount: state.availableImages.length,
              itemBuilder: (context, index) {
                final image = state.availableImages[index];
                final isSelected = state.selectedImageIds.contains(
                  image.meta.id,
                );
                final canSelect =
                    state.selectionCount < kMaxReferenceImages || isSelected;
                final isFromLinkedTask = state.linkedTaskImageIds.contains(
                  image.meta.id,
                );

                return ReferenceImageTile(
                  image: image,
                  isSelected: isSelected,
                  canSelect: canSelect,
                  isFromLinkedTask: isFromLinkedTask,
                  onTap: () => controller.toggleImageSelection(image.meta.id),
                );
              },
            ),
          ),
          SizedBox(height: spacing.step6),

          // Action button — always pinned at the bottom
          Padding(
            padding: EdgeInsets.all(spacing.step5),
            child: DesignSystemButton(
              label: state.selectionCount > 0
                  ? context.messages.referenceImageContinueWithCount(
                      state.selectionCount,
                    )
                  : context.messages.referenceImageContinue,
              leadingIcon: LottiIcons.forward,
              size: DesignSystemButtonSize.large,
              onPressed: state.isProcessing
                  ? null
                  : () async {
                      final images = await controller.processSelectedImages();
                      if (!mounted) return;
                      widget.onContinue(images);
                    },
            ),
          ),
        ],
      ),
    );
  }
}

/// One task image to pick or leave: a cover-cropped thumbnail, ringed and
/// checked while [isSelected], dimmed when it cannot be picked
/// ([canSelect]), and marked when it comes from a linked task.
class ReferenceImageTile extends StatelessWidget {
  const new({
    required this.image,
    required this.isSelected,
    required this.canSelect,
    required this.isFromLinkedTask,
    required this.onTap,
    this.semanticsLabel,
    super.key,
  });

  final JournalImage image;
  final bool isSelected;
  final bool canSelect;
  final bool isFromLinkedTask;
  final VoidCallback onTap;

  /// What assistive tech announces for the tile.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final file = File(getFullImagePath(image));

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: canSelect,
      label: semanticsLabel,
      onTap: canSelect ? onTap : null,
      // An InkWell rather than a bare gesture: Tab reaches the tile, and
      // Enter or Space picks it, as a tap does.
      child: InkWell(
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(tokens.radii.m),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        onTap: canSelect ? onTap : null,
        child: Builder(
          builder: (context) => AnimatedContainer(
            duration: MotionDurations.short4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(tokens.radii.m),
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary
                    // Keyboard focus, apart from the selection's teal.
                    : Focus.of(context).hasFocus
                    ? tokens.colors.text.highEmphasis
                    : Colors.transparent,
                width: BorderWidths.emphasis,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(tokens.radii.s),
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Decode only the pixels this tile can display. Full-size
                    // screenshots and photos otherwise allocate oversized iOS
                    // textures for a tiny grid cell, which can surface stale
                    // texture fragments from previously rendered app content.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final devicePixelRatio = MediaQuery.devicePixelRatioOf(
                          context,
                        );
                        final cacheExtent =
                            (constraints.biggest.longestSide * devicePixelRatio)
                                .ceil()
                                .clamp(1, 10000);
                        return Image(
                          image: CoverResizeImage(
                            FileImage(file),
                            width: cacheExtent,
                            height: cacheExtent,
                          ),
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                          errorBuilder: (context, error, stackTrace) =>
                              ColoredBox(
                                color: colorScheme.surfaceContainerHighest,
                                child: Icon(
                                  LottiIcons.imageBroken,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                        );
                      },
                    ),
                    // Dimming overlay for non-selectable
                    if (!canSelect)
                      ColoredBox(
                        color: colorScheme.scrim.withValues(alpha: 0.54),
                      ),
                    // Selection indicator
                    if (isSelected)
                      Positioned(
                        top: spacing.step1,
                        right: spacing.step1,
                        child: Container(
                          padding: EdgeInsets.all(spacing.step1),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            LottiIcons.confirm,
                            size: IconSizes.s,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    // Linked-task indicator
                    if (isFromLinkedTask)
                      Positioned(
                        bottom: spacing.step1,
                        left: spacing.step1,
                        child: Tooltip(
                          message: context.messages.linkedTaskImageBadge,
                          child: Container(
                            padding: EdgeInsets.all(spacing.step1),
                            decoration: BoxDecoration(
                              color: colorScheme.secondaryContainer.withValues(
                                alpha: 0.85,
                              ),
                              borderRadius: BorderRadius.circular(
                                tokens.radii.xs,
                              ),
                            ),
                            child: Icon(
                              LottiIcons.link,
                              size: IconSizes.xs,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An image provider that decodes enough pixels for a [BoxFit.cover] target.
///
/// Unlike [ResizeImagePolicy.fit], the shorter source edge is decoded to the
/// target extent. The longer edge remains proportional and is cropped by the
/// painting step, avoiding blurry wide or tall thumbnails without retaining
/// the full-size image in Flutter's image cache.
@immutable
class CoverResizeImage extends ImageProvider<CoverResizeImageKey> {
  const new(
    this.imageProvider, {
    required this.width,
    required this.height,
  });

  final ImageProvider imageProvider;
  final int width;
  final int height;

  @override
  ImageStreamCompleter loadImage(
    CoverResizeImageKey key,
    ImageDecoderCallback decode,
  ) {
    Future<ui.Codec> decodeForCover(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) {
      assert(
        getTargetSize == null,
        'CoverResizeImage cannot wrap an ImageProvider that already resizes.',
      );
      return decode(
        buffer,
        getTargetSize: (intrinsicWidth, intrinsicHeight) {
          final dimensions = coverDecodeDimensions(
            intrinsicWidth: intrinsicWidth,
            intrinsicHeight: intrinsicHeight,
            targetWidth: width,
            targetHeight: height,
          );
          return ui.TargetImageSize(
            width: dimensions.width,
            height: dimensions.height,
          );
        },
      );
    }

    final completer =
        imageProvider.loadImage(
          key.providerCacheKey,
          decodeForCover,
        )..addEphemeralErrorListener((exception, stackTrace) {
          scheduleMicrotask(() {
            PaintingBinding.instance.imageCache.evict(key);
          });
        });
    return completer;
  }

  @override
  Future<CoverResizeImageKey> obtainKey(
    ImageConfiguration configuration,
  ) async {
    final providerCacheKey = await imageProvider.obtainKey(configuration);
    return CoverResizeImageKey(
      providerCacheKey: providerCacheKey,
      width: width,
      height: height,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoverResizeImage &&
          imageProvider == other.imageProvider &&
          width == other.width &&
          height == other.height;

  @override
  int get hashCode => Object.hash(imageProvider, width, height);
}

/// Cache key for [CoverResizeImage].
@immutable
class CoverResizeImageKey {
  const new({
    required this.providerCacheKey,
    required this.width,
    required this.height,
  });

  final Object providerCacheKey;
  final int width;
  final int height;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoverResizeImageKey &&
          providerCacheKey == other.providerCacheKey &&
          width == other.width &&
          height == other.height;

  @override
  int get hashCode => Object.hash(providerCacheKey, width, height);
}

/// Calculates a proportional decode size that fully covers the target.
///
/// Extremely elongated sources are capped on their longer edge to keep the
/// decoded bitmap within a safe texture and memory bound.
({int width, int height}) coverDecodeDimensions({
  required int intrinsicWidth,
  required int intrinsicHeight,
  required int targetWidth,
  required int targetHeight,
}) {
  final coverScale = math.max(
    targetWidth / intrinsicWidth,
    targetHeight / intrinsicHeight,
  );
  final boundedScale =
      _maxThumbnailDecodeDimension / math.max(intrinsicWidth, intrinsicHeight);
  final scale = math.min(
    1,
    math.min(coverScale, boundedScale),
  );
  return (
    width: (intrinsicWidth * scale).ceil(),
    height: (intrinsicHeight * scale).ceil(),
  );
}

/// Maps error codes to localized strings.
String _getLocalizedError(
  BuildContext context,
  ReferenceImageSelectionError errorCode,
) {
  return switch (errorCode) {
    ReferenceImageSelectionError.loadImagesFailed =>
      context.messages.referenceImageLoadError,
  };
}
