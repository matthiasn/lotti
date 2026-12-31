import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal.dart';

void main() {
  group('fromBody', () {
    test("reads the service's code", () {
      expect(
        LottiAiRefusal.fromBody('{"error":"ai_limit_reached"}'),
        LottiAiRefusal.limitReached,
      );
      expect(
        LottiAiRefusal.fromBody('{"error":"unauthorized"}'),
        LottiAiRefusal.signedOut,
      );
    });

    for (final body in [
      '{"error":"ai_failed"}',
      '{"error":{"message":"unauthorized"}}',
      '{"message":"ai_limit_reached"}',
      '["ai_limit_reached"]',
      'unauthorized',
      '',
    ]) {
      test('is null for $body', () {
        expect(LottiAiRefusal.fromBody(body), isNull);
      });
    }
  });

  group('of', () {
    test('finds the tag in whatever wraps it', () {
      for (final refusal in LottiAiRefusal.values) {
        final error = StateError('outer: ${Exception('402, ${refusal.tag}')}');
        expect(LottiAiRefusal.of(error), refusal);
      }
    });

    test("is null for a provider's own refusal, and for none", () {
      expect(LottiAiRefusal.of(Exception('HTTP 401 unauthorized')), isNull);
      expect(LottiAiRefusal.of(null), isNull);
    });
  });
}
