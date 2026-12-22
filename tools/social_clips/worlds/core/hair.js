// Granny's hair: locks combed from a side parting over the ears into a twisted
// low bun. Every lock is its own tapered tube, laid along the head.
import * as THREE from 'three';
import { clamp01, lerp, rng, smooth } from './util.js';

const V = (p) => new THREE.Vector3(...p);
const HEAD = V([0, 0.22, -0.12]);
const SIZE = V([0.9, 0.9, 0.92]);
const BUN = V([-0.66, -0.36, -0.7]);

// How the comb runs, at the hairline and at the crown; every lock lies between.
const LEFT = [
  [[0.22, 0.76, 0.66], [-0.12, 0.69, 0.75], [-0.49, 0.44, 0.71], [-0.74, 0.06, 0.48], [-0.84, -0.22, 0.06], [-0.76, -0.36, -0.38], [-0.62, -0.38, -0.62]],
  [[0.2, 1.1, -0.5], [0.12, 1.0, -0.78], [0.02, 0.75, -0.95], [-0.12, 0.42, -1.04], [-0.28, 0.1, -1.04], [-0.45, -0.12, -0.96], [-0.6, -0.3, -0.82]],
];
const RIGHT = [
  [[0.24, 0.76, 0.66], [0.5, 0.6, 0.68], [0.68, 0.28, 0.62], [0.81, -0.06, 0.38], [0.8, -0.34, -0.12], [0.25, -0.44, -0.76], [-0.45, -0.4, -0.78]],
  [[0.22, 1.1, -0.5], [0.13, 0.98, -0.78], [0.03, 0.72, -0.96], [-0.1, 0.4, -1.05], [-0.24, 0.08, -1.05], [-0.35, -0.14, -0.98], [-0.56, -0.32, -0.84]],
];

/** Collects tubes into one mesh; `u` runs round a lock and `v` along it. */
function locks() {
  const [pos, nor, uv, col, index] = [[], [], [], [], []];
  const ROUND = 10;
  return {
    /** `up` gives the way out of the head at a point; the lock lies flat to it. */
    add(points, { width, height, tint, up, taper = (k) => Math.min(1, 0.35 + 5 * k, 0.45 + 4 * (1 - k)), steps = 40 }) {
      const curve = new THREE.CatmullRomCurve3(points, false, 'centripetal');
      const first = pos.length / 3;
      const u0 = tint * 7.3;
      for (let i = 0; i <= steps; i++) {
        const k = i / steps;
        const p = curve.getPoint(k);
        const t = curve.getTangent(k);
        const n = up(p, k);
        n.addScaledVector(t, -n.dot(t)).normalize();
        const b = new THREE.Vector3().crossVectors(t, n);
        const [w, h] = [width * taper(k), height * Math.sqrt(taper(k))];
        for (let j = 0; j <= ROUND; j++) {
          const a = (j / ROUND) * Math.PI * 2;
          const [c, s] = [Math.cos(a), Math.sin(a)];
          pos.push(p.x + b.x * c * w + n.x * s * h, p.y + b.y * c * w + n.y * s * h, p.z + b.z * c * w + n.z * s * h);
          const q = new THREE.Vector3().addScaledVector(b, c / w).addScaledVector(n, s / h).normalize();
          nor.push(q.x, q.y, q.z);
          uv.push(u0 + j / ROUND, k * 1.5);
          // Darker where a lock sinks between its neighbours.
          const shade = lerp(0.32, 1, smooth(-0.3, 0.85, s)) * lerp(0.84, 1.05, tint);
          col.push(shade, shade * lerp(0.985, 1, tint), shade * lerp(0.97, 1.01, tint));
        }
      }
      const row = ROUND + 1;
      for (let i = 0; i < steps; i++)
        for (let j = 0; j < ROUND; j++) {
          const a = first + i * row + j;
          index.push(a, a + row, a + 1, a + 1, a + row, a + row + 1);
        }
    },
    build() {
      const geo = new THREE.BufferGeometry();
      geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
      geo.setAttribute('normal', new THREE.Float32BufferAttribute(nor, 3));
      geo.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
      geo.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
      geo.setIndex(index);
      return geo;
    },
  };
}

