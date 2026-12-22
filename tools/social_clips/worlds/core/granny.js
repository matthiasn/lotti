// Granny, in three dimensions: the clips' own character (silver bun, round
// tortoiseshell glasses, pearls, mustard cardigan, teal dress, red dotted
// scarf), sculpted in code. About 1.5 units tall, feet at y = 0, facing +z.
import * as THREE from 'three';
import { ball, egg, relief, rod, sculpt, smax, smin } from './sculpt.js';
import { clamp01, smooth } from './util.js';

const C = Object.fromEntries(
  Object.entries({
    skin: '#eab596', blush: '#e5806f', deep: '#c98468', lip: '#c96a68',
    hair: '#dcd9d6', brow: '#8d8783', dress: '#167480', dressDark: '#0b4a53',
    wool: '#e09a14', woolDark: '#b87608', scarf: '#b8203e', dot: '#f8ead0', shoe: '#5c1424',
  }).map(([k, v]) => [k, new THREE.Color(v)]),
);
const mix = (a, b, k) => a.clone().lerp(b, clamp01(k));
const S = 0.212; // the head is modelled at about ±1 and scaled down: big, as in the cartoon

// ---- Head -----------------------------------------------------------------
// A cartoon's face, not a portrait: one smooth egg down to a small chin, a
// button nose, and room for the eyes. Realistic detail here turns her creepy.
// Her mouth is closed: an open one, held for a whole shot, is a grimace.
const smile = (x) => -0.49 + 1.7 * x * x; // where the lips meet

function face(x, y, z) {
  const ax = Math.abs(x);
  let d = egg(x, y - 0.2, z + 0.1, 0.82, 0.85, 0.85);
  d = smin(d, egg(x, y + 0.32, z - 0.1, 0.55, 0.56, 0.57), 0.42);
  d = smin(d, ball(ax - 0.37, y + 0.2, z - 0.44, 0.26), 0.24); // cheeks, lifted by the smile
  d = smin(d, ball(x, y + 0.74, z - 0.4, 0.13), 0.22);
  d = smin(d, egg(x, y + 0.13, z - 0.79, 0.092, 0.08, 0.1), 0.1);
  d = smax(d, -ball(ax - 0.29, y - 0.07, z - 0.97, 0.22), 0.16); // room for the eyes
  return d;
}

function headColor(x, y, z) {
  const ax = Math.abs(x);
  let c = mix(C.skin, C.blush, 0.6 * smooth(0.34, 0.04, Math.hypot(ax - 0.47, y + 0.18, z - 0.62)));
  c = mix(c, C.blush, 0.4 * smooth(0.16, 0.03, Math.hypot(x, y + 0.13, z - 0.88)));
  // Eighty years of laughing: a soft line from nose to mouth, drawn, not carved.
  c = mix(c, C.deep, 0.32 * smooth(0.035, 0.0, Math.abs(Math.hypot(ax - 0.06, y + 0.42) - 0.33)) * smooth(-0.14, -0.24, y) * smooth(-0.5, -0.38, y) * smooth(0.3, 0.5, z));
  if (z > 0.3) c = mix(c, C.lip, 0.75 * smooth(0.014, 0.004, Math.abs(y - smile(x))) * smooth(0.285, 0.24, ax)); // the corners
  return c;
}

// ---- Hair: swept back from a side parting to a low bun --------------------
const BUN = [-0.62, -0.36, -0.72];
const chain = (x, y, z, pts, k) => {
  let d = 9;
  for (let i = 0; i + 1 < pts.length; i++) d = smin(d, rod(x, y, z, pts[i], pts[i + 1], pts[i][3], pts[i + 1][3]), k);
  return d;
};
const SWEEP = [[0.26, 0.86, 0.4, 0.13], [-0.12, 0.8, 0.52, 0.17], [-0.5, 0.56, 0.45, 0.17], [-0.77, 0.16, 0.22, 0.14], [-0.8, -0.24, 0.02, 0.1]];
const SIDE = [[0.3, 0.86, 0.38, 0.12], [0.58, 0.56, 0.42, 0.15], [0.78, 0.14, 0.22, 0.13], [0.8, -0.24, 0.02, 0.09]];
function hair(x, y, z) {
  const a = Math.atan2(x - 0.2, y - 0.1 + z * 0.15);
  const locks = 0.013 * Math.sin(a * 9 + 1.5 * Math.sin(z * 2 + a)) + 0.006 * Math.sin(a * 21 + z * 1.5);
  let d = egg(x, y - 0.28, z + 0.17, 0.93, 0.9, 0.93) + locks;
  d = smax(d, -egg(x, y + 0.12, z - 0.85, 0.72, 0.86, 0.7), 0.08);
  d = smax(d, -(y + 0.36 + 0.3 * z), 0.12);
  d = smin(d, chain(x, y, z, SWEEP, 0.1) + locks * 0.9, 0.09);
  d = smin(d, chain(x, y, z, SIDE, 0.1) + locks * 0.9, 0.09);
  const [bx, by, bz] = [x - BUN[0], y - BUN[1], z - BUN[2]];
  const twist = Math.atan2(by, bx);
  return smin(d, egg(bx, by, bz, 0.35, 0.34, 0.3) + 0.016 * Math.sin(Math.hypot(bx, by) * 30 - twist * 2), 0.06);
}

