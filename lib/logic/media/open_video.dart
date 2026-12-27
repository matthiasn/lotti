import 'package:media_kit/media_kit.dart';

/// The video whose player is open. There is at most one: opening another
/// closes it, and so does leaving the app, because mpv's native thread must
/// not outlive the Dart VM.
abstract final class OpenVideo {
  static ({Player player, void Function() onClosed})? _open;
  static final Set<Future<void>> _closing = {};

  /// Whether it was paused since [opened]. One that is still being set up must
  /// then not start playing.
  static bool get wasPaused => _wasPaused;
  static bool _wasPaused = false;

  /// Makes [player] the open one. [onClosed] runs when it is closed, before
  /// the player is disposed.
  static void opened(Player player, {required void Function() onClosed}) {
    close();
    _wasPaused = false;
    _open = (player: player, onClosed: onClosed);
  }

  /// Pauses it, as before a recording starts.
  static Future<void> pause() async {
    _wasPaused = true;
    await _open?.player.pause();
  }

  /// Done once every player that was open is gone, also one that another
  /// caller is closing.
  static Future<void> close() async {
    final open = _open;
    _open = null;
    if (open != null) {
      open.onClosed();
      final gone = open.player.dispose();
      _closing.add(gone);
      gone.whenComplete(() => _closing.remove(gone)).ignore();
    }
    await Future.wait(_closing);
  }
}
