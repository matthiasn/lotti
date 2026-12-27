import 'dart:async';

import 'package:media_kit/media_kit.dart';

/// The video whose player is open. There is at most one: opening another
/// closes it, and so does leaving the app, because mpv's native thread must
/// not outlive the Dart VM.
abstract final class OpenVideo {
  static ({Player player, void Function() onClosed})? _open;

  /// Makes [player] the open one. [onClosed] runs when it is closed, before
  /// the player is disposed.
  static void opened(Player player, {required void Function() onClosed}) {
    unawaited(close());
    _open = (player: player, onClosed: onClosed);
  }

  static Future<void> close() async {
    final open = _open;
    _open = null;
    if (open == null) return;
    open.onClosed();
    await open.player.dispose();
  }
}
