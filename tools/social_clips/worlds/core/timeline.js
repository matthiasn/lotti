// The one-take: which world is on screen when, and where its camera is.
// No three.js in here, so it can be tested in plain Node.
export const WORLD_SECONDS = 7.5;
export const PORTAL_SECONDS = 1.9; // how long the next world shows inside the gate

/** World index and local time at `seconds`, plus the world seen through its gate. */
export function at(seconds, count) {
  const total = WORLD_SECONDS * count;
  const s = ((seconds % total) + total) % total;
  const index = Math.min(count - 1, Math.floor(s / WORLD_SECONDS));
  const t = s - index * WORLD_SECONDS;
  const left = WORLD_SECONDS - t;
  return {
    index,
    t,
    // The next world runs its last seconds before zero, so it is already
    // moving when the camera arrives; the last gate leads back to the first.
    next: left < PORTAL_SECONDS ? { index: (index + 1) % count, t: -left } : null,
  };
}

/**
 * A smooth curve through keys `[time, ...numbers]`, with the speed at each key
 * taken from its neighbours, so uneven key times do not make the camera lurch.
 */
export function curve(keys) {
  const n = keys.length;
  const slope = keys.map((k, i) => {
    const a = keys[Math.max(0, i - 1)];
    const b = keys[Math.min(n - 1, i + 1)];
    return k.map((_, c) => (b[c] - a[c]) / (b[0] - a[0]));
  });
  return (time) => {
    const t = Math.min(keys[n - 1][0], Math.max(keys[0][0], time));
    let i = 0;
    while (i < n - 2 && t > keys[i + 1][0]) i++;
    const [a, b] = [keys[i], keys[i + 1]];
    const h = b[0] - a[0];
    const u = (t - a[0]) / h;
    const u2 = u * u;
    const u3 = u2 * u;
    return a.slice(1).map((v, j) => {
      const c = j + 1;
      return (
        (2 * u3 - 3 * u2 + 1) * v +
        (u3 - 2 * u2 + u) * h * slope[i][c] +
        (3 * u2 - 2 * u3) * b[c] +
        (u3 - u2) * h * slope[i + 1][c]
      );
    });
  };
}