/** Two soft rolls, the lower one fuller and shorter, meeting in a crease. */
const lips = (x, y, z) => {
  const [m, f] = [y - smile(x), face(x, y, z) + 0.006];
  const taper = (w) => Math.sqrt(Math.max(0, 1 - (x / w) ** 2));
  return Math.min(Math.hypot((m - 0.014) * 0.9, f) - 0.02 * taper(0.25), Math.hypot((m + 0.02) * 0.85, f) - 0.027 * taper(0.19));
};
/** Laid on the forehead, high and round: she is pleased to see you. */
const brows = (x, y, z) => {
  const ax = Math.abs(x);
  const wide = 0.036 * Math.sqrt(Math.max(0, 1 - ((ax - 0.34) / 0.215) ** 2));
  return smax(Math.abs(y - 0.46 + 2.0 * (ax - 0.29) ** 2) - wide, Math.abs(face(x, y, z)) - 0.032, 0.03);
};

// ---- Clothes and hands, in body units -------------------------------------
function dress(x, y, z) {
  const chest = egg(x, y - 0.99, z, 0.158, 0.17, 0.122);
  const belly = egg(x, y - 0.8, z - 0.012, 0.17, 0.2, 0.145);
  const k = clamp01((0.8 - y) / 0.5);
  const a = Math.atan2(x, z);
  const r = 0.155 + 0.15 * Math.pow(k, 0.85) + k * (0.014 * Math.sin(a * 11 + y * 3) + 0.008 * Math.sin(a * 6 + 1));
  const cone = (Math.hypot(x, z * 1.12) - r) * 0.8;
  let skirt = smax(smax(cone, y - 0.8, 0.05), 0.3 - y, 0.012);
  skirt = smax(skirt, -Math.max(cone + 0.02, y - 0.5), 0.01);
  return smax(smin(smin(chest, belly, 0.08), skirt, 0.05), -ball(x, y - 1.19, z - 0.03, 0.095), 0.02);
}
function cardigan(x, y, z) {
  let d = smin(egg(x, y - 0.99, z, 0.158, 0.17, 0.122), egg(x, y - 0.8, z - 0.012, 0.17, 0.2, 0.145), 0.08);
  d = smin(d, egg(Math.abs(x) - 0.135, y - 1.045, z, 0.075, 0.066, 0.07), 0.07);
  const hip = (Math.hypot(x, z * 1.1) - (0.165 + 0.17 * (0.86 - y))) * 0.8;
  d = smin(d, smax(hip, Math.abs(y - 0.68) - 0.13, 0.12), 0.1);
  // Heavy wool hangs in soft folds, and ends in a ribbed band.
  const a = Math.atan2(x, z);
  d -= 0.026 + 0.004 * Math.sin(a * 7 + y * 6) * smooth(0.95, 0.7, y) + 0.003 * smooth(0.635, 0.625, y);
  const front = 0.036 + 0.05 * smooth(1.0, 0.6, y) + 0.03 * smooth(0.98, 1.1, y);
  if (z > 0) {
    // The button band: a rounder, thicker edge.
    d -= 0.005 * smooth(0.026, 0.02, Math.abs(Math.abs(x) - front - 0.012));
    d = smax(d, front - Math.abs(x), 0.012);
  }
  d = smax(d, -ball(x, y - 1.2, z - 0.02, 0.1), 0.02);
  return smax(d, 0.58 - y, 0.015);
}
function scarf(x, y, z) {
  const tilt = y - 1.128 + z * 0.42;
  const a = Math.atan2(x, z);
  const ring = (Math.hypot(Math.hypot(x, z) - 0.083, tilt * 0.72) - 0.031 + 0.004 * Math.sin(a * 7 + tilt * 70)) * 0.85;
  let d = smin(ring, egg(x - 0.03, y - 1.07, z - 0.118, 0.027, 0.026, 0.022), 0.02);
  d = smin(d, egg(x - 0.012, y - 1.0, z - 0.142, 0.026, 0.062, 0.011) + 0.003 * Math.sin(x * 260), 0.022);
  return smin(d, egg((x - 0.062) * 0.94 + (y - 1.01) * 0.34, (y - 1.01) * 0.94 - (x - 0.062) * 0.34, z - 0.152, 0.023, 0.056, 0.011), 0.022);
}
const scarfColor = (x, y, z) => {
  const g = 0.026;
  const [i, j, k] = [Math.round(y / g), 0, 0];
  const a = Math.atan2(x, z) * 0.085 + (i % 2) * g * 0.5;
  const du = a - Math.round(a / g) * g;
  return mix(C.dot, C.scarf, smooth(0.0042, 0.0062, Math.hypot(du, y - i * g) + j + k));
};

