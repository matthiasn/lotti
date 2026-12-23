import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/logic/year_space_camera.dart';

List<double> _values(YearSpaceShot v) => [
  v.x,
  v.y,
  v.z,
  v.lookX,
  v.lookY,
  v.lookZ,
  v.fov,
  v.roll,
];

void main() {
  test('a round starts and ends where the camera rests', () {
    expect(yearSpaceRound(0), yearSpaceRest);
    for (final (i, value) in _values(yearSpaceRound(26)).indexed) {
      expect(value, closeTo(_values(yearSpaceRest)[i], 1e-9));
    }
  });

  test('it flies without a jump or a kink, over the seam too', () {
    const step = 1 / 60;
    for (var t = 24.0; t < 60; t += step) {
      final a = _values(yearSpaceRound(t));
      final b = _values(yearSpaceRound(t + step));
      final c = _values(yearSpaceRound(t + 2 * step));
      for (var i = 0; i < a.length; i++) {
        // The angle of view is in degrees, the rest in world units.
        final scale = i == 6 ? 40 : 1;
        expect((b[i] - a[i]).abs(), lessThan(0.03 * scale), reason: '$t $i');
        expect(
          ((c[i] - b[i]) - (b[i] - a[i])).abs(),
          lessThan(0.002 * scale),
          reason: 'speed at $t, value $i',
        );
      }
    }
  });

  test('the camera stays in front of her disc and never inside her', () {
    for (var t = 0.0; t < 26; t += 0.1) {
      final view = yearSpaceRound(t);
      expect(view.z, greaterThan(1.5));
      expect(view.fov, inInclusiveRange(40, 65));
    }
  });

  test('a view is mixed by its share', () {
    final far = yearSpaceRound(20);
    expect(yearSpaceBetween(yearSpaceRest, far, 0), yearSpaceRest);
    expect(yearSpaceBetween(yearSpaceRest, far, 1).z, closeTo(far.z, 1e-9));
    expect(
      yearSpaceBetween(yearSpaceRest, far, 0.5).fov,
      closeTo((yearSpaceRest.fov + far.fov) / 2, 1e-9),
    );
  });
}
