import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_space_cards.dart';

TunnelPlacedMoment _placed(
  String id,
  double tau, {
  double weight = 0.5,
  TunnelMark mark = TunnelMark.none,
  String title = 'Ice rink opening',
  String? photoPath,
}) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: id,
    at: DateTime(2026, 6, 15),
    title: title,
    cue: 'The penguins skated until dusk',
    weight: weight,
    mark: mark,
    photoPath: photoPath,
  ),
  tau: tau,
  anchor: Offset.zero,
  color: const Color(0xFFFFFFFF),
);

void main() {
  final depths = TunnelDepths(List.filled(52, 1));

  List<String> kept(List<TunnelPlacedMoment> moments) => [
    for (final placed in yearSpaceMemories(moments, depths)) placed.moment.id,
  ];

  test('of memories in one place the strongest gets the pane', () {
    expect(
      kept([
        _placed('weak', 10, weight: 0.3),
        _placed('strong', 10.01, weight: 0.9),
        _placed('elsewhere', 30, weight: 0.2),
      ]),
      ['strong', 'elsewhere'],
    );
  });

  test('a memory the user kept quiet gets no pane, however strong', () {
    expect(
      kept([
        _placed('quiet', 10, weight: 1.2, mark: TunnelMark.quiet),
        _placed('beside', 10.01, weight: 0.2),
      ]),
      ['beside'],
    );
  });

  test(
    'a year of 300 memories keeps room between its panes, in date order',
    () {
      final panes = yearSpaceMemories([
        for (var i = 0; i < 300; i++)
          _placed('$i', i * 52 / 300, weight: 0.2 + (i * 37 % 100) / 100),
      ], depths);
      expect(panes.length, greaterThan(20));
      for (var i = 1; i < panes.length; i++) {
        expect(panes[i].tau, greaterThan(panes[i - 1].tau));
        expect(
          panes[i].depthIn(depths) - panes[i - 1].depthIn(depths),
          greaterThanOrEqualTo(0.6),
        );
      }
    },
  );

  test('a pane with a photo is taller than one with words', () {
    expect(
      yearSpaceCardSize(_placed('photo', 1, photoPath: '/a.jpg')),
      yearSpacePhotoSize,
    );
    expect(yearSpaceCardSize(_placed('words', 1)), yearSpaceWordsSize);
  });

  test('a face is painted again only when it reads differently', () {
    final face = _placed('a', 10);
    expect(
      yearSpaceSaysTheSame(face, _placed('a', 12, mark: TunnelMark.mattered)),
      isTrue,
    );
    expect(
      yearSpaceSaysTheSame(face, _placed('a', 10, title: 'Rink closing')),
      isFalse,
    );
    expect(
      yearSpaceSaysTheSame(face, _placed('a', 10, photoPath: '/a.jpg')),
      isFalse,
    );
  });
}