/** A hand reaching along +y, palm towards +z. `curl` per finger, thumb first. */
function hand(curl, side) {
  const fingers = [
    { at: [0.027 * side, 0.082, 0], out: 0.16 * side, len: 0.056, curl: curl[1] },
    { at: [0.0095 * side, 0.088, 0], out: 0.04 * side, len: 0.062, curl: curl[2] },
    { at: [-0.009 * side, 0.086, 0], out: -0.05 * side, len: 0.057, curl: curl[3] },
    { at: [-0.026 * side, 0.078, 0], out: -0.17 * side, len: 0.045, curl: curl[4] },
  ].map(({ at, out, len, curl: c }) => {
    const joints = [at];
    let bend = 0.08 + c * 0.9;
    for (const share of [0.45, 0.32, 0.23]) {
      const p = joints[joints.length - 1];
      const l = len * share * 1.15;
      joints.push([p[0] + Math.sin(out) * l, p[1] + Math.cos(bend) * l, p[2] + Math.sin(bend) * l]);
      bend += c * 1.25;
    }
    return joints;
  });
  const t = curl[0];
  const thumb = [[0.026 * side, 0.026, 0.004], [(0.052 - 0.012 * t) * side, 0.052, 0.012 + 0.012 * t], [(0.066 - 0.04 * t) * side, 0.082, 0.016 + 0.018 * t]];
  const geo = sculpt({
    min: [-0.08, -0.03, -0.04], max: [0.08, 0.165, 0.085], cell: 0.0029,
    field: (x, y, z) => {
      let d = smin(egg(x, y - 0.048, z, 0.036, 0.048, 0.0165), rod(x, y, z, [0, -0.04, 0], [0, 0.02, 0], 0.021, 0.02), 0.03);
      d = smin(d, egg(x - 0.02 * side, y - 0.035, z - 0.008, 0.018, 0.026, 0.014), 0.012);
      for (const f of fingers) {
        const r = 0.0098;
        d = smin(d, Math.min(rod(x, y, z, f[0], f[1], r, r * 0.94), rod(x, y, z, f[1], f[2], r * 0.94, r * 0.86), rod(x, y, z, f[2], f[3], r * 0.86, r * 0.74)), 0.006);
      }
      return smin(d, Math.min(rod(x, y, z, thumb[0], thumb[1], 0.0135, 0.0115), rod(x, y, z, thumb[1], thumb[2], 0.0115, 0.009)), 0.01);
    },
    paint: (x, y, z) => {
      const tip = Math.min(...fingers.map((f) => ball(x - f[3][0], y - f[3][1], z - f[3][2], 0)));
      return mix(C.skin, C.blush, 0.3 * smooth(0.02, 0.006, tip) + 0.12 * smooth(0.09, 0.08, Math.abs(y - 0.08) + 0.07));
    },
  });
  return geo;
}

