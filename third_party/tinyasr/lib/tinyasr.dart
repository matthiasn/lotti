/// Dart bindings for the parts of tinyasr (`rust/include/tinyasr.h`) that
/// transcribe a recording, finished or still being made.
library;

import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

final class _Models extends Opaque {}

final class _File extends Opaque {}

final class _Session extends Opaque {}

@Native<
  Pointer<_Models> Function(
    Pointer<Uint8>,
    Size,
    Pointer<Uint8>,
    Size,
    Pointer<Utf8>,
    Size,
  )
>(symbol: 'tinyasr_load')
external Pointer<_Models> _load(
  Pointer<Uint8> asr,
  int asrLength,
  Pointer<Uint8> vad,
  int vadLength,
  Pointer<Utf8> error,
  int errorLength,
);

@Native<
  Int Function(Pointer<_Models>, Pointer<Uint8>, Size, Pointer<Utf8>, Size)
>(symbol: 'tinyasr_set_para')
external int _setParagraphs(
  Pointer<_Models> models,
  Pointer<Uint8> paragraphs,
  int length,
  Pointer<Utf8> error,
  int errorLength,
);

@Native<Void Function(Pointer<_Models>, Uint32)>(symbol: 'tinyasr_set_threads')
external void _setThreads(Pointer<_Models> models, int threads);

@Native<Void Function(Pointer<_Models>)>(symbol: 'tinyasr_free')
external void _free(Pointer<_Models> models);

@Native<
  Pointer<_File> Function(
    Pointer<_Models>,
    Pointer<Utf8>,
    Uint32,
    Pointer<Utf8>,
    Size,
  )
>(symbol: 'tinyasr_file_new')
external Pointer<_File> _fileNew(
  Pointer<_Models> models,
  Pointer<Utf8> language,
  int beam,
  Pointer<Utf8> error,
  int errorLength,
);

@Native<Void Function(Pointer<_File>, Pointer<Float>, Size)>(
  symbol: 'tinyasr_file_push',
)
external void _filePush(Pointer<_File> file, Pointer<Float> samples, int count);

@Native<Void Function(Pointer<_File>)>(symbol: 'tinyasr_file_finish')
external void _fileFinish(Pointer<_File> file);

@Native<Pointer<Utf8> Function(Pointer<_File>)>(symbol: 'tinyasr_file_next')
external Pointer<Utf8> _fileNext(Pointer<_File> file);

@Native<Void Function(Pointer<_File>)>(symbol: 'tinyasr_file_free')
external void _fileFree(Pointer<_File> file);

@Native<
  Pointer<_Session> Function(
    Pointer<_Models>,
    Pointer<Utf8>,
    Pointer<Void>,
    Uint32,
    Int,
    Pointer<Utf8>,
    Size,
  )
>(symbol: 'tinyasr_session_new')
external Pointer<_Session> _sessionNew(
  Pointer<_Models> models,
  Pointer<Utf8> language,
  Pointer<Void> clock,
  int beam,
  int lowCpu,
  Pointer<Utf8> error,
  int errorLength,
);

@Native<Pointer<Utf8> Function(Pointer<_Session>, Pointer<Float>, Size)>(
  symbol: 'tinyasr_session_push',
)
external Pointer<Utf8> _sessionPush(
  Pointer<_Session> session,
  Pointer<Float> samples,
  int count,
);

@Native<Void Function(Pointer<_Session>)>(symbol: 'tinyasr_session_free')
external void _sessionFree(Pointer<_Session> session);

/// The sample rate of the mono audio every recognition takes.
const tinyAsrSampleRate = 16000;

/// Why the engine refused a model or a language.
class TinyAsrException implements Exception {
  const TinyAsrException(this.message);

  final String message;

  @override
  String toString() => 'TinyAsrException: $message';
}

/// A loaded recognizer. Native memory: call [close] when done, after closing
/// every [TinyAsrTranscription] and [TinyAsrSession] made from it.
class TinyAsrModels {
  TinyAsrModels._(this._pointer);

  /// Loads uncompressed model files: the recognizer (`.tzf`), Silero VAD
  /// (`.onnx`) and the paragraph model (`.tpar`).
  factory TinyAsrModels.load({
    required Uint8List recognizer,
    required Uint8List vad,
    required Uint8List paragraphs,
    int threads = 1,
  }) => using((arena) {
    final error = arena<Uint8>(_errorLength).cast<Utf8>();
    final models = _load(
      _copy(recognizer, arena),
      recognizer.length,
      _copy(vad, arena),
      vad.length,
      error,
      _errorLength,
    );
    if (models == nullptr) throw TinyAsrException(error.toDartString());
    final loaded = _setParagraphs(
      models,
      _copy(paragraphs, arena),
      paragraphs.length,
      error,
      _errorLength,
    );
    if (loaded != 1) {
      _free(models);
      throw TinyAsrException(error.toDartString());
    }
    _setThreads(models, threads);
    return TinyAsrModels._(models);
  });

