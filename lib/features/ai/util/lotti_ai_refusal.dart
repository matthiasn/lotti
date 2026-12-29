import 'dart:convert';

/// Why the account service turned an AI request down, where the user can do
/// something about it that differs from what a provider of their own needs.
enum LottiAiRefusal {
  /// The month's share is used up.
  limitReached('ai_limit_reached'),

  /// The sign-in is no longer accepted.
  signedOut('unauthorized');

  new(this.code);

  /// The service's `error` value.
  final String code;

  /// How the refusal is written into an exception's text, which is all that
  /// crosses the layers up to the screens.
  String get tag => 'lotti-ai: $code';

  /// The refusal in a response [body]. The service answers `{"error": "…"}`;
  /// the providers nest an object there, so theirs is never taken for it.
  static LottiAiRefusal? fromBody(String body) {
    try {
      final decoded = jsonDecode(body);
      final code = decoded is Map<String, dynamic> ? decoded['error'] : null;
      return values.where((refusal) => refusal.code == code).firstOrNull;
    } on FormatException {
      return null;
    }
  }

  /// The refusal [error] carries, or null when it is another failure.
  static LottiAiRefusal? of(Object? error) {
    final text = '$error';
    return values.where((refusal) => text.contains(refusal.tag)).firstOrNull;
  }
}