// ---- Materials ------------------------------------------------------------
function materials(sway) {
  const skin = (extra = {}) =>
    relief(
      new THREE.MeshPhysicalMaterial({ color: 0xffffff, vertexColors: true, roughness: 0.5, sheen: 0.6, sheenRoughness: 0.5, sheenColor: new THREE.Color(0.8, 0.3, 0.2), ...extra }),
      'return noiseR(p*SCALE)+.5*noiseR(p*SCALE*2.3);'.replaceAll('SCALE', extra.name === 'hand' ? '420.' : '62.'),
      { depth: extra.name === 'hand' ? 0.00015 : 0.0002, unit: extra.name === 'hand' ? 1 : S },
    );
  // `cols` and `rows` suit the size of the piece: a sleeve has fewer stitches round.
  const knit = (color, cols = 13, rows = 105) =>
    relief(
      new THREE.MeshPhysicalMaterial({ color, roughness: 0.86, sheen: 1, sheenRoughness: 0.5, sheenColor: new THREE.Color(1, 0.72, 0.3).multiplyScalar(0.55) }),
      // Stocking stitch: columns of little V's around the body.
      `float a=atan(p.x,p.z)*${cols}.;float col=fract(a)-.5;float row=p.y*${rows}.+abs(col)*1.5;return (1.-abs(fract(row)-.5)*1.1)*(1.-smoothstep(.28,.5,abs(col)));`,
      { depth: 0.0042 },
    );
  return {
    face: skin(),
    hand: skin({ name: 'hand' }),
    hair: relief(new THREE.MeshPhysicalMaterial({ color: C.hair, roughness: 0.4, sheen: 0.8, sheenRoughness: 0.35, sheenColor: new THREE.Color(0.8, 0.85, 1).multiplyScalar(0.5) }), 'float a=atan(p.x,p.y-.12+p.z*.12);float w=noiseR(p*vec3(3.,3.,2.))*5.;return sin(a*60.+w)*.5+sin(a*97.+w*1.7)*.3;', { depth: 0.0022, unit: S }),
    knit: knit(C.wool),
    sleeve: knit(C.wool, 4, 92),
    dress: relief(new THREE.MeshPhysicalMaterial({ color: C.dress, roughness: 0.62, sheen: 0.8, sheenRoughness: 0.4, sheenColor: new THREE.Color(0.2, 0.7, 0.75).multiplyScalar(0.5) }), 'return noiseR(p*vec3(260.,90.,260.));', { depth: 0.0007, sway }),
    scarf: new THREE.MeshPhysicalMaterial({ vertexColors: true, roughness: 0.42, sheen: 0.7, sheenColor: new THREE.Color(1, 0.4, 0.4) }),
    gold: new THREE.MeshStandardMaterial({ color: '#e8bd62', metalness: 1, roughness: 0.22 }),
    pearl: new THREE.MeshPhysicalMaterial({ color: '#f8efe6', roughness: 0.18, clearcoat: 1, iridescence: 0.6, sheen: 0.4 }),
    frame: new THREE.MeshPhysicalMaterial({ color: '#46200c', roughness: 0.2, clearcoat: 1, clearcoatRoughness: 0.05 }),
    shoe: new THREE.MeshPhysicalMaterial({ color: C.shoe, roughness: 0.3, clearcoat: 0.8 }),
    tights: new THREE.MeshStandardMaterial({ color: '#3a2b33', roughness: 0.8 }),
  };
}

