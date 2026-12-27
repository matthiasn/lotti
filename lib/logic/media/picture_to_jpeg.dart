import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;
import 'package:lotti/logic/media/video_facts.dart';
import 'package:media_kit/media_kit.dart';

typedef _Pixels = ({
  Uint8List bytes,
  int width,
  int height,
  img.ChannelOrder order,
});

/// Writes the picture at [source] to [target] as a JPEG, for the formats that
/// Flutter cannot show on every platform (AVIF, WebP). False when neither the
/// system nor the player can read it.
Future<bool> pictureToJpeg(
  String source,
  String target, {
  Player Function() createPlayer = Player.new,
  Duration patience = const Duration(seconds: 10),
}) async {
  final pixels =
      await _readBySystem(source, patience) ??
      await _readByPlayer(source, createPlayer, patience);
  if (pixels == null) return false;
  await Isolate.run(() {
    final picture = img.Image.fromBytes(
      width: pixels.width,
      height: pixels.height,
      bytes: pixels.bytes.buffer,
      bytesOffset: pixels.bytes.offsetInBytes,
      rowStride: pixels.bytes.length ~/ pixels.height,
      numChannels: 4,
      order: pixels.order,
    );
    // From the player, the fourth byte is padding, not transparency.
    final jpeg = img.encodeJpg(picture.convert(numChannels: 3), quality: 90);
    File('$target.part')
      ..writeAsBytesSync(jpeg, flush: true)
      ..renameSync(target);
  });
  return true;
}

/// Flutter reads WebP itself, and asks the system for what it does not know:
/// AVIF is known to recent versions of macOS, iOS, Android and Windows.
Future<_Pixels?> _readBySystem(String source, Duration patience) async {
  Future<_Pixels?> read() async {
    final codec = await ui.instantiateImageCodec(
      await File(source).readAsBytes(),
    );
    final picture = (await codec.getNextFrame()).image;
    codec.dispose();
    final (width, height) = (picture.width, picture.height);
    final data = await picture.toByteData();
    picture.dispose();
    if (data == null) return null;
    return (
      bytes: Uint8List.sublistView(data),
      width: width,
      height: height,
      order: img.ChannelOrder.rgba,
    );
  }

  try {
    return await read().timeout(patience);
  } on Object {
    return null;
  }
}

Future<_Pixels?> _readByPlayer(
  String source,
  Player Function() createPlayer,
  Duration patience,
) async {
  Player? player;
  Future<_Pixels?> read(Player player) async {
    final platform = player.platform;
    // A hardware frame cannot be read back everywhere.
    if (platform is NativePlayer) await platform.setProperty('hwdec', 'no');
    // The player reports a file it cannot read here, and nowhere else.
    final fault = player.stream.error.first.then<int?>(
      (error) => throw FormatException(error),
    )..ignore();
    await player.open(Media(source), play: false);
    await player.setVideoTrack(VideoTrack.auto());
    if (player.state.height == null) {
      await Future.any([
        player.stream.height.firstWhere((height) => height != null),
        fault,
      ]);
    }
    final (width, height) = (player.state.width!, player.state.height!);
    final bytes = await player.screenshot(format: null);
    if (bytes == null) return null;
    return (
      bytes: bytes,
      width: width,
      height: height,
      order: img.ChannelOrder.bgra,
    );
  }

  try {
    player = createPlayer();
    return await read(player).timeout(patience);
  } on Object {
    return null;
  } finally {
    await closePlayer(player);
  }
}
