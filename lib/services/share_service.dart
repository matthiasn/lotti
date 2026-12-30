import 'dart:ui';

import 'package:share_plus/share_plus.dart';

class ShareService {
  new({SharePlus? sharePlus}) : this._(sharePlus);

  new _(this._sharePlus);

  /// Injectable for tests: `SharePlus.instance` is a lazy `static final`
  /// that captures `SharePlatform.instance` at first access, so platform
  /// doubles installed later are silently ignored in a shared test isolate.
  /// Constructing with `SharePlus.custom(mockPlatform)` sidesteps the
  /// global singleton entirely.
  final SharePlus? _sharePlus;

  Future<void> shareText({required String text, String? subject}) async {
    final sharePlus = _sharePlus ?? SharePlus.instance;
    await sharePlus.share(ShareParams(text: text, subject: subject));
  }

  /// Opens the share sheet for the files at [paths]. False when the user closed
  /// it without picking anything. An iPad shows it at [origin] and needs one.
  Future<bool> shareFiles(List<String> paths, {Rect? origin}) async {
    final sharePlus = _sharePlus ?? SharePlus.instance;
    final result = await sharePlus.share(
      ShareParams(
        files: [for (final path in paths) XFile(path)],
        sharePositionOrigin: origin,
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }

  static ShareService instance = ShareService();
}
