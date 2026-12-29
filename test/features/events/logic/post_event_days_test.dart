import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/post_event_days.dart';

void main() {
  final posted = DateTime(2019, 9, 19, 14, 20);

  List<DateTime> taken(Map<int, int> photosOfDay) => [
    for (final MapEntry(key: day, value: count) in photosOfDay.entries)
      for (var i = 0; i < count; i++) DateTime(2019, 9, day, 8 + i),
  ];

  DayRange days(int from, int to) =>
      (from: DateTime(2019, 9, from), to: DateTime(2019, 9, to));

  test('the busy days are the run the post is in, up to a quiet day', () {
    expect(
      busyDays(
        posted,
        taken({12: 9, 16: 3, 17: 4, 18: 5, 19: 6, 20: 4, 22: 9}),
      ),
      days(17, 20),
    );
  });

  test('a post from home finds the trip that ended before it', () {
    expect(busyDays(posted, taken({12: 5, 13: 5, 27: 5})), days(12, 13));
    expect(busyDays(posted, taken({12: 5, 13: 5, 24: 5})), days(24, 24));
    // As far either way: one posts after a trip rather than before it.
    expect(busyDays(posted, taken({12: 5, 13: 5, 25: 5})), days(12, 13));
  });

  test('without a busy day within reach it is the day of the post', () {
    expect(busyDays(posted, taken({18: 3, 19: 1})), days(19, 19));
    expect(busyDays(posted, const []), days(19, 19));
    expect(busyDays(DateTime(2019, 9, 1), taken({20: 9})), days(1, 1));
  });

  test('the trip comes first, and is no choice of its own on one day', () {
    final trip = photoDaysAround(posted, taken({18: 4, 19: 4}));
    expect(trip.keys, [
      PhotoDays.busy,
      PhotoDays.day,
      PhotoDays.threeDays,
      PhotoDays.week,
    ]);
    expect(trip[PhotoDays.busy], days(18, 19));
    expect(trip[PhotoDays.threeDays], days(16, 22));
    expect(trip[PhotoDays.week], days(12, 26));

    expect(
      photoDaysAround(posted, taken({19: 9})).keys.first,
      PhotoDays.day,
    );
  });

  test('a range holds its first and its last day as a whole', () {
    final range = days(17, 19);
    expect(range.holds(DateTime(2019, 9, 16, 23, 59)), isFalse);
    expect(range.holds(DateTime(2019, 9, 17)), isTrue);
    expect(range.holds(DateTime(2019, 9, 19, 23, 59)), isTrue);
    expect(range.holds(DateTime(2019, 9, 20)), isFalse);
  });

  test('an event lasts from its first photo to its last, or is the time of '
      'its post', () {
    final first = DateTime(2019, 9, 17, 9);
    final last = DateTime(2019, 9, 21, 12);
    expect(
      eventSpan(posted, [last, first, DateTime(2019, 9, 18)]),
      (from: first, to: last),
    );
    expect(eventSpan(posted, const []), (from: posted, to: posted));
  });

  test('suggests the town, the place, how the words begin, a title, or what '
      'is left', () {
    String suggest({
      String? town,
      String? place,
      String? text,
      String? title,
    }) => suggestedEventTitle(
      town: town,
      place: place,
      text: text,
      title: title,
      otherwise: 'Instagram',
    );
    expect(suggest(town: 'Nuuk', place: 'Harbour', text: 'Waves'), 'Nuuk');
    expect(suggest(town: ' ', place: 'Harbour', text: 'Waves'), 'Harbour');
    expect(suggest(text: '\n Waves! \nAnd wind.', title: 'Album'), 'Waves');
    expect(
      suggest(text: 'The whole harbour came out to wave at five penguins.'),
      'The whole harbour came out to wave at…',
    );
    // Nothing to cut at.
    expect(suggest(text: 'https://${'a' * 60}', title: 'Album'), 'Album');
    expect(suggest(), 'Instagram');
  });
}