const out = (p) => p.clone().sub(HEAD).divide(SIZE).divide(SIZE).normalize();
/** Onto the head, `lift` above it. */
const lay = (p, lift) => {
  const d = p.clone().sub(HEAD);
  const r = d.clone().divide(SIZE).length();
  return d.multiplyScalar((1 + lift) / r).add(HEAD);
};

export function hairGeometry() {
  const random = rng(80);
  const all = locks();
  const comb = (guides, s, lift, wave) => {
    const points = guides[0].map((p, i) => {
      const at = V(p).lerp(V(guides[1][i]), s);
      const k = i / (guides[0].length - 1);
      if (i && i < 6) at.y += wave * Math.sin(i * 2.1 + s * 23); // hair is never ruled with a ruler
      // Down into the parting, full over the forehead and the crown, close at the nape.
      return lay(at, lift + (i ? 0.1 * Math.sin(Math.PI * clamp01(k * 1.3)) * (1 - 0.35 * s) : -0.03));
    });
    points.push(BUN.clone());
    return points;
  };
  for (const guides of [LEFT, RIGHT]) {
    const n = 19;
    for (let i = 0; i < n; i++) all.add(comb(guides, i / (n - 1), 0.02 + random() * 0.02, 0.012), { width: 0.08, height: 0.062, tint: random(), up: out });
    // Finer locks on top, never quite in line.
    for (let i = 0; i < 30; i++) all.add(comb(guides, clamp01((i + random()) / 30), 0.045 + random() * 0.025, 0.035), { width: 0.02 + random() * 0.03, height: 0.02, tint: random(), up: out });
  }

  // The bun: locks wound round and in, like a rose.
  const axis = V([-0.62, -0.12, -0.6]).normalize();
  const e1 = new THREE.Vector3(0, 1, 0).addScaledVector(axis, -axis.y).normalize();
  const e2 = new THREE.Vector3().crossVectors(axis, e1);
  const on = (a, r, h) => BUN.clone().addScaledVector(e1, Math.cos(a) * r).addScaledVector(e2, Math.sin(a) * r).addScaledVector(axis, h);
  const away = (p) => p.clone().sub(BUN).addScaledVector(axis, 0.1);
  for (const [arms, r0, r1, h0, h1, width, turns] of [[6, 0.3, 0.2, -0.04, 0.16, 0.085, 0.8], [5, 0.21, 0.05, 0.12, 0.27, 0.07, 0.9], [9, 0.33, 0.12, 0.0, 0.27, 0.022, 1.1]])
    for (let i = 0; i < arms; i++) {
      const a0 = (i / arms) * Math.PI * 2 + random() * 0.2;
      const points = Array.from({ length: 9 }, (_, j) => on(a0 + (j / 8) * turns * Math.PI * 2, lerp(r0, r1, j / 8), lerp(h0, h1, Math.sqrt(j / 8))));
      all.add(points, { width, height: width * 0.8, tint: random(), up: away });
    }

  return all.build();
}

/** Fine strands along every lock, as a bump map. */
function strands() {
  const c = document.createElement('canvas');
  c.width = 256;
  c.height = 64;
  const g = c.getContext('2d');
  g.fillStyle = '#808080';
  g.fillRect(0, 0, 256, 64);
  const random = rng(7);
  for (let i = 0; i < 150; i++) {
    const light = Math.floor(random() * 255);
    g.strokeStyle = `rgba(${light},${light},${light},.5)`;
    g.lineWidth = 0.8 + random() * 2.2;
    const x = random() * 256;
    g.beginPath();
    g.moveTo(x, -2);
    g.lineTo(x, 66);
    g.stroke();
  }
  const t = new THREE.CanvasTexture(c);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.anisotropy = 8;
  return t;
}

export const hairMaterial = () =>
  new THREE.MeshPhysicalMaterial({
    color: '#e2dedb', vertexColors: true, roughness: 0.5, specularIntensity: 0.8, anisotropy: 0.65, anisotropyRotation: Math.PI / 2,
    bumpMap: strands(), bumpScale: 2.4, sheen: 0.5, sheenRoughness: 0.5, sheenColor: new THREE.Color(0.8, 0.85, 1),
  });
