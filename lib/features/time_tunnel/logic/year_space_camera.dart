/// Where the camera is and what it looks at, beside the rider.
typedef YearSpaceShot = ({
  double x,
  double y,
  double z,
  double lookX,
  double lookY,
  double lookZ,
  double fov,
  double roll,
});

/// Behind her shoulder, with the year ahead: where the camera rests.
const YearSpaceShot yearSpaceRest = (
  x: -0.95,
  y: 1.55,
  z: 3.15,
  lookX: 0.05,
  lookY: 1.2,
  lookZ: -1.2,
  fov: 54,
  roll: 0.1,
);

/// The round the camera flies about her on a ride, in seconds from its start.
/// It starts and ends at [yearSpaceRest].
const List<(double, YearSpaceShot)> _round = [
  (0, yearSpaceRest),
  (
    5,
    (
      x: 0.15,
      y: 0.95,
      z: 2.75,
      lookX: 0,
      lookY: 1.12,
      lookZ: 0,
      fov: 48,
      roll: -0.04,
    ),
  ),
  (
    10,
    (
      x: 1.2,
      y: 1.32,
      z: 1.9,
      lookX: 0,
      lookY: 1.2,
      lookZ: -0.05,
      fov: 46,
      roll: -0.1,
    ),
  ),
  (
    15,
    (
      x: 1.25,
      y: 1.75,
      z: 3.6,
      lookX: -0.1,
      lookY: 1.24,
      lookZ: -2.2,
      fov: 56,
      roll: -0.1,
    ),
  ),
  (
    20,
    (
      x: 0.1,
      y: 1.9,
      z: 5.2,
      lookX: 0,
      lookY: 1.3,
      lookZ: -4,
      fov: 60,
      roll: 0,
    ),
  ),
  (26, yearSpaceRest),
];

List<double> _list(YearSpaceShot v) => [
  v.x,
  v.y,
  v.z,
  v.lookX,
  v.lookY,
  v.lookZ,
  v.fov,
  v.roll,
];

YearSpaceShot _view(List<double> v) => (
  x: v[0],
  y: v[1],
  z: v[2],
  lookX: v[3],
  lookY: v[4],
  lookZ: v[5],
  fov: v[6],
  roll: v[7],
);

/// The view [seconds] into a ride. One smooth curve through every key, and it
/// repeats without a jump.
YearSpaceShot yearSpaceRound(double seconds) {
  final length = _round.last.$1;
  final t = seconds % length;
  var i = 0;
  while (i < _round.length - 2 && t > _round[i + 1].$1) {
    i++;
  }
  // The first and last keys are one place, so the slope there spans both.
  final last = _round.length - 1;
  List<double> slope(int k) {
    final before = k == 0 ? _round[last - 1] : _round[k - 1];
    final after = k == last ? _round[1] : _round[k + 1];
    final span =
        (k == last ? length + after.$1 : after.$1) -
        (k == 0 ? before.$1 - length : before.$1);
    final (from, to) = (_list(before.$2), _list(after.$2));
    return [for (var c = 0; c < from.length; c++) (to[c] - from[c]) / span];
  }

  final (a, b) = (_round[i], _round[i + 1]);
  final h = b.$1 - a.$1;
  final u = (t - a.$1) / h;
  final (u2, u3) = (u * u, u * u * u);
  final (from, to) = (_list(a.$2), _list(b.$2));
  final (leave, arrive) = (slope(i), slope(i + 1));
  return _view([
    for (var c = 0; c < from.length; c++)
      (2 * u3 - 3 * u2 + 1) * from[c] +
          (u3 - 2 * u2 + u) * h * leave[c] +
          (3 * u2 - 2 * u3) * to[c] +
          (u3 - u2) * h * arrive[c],
  ]);
}

/// [from] on its way to [to], [share] of it done.
YearSpaceShot yearSpaceBetween(
  YearSpaceShot from,
  YearSpaceShot to,
  double share,
) {
  final (a, b) = (_list(from), _list(to));
  return _view([
    for (var c = 0; c < a.length; c++) a[c] + (b[c] - a[c]) * share,
  ]);
}
