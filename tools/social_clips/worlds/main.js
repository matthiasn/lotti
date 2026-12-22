// The showcase: runs the tour, the buttons and free look. `renderAt` draws one
// exact moment, which is what render.mjs records.
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { loadFonts } from './core/cards.js';
import { createEngine } from './core/engine.js';
import { PORTAL_SECONDS, WORLD_SECONDS, at } from './core/timeline.js';
import { clamp01, smooth } from './core/util.js';
import { WORLDS } from './worlds.js';

const query = new URLSearchParams(location.search);
const canvas = document.querySelector('canvas');
const status = document.querySelector('#loading');
const hud = document.querySelector('#hud');
let engine;
try {
  engine = createEngine(canvas);
} catch (error) {
  status.textContent = 'This needs WebGL 2, which this browser does not offer.';
  status.className = 'failed';
  throw error;
}

await loadFonts();
const worlds = [];
for (const create of WORLDS) {
  status.firstElementChild.style.transform = `scaleX(${(worlds.length + 0.4) / WORLDS.length})`;
  await new Promise((r) => setTimeout(r)); // lets the bar paint
  worlds.push(create({ renderer: engine.renderer }));
}
const TOTAL = WORLD_SECONDS * worlds.length;

/** What the engine draws at `seconds` of the tour; `drift` is how long it has stood paused. */
function frameAt(seconds, drift = 0) {
  const { index, t, next } = at(seconds, worlds.length);
  const shot = (w, time) => ({ world: worlds[w], t: time, ambient: time + drift, aim: (c) => worlds[w].aim(c, time) });
  const left = WORLD_SECONDS - t;
  return {
    shot: { ...shot(index, t), arrival: smooth(PORTAL_SECONDS * 0.55, 0.05, left), rush: smooth(1.5, 0.35, left) + smooth(0.7, 0, t) * 0.7 },
    next: next && shot(next.index, next.t),
  };
}

/** One frame for the recorder: `samples` moments of a half-open shutter. */
window.renderAt = (seconds, { samples = 1, fps = 30 } = {}) => {
  engine.render(Array.from({ length: samples }, (_, i) => frameAt(seconds + (i / samples) * (0.5 / fps))));
};
window.tour = { seconds: TOTAL, worlds: worlds.map((w) => w.name) };

function resize() {
  engine.resize(innerWidth, innerHeight, query.has('capture') ? 1 : Math.min(devicePixelRatio, 1.5));
}
addEventListener('resize', resize);
resize();
status.remove();
document.body.dataset.ready = 'true';

if (query.has('capture')) hud.remove();
else live();

function live() {
  let seconds = Number(query.get('t')) || 0;
  let playing = !matchMedia('(prefers-reduced-motion: reduce)').matches;
  let drift = 0; // the things in the air keep moving while the tour stands still
  let free = null; // the world whose camera the visitor has taken
  let last = performance.now();
  if (!playing && !query.has('t')) seconds = worlds[0].hero;

  const eye = new THREE.PerspectiveCamera(45, 1, 0.05, 400);
  const orbit = new OrbitControls(eye, canvas);
  Object.assign(orbit, { enableDamping: true, dampingFactor: 0.06, minDistance: 0.7, maxDistance: 9, enabled: true });

  const play = document.querySelector('#play');
  const buttons = worlds.map(({ name }, i) => {
    const b = document.createElement('button');
    b.dataset.world = i + 1;
    b.append(`${i + 1} `, Object.assign(document.createElement('span'), { textContent: name }));
    play.before(b);
    return b;
  });
  const caption = document.querySelector('#caption');
  const setPlaying = (on) => {
    playing = on;
    if (on) free = null;
    play.textContent = on ? 'Pause' : 'Play tour';
  };
  const go = (i) => {
    free = null;
    seconds = i * WORLD_SECONDS + (playing ? 0 : worlds[i].hero);
  };
  orbit.addEventListener('start', () => {
    const { index, t } = at(seconds, worlds.length);
    if (free === index) return;
    // An undamped update drops what is left of the last drag's momentum.
    orbit.enableDamping = false;
    orbit.update();
    orbit.enableDamping = true;
    // Pick the camera up exactly where the tour left it, and circle what is
    // ahead of it, at her distance.
    worlds[index].aim(eye, t);
    const far = Math.min(8, Math.max(1, eye.position.distanceTo(worlds[index].target(t))));
    eye.getWorldDirection(orbit.target).multiplyScalar(far).add(eye.position);
    // Not below the floor, but never tighter than a view the tour itself takes.
    orbit.maxPolarAngle = Math.max(1.75, eye.position.clone().sub(orbit.target).angleTo(THREE.Object3D.DEFAULT_UP) + 0.001);
    setPlaying(false);
    free = index;
  });
  const toggleHud = () => (hud.hidden = !hud.hidden);
  play.onclick = () => setPlaying(!playing);
  document.querySelector('#hide').onclick = toggleHud;
  buttons.forEach((b, i) => (b.onclick = () => go(i)));
  addEventListener('keydown', (e) => {
    if (e.key >= '1' && e.key <= String(worlds.length)) go(Number(e.key) - 1);
    else if (e.key === ' ') {
      e.preventDefault();
      setPlaying(!playing);
    } else if (e.key === 'h' || e.key === 'H') toggleHud();
    else if (e.key === 'f' || e.key === 'F') document.documentElement.requestFullscreen?.().catch(() => {});
  });
  setPlaying(playing);
  hud.hidden = query.has('clean');

  engine.renderer.setAnimationLoop((now) => {
    const dt = Math.min(0.1, (now - last) / 1000);
    last = now;
    if (playing) seconds = (seconds + dt) % TOTAL;
    else drift += dt;
    const { index, t } = at(seconds, worlds.length);
    const frame = frameAt(seconds, drift);
    if (free !== null) {
      orbit.update();
      Object.assign(frame.shot, { rush: 0, arrival: 0, focus: eye.position.distanceTo(orbit.target), aim: (c) => {
        c.position.copy(eye.position);
        c.quaternion.copy(eye.quaternion);
        c.up.copy(eye.up);
        c.fov = eye.fov;
      } });
      frame.next = null;
    }
    engine.render([frame]);
    buttons.forEach((b, i) => {
      b.setAttribute('aria-pressed', i === index);
      b.style.setProperty('--at', i === index ? clamp01(t / WORLD_SECONDS) : 0);
    });
    if (caption.textContent !== worlds[index].note) caption.textContent = worlds[index].note;
  });
}
