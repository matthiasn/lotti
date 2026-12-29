import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_post_event.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';

Geolocation _place(double latitude, double longitude) => Geolocation(
  createdAt: DateTime(2026),
  latitude: latitude,
  longitude: longitude,
  geohashString: '',
);

final Geolocation _nuuk = _place(64.18, -51.72);
final Geolocation _fjord = _place(64.35, -51.2);
final Geolocation _paris = _place(48.85, 2.35);

TunnelCheckInSource _post(
  DateTime at, {
  Geolocation? place,
  TunnelCheckInKind kind = TunnelCheckInKind.post,
}) => TunnelCheckInSource(
  id: 'post',
  at: at,
  place: place,
  checkIn: TunnelCheckIn(kind: kind, name: 'Instagram', path: '/post'),
);

TunnelEventSource _event(
  String id,
  int from,
  int to, {
  List<Geolocation>? posts = const [],
}) => TunnelEventSource(
  id: id,
  at: DateTime(2026, 9, from, 9),
  until: DateTime(2026, 9, to, 20),
  title: 'Trip $id',
  postPlaces: posts,
);

void main() {
  String? fits(TunnelCheckInSource post, List<TunnelEventSource> events) =>
      tunnelEventForPost(post, events)?.id;

  test('a post joins an event made of posts from around there and then', () {
    final trip = _event('nuuk', 17, 19, posts: [_nuuk]);
    final host = tunnelEventForPost(
      _post(DateTime(2026, 9, 18), place: _fjord),
      [trip],
    );
    expect(host, (id: 'nuuk', title: 'Trip nuuk'));
    // Three days either side of it, and no more.
    for (final (day, joins) in [
      (13, false),
      (15, true),
      (22, true),
      (23, false),
    ]) {
      expect(
        fits(_post(DateTime(2026, 9, day, 12), place: _nuuk), [trip]) != null,
        joins,
        reason: '$day',
      );
    }
  });

  test('not one from somewhere else, nor one that holds no post', () {
    final during = DateTime(2026, 9, 18);
    expect(
      fits(_post(during, place: _paris), [
        _event('nuuk', 17, 19, posts: [_nuuk]),
        _event('concert', 17, 19, posts: null),
      ]),
      isNull,
    );
  });

  test('without a place only the day before and after count', () {
    final trip = _event('nuuk', 17, 19, posts: [_nuuk]);
    expect(fits(_post(DateTime(2026, 9, 20, 12)), [trip]), 'nuuk');
    expect(fits(_post(DateTime(2026, 9, 21, 12)), [trip]), isNull);
    expect(
      fits(_post(DateTime(2026, 9, 21, 12), place: _nuuk), [
        _event('unplaced', 17, 19),
      ]),
      isNull,
    );
  });

  test('the nearest of several', () {
    final events = [
      _event('before', 10, 14, posts: [_nuuk]),
      _event('after', 17, 19, posts: [_nuuk]),
      _event('later', 18, 19, posts: [_nuuk]),
    ];
    expect(
      fits(_post(DateTime(2026, 9, 16, 12), place: _nuuk), events),
      'after',
    );
  });

  test('a check-in never joins one', () {
    expect(
      fits(
        _post(DateTime(2026, 9, 18), kind: TunnelCheckInKind.goal),
        [_event('nuuk', 17, 19)],
      ),
      isNull,
    );
  });
}
