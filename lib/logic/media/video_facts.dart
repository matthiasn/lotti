import 'dart:io';

import 'package:lotti/utils/video_utils.dart';
import 'package:media_kit/media_kit.dart';

/// Opens the video at [path] without playing it, reads its length and writes
/// its preview picture ([videoPosterPath]) unless there is one.
///
/// Null when the player cannot open it. A video with no usable picture still
/// has a length.
Future<Duration?> readVideoFacts(
  String path, {
  Player Function() createPlayer = Player.new,
}) async {
  Player? player;
  try {
    player = createPlayer();
    return await _read(player, path).timeout(const Duration(seconds: 20));
  } on Object {
    return null;
  } finally {
    await closePlayer(player);
  }
}

Future<Duration?> _read(Player player, String path) async {
  const patience = Duration(seconds: 5);
  final platform = player.platform;
  if (platform is NativePlayer) {
    // Decoding stays on the CPU: a hardware frame cannot be scaled here.
    await platform.setProperty('hwdec', 'no');
    // Never larger than a list or a card needs, never enlarged.
    await platform.setProperty(
      'vf',
      "lavfi=[scale='min(iw,960)':'min(ih,960)'"
          ':force_original_aspect_ratio=decrease]',
    );
  }
  await player.setVolume(0);
  await player.open(Media(path), play: false).timeout(patience);
  await player.setVideoTrack(VideoTrack.auto());
  if (player.state.width == null) {
    await player.stream.width.firstWhere((w) => w != null).timeout(patience);
  }
  final duration = player.state.duration;
  final poster = File(videoPosterPath(path));
  if (!poster.existsSync()) {
    try {
      final bytes = await player.screenshot().timeout(patience);
      if (bytes != null && bytes.isNotEmpty) {
        final part = File('${poster.path}.part');
        await part.writeAsBytes(bytes, flush: true);
        await part.rename(poster.path);
      }
    } on Object {
      // The length is known all the same.
    }
  }
  return duration > Duration.zero ? duration : null;
}

/// Closes [player]. One that hangs is left behind: it answers its calls one
/// after the other, so closing it would wait for the call that hangs.
Future<void> closePlayer(Player? player) async {
  try {
    await player?.dispose().timeout(const Duration(seconds: 5));
  } on Object {
    // There is nothing more to do with it.
  }
}

Future<void> _posterQueue = Future.value();
final Map<String, Future<void>> _posters = {};

/// Makes the preview picture of the video at [path] when this device has none
/// yet, as for one that arrived through sync. One at a time, and once per run
/// of the app: a video without a usable picture is not opened again and again.
Future<void> ensureVideoPoster(
  String path, {
  Future<Duration?> Function(String path) readFacts = readVideoFacts,
}) => _posters[path] ??= _posterQueue = _posterQueue.then(
  (_) async => readFacts(path),
);
