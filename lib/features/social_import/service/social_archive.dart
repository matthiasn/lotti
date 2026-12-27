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
          throwOnError: true,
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
  Object? readJson(String name) {
    final file = _files[name]!;
    final bytes = file.readBytes()!;
    file.closeSync();
    return jsonDecode(utf8.decode(bytes));
  }

  /// The file at [path], which is as the export's own files write it. Someone
  /// who packed the export again has it all inside one more folder.
  String? find(String path) => _files.containsKey(path)
      ? path
      : _files.keys.firstWhereOrNull((name) => name.endsWith('/$path'));

  int? sizeOf(String name) => _files[name]?.size;

  /// Unpacks the file [name] to [target], which is there only once it is
  /// complete.
  void extract(String name, String target) {
    final partial = File('$target.part');
    final output = OutputFileStream(partial.path);
    try {
      _files[name]!.writeContent(output);
      output.closeSync();
      partial.renameSync(target);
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
