import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:lotti/features/demo/media/demo_media_asset.dart';

typedef DemoMediaDownload = Future<Uint8List> Function(Uri uri);
typedef DemoMediaFileDigest = Future<String> Function(File file);
typedef DemoMediaFileRename = Future<File> Function(
  File source,
  String targetPath,
);
typedef DemoMediaHydrationError = void Function(
  DemoMediaAsset asset,
  Object error,
  StackTrace stackTrace,
);

/// Snapshot of background demo-media reconciliation.
@immutable
class DemoMediaHydrationProgress {
  const new({
    required this.completed,
    required this.total,
    this.failed = 0,
    this.cancelled = 0,
  });

  /// Items whose local file was verified or whose download installed safely.
  final int completed;
  final int total;
  final int failed;
  final int cancelled;

  bool get isComplete => completed == total;

  bool get hasFailures => failed > 0;

  double get fraction => total == 0 ? 0 : completed / total;
}

class DemoMediaHydrationResult {
  const new({
    required this.alreadyComplete,
    required this.downloaded,
    required this.failed,
    required this.cancelled,
  });

  final int alreadyComplete;
  final int downloaded;
  final int failed;
  final int cancelled;

  bool get isComplete => failed == 0 && cancelled == 0;
}

/// Reconciles the immutable R2 catalog into one demo tenant's media folder.
///
/// [hydrate] is intentionally fire-and-forget at bootstrap: demo activation
/// never waits for the network. Missing covers render as their established
/// placeholders, and the existing file watchers reveal them as each atomic
/// download lands. A later startup simply retries anything still incomplete.
class DemoMediaHydrator {
  new({
    required this.root,
    required this.assets,
    required this.download,
    this.onError,
    this.onDownloaded,
    this.concurrency = 3,
    this.closeDownloader,
    DemoMediaFileDigest? digestFile,
    DemoMediaFileRename? renameFile,
  }) : _digestFile = digestFile ?? _defaultDigestFile,
       _renameFile = renameFile ?? _defaultRenameFile,
       assert(concurrency > 0, 'concurrency must be positive');

  factory network({
    required Directory root,
    required List<DemoMediaAsset> assets,
    DemoMediaHydrationError? onError,
    void Function(DemoMediaAsset asset)? onDownloaded,
    int concurrency = 3,
    Duration requestTimeout = const Duration(seconds: 20),
    http.Client? client,
  }) {
    final httpClient = client ?? http.Client();
    return DemoMediaHydrator(
      root: root,
      assets: assets,
      concurrency: concurrency,
      onError: onError,
      onDownloaded: onDownloaded,
      download: (uri) async {
        final response = await httpClient.get(uri).timeout(requestTimeout);
        if (response.statusCode != HttpStatus.ok) {
          throw HttpException(
            'Demo media request returned HTTP ${response.statusCode}',
            uri: uri,
          );
        }
        return response.bodyBytes;
      },
      closeDownloader: httpClient.close,
    );
  }

  final Directory root;
  final List<DemoMediaAsset> assets;
  final int concurrency;
  final DemoMediaHydrationError? onError;

  /// Told of each file once it is in place.
  final void Function(DemoMediaAsset asset)? onDownloaded;
  final DemoMediaDownload download;
  final void Function()? closeDownloader;
  final DemoMediaFileDigest _digestFile;
  final DemoMediaFileRename _renameFile;

  /// Updates as catalog items finish verification or download.
  final ValueNotifier<DemoMediaHydrationProgress> progress = ValueNotifier(
    const DemoMediaHydrationProgress(completed: 0, total: 0),
  );

  bool _disposed = false;

  Future<DemoMediaHydrationResult> hydrate() async {
    // File watchers are installed by mounted cover widgets before the first
    // R2 response may arrive. Their parent directories must therefore exist
    // synchronously, rather than only after [_hydrateAsset] writes a file.
    for (final asset in assets) {
      _target(asset).parent.createSync(recursive: true);
    }
    var alreadyComplete = 0;
    var downloaded = 0;
    var failed = 0;
    var cancelled = 0;
    var nextIndex = 0;

    void report() {
      if (_disposed) return;
      progress.value = DemoMediaHydrationProgress(
        completed: alreadyComplete + downloaded,
        total: assets.length,
        failed: failed,
        cancelled: cancelled,
      );
    }

    report();

    final pending = <DemoMediaAsset>[];
    for (final asset in assets) {
      if (await _isComplete(asset)) {
        alreadyComplete++;
        report();
      } else {
        pending.add(asset);
      }
    }

    Future<void> worker() async {
      while (true) {
        if (_disposed) return;
        final index = nextIndex++;
        if (index >= pending.length) return;
        final asset = pending[index];
        try {
          final installed = await _hydrateAsset(asset);
          if (installed) {
            downloaded++;
            onDownloaded?.call(asset);
          } else {
            cancelled++;
          }
        } catch (error, stackTrace) {
          failed++;
          onError?.call(asset, error, stackTrace);
        }
        report();
      }
    }

    final workerCount = pending.length < concurrency
        ? pending.length
        : concurrency;
    await Future.wait([for (var i = 0; i < workerCount; i++) worker()]);
    if (_disposed && nextIndex < pending.length) {
      cancelled += pending.length - nextIndex;
    }

    return DemoMediaHydrationResult(
      alreadyComplete: alreadyComplete,
      downloaded: downloaded,
      failed: failed,
      cancelled: cancelled,
    );
  }

  Future<bool> _hydrateAsset(DemoMediaAsset asset) async {
    final bytes = await download(asset.uri);
    if (_disposed) return false;

    final actualDigest = sha256.convert(bytes).toString();
    if (actualDigest != asset.sha256) {
      throw StateError(
        'Checksum mismatch for demo media ${asset.fileName}',
      );
    }

    final target = _target(asset);
    await target.parent.create(recursive: true);
    final partial = File('${target.path}.part');
    try {
      await partial.writeAsBytes(bytes, flush: true);
      if (_disposed) return false;
      try {
        await _renameFile(partial, target.path);
      } on FileSystemException {
        // Windows does not replace an existing destination on rename. The
        // fallback only touches this catalog-owned file inside the demo root.
        if (target.existsSync()) target.deleteSync();
        await _renameFile(partial, target.path);
      }
      return true;
    } finally {
      if (partial.existsSync()) partial.deleteSync();
    }
  }

  Future<bool> _isComplete(DemoMediaAsset asset) async {
    final file = _target(asset);
    if (!file.existsSync()) return false;
    try {
      return await _digestFile(file) == asset.sha256;
    } on FileSystemException {
      return false;
    }
  }

  static Future<String> _defaultDigestFile(File file) async =>
      (await sha256.bind(file.openRead()).first).toString();

  static Future<File> _defaultRenameFile(File source, String targetPath) =>
      source.rename(targetPath);

  File _target(DemoMediaAsset asset) => asset.localFile(root);

  void dispose() {
    _disposed = true;
    closeDownloader?.call();
    progress.dispose();
  }
}
