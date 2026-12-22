// World 1. Daylight: a glass gallery above the clouds, where the day lays
// itself out at her fingertips. The idea: everything you need, one touch away.
import * as THREE from 'three';
import { cardMaker } from '../core/cards.js';
import { createGranny } from '../core/granny.js';
import { addSky, cameraPath, createGate, lightPlane, mirrorFloor, motes, scatter, softbox } from '../core/kit.js';
import { WORLD_SECONDS } from '../core/timeline.js';
import { lerp, lerp3, rng, smooth } from '../core/util.js';

const SKY = /* glsl */ `
vec3 sky(vec3 d){
  vec3 sun=normalize(vec3(.62,.52,-.58));
  float h=max(d.y,0.);
  vec3 c=mix(vec3(.46,.70,.86),vec3(.03,.19,.58),pow(h,.62));
  float s=max(dot(d,sun),0.);
  c+=vec3(1.,.78,.48)*(pow(s,9.)*.30+pow(s,60.)*.9)+vec3(1.,.95,.85)*smoothstep(.9985,.9992,s)*22.;
  // A sea of clouds below, towers of them at the horizon.
  float y=d.y+.10;
  if(y<.42){
    float n=fbm(vec3(d.x*3.4,d.y*7.,d.z*3.4)+vec3(4.,0.,1.));
    float bank=smoothstep(.0,.16,n*.62-.10-max(y,0.)*.95);
    float lit=fbm(vec3(d.x*3.4,d.y*7.,d.z*3.4)+vec3(4.18,.42,.8));
    vec3 cloud=mix(vec3(.40,.52,.70),vec3(1.05,.95,.84),clamp(.5+(n-lit)*3.2+s*.35,0.,1.));
    c=mix(c,cloud,bank*.94);
  }
  if(d.y<0.)c=mix(c,vec3(.62,.74,.86),smoothstep(0.,-.25,d.y)*.6);
  return c;
}`;

const PALETTE = { ink: '#14323c', muted: '#4f6f7a', soft: 'rgba(20,150,140,.16)', accent: '#0f9d8c', accent2: '#ee8434', accent3: '#3f7fe0', agent: '#7a5cf0', onAccent: '#ffffff' };

