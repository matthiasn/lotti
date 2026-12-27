import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/audio_player_state.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/progress_bars/audio_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/entry_image_widget.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/media/open_video.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/themes/theme.dart' show numericBadgeFontFeatures;
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:lotti/widgets/media/file_watcher_mixin.dart';
import 'package:lotti/widgets/media/image_viewer_orientation_scope.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// Builds the picture of an open [Player]. The same widget is shown in the
/// entry and full screen, so both draw from one native texture.
final videoSurfaceProvider = Provider<Widget Function(Player player)>(
  // The native texture needs a device.
  // coverage:ignore-start
  (ref) => (player) {
    final video = Video(
      controller: VideoController(player),
      // The preview picture shows through until the first frame is drawn.
      fill: Colors.transparent,
      controls: null,
    );
    return isLinux ? TurnedVideo(player: player, child: video) : video;
  },
  // coverage:ignore-end
  name: 'videoSurfaceProvider',
);

/// Turns a phone's sideways recording upright on Linux, where mpv must not:
/// drawing in software, it aborts the whole app on a video that says it is
/// turned (ADR 0229). The player opens such a video with `video-rotate` off.
class TurnedVideo extends StatelessWidget {
  const new({required this.player, required this.child, super.key});

  final Player player;
  final Widget child;

  Future<int> _quarterTurns(int? width) async {
    final native = player.platform;
    if (width == null || native is! NativePlayer) return 0;
    final degrees = await native.getProperty(
      'current-tracks/video/demux-rotation',
    );
    return (int.tryParse(degrees) ?? 0) ~/ 90;
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    // A video has its width once it is open, and its turn with it.
    stream: player.stream.width.asyncMap(_quarterTurns),
    builder: (_, turns) =>
        RotatedBox(quarterTurns: turns.data ?? 0, child: child),
  );
}

/// A [JournalVideo] in its entry: the preview picture, which plays in place
/// when tapped, or why there is nothing to play on this device.
class EntryVideoWidget extends ConsumerStatefulWidget {
  const new(this.video, {super.key});

  final JournalVideo video;

  @override
  ConsumerState<EntryVideoWidget> createState() => _EntryVideoWidgetState();
}

class _EntryVideoWidgetState extends ConsumerState<EntryVideoWidget> {
  Player? _player;
  Widget? _surface;
  StreamSubscription<String>? _errors;
  StreamSubscription<bool>? _playing;
  bool _failed = false;

  void _pauseRecording() =>
      ref.read(audioPlayerControllerProvider.notifier).pause();

  Future<void> _start(String path) async {
    final player = ref.read(playerFactoryProvider)();
    OpenVideo.opened(player, onClosed: _closed);
    // mpv also reports faults it plays past; only a video that never gets a
    // picture has failed.
    _errors = player.stream.error.listen((_) {
      if (player.state.width != null) return;
      setState(() => _failed = true);
      OpenVideo.close();
    });
    // However it comes to play: the first tap, a later one, a key, full screen.
    _playing = player.stream.playing
        .where((playing) => playing)
        .listen((_) => _pauseRecording());
    setState(() {
      _failed = false;
      _player = player;
      _surface = ref.read(videoSurfaceProvider)(player);
    });
    final native = player.platform;
    if (isLinux && native is NativePlayer) {
      await native.setProperty('video-rotate', 'no');
      if (_player != player) return;
    }
    // From here on the player itself puts a pause after the opening.
    await player.open(Media(path), play: !OpenVideo.wasPaused);
  }

  void _pause() {
    if (_player != null) OpenVideo.pause();
  }

