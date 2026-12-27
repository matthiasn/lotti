import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/logic/media/video_facts.dart';
import 'package:lotti/themes/theme.dart' show numericBadgeFontFeatures;
import 'package:lotti/utils/document_path_guard.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:lotti/widgets/media/file_watcher_mixin.dart';
import 'package:material_ui/material_ui.dart';

/// Makes the preview picture of the video at a path, for a device that has
/// the video but no picture yet.
final videoPosterMakerProvider = Provider<Future<void> Function(String path)>(
  (ref) => ensureVideoPoster,
  name: 'videoPosterMakerProvider',
);

/// What a video can show right now: `path` is where its file is or will be,
/// `poster` its preview picture once there is one.
typedef ResolvedVideo = ({String path, bool exists, File? poster});

/// Resolves [video] to what this device can show, and rebuilds when its file
/// arrives through sync and when its preview picture has been made.
class VideoFileResolver extends ConsumerStatefulWidget {
  const new({required this.video, required this.builder, super.key});

  final JournalVideo video;
  final Widget Function(BuildContext context, ResolvedVideo resolved) builder;

  @override
  ConsumerState<VideoFileResolver> createState() => _VideoFileResolverState();
}

class _VideoFileResolverState extends ConsumerState<VideoFileResolver>
    with FileWatcherMixin {
  String? _askedFor;

  @override
  void didUpdateWidget(VideoFileResolver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.id != widget.video.id) resetFileWatcher();
  }

  @override
  void dispose() {
    disposeFileWatcher();
    super.dispose();
  }

  Future<void> _makePoster(String path) async {
    if (_askedFor == path) return;
    _askedFor = path;
    await ref.read(videoPosterMakerProvider)(path);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final path = getFullVideoPath(widget.video);
    // The directory and file name arrive by sync: a path a peer pointed
    // outside the documents directory is neither read nor written beside.
    if (!isInsideDocuments(getDocumentsDirectory().path, path)) {
      return widget.builder(context, (path: path, exists: false, poster: null));
    }
    setupFileWatcher(path);
    final poster = File(videoPosterPath(path));
    final hasPoster = poster.existsSync();
    if (fileExists && !hasPoster) unawaited(_makePoster(path));
    return widget.builder(context, (
      path: path,
      exists: fileExists,
      poster: hasPoster ? poster : null,
    ));
  }
}

/// A preview of [video] that is [size] wide, with a play mark and, where
/// there is room beside the mark, the video's length.
class VideoThumbnail extends StatelessWidget {
  const new(
    this.video, {
    required this.size,
    this.aspectRatio = 1,
    super.key,
  });

  final JournalVideo video;
  final double size;

  /// Width over height, at least 1.
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final duration = video.data.duration;
    final roomy = size > ControlSizes.mediaThumbnail;
    return VideoFileResolver(
      video: video,
      builder: (context, resolved) => ClipRRect(
        borderRadius: BorderRadius.circular(tokens.radii.s),
        child: SizedBox(
          width: size,
          height: size / aspectRatio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: tokens.colors.background.level03),
              if (resolved.poster case final poster?)
                Image(
                  image: cappedFileImage(
                    poster.path,
                    size: size,
                    devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                  ),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              Center(
                child: VideoPlayMark(
                  size: roomy ? IconSizes.l : IconSizes.s,
                ),
              ),
              if (roomy && duration != null)
                Positioned(
                  right: tokens.spacing.step1,
                  bottom: tokens.spacing.step1,
                  child: VideoLengthLabel(duration),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The play glyph on photo-neutral glass, legible over any picture.
class VideoPlayMark extends StatelessWidget {
  const new({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: PhotoNeutralGlass.fill,
      shape: BoxShape.circle,
    ),
    child: Padding(
      padding: EdgeInsets.all(
        size > IconSizes.s
            ? context.designTokens.spacing.step3
            : context.designTokens.spacing.step1,
      ),
      child: Icon(LottiIcons.play, size: size, color: PhotoNeutralGlass.glyph),
    ),
  );
}

/// A video's length on photo-neutral glass.
class VideoLengthLabel extends StatelessWidget {
  const new(this.duration, {super.key});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PhotoNeutralGlass.fill,
        borderRadius: BorderRadius.circular(tokens.radii.xs),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step2),
        child: Text(
          formatElapsed(duration),
          style: tokens.typography.styles.others.caption.copyWith(
            color: PhotoNeutralGlass.glyph,
            fontFeatures: numericBadgeFontFeatures,
          ),
        ),
      ),
    );
  }
}
