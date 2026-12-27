import 'dart:io';
import 'dart:isolate';

import 'package:image/image.dart' as img;
import 'package:media_kit/media_kit.dart';

/// Writes the picture at [source] to [target] as a JPEG, for the formats that
/// Flutter cannot show on every platform (AVIF, WebP). The player's decoder
/// reads them all. False when it cannot.
Future<bool> pictureToJpeg(
  String source,
  String target, {
  Player Function() createPlayer = Player.new,
}) async {
  const patience = Duration(seconds: 10);
  Player? player;
  try {
    player = createPlayer();
    final platform = player.platform;
    // A hardware frame cannot be read back everywhere.
    if (platform is NativePlayer) await platform.setProperty('hwdec', 'no');
    await player.open(Media(source), play: false).timeout(patience);
    await player.setVideoTrack(VideoTrack.auto());
    if (player.state.height == null) {
      await player.stream.height.firstWhere((h) => h != null).timeout(patience);
    }
    final (width, height) = (player.state.width!, player.state.height!);
    final pixels = await player.screenshot(format: null).timeout(patience);
    if (pixels == null) return false;
    await Isolate.run(() {
      final picture = img.Image.fromBytes(
        width: width,
        height: height,
        bytes: pixels.buffer,
        bytesOffset: pixels.offsetInBytes,
        rowStride: pixels.length ~/ height,
        numChannels: 4,
        order: img.ChannelOrder.bgra,
      );
      // The fourth byte is padding, which would be taken for transparency.
      final jpeg = img.encodeJpg(
        picture.convert(numChannels: 3),
        quality: 90,
      );
      File('$target.part')
        ..writeAsBytesSync(jpeg, flush: true)
        ..renameSync(target);
    });
    return true;
  } on FileSystemException {
    rethrow;
  } on Object {
    return false;
  } finally {
    await player?.dispose();
  }
}
