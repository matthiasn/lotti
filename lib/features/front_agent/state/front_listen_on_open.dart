import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A request that her surface, when it opens, starts listening at once: set
/// by whoever opens her *to be spoken to* (a home screen widget's voice
/// button), used up by the chat that honours it.
///
/// A plain object rather than a notifier: it is taken while her chat is
/// first built, when no provider may change, and nothing draws from it.
class FrontListenOnOpen {
  bool _asked = false;

  /// Asks the next chat shown to start listening.
  void request() => _asked = true;

  /// Whether listening was asked for; asking is used up by the answer.
  bool take() {
    final asked = _asked;
    _asked = false;
    return asked;
  }

  /// Withdraws a request no chat took, so it cannot start a recording the
  /// next time she is opened by hand.
  void clear() => _asked = false;
}

final frontListenOnOpenProvider = Provider<FrontListenOnOpen>(
  (ref) => FrontListenOnOpen(),
);
