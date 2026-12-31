import 'dart:async';
import 'dart:collection';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:lotti/logic/video/mp4_file.dart';
import 'package:lotti/logic/video/slide_video.dart';

typedef _Setup = ({SendPort replies, int width, int height, int id});
typedef _Frame = ({TransferableTypedData pixels, VideoShift shift});

/// A [FrameEncoder] in an isolate of its own, which gets its frames one by one:
/// all of them together would be more than a phone can hold.
class FrameIsolate {
  new _(this._isolate, this._replies);

  static Future<FrameIsolate> start({
    required int width,
    required int height,
    required int id,
  }) async {
    final replies = ReceivePort();
    final setup = (
      replies: replies.sendPort,
      width: width,
      height: height,
      id: id,
    );
    final it = FrameIsolate._(
      await Isolate.spawn(_work, setup, onError: replies.sendPort),
      replies,
    );
    replies.listen(it._heard);
    await it._ready.future;
    return it;
  }

  final Isolate _isolate;
  final ReceivePort _replies;
  final Completer<void> _ready = Completer();
  late final SendPort _frames;
  final Queue<Completer<VideoSample>> _waiting = Queue();

  void _heard(Object? message) {
    switch (message) {
      case final SendPort port:
        _frames = port;
        _ready.complete();
      case final VideoSample sample:
        _waiting.removeFirst().complete(sample);
      case [final error, final stack]:
        for (final one in _waiting) {
          one.completeError(
            RemoteError('$error', '$stack'),
            StackTrace.fromString('$stack'),
          );
        }
        _waiting.clear();
    }
  }

  /// See [FrameEncoder.add].
  Future<VideoSample> add(ByteData pixels, VideoShift shift) {
    final sample = Completer<VideoSample>();
    _waiting.add(sample);
    _frames.send((
      pixels: TransferableTypedData.fromList([pixels]),
      shift: shift,
    ));
    return sample.future;
  }

  void close() {
    _isolate.kill(priority: Isolate.immediate);
    _replies.close();
  }

  static void _work(_Setup setup) {
    final (:replies, :width, :height, :id) = setup;
    final encoder = FrameEncoder(width: width, height: height, id: id);
    final frames = ReceivePort();
    replies.send(frames.sendPort);
    frames.cast<_Frame>().listen((frame) {
      replies.send(
        encoder.add(frame.pixels.materialize().asUint8List(), frame.shift),
      );
    });
  }
}
