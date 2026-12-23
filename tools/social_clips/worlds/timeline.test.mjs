// node --test tools/social_clips/worlds/timeline.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PORTAL_SECONDS, WORLD_SECONDS, at, curve } from './core/timeline.js';

test('each world plays in turn, and the end is the beginning', () => {
  assert.deepEqual(at(0, 4), { index: 0, t: 0, next: null });
  assert.equal(at(WORLD_SECONDS * 2 + 1, 4).index, 2);
  assert.deepEqual(at(WORLD_SECONDS * 4, 4), at(0, 4));
  assert.equal(at(-1, 4).index, 3);
});

test('the next world is running before the camera arrives, with no jump at the gate', () => {
  for (let w = 0; w < 4; w++) {
    const end = WORLD_SECONDS * (w + 1);
    assert.equal(at(end - PORTAL_SECONDS - 0.01, 4).next, null);
    const before = at(end - 0.001, 4);
    const after = at(end + 0.001, 4);
    assert.equal(before.next.index, after.index);
    assert.ok(Math.abs(after.t - before.next.t - 0.002) < 1e-6);
  }
});

test('a camera curve passes through its keys and never jumps in speed', () => {
  const keys = [[0, 0, 5], [1, 2, 4], [4, -1, 0], [4.5, 3, 1]];
  const f = curve(keys);
  for (const [t, ...v] of keys) f(t).forEach((x, i) => assert.ok(Math.abs(x - v[i]) < 1e-9));
  const speed = (t) => (f(t + 1e-5)[0] - f(t - 1e-5)[0]) / 2e-5;
  for (const t of [1, 4]) assert.ok(Math.abs(speed(t - 1e-4) - speed(t + 1e-4)) < 0.05);
  assert.deepEqual(f(99), f(4.5));
});
