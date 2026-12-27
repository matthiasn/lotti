import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks/mocks.dart';

/// A [MockPlayer] that keeps the state a video surface reads: whether it
/// plays, where it is, how long the video is, and the faults it reports.
class FakeVideoPlayer extends MockPlayer {
  new({this.length = const Duration(seconds: 8)}) {
    final streams = MockPlayerStream();
    when(() => streams.playing).thenAnswer((_) => _playing.stream);
    when(() => streams.position).thenAnswer((_) => _position.stream);
    when(() => streams.error).thenAnswer((_) => _errors.stream);
    when(() => stream).thenReturn(streams);
    when(() => state).thenAnswer(
      (_) => PlayerState(
        playing: isPlaying,
        position: at,
        duration: length,
        width: width,
        height: width,
      ),
    );
    when(() => open(any(), play: any(named: 'play'))).thenAnswer((call) async {
      opened.add((call.positionalArguments.first as Media).uri);
      if (call.namedArguments[#play] != false) await play();
    });
    when(playOrPause).thenAnswer((_) async => isPlaying ? _stop() : play());
    when(pause).thenAnswer((_) async => _stop());
    when(() => seek(any())).thenAnswer((call) async {
      at = call.positionalArguments.first as Duration;
      _position.add(at);
    });
    when(dispose).thenAnswer((_) async => disposed = true);
  }

  final Duration length;
  final _playing = StreamController<bool>.broadcast(sync: true);
  final _position = StreamController<Duration>.broadcast(sync: true);
  final _errors = StreamController<String>.broadcast(sync: true);

  final List<String> opened = [];
  bool isPlaying = false;
  bool disposed = false;
  Duration at = Duration.zero;

  /// Null until the first frame has been decoded.
  int? width;

  @override
  Future<void> play() async => _playing.add(isPlaying = true);

  void _stop() => _playing.add(isPlaying = false);

  void fail() => _errors.add('Failed to recognize file format.');
}

JournalVideo testVideo(
  String id, {
  Duration? duration = const Duration(seconds: 8),
}) {
  final day = DateTime(2024, 3, 15, 10, 30);
  return JournalVideo(
    meta: Metadata(
      id: id,
      createdAt: day,
      updatedAt: day,
      dateFrom: day,
      dateTo: day,
    ),
    data: VideoData(
      capturedAt: day,
      videoFile: '$id.mp4',
      videoDirectory: '/videos/2024-03-15/',
      duration: duration,
    ),
  );
}

/// Puts a file for [video] on this device, with its preview picture unless
/// [poster] is false. Returns the video's path.
String putVideoFile(JournalVideo video, {bool poster = true}) {
  final path = getFullVideoPath(video);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(const [1, 2, 3]);
  if (poster) File(videoPosterPath(path)).writeAsBytesSync(videoPosterPng);
  return path;
}

/// A 1×1 picture, which is all a decoder needs.
final Uint8List videoPosterPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);
