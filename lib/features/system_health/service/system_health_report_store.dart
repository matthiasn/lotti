import 'dart:io';

import 'package:intl/intl.dart';
import 'package:lotti/features/system_health/domain/system_health_report.dart';
import 'package:path/path.dart' as p;

/// Keeps every generated report as a Markdown file so it outlives the app.
///
/// Files use `system-health-<yyyy-MM-dd-HHmmss>[-sequence].md` in [directory],
/// which sits next to the log files they were built from. The name carries
/// the generation time, so restoring the newest one needs no index.
class SystemHealthReportStore {
  const new({required this.directory});

  final Directory directory;

  static const String filePrefix = 'system-health-';
  static const String fileSuffix = '.md';
  static final DateFormat _stamp = DateFormat('yyyy-MM-dd-HHmmss');

  /// Writes [report] and returns it as a document that knows its path.
  Future<SystemHealthReportDocument> save(SystemHealthReport report) async {
    await directory.create(recursive: true);
    final base = '$filePrefix${_stamp.format(report.generatedAt)}';
    for (var index = 0; ; index++) {
      final suffix = index == 0 ? '' : '-$index';
      final file = File(p.join(directory.path, '$base$suffix$fileSuffix'));
      // Reserve a name before checking its destination. Other writers skip
      // our reservation and readers see only fully flushed reports.
      final pending = File('${file.path}.tmp');
      try {
        await pending.create(exclusive: true);
      } on PathExistsException {
        continue;
      }
      try {
        if (file.existsSync()) {
          await pending.delete();
          continue;
        }
        await pending.writeAsString(report.markdown, flush: true);
        await pending.rename(file.path);
      } on FileSystemException {
        if (pending.existsSync()) await pending.delete();
        rethrow;
      }
      return report.toDocument(path: file.path);
    }
  }

  /// Every saved report, newest first. A file that cannot be read is left
  /// out rather than failing the listing.
  Future<List<SystemHealthReportDocument>> list() => _documents().toList();

  Stream<SystemHealthReportDocument> _documents() async* {
    if (!directory.existsSync()) return;
    final files = <(DateTime, int, File)>[];
    await for (final entity in directory.list()) {
      if (entity is! File) continue;
      final stamp = _stampFromName(p.basename(entity.path));
      if (stamp != null) files.add((stamp.$1, stamp.$2, entity));
    }
    files.sort((a, b) {
      final order = b.$1.compareTo(a.$1);
      return order == 0 ? b.$2.compareTo(a.$2) : order;
    });
    for (final (at, _, file) in files) {
      try {
        yield SystemHealthReportDocument.fromMarkdown(
          await file.readAsString(),
          generatedAt: at,
          path: file.path,
        );
      } on FileSystemException {
        continue;
      }
    }
  }

  /// The most recently generated saved report, or `null` when none exists.
  Future<SystemHealthReportDocument?> loadLatest() async {
    await for (final document in _documents()) {
      return document;
    }
    return null;
  }

  static final RegExp _fileName = RegExp(
    '^$filePrefix'
    r'(\d{4})-(\d{2})-(\d{2})-(\d{2})(\d{2})(\d{2})'
    r'(?:-([1-9]\d*))?'
    '${RegExp.escape(fileSuffix)}\$',
  );

  static (DateTime, int)? _stampFromName(String name) {
    final match = _fileName.firstMatch(name);
    if (match == null) return null;
    int part(int group) => int.parse(match.group(group)!);
    final at = DateTime(
      part(1),
      part(2),
      part(3),
      part(4),
      part(5),
      part(6),
    );
    // A stamp like month 13 rolls over in DateTime; reject what did not
    // round-trip.
    final suffix = match.group(7);
    final index = suffix == null ? 0 : int.tryParse(suffix);
    if (index == null ||
        !name.startsWith(_stamp.format(at), filePrefix.length)) {
      return null;
    }
    return (at, index);
  }
}