  void _closed() {
    _errors?.cancel();
    _playing?.cancel();
    if (_player == null) return;
    setState(() => _player = _surface = null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off while the entry is folded away or another page covers it.
    if (!TickerMode.valuesOf(context).enabled) _pause();
  }

  @override
  void dispose() {
    if (_player != null) {
      _player = null;
      OpenVideo.close();
    }
    super.dispose();
  }

  void _openFullScreen(Player player, Widget surface) {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        // Not opaque, so the entry underneath keeps its tickers and does not
        // take the video for hidden.
        opaque: false,
        pageBuilder: (context, _, _) => ImageViewerOrientationScope(
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () =>
                  Navigator.of(context).maybePop(),
            },
            child: ColoredBox(
              color: PhotoScrim.color,
              child: SafeArea(
                child: _VideoStage(
                  player: player,
                  surface: surface,
                  fullScreen: true,
                  onToggleFullScreen: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A recording that starts playing pauses the video, as the video paused
    // the recording.
    ref.listen(
      audioPlayerControllerProvider.select((state) => state.status),
      (_, status) {
        if (status == AudioPlayerStatus.playing) _pause();
      },
    );
    final tokens = context.designTokens;
    final messages = context.messages;
    return VideoFileResolver(
      video: widget.video,
      builder: (context, resolved) {
        if (!resolved.exists) {
          return _VideoNote(
            icon: LottiIcons.cloudOff,
            text: messages.videoNotOnThisDevice,
          );
        }
        final player = _player;
        final surface = _surface;
        final duration = widget.video.data.duration;
        final poster = resolved.poster;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(tokens.radii.s),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: EntryImageWidget.maxHeight,
                ),
                child: Stack(
                  children: [
                    // The picture gives the video its shape, before and while
                    // it plays, so nothing below it moves.
                    if (poster != null)
                      Image.file(
                        poster,
                        frameBuilder: (_, child, frame, _) =>
                            frame == null ? const _NoPoster() : child,
                        errorBuilder: (_, _, _) => const _NoPoster(),
                      )
                    else
                      const _NoPoster(),
                    if (player != null && surface != null)
                      Positioned.fill(
                        child: _VideoStage(
                          player: player,
                          surface: surface,
                          onToggleFullScreen: () =>
                              _openFullScreen(player, surface),
                        ),
                      )
                    else ...[
                      Positioned.fill(
                        child: Semantics(
                          button: true,
                          label: messages.videoPlay,
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              onTap: () => _start(resolved.path),
                              child: const Center(
                                child: VideoPlayMark(size: IconSizes.xl),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (duration != null)
                        Positioned(
                          right: tokens.spacing.step3,
                          bottom: tokens.spacing.step3,
                          child: IgnorePointer(
                            child: VideoLengthLabel(duration),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            if (_failed)
              _VideoNote(
                icon: LottiIcons.warning,
                text: messages.videoCannotPlay,
              ),
            _StaysHereNote(staysHereMarkerPath(resolved.path)),
          ],
        );
      },
    );
  }
}

/// Stands in for a preview picture that is not made yet or cannot be made.
class _NoPoster extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,
    child: ColoredBox(color: context.designTokens.colors.background.level03),
  );
}

/// Says that the server does not take the video, also when that is found out
/// while the entry is open: sending leaves a file at [marker].
class _StaysHereNote extends StatefulWidget {
  const new(this.marker);

  final String marker;

  @override
  State<_StaysHereNote> createState() => _StaysHereNoteState();
}

class _StaysHereNoteState extends State<_StaysHereNote> with FileWatcherMixin {
  @override
  void dispose() {
    disposeFileWatcher();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The marker goes again once the server takes the video.
    setupFileWatcher(widget.marker, forceReset: fileExists);
    if (!fileExists) return const SizedBox.shrink();
    return _VideoNote(
      icon: LottiIcons.cloudOff,
      text: context.messages.videoStaysOnThisDevice,
    );
  }
}

/// One quiet line about the video.
class _VideoNote extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final color = tokens.colors.text.mediumEmphasis;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: IconSizes.s, color: color),
          SizedBox(width: tokens.spacing.step2),
          Expanded(
            child: Text(
              text,
              style: tokens.typography.styles.others.caption.copyWith(
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The open video with its controls. They show while it is paused and while
/// the pointer or the keyboard focus is on it, and always for a screen reader.
class _VideoStage extends StatefulWidget {
  const new({
    required this.player,
    required this.surface,
    required this.onToggleFullScreen,
    this.fullScreen = false,
  });

  final Player player;
  final Widget surface;
  final VoidCallback onToggleFullScreen;
  final bool fullScreen;

  @override
  State<_VideoStage> createState() => _VideoStageState();
}

class _VideoStageState extends State<_VideoStage> {
  bool _attended = false;

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    final messages = context.messages;
    // Chrome over a picture is dark in both themes.
    final dark = Theme.of(context).copyWith(
      brightness: Brightness.dark,
      extensions: [
        ...Theme.of(context).extensions.values.where((e) => e is! DsTokens),
        dsTokensDark,
      ],
    );
    return StreamBuilder<bool>(
      stream: player.stream.playing,
      initialData: player.state.playing,
      builder: (context, playing) {
        final isPlaying = playing.data ?? false;
        void toggle() => player.playOrPause();
        final showControls =
            !isPlaying ||
            _attended ||
            MediaQuery.accessibleNavigationOf(context);
        return FocusableActionDetector(
          autofocus: widget.fullScreen,
          onShowHoverHighlight: (on) => setState(() => _attended = on),
          onShowFocusHighlight: (on) => setState(() => _attended = on),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => toggle(),
            ),
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                // Else it merges with the time beside it.
                container: true,
                button: true,
                label: isPlaying ? messages.videoPause : messages.videoPlay,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: toggle,
                  child: ExcludeSemantics(child: widget.surface),
                ),
              ),
              if (!isPlaying)
                const IgnorePointer(
                  child: Center(child: VideoPlayMark(size: IconSizes.xl)),
                ),
              if (showControls)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Theme(
                    data: dark,
                    child: _VideoControls(
                      player: player,
                      fullScreen: widget.fullScreen,
                      onToggleFullScreen: widget.onToggleFullScreen,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Timeline, position and the full-screen button on one strip of glass.
class _VideoControls extends StatelessWidget {
  const new({
    required this.player,
    required this.fullScreen,
    required this.onToggleFullScreen,
  });

  final Player player;
  final bool fullScreen;
  final VoidCallback onToggleFullScreen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Material(
      color: PhotoNeutralGlass.fill,
      child: Padding(
        padding: EdgeInsets.only(left: tokens.spacing.step4),
        child: StreamBuilder<Duration>(
          stream: player.stream.position,
          initialData: player.state.position,
          builder: (context, position) {
            final at = position.data ?? Duration.zero;
            final total = player.state.duration;
            return Row(
              children: [
                Expanded(
                  child: AudioProgressBar(
                    progress: at,
                    buffered: Duration.zero,
                    total: total,
                    enabled: total > Duration.zero,
                    semanticLabel: messages.videoTimeline,
                    onSeek: player.seek,
                  ),
                ),
                SizedBox(width: tokens.spacing.step3),
                Text(
                  '${formatElapsed(at)} / ${formatElapsed(total)}',
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: PhotoNeutralGlass.glyph,
                    fontFeatures: numericBadgeFontFeatures,
                  ),
                ),
                IconButton(
                  tooltip: fullScreen
                      ? messages.videoExitFullScreen
                      : messages.videoFullScreen,
                  icon: Icon(
                    fullScreen ? LottiIcons.shrinkFull : LottiIcons.expandFull,
                    size: IconSizes.m,
                    color: PhotoNeutralGlass.glyph,
                  ),
                  onPressed: onToggleFullScreen,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
