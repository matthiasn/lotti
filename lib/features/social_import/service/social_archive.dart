import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:collection/collection.dart';

/// One export, which can come as several ZIPs. They are read from disk, never
/// loaded whole. Use it in a background isolate: every call blocks.
class SocialArchive {
  /// Throws an [ArchiveException] when one of [paths] is no intact ZIP.
  factory open(List<String> paths) {
    final streams = <InputFileStream>[];
    try {
      final files = <String, ArchiveFile>{};
      for (final path in paths) {
        final stream = InputFileStream(path);
        streams.add(stream);
        for (final file in ZipDecoder().decodeStream(
          stream,
          verify: true,
        )) {
          if (file.isFile && !file.name.startsWith('__MACOSX/')) {
            files[file.name] = file;
          }
        }
      }
      return SocialArchive._(streams, files);
    } catch (_) {
      for (final stream in streams) {
        stream.closeSync();
      }
      rethrow;
    }
  }

  new _(this._streams, this._files);

  final List<InputFileStream> _streams;
  final Map<String, ArchiveFile> _files;

  Iterable<String> get names => _files.keys;

  /// The decoded JSON of the file [name]. Throws a [FormatException] when it
  /// is none.
  Object? readJson(String name) => jsonDecode(readText(name));

  /// The text of the file [name]. Throws a [FormatException] when it is no
  /// UTF-8.
  String readText(String name) {
    final file = _files[name]!;
    final bytes = file.readBytes()!;
    file.closeSync();
    return utf8.decode(bytes);
  }

  /// The file at [path], which is as the export's own files write it. Someone
  /// who packed the export again has it all inside one more folder.
  String? find(String path) => _files.containsKey(path)
      ? path
      : _files.keys.firstWhereOrNull((name) => name.endsWith('/$path'));

  int? sizeOf(String name) => _files[name]?.size;

  /// Unpacks the file [name] to [target], which is there only once it is
  /// complete. False when a file was there already, and that one stays.
  bool extract(String name, String target) {
    final partial = File('$target.part');
    final output = OutputFileStream(partial.path);
    try {
      _files[name]!.writeContent(output);
      output.closeSync();
      return moveUnlessThere(partial, target);
    } catch (_) {
      output.closeSync();
      if (partial.existsSync()) partial.deleteSync();
      rethrow;
    }
  }

  void close() {
    for (final stream in _streams) {
      stream.closeSync();
    }
  }
}

/// Moves [made] to [target], or deletes it and says false when a file is there:
/// another device can have sent the same photo meanwhile. An empty file is what
/// a crash leaves, and is replaced.
bool moveUnlessThere(File made, String target) {
  final there = File(target);
  if (there.existsSync() && there.lengthSync() > 0) {
    made.deleteSync();
    return false;
  }
  made.renameSync(target);
  return true;
}