export function createDaylight({ renderer }) {
  const clock = { value: 0 };
  const scene = new THREE.Scene();
  scene.fog = new THREE.Fog('#a9cbe2', 20, 90);
  addSky(scene, renderer, SKY, clock, { intensity: 0.5, lights: [softbox('#fff4e2', 3, [6, 9, 6], [8, 4])] });

  const sun = new THREE.DirectionalLight('#ffdca6', 3.1);
  sun.position.set(5.4, 6.4, 4.6);
  sun.castShadow = true;
  sun.shadow.mapSize.set(2048, 2048);
  Object.assign(sun.shadow.camera, { left: -7, right: 7, top: 7, bottom: -7, near: 1, far: 26 });
  sun.shadow.bias = -0.0004;
  sun.shadow.normalBias = 0.012;
  const rim = new THREE.DirectionalLight('#ffe7c0', 2.6);
  rim.position.set(3, 3, -6);
  const bounce = new THREE.DirectionalLight('#fff3e2', 1.5);
  bounce.position.set(-2.5, 1.6, 5);
  scene.add(sun, rim, bounce);

  // ---- The gallery: white ribs, glass between them, water underfoot.
  const HALF = 3.1;
  const profile = (k) => {
    // k from -1 (left foot) over the ridge to 1 (right foot).
    const a = (k * Math.PI) / 2;
    return [Math.sin(a) * HALF, Math.cos(a) ** 0.72 * 4.5];
  };
  const white = new THREE.MeshPhysicalMaterial({ color: '#f6f4ef', roughness: 0.28, clearcoat: 0.7, clearcoatRoughness: 0.12 });
  const line = new THREE.CatmullRomCurve3(Array.from({ length: 33 }, (_, i) => new THREE.Vector3(...profile(i / 16 - 1), 0)));
  const ribs = scatter(new THREE.TubeGeometry(line, 90, 0.065, 12), white, 22, (i, o) => o.position.set(0, -0.05, 14 - i * 2.2));
  ribs.castShadow = true;
  const beam = scatter(new THREE.CylinderGeometry(0.026, 0.026, 50, 8), white, 7, (i, o) => {
    const [x, y] = profile((i - 3) / 3.6);
    o.position.set(x, y - 0.05, -9);
    o.rotation.x = Math.PI / 2;
  });
  scene.add(ribs, beam);
  const paneGeo = new THREE.BufferGeometry();
  {
    const [pos, idx] = [[], []];
    for (let i = 0; i <= 48; i++) for (const z of [15, -33]) pos.push(...profile(i / 24 - 1), z);
    for (let i = 0; i < 48; i++) idx.push(i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2);
    paneGeo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    paneGeo.setIndex(idx);
    paneGeo.computeVertexNormals();
  }
  scene.add(new THREE.Mesh(paneGeo, new THREE.MeshPhysicalMaterial({ color: '#cfeeee', transparent: true, opacity: 0.02, roughness: 0.05, specularIntensity: 0.35, side: THREE.DoubleSide, depthWrite: false, envMapIntensity: 0.3 })));

  const floor = mirrorFloor({
    size: [2.9, 60], clock, resolution: 1024, blur: 0.006,
    glsl: `float tile=max(smoothstep(.012,.004,abs(fract(p.z/1.1)-.5)*1.1),smoothstep(.012,.004,abs(abs(p.x)-1.42)));
      base=mix(vec3(.30,.275,.235),vec3(.13,.14,.14),tile*.8)*(.86+.14*fbm(p*vec3(1.6,1.,5.)));gloss=.34;
      // The inlaid line her day runs along.
      float l=smoothstep(.020,.012,abs(p.x));float run=smoothstep(.0,1.,fract(p.z*.16+uTime*.35));
      base=mix(base,vec3(.05,.62,.56)*(1.+run*run*2.2),l);`,
  });
  floor.position.z = -14;
  scene.add(floor);
  const pools = mirrorFloor({
    size: [6.2, 60], clock, resolution: 512, blur: 0.003,
    glsl: `float a=noise3(vec3(p.xz*3.,uTime*.7)),b=noise3(vec3(p.zx*5.+9.,uTime*.9));bend=(vec2(a,b)-.5)*.045;
      base=vec3(.05,.23,.25)+smoothstep(.62,.9,noise3(vec3(p.xz*7.+a*2.,uTime*.8)))*vec3(.28,.32,.26);gloss=.62;`,
  });
  pools.position.set(0, -0.09, -14);
  scene.add(pools);
  const shade = new THREE.Mesh(new THREE.PlaneGeometry(2.9, 60), new THREE.ShadowMaterial({ color: '#1f3a48', opacity: 0.42 }));
  shade.rotation.x = -Math.PI / 2;
  shade.position.set(0, 0.003, -14);
  shade.receiveShadow = true;
  scene.add(shade);

  // ---- Growing things along both sides, and hanging from the ribs.
  const r = rng(11);
  const leaf = new THREE.PlaneGeometry(0.1, 0.5, 2, 6);
  {
    const p = leaf.attributes.position;
    for (let i = 0; i < p.count; i++) {
      const k = p.getY(i) / 0.5 + 0.5;
      p.setXYZ(i, p.getX(i) * Math.sin(Math.PI * Math.min(0.97, k * 0.9 + 0.08)) * 1.6, k * 0.5, -0.28 * k * k + Math.abs(p.getX(i)) * 0.35);
    }
    leaf.computeVertexNormals();
  }
  const green = new THREE.MeshPhysicalMaterial({ color: '#ffffff', roughness: 0.5, side: THREE.DoubleSide, sheen: 0.4, sheenColor: new THREE.Color('#c8f07a') });
  green.onBeforeCompile = (s) => {
    s.uniforms.uTime = clock;
    s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nuniform float uTime;').replace('#include <begin_vertex>', '#include <begin_vertex>\nfloat w=instanceMatrix[3].x*2.+instanceMatrix[3].z*1.3;transformed.z+=sin(uTime*1.4+w)*.05*position.y*2.;');
    // Sun through a leaf.
    s.fragmentShader = s.fragmentShader.replace('#include <emissivemap_fragment>', '#include <emissivemap_fragment>\ntotalEmissiveRadiance+=diffuseColor.rgb*vec3(.16,.21,.03);');
  };
  const tones = ['#2f8a3c', '#4fae49', '#8ccf4e', '#1f6f49', '#69b85a'].map((c) => new THREE.Color(c));
  const clumps = Array.from({ length: 64 }, (_, i) => ({ x: (i % 2 ? 1 : -1) * (1.95 + r() * 0.75), z: 12 - Math.floor(i / 2) * 1.25 + r() * 0.5, s: 0.7 + r() * 1.15 }));
  const leaves = scatter(leaf, green, 64 * 44, (i, o) => {
    const c = clumps[Math.floor(i / 44)];
    o.position.set(c.x + (r() - 0.5) * 0.22, 0.02, c.z + (r() - 0.5) * 0.22);
    o.rotation.set(-0.15 - r() * 0.9, r() * Math.PI * 2, 0, 'YXZ');
    o.scale.setScalar(c.s * (0.75 + r() * 1.1));
    return tones[Math.floor(r() * 5)];
  });
  leaves.castShadow = true;
  const vines = scatter(leaf, green, 1500, (i, o) => {
    const v = Math.floor(i / 60);
    const hang = (i % 60) / 60;
    const [x, y] = profile((v % 2 ? 1 : -1) * (0.36 + ((v * 7) % 5) * 0.06));
    o.position.set(x + Math.sin(hang * 9 + v) * 0.07, y - hang * (0.9 + (v % 3) * 0.45), 12.8 - v * 2.2 * 0.9);
    o.rotation.set(1.9 + r() * 0.9, r() * Math.PI * 2, 0, 'YXZ');
    o.scale.setScalar(0.3 + r() * 0.28);
    return tones[Math.floor(r() * 5)];
  });
  const petals = ['#ff8a7a', '#ffd45e', '#ffffff', '#f4a6d0'].map((c) => new THREE.Color(c));
  const flowers = scatter(new THREE.IcosahedronGeometry(0.035, 1), new THREE.MeshStandardMaterial({ roughness: 0.6 }), 420, (i, o) => {
    const c = clumps[Math.floor(r() * 64)];
    o.position.set(c.x + (r() - 0.5) * 0.7, (0.22 + r() * 0.42) * c.s, c.z + (r() - 0.5) * 0.7);
    o.scale.set(1, 0.6, 1).multiplyScalar(0.6 + r());
    return petals[i % 4];
  });
  scene.add(leaves, vines, flowers);

  // ---- Lenses of solid glass, bending the gallery behind them.
  const crystal = new THREE.MeshPhysicalMaterial({ transmission: 1, thickness: 0.5, roughness: 0, ior: 1.42, dispersion: 4, clearcoat: 1, envMapIntensity: 1.3, attenuationColor: new THREE.Color('#bff3ea'), attenuationDistance: 2.5 });
  const drops = [[-1.35, 2.25, 0.6, 0.2], [1.5, 2.6, -1.4, 0.26], [-1.6, 2.7, -4.5, 0.34], [1.35, 2.9, -7.5, 0.3], [1.25, 1.9, 3.6, 0.15], [-1.2, 3.0, -11, 0.4]].map(([x, y, z, s]) => {
    const m = new THREE.Mesh(new THREE.SphereGeometry(s, 48, 32), crystal);
    m.position.set(x, y, z);
    scene.add(m);
    return { m, y };
  });

  // ---- Light in the air.
  for (let i = 0; i < 9; i++) {
    const shaft = lightPlane({ size: [1.5, 8], color: '#ffd796', gain: 0.24, clock, glsl: 'float x=abs(p.x-.5)*2.;return .16*pow(1.-x,1.6)*smoothstep(0.,.3,p.y)*smoothstep(1.,.6,p.y)*(.55+.45*noise3(vec3(p.x*7.,p.y*2.,uTime*.25+vW.z)));' });
    shaft.position.set(0.9, 2.3, 5 - i * 2.2);
    shaft.rotation.set(0, 0.25, -0.62);
    scene.add(shaft);
  }
  scene.add(motes({ count: 700, box: [[-3, 0, -24], [3, 4.2, 12]], color: '#fff3cf', color2: '#ffffff', size: 0.018, gain: 1.6, clock, seed: 3 }));

  // ---- Her day.
  const card = cardMaker({ palette: PALETTE, sky: SKY, glass: '#eef9f8', edge: '#bff5ea', gain: 0.95, edgeGain: 1.1, alpha: 0.8, reflect: 0.35, clock });
  const near = [
    ['day', 0.38, {}, [0.52, 1.2, 0.26], -0.36],
    ['task', 0.46, {}, [-0.6, 1.5, 0.05], 0.42],
    ['habit', 0.34, {}, [-0.68, 1.02, 0.22], 0.52],
    ['photo', 0.36, { scene: 'pond', caption: 'This morning' }, [0.66, 1.72, -0.08], -0.36],
    ['summary', 0.44, {}, [-0.5, 1.8, -0.12], 0.3],
    ['voice', 0.4, {}, [0.4, 1.94, -0.16], -0.24],
  ].map(([kind, width, props, at, turn], i) => {
    const m = card(kind, { width, props });
    scene.add(m);
    return { m, at: new THREE.Vector3(...at), turn, from: new THREE.Vector3((i % 2 ? -1 : 1) * 1.7, 1.2 + (i % 3) * 0.75, -5 - i * 1.3), i };
  });
  const FAR = [['photo', { scene: 'garden', caption: 'The roses' }], ['time', {}], ['person', {}], ['goal', {}], ['photo', { scene: 'cake', caption: 'Eighty!' }], ['task', { title: 'Knitting club site', items: ['Sign-up form', 'Photos page', 'Thank-you note'], done: 1 }], ['habit', { title: 'Tea, no sugar' }], ['photo', { scene: 'mountains', caption: 'Up at last' }], ['summary', {}], ['voice', {}], ['person', { name: 'Theo', line: 'Call on Sunday', color: '#5b8def' }], ['photo', { scene: 'sunset' }]];
  const wall = Array.from({ length: 34 }, (_, i) => {
    const [kind, props] = FAR[i % FAR.length];
    const side = i % 2 ? 1 : -1;
    const m = card(kind, { width: { photo: 0.95, task: 0.95, summary: 0.9 }[kind] ?? 0.72, props });
    const high = [0.95, 1.95, 2.85][Math.floor(i / 2) % 3];
    m.position.set(side * (2.15 - (high > 2.5 ? 0.75 : 0)), high, 9.5 - Math.floor(i / 2) * 1.75);
    if (Math.abs(m.position.z) < 1.4) m.position.z -= 2.2;
    m.rotation.set(high > 2.5 ? 0.3 : 0, -side * 0.72, 0);
    scene.add(m);
    return { m, y: m.position.y, i };
  });

  const granny = createGranny();
  scene.add(granny.root);
  const spark = motes({ count: 60, box: [[-0.12, -0.12, -0.12], [0.12, 0.12, 0.12]], color: '#0fd6bd', color2: '#ffffff', size: 0.018, gain: 2.6, clock, seed: 5, drift: 0.05 });
  scene.add(spark);

  const gate = createGate({ radius: 1.55, position: [0, 1.9, -19], color: '#5ff0dc', clock });
  scene.add(gate.group);

  const path = cameraPath([
    [-1.9, 0.95, 1.9, 8.6, 0, 1.35, 0, 44, 0.05],
    [0, 0.72, 1.6, 4.7, 0.05, 1.22, 0, 42, 0.03],
    [2.1, 0.42, 1.38, 2.75, 0.16, 1.22, 0, 38, 0],
    [4.1, -0.3, 1.36, 2.25, 0.12, 1.26, 0, 38, -0.015],
    [5.35, -1.12, 1.5, 0.15, -0.4, 1.6, -7, 50, -0.05],
    [6.3, -0.55, 1.78, -5.6, 0, 1.88, -19, 56, 0.02],
    [7.5, 0, 1.9, -18.9, 0, 1.9, -30, 58, 0],
  ]);

  const [hand, other, waving] = [new THREE.Vector3(), new THREE.Vector3(), new THREE.Vector3()];
  return {
    name: 'Daylight',
    note: 'Your day, at your fingertips',
    scene,
    look: { exposure: 0.95, saturation: 1.16, contrast: 0.5, bloom: 0.07, bloomRadius: 0.7, threshold: 1.3, vignette: 0.16, blur: 0.85 },
    hero: 2.9,
    target: () => new THREE.Vector3(0, 1.15, 0),
    aim: path,
    focus: (t, camera) => (t > 4.9 ? lerp(camera.position.length(), 9, smooth(4.9, 5.6, t)) : camera.position.distanceTo(new THREE.Vector3(0, 1.25, 0.1))),
    update(t, ambient) {
      clock.value = ambient;
      // Cards fly in from down the gallery and settle round her, one by one.
      const touch = smooth(2.2, 2.6, t);
      for (const { m, at, turn, from, i } of near) {
        const k = smooth(-0.5 + i * 0.2, 1.35 + i * 0.2, t);
        const back = 1 - k;
        m.position.lerpVectors(from, at, k);
        m.position.y += Math.sin(ambient * 1.1 + i * 1.9) * 0.012 + Math.sin(k * Math.PI) * 0.35;
        // At her touch the others step aside for the one she wants.
        if (i) m.position.x += Math.sign(at.x) * 0.07 * touch;
        else m.position.x -= 0.05 * touch;
        m.scale.setScalar(i ? 1 : 1 + 0.12 * touch);
        m.rotation.set(Math.sin(ambient * 0.8 + i) * 0.02, turn * k + back * (i % 2 ? 2.4 : -2.4), 0);
        m.lit = i === 0 ? Math.exp(-Math.max(0, t - 2.45) * 1.6) * smooth(2.3, 2.45, t) * 1.4 : 0;
      }
      for (const { m, y, i } of wall) m.position.y = y + Math.sin(ambient * 0.6 + i * 2.1) * 0.035;
      drops.forEach(({ m, y }, i) => (m.position.y = y + Math.sin(ambient * 0.7 + i * 2) * 0.05));
      const up = smooth(1.2, 2.3, t);
      // She waves you in, then turns to the day card on the viewer's right.
      const hello = 1 - smooth(1.0, 1.6, t);
      const wave = Math.sin(ambient * 8.5) * hello;
      const show = smooth(3.0, 3.8, t);
      const drift = Math.sin(ambient * 1.7) * 0.014;
      hand.set(...lerp3([0.35, 0.86, 0.3], [0.36, 1.13 + drift * 0.6, 0.38], up)).lerp(waving.set(0.35 + wave * 0.025, 1.3, 0.2), hello);
      other.set(...lerp3([-0.24, 0.74, 0.16], lerp3([-0.25, 0.8, 0.24], [-0.38, 0.95, 0.26], show), up));
      other.y += drift * 1.6;
      granny.pose({
        time: ambient, left: hand, right: other,
        leftHand: { palm: lerp3([-0.4, 0.2, -1], [-0.1, 0, 1], hello), along: lerp3([0.25, 1, 0.25], [0.1 + wave * 0.5, 1, 0.1], hello) },
        rightHand: { palm: lerp3([0.8, 0.2, 0.3], [0.35, 0.8, 0.4], show), along: lerp3([0.1, -0.3, 0.9], [-0.5, 0.35, 0.8], show) },
        look: [lerp(0.1, lerp(0.62, -0.15, smooth(3.1, 3.7, t)), up), lerp(1.4, lerp(1.2, 1.36, smooth(3.1, 3.7, t)), up), lerp(3, lerp(0.9, 2.4, smooth(3.1, 3.7, t)), up)],
        tilt: 0.06 * hello - 0.05 * show, wind: 0.008,
      });
      granny.root.rotation.y = 0.08;
      spark.position.set(0.4, 1.27, 0.43);
      spark.visible = t > 2.2 && t < 4.6;
      gate.update(t, WORLD_SECONDS);
    },
  };
}
