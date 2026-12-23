import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';

import '../test_utils.dart';

void main() {
  TunnelCheckIn checkIn({String? summary, String? ownWords, String? quote}) =>
      TunnelCheckIn(
        kind: TunnelCheckInKind.goal,
        name: 'Ice journal',
        path: '/goals/details/coach/entries/said',
        summary: summary,
        ownWords: ownWords,
        recording: quote == null
            ? null
            : penguinRecording('said', DateTime(2026), quote, quote: quote),
      );

  test('shows its best moment, else its summary, else how it begins', () {
    const said = 'The airlock held.';
    expect(
      checkIn(quote: said, summary: 'A good day.', ownWords: said).words,
      said,
    );
    expect(
      checkIn(summary: 'A good day.', ownWords: said).words,
      'A good day.',
    );
    expect(checkIn(ownWords: said).words, said);
    expect(checkIn().words, isNull);
  });

  test('long words begin with whole ones, or are cut where there are '
      'none', () {
    final words = checkIn(ownWords: List.filled(60, 'waddle').join(' ')).words!;
    expect(words, endsWith('waddle…'));
    expect(words.length, lessThanOrEqualTo(141));
    expect(checkIn(ownWords: 'w' * 300).words, '${'w' * 140}…');
  });
}