  final Pointer<_Models> _pointer;

  /// Starts recognizing one recording spoken in [language], a code the
  /// recognizer has.
  TinyAsrTranscription transcribe({required String language}) => using((arena) {
    final error = arena<Uint8>(_errorLength).cast<Utf8>();
    final file = _fileNew(
      _pointer,
      language.toNativeUtf8(allocator: arena),
      0,
      error,
      _errorLength,
    );
    if (file == nullptr) throw TinyAsrException(error.toDartString());
    return TinyAsrTranscription._(file);
  });

  /// Starts recognizing speech in [language] while it is being spoken.
  TinyAsrSession listen({required String language}) => using((arena) {
    final error = arena<Uint8>(_errorLength).cast<Utf8>();
    final session = _sessionNew(
      _pointer,
      language.toNativeUtf8(allocator: arena),
      nullptr,
      0,
      0,
      error,
      _errorLength,
    );
    if (session == nullptr) throw TinyAsrException(error.toDartString());
    return TinyAsrSession._(session);
  });

  void close() => _free(_pointer);
}

/// One recording being recognized: [push] its audio in order, take what is
/// ready with [next], then [finish] and take the rest.
class TinyAsrTranscription {
  TinyAsrTranscription._(this._pointer);

  final Pointer<_File> _pointer;

  /// Adds mono samples at [tinyAsrSampleRate], each in -1..1.
  void push(Float32List samples) => using((arena) {
    final copy = arena<Float>(samples.length);
    copy.asTypedList(samples.length).setAll(0, samples);
    _filePush(_pointer, copy, samples.length);
  });

  /// Says that no more audio follows.
  void finish() => _fileFinish(_pointer);

  /// The words of the next piece that is ready, or null when more audio is
  /// needed or, after [finish], when everything was returned. A line or
  /// paragraph break is a word of its own: `"\n"` or `"\n\n"`.
  List<TinyAsrWord>? next() {
    final json = _fileNext(_pointer);
    if (json == nullptr) return null;
    return _words(jsonDecode(json.toDartString()));
  }

  void close() => _fileFree(_pointer);
}

/// A recognized word. `joined` when it is written without a space before it:
/// Chinese characters and Korean and Khmer syllables come as words of their own.
typedef TinyAsrWord = ({String text, bool joined});

List<TinyAsrWord> _words(Object? words) => [
  for (final word in words as List<dynamic>? ?? const <dynamic>[])
    if (word case {'text': final String text})
      (text: text, joined: word['join'] == true),
];

/// What [TinyAsrSession.push] changed: the words that are now `settled`, to
/// add to the ones before, and the `open` ones after them, which may still
/// change and replace the last open ones. `open` is null when it is as it was.
typedef TinyAsrHeard = ({List<TinyAsrWord> settled, List<TinyAsrWord>? open});

/// Speech recognized while it is being spoken.
class TinyAsrSession {
  TinyAsrSession._(this._pointer);

  final Pointer<_Session> _pointer;

  /// Adds mono samples at [tinyAsrSampleRate], each in -1..1. A line or
  /// paragraph break is a word of its own, as in [TinyAsrTranscription.next].
  TinyAsrHeard push(Float32List samples) => using((arena) {
    final copy = arena<Float>(samples.length);
    copy.asTypedList(samples.length).setAll(0, samples);
    final json = _sessionPush(_pointer, copy, samples.length);
    return parseTinyAsrEvents(json == nullptr ? '[]' : json.toDartString());
  });

  void close() => _sessionFree(_pointer);
}

/// Reads the events of `tinyasr_session_push`.
TinyAsrHeard parseTinyAsrEvents(String json) {
  final settled = <TinyAsrWord>[];
  List<TinyAsrWord>? open;
  for (final event in jsonDecode(json) as List<dynamic>) {
    final fields = event as Map<String, dynamic>;
    switch (fields['type']) {
      case 'commit':
        settled.addAll(_words(fields['words']));
        open = const [];
      case 'partial':
        open = [..._words(fields['open']), ..._words(fields['tail'])];
    }
  }
  return (settled: settled, open: open);
}

const _errorLength = 512;

Pointer<Uint8> _copy(Uint8List bytes, Arena arena) {
  final copy = arena<Uint8>(bytes.length);
  copy.asTypedList(bytes.length).setAll(0, bytes);
  return copy;
}
