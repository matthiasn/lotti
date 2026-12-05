import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/riverpod.dart';

/// Abstraction over clipboard operations to enable mocking in tests.
class AppClipboard {
  const new({required this.writePlainText});
  final Future<void> Function(String text) writePlainText;
}

/// Writes text through Flutter's own clipboard, keeping newlines; an empty
/// string leaves the clipboard as it was.
AppClipboard makeAppClipboardService() => AppClipboard(
  writePlainText: (String text) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
  },
);

final appClipboardProvider = Provider<AppClipboard>((ref) {
  return makeAppClipboardService();
});