function irisTexture() {
  const c = document.createElement('canvas');
  c.width = c.height = 256;
  const g = c.getContext('2d');
  const ring = g.createRadialGradient(128, 128, 30, 128, 128, 128);
  ring.addColorStop(0, '#bfe6fa');
  ring.addColorStop(0.5, '#6db4e0');
  ring.addColorStop(0.84, '#3478ad');
  ring.addColorStop(1, '#16344e');
  g.fillStyle = ring;
  g.fillRect(0, 0, 256, 256);
  for (let i = 0; i < 150; i++) {
    const a = (i / 150) * Math.PI * 2;
    g.strokeStyle = i % 3 ? 'rgba(230,248,255,.12)' : 'rgba(20,70,110,.12)';
    g.lineWidth = 1.6;
    g.beginPath();
    g.moveTo(128 + Math.cos(a) * 46, 128 + Math.sin(a) * 46);
    g.lineTo(128 + Math.cos(a + 0.05) * (92 + (i * 37) % 28), 128 + Math.sin(a + 0.05) * (92 + (i * 37) % 28));
    g.stroke();
  }
  g.fillStyle = '#05080c';
  g.beginPath();
  g.arc(128, 128, 62, 0, 7);
  g.fill();
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

// Clay once, however many worlds she stands in.
let clay;
const shapes = () =>
  (clay ??= {
    head: sculpt({ min: [-1, -1.05, -1.05], max: [1, 1.15, 1.05], cell: 0.0175, field: face, paint: headColor }),
    lips: sculpt({ min: [-0.36, -0.72, 0.3], max: [0.36, -0.28, 0.88], cell: 0.0075, field: lips }),
    brows: sculpt({ min: [-0.65, 0.3, 0.4], max: [0.65, 0.65, 0.9], cell: 0.014, field: brows }),
    hair: sculpt({ min: [-1.1, -0.65, -1.6], max: [1.1, 1.3, 0.95], cell: 0.0165, field: hair }),
    dress: sculpt({ min: [-0.38, 0.26, -0.36], max: [0.38, 1.2, 0.36], cell: 0.0085, field: dress }),
    cardigan: sculpt({ min: [-0.32, 0.54, -0.3], max: [0.32, 1.2, 0.3], cell: 0.0066, field: cardigan }),
    scarf: sculpt({ min: [-0.16, 0.92, -0.16], max: [0.17, 1.22, 0.2], cell: 0.0032, field: scarf, paint: scarfColor }),
    point: { r: hand([0.7, 0.02, 0.75, 0.85, 0.9], -1), l: hand([0.7, 0.02, 0.75, 0.85, 0.9], 1) },
    open: { r: hand([0.1, 0.1, 0.16, 0.2, 0.26], -1), l: hand([0.1, 0.1, 0.16, 0.2, 0.26], 1) },
    hold: { r: hand([0.55, 0.62, 0.62, 0.64, 0.66], -1), l: hand([0.55, 0.62, 0.62, 0.64, 0.66], 1) },
    iris: irisTexture(),
  });

const Y = new THREE.Vector3(0, 1, 0);
const UPPER = 0.225;
const FORE = 0.225;

/**
 * @param {{hands?: {r?: 'point'|'open'|'hold', l?: 'point'|'open'|'hold'}}} options
 * Pose her every frame with `pose({ time, right, left, look, ... })`; hand
 * targets and `look` are in her own space.
 */
export function createGranny({ hands = {} } = {}) {
  const s = shapes();
  const sway = { value: new THREE.Vector2(0, 0.006) };
  const m = materials(sway);
  const root = new THREE.Group();
  const body = new THREE.Group();
  root.add(body);
  const add = (parent, geo, mat, pos, scale) => {
    const mesh = new THREE.Mesh(geo, mat);
    if (pos) mesh.position.set(...pos);
    if (scale) mesh.scale.setScalar(scale);
    mesh.castShadow = mesh.receiveShadow = true;
    parent.add(mesh);
    return mesh;
  };

  add(body, s.dress, m.dress);
  add(body, s.cardigan, m.knit);
  add(body, s.scarf, m.scarf);
  for (const y of [0.68, 0.78, 0.88, 0.97]) add(body, new THREE.SphereGeometry(0.0095, 20, 12), m.gold, [-0.058 - 0.03 * (0.97 - y), y, 0.166 - 0.1 * Math.max(0, y - 0.86) + 0.02 * smooth(0.8, 0.68, y)]);
  const neckGeo = new THREE.CylinderGeometry(0.046, 0.055, 0.16, 32);
  neckGeo.setAttribute('color', new THREE.Float32BufferAttribute(new Float32Array(neckGeo.attributes.position.count * 3).map((_, i) => C.skin.toArray()[i % 3]), 3));
  add(body, neckGeo, m.hand, [0, 1.16, -0.005]);

  const legs = [-1, 1].map((side) => {
    const leg = new THREE.Group();
    leg.position.set(0.07 * side, 0.42, 0);
    add(leg, new THREE.CapsuleGeometry(0.038, 0.3, 8, 20), m.tights, [0, -0.2, 0]);
    const shoe = add(leg, new THREE.SphereGeometry(1, 32, 20), m.shoe, [0, -0.385, 0.035]);
    shoe.scale.set(0.045, 0.036, 0.088);
    add(leg, new THREE.CylinderGeometry(0.028, 0.024, 0.045, 20), m.shoe, [0, -0.398, -0.03]);
    body.add(leg);
    return leg;
  });

  // Head
  const neck = new THREE.Group();
  neck.position.set(0, 1.165, 0.005);
  body.add(neck);
  const skull = new THREE.Group();
  skull.scale.setScalar(S);
  skull.position.y = S * 0.93;
  neck.add(skull);
  add(skull, s.head, m.face);
  add(skull, s.hair, m.hair);
  add(skull, s.brows, new THREE.MeshPhysicalMaterial({ color: C.brow, roughness: 0.75, sheen: 1, sheenColor: new THREE.Color(0.5, 0.5, 0.5) }));
  add(skull, s.lips, new THREE.MeshPhysicalMaterial({ color: C.lip, roughness: 0.38, clearcoat: 0.3, clearcoatRoughness: 0.3 }));

  const white = new THREE.MeshPhysicalMaterial({ color: '#f3ece6', roughness: 0.18, clearcoat: 1, clearcoatRoughness: 0.03 });
  const irisMat = new THREE.MeshPhysicalMaterial({ map: s.iris, roughness: 0.15, clearcoat: 1, clearcoatRoughness: 0.02, emissiveMap: s.iris, emissive: 0xffffff, emissiveIntensity: 0.18 });
  const lidMat = new THREE.MeshPhysicalMaterial({ color: '#e8b092', roughness: 0.5, sheen: 0.5, sheenColor: new THREE.Color(0.8, 0.25, 0.16) });
  const lashMat = new THREE.MeshStandardMaterial({ color: '#2b1c18', roughness: 0.7 });
  const R = 0.18;
  const irisGeo = new THREE.SphereGeometry(R * 1.015, 48, 20, 0, Math.PI * 2, 0, 0.68);
  {
    // Lay the round picture flat over the cap.
    const [p, uv] = [irisGeo.attributes.position, irisGeo.attributes.uv];
    const r = R * 1.015 * Math.sin(0.68);
    for (let i = 0; i < p.count; i++) uv.setXY(i, 0.5 + (p.getX(i) / r) * 0.5, 0.5 - (p.getZ(i) / r) * 0.5);
    irisGeo.rotateX(Math.PI / 2);
  }
  const glint = new THREE.MeshBasicMaterial({ color: new THREE.Color(2.2, 2.2, 2.2) });
  const eyes = [-1, 1].map((side) => {
    const socket = new THREE.Group();
    socket.position.set(0.285 * side, 0.07, 0.6);
    skull.add(socket);
    const globe = new THREE.Group();
    socket.add(globe);
    add(globe, new THREE.SphereGeometry(R, 40, 28), white);
    add(globe, irisGeo, irisMat);
    const upper = new THREE.Group();
    const lower = new THREE.Group();
    socket.add(upper, lower);
    add(upper, new THREE.SphereGeometry(R * 1.06, 40, 20, 0, Math.PI * 2, 0, Math.PI / 2), lidMat);
    const lash = add(upper, new THREE.TorusGeometry(R * 1.065, 0.012, 10, 40, Math.PI), lashMat);
    lash.rotation.x = Math.PI / 2;
    for (const [a, l] of [[0.42, 0.05], [0.6, 0.055], [0.8, 0.045]]) {
      const dir = new THREE.Vector3(Math.cos(a) * side, 0, Math.sin(a));
      const hair = add(upper, new THREE.ConeGeometry(0.01, l, 8), lashMat);
      hair.position.copy(dir).multiplyScalar(R * 1.05 + l * 0.32).setY(l * 0.18);
      hair.quaternion.setFromUnitVectors(Y, dir.setY(0.5).normalize());
    }
    add(lower, new THREE.SphereGeometry(R * 1.04, 40, 20, 0, Math.PI * 2, Math.PI / 2, Math.PI / 2), lidMat);
    const spark = new THREE.Group();
    socket.add(spark);
    for (const [px, py, pr] of [[-0.042, 0.05, 0.021], [0.04, -0.04, 0.009]]) add(spark, new THREE.SphereGeometry(pr, 14, 10), glint, [px, py, R * 1.0]).castShadow = false;
    return { globe, upper, lower, spark };
  });

  const glasses = new THREE.Group();
  skull.add(glasses);
  const lens = new THREE.MeshPhysicalMaterial({ color: '#ffffff', transparent: true, opacity: 0.07, roughness: 0.02, clearcoat: 1, envMapIntensity: 1.4, depthWrite: false });
  for (const side of [-1, 1]) {
    const rim = add(glasses, new THREE.TorusGeometry(0.238, 0.02, 18, 64), m.frame, [0.29 * side, 0.05, 0.9]);
    rim.rotation.y = 0.16 * side;
    const pane = add(glasses, new THREE.CircleGeometry(0.234, 40), lens, [0.29 * side, 0.05, 0.9]);
    pane.rotation.y = 0.16 * side;
    pane.castShadow = false;
    const arm = new THREE.CatmullRomCurve3([[0.52, 0.09, 0.865], [0.76, 0.11, 0.6], [0.84, 0.08, 0.1], [0.84, -0.02, -0.1]].map((p) => new THREE.Vector3(p[0] * side, p[1], p[2])));
    add(glasses, new THREE.TubeGeometry(arm, 24, 0.018, 10), m.frame);
    add(skull, new THREE.SphereGeometry(0.062, 24, 16), m.pearl, [0.8 * side, -0.46, 0.12]);
    add(skull, new THREE.SphereGeometry(0.022, 16, 10), m.gold, [0.8 * side, -0.375, 0.12]);
  }
  add(glasses, new THREE.TubeGeometry(new THREE.CatmullRomCurve3([[-0.055, 0.1, 0.935], [0, 0.125, 0.96], [0.055, 0.1, 0.935]].map((p) => new THREE.Vector3(...p))), 16, 0.02, 10), m.frame);

  // Arms: one soft sleeve each, bent along a curve by a string of small bones,
  // so the elbow is round and the knit stays whole.
  const BONES = 12;
  const SLEEVE = UPPER + FORE - 0.02;
  const sleeveGeo = () => {
    // Height along the arm and radius there: shoulder, elbow, a ribbed cuff.
    const outline = [[-0.058, 0.004], [-0.05, 0.034], [-0.03, 0.055], [0, 0.064]];
    for (let i = 1; i <= 26; i++) outline.push([(i / 26) * (SLEEVE - 0.04), 0.064 - 0.024 * smooth(0, 1, i / 26) + 0.004 * smooth(0.75, 0.95, i / 26)]);
    outline.push([SLEEVE - 0.034, 0.038], [SLEEVE - 0.028, 0.041], [SLEEVE - 0.012, 0.042], [SLEEVE, 0.038], [SLEEVE, 0.022]);
    const geo = new THREE.LatheGeometry(outline.map(([y, r]) => new THREE.Vector2(r, y)), 36);
    const p = geo.attributes.position;
    const [index, weight] = [[], []];
    for (let i = 0; i < p.count; i++) {
      const at = clamp01(p.getY(i) / SLEEVE) * (BONES - 1);
      const b = Math.min(BONES - 2, Math.floor(at));
      index.push(b, b + 1, 0, 0);
      weight.push(1 - (at - b), at - b, 0, 0);
    }
    geo.setAttribute('skinIndex', new THREE.Uint16BufferAttribute(index, 4));
    geo.setAttribute('skinWeight', new THREE.Float32BufferAttribute(weight, 4));
    return geo;
  };
  const makeArm = (side, pose) => {
    const sleeve = new THREE.SkinnedMesh(sleeveGeo(), m.sleeve);
    sleeve.castShadow = sleeve.receiveShadow = true;
    sleeve.frustumCulled = false;
    const bones = Array.from({ length: BONES }, () => new THREE.Bone());
    sleeve.add(...bones);
    sleeve.bind(new THREE.Skeleton(bones, bones.map((_, i) => new THREE.Matrix4().makeTranslation(0, (-i / (BONES - 1)) * SLEEVE, 0))), new THREE.Matrix4());
    const wrist = new THREE.Group();
    body.add(sleeve, wrist);
    add(wrist, s[pose][side < 0 ? 'r' : 'l'], m.hand, [0, 0.018, 0]);
    return { side, bones, wrist, shoulder: new THREE.Vector3(0.155 * side, 1.04, 0) };
  };
  const arms = { r: makeArm(-1, hands.r ?? 'open'), l: makeArm(1, hands.l ?? 'open') };

  const vec = () => new THREE.Vector3();
  const basis = new THREE.Matrix4();
  const BEND = 0.6; // as far as a wrist bends without looking broken
  /** Two bones to a target; `palm` is where the palm faces, `along` where the fingers go. */
  function reach(arm, target, { palm = [0, 0, 1], along = null, elbow = [0.22, -1, -0.45] } = {}) {
    // The shoulder follows a raised hand a little.
    const from = arm.shoulder.clone();
    from.y += 0.022 * smooth(1.0, 1.35, target.y);
    const to = target.clone().sub(from);
    const len = Math.min(to.length(), (UPPER + FORE) * 0.985);
    to.normalize();
    const a = (UPPER ** 2 - FORE ** 2 + len ** 2) / (2 * len);
    const h = Math.sqrt(Math.max(0, UPPER ** 2 - a ** 2));
    const pole = new THREE.Vector3(elbow[0] * arm.side, elbow[1], elbow[2]);
    pole.addScaledVector(to, -pole.dot(to)).normalize();
    const joint = from.clone().addScaledVector(to, a).addScaledVector(pole, h);
    const end = from.clone().addScaledVector(to, len);
    const [d0, d1] = [joint.clone().sub(from).normalize(), end.clone().sub(joint).normalize()];

    // Straight, round the elbow, straight again.
    const soft = 0.12;
    const curve = new THREE.CurvePath();
    const [c0, c1] = [joint.clone().addScaledVector(d0, -soft), joint.clone().addScaledVector(d1, soft)];
    curve.add(new THREE.LineCurve3(from, c0));
    curve.add(new THREE.QuadraticBezierCurve3(c0, joint, c1));
    curve.add(new THREE.LineCurve3(c1, end.clone().addScaledVector(d1, -0.02)));
    const turn = new THREE.Quaternion().setFromUnitVectors(Y, d0);
    const was = d0.clone();
    arm.bones.forEach((bone, i) => {
      const k = i / (BONES - 1);
      const dir = i === BONES - 1 ? d1 : curve.getTangentAt(k, vec());
      turn.premultiply(new THREE.Quaternion().setFromUnitVectors(was, dir));
      was.copy(dir);
      bone.position.copy(curve.getPointAt(k, vec()));
      bone.quaternion.copy(turn);
    });

    const y = along ? new THREE.Vector3(...along).normalize() : d1.clone();
    const off = d1.angleTo(y);
    if (off > BEND) y.lerpVectors(d1, y.clone(), BEND / off).normalize();
    const z = new THREE.Vector3(...palm);
    z.addScaledVector(y, -z.dot(y)).normalize();
    basis.makeBasis(new THREE.Vector3().crossVectors(y, z), y, z);
    arm.wrist.position.copy(end);
    arm.wrist.quaternion.setFromRotationMatrix(basis);
  }

  const rest = { r: new THREE.Vector3(-0.27, 0.68, 0.08), l: new THREE.Vector3(0.27, 0.68, 0.08) };
  return {
    root,
    pose({ time, right = rest.r, left = rest.l, rightHand, leftHand, look = [0, 1.3, 3], tilt = 0, wind = 0.006, float = 0 }) {
      sway.value.set(time, wind);
      const breath = Math.sin(time * 1.9);
      body.scale.set(1 + breath * 0.002, 1, 1 + breath * 0.006);
      // Her weight shifts, and the shoulders turn after the hand that is up.
      body.rotation.set(0, (left.z - right.z) * -0.35 + Math.sin(time * 0.9) * 0.025, Math.sin(time * 0.8) * 0.014);
      reach(arms.r, right, rightHand);
      reach(arms.l, left, leftHand);
      // Head and eyes share the look: the eyes lead, the head follows.
      const eye = new THREE.Vector3(...look).sub(new THREE.Vector3(0, 1.33, 0.1));
      const yaw = Math.atan2(eye.x, eye.z);
      const pitch = Math.atan2(-eye.y, Math.hypot(eye.x, eye.z));
      neck.rotation.set(pitch * 0.6 + 0.02 * Math.sin(time * 1.1), yaw * 0.72, tilt + 0.02 * Math.sin(time * 0.7), 'YXZ');
      const b = (time + 40) % 3.4;
      const shut = smooth(0, 0.07, b) * smooth(0.2, 0.1, b);
      for (const e of eyes) {
        e.globe.rotation.set(pitch * 0.35, Math.max(-0.4, Math.min(0.4, yaw * 0.28)), 0);
        e.upper.rotation.x = -0.63 + pitch * 0.2 + shut * 1.05;
        e.lower.rotation.x = 0.6 - shut * 0.15;
        e.spark.visible = shut < 0.4;
      }
      legs.forEach((leg, i) => {
        leg.rotation.x = float * (0.35 + 0.12 * Math.sin(time * 1.3 + i * 1.7)) * (i ? 1 : 0.6);
      });
    },
  };
}
