// World 3. The observatory: her own study above the city at dusk. She says a
// thought out loud and it becomes a task. The idea: your archive lives with
// you, in your own house, not in somebody's cloud.
import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
import { cardMaker } from '../core/cards.js';
import { createGranny } from '../core/granny.js';
import { addSky, cameraPath, createGate, lightPlane, mirrorFloor, motes, scatter, softbox } from '../core/kit.js';
import { egg, relief, rod, sculpt, smin } from '../core/sculpt.js';
import { WORLD_SECONDS } from '../core/timeline.js';
import { NOISE, lerp, rng, smooth } from '../core/util.js';

const SKY = /* glsl */ `
vec3 sky(vec3 d){
  float h=d.y;
  vec3 c=mix(vec3(1.25,.46,.20),vec3(.42,.20,.36),smoothstep(-.02,.16,h));
  c=mix(c,vec3(.045,.085,.20),smoothstep(.08,.48,h));
  float glow=max(0.,dot(normalize(d.xz+1e-5),normalize(vec2(.25,-1.))));
  c*=.55+.75*pow(glow,2.);
  c+=vec3(1.5,.55,.18)*pow(max(dot(d,normalize(vec3(.22,.015,-1.))),0.),38.)*.9;
  float n=fbm(vec3(d.x*4.,d.y*17.,d.z*4.));
  c=mix(c,vec3(1.15,.42,.30)*(.35+glow*.7),smoothstep(.52,.75,n)*smoothstep(.42,.05,h)*.65);
  if(h>.12){vec3 g=floor(d*150.);float s=hash31(g);if(s>.9975)c+=smoothstep(.45,0.,length(fract(d*150.)-.5))*smoothstep(.12,.4,h)*1.3;}
  return c;
}`;
const PALETTE = { ink: '#fff4e2', muted: '#cdb08a', soft: 'rgba(255,196,110,.2)', accent: '#ffc163', accent2: '#5fd6c4', accent3: '#ff8c6b', agent: '#e3b3ff', onAccent: '#3a2208' };

function wood(color, seed = 0) {
  return relief(new THREE.MeshPhysicalMaterial({ color, roughness: 0.42, clearcoat: 0.35, clearcoatRoughness: 0.3 }), `return noiseR(vec3(p.x*9.+${seed}.,p.y*1.2,p.z*42.))+.4*noiseR(p*vec3(20.,3.,90.));`, { depth: 0.0035 });
}

function cat() {
  // A loaf of ginger cat, asleep: the most private archive of all.
  const spine = (x, y, z) => {
    let d = egg(x, y - 0.1, z, 0.2, 0.115, 0.13);
    d = smin(d, egg(x - 0.17, y - 0.1, z - 0.07, 0.085, 0.075, 0.08), 0.05);
    d = smin(d, rod(x, y, z, [0.21, 0.15, 0.02], [0.225, 0.2, 0.01], 0.03, 0.006), 0.012);
    d = smin(d, rod(x, y, z, [0.15, 0.155, 0.1], [0.15, 0.205, 0.11], 0.03, 0.006), 0.012);
    d = smin(d, rod(x, y, z, [-0.18, 0.05, 0.02], [-0.06, 0.035, 0.15], 0.032), 0.04);
    return smin(d, rod(x, y, z, [-0.06, 0.035, 0.15], [0.14, 0.03, 0.17], 0.03, 0.022), 0.04);
  };
  const [ginger, cream, dark] = ['#c96f24', '#f0d2a4', '#8f4412'].map((c) => new THREE.Color(c));
  return new THREE.Mesh(
    sculpt({ min: [-0.28, -0.03, -0.18], max: [0.3, 0.26, 0.24], cell: 0.0075, field: spine, paint: (x, y, z) => ginger.clone().lerp(dark, smooth(0.3, 0.75, Math.sin(x * 62 + Math.sin(z * 20))) * 0.75).lerp(cream, smooth(0.07, 0.03, y)) }),
    relief(new THREE.MeshPhysicalMaterial({ vertexColors: true, roughness: 0.9, sheen: 1, sheenColor: new THREE.Color('#ffb46b') }), 'return noiseR(p*vec3(120.,260.,260.));', { depth: 0.003 }),
  );
}

export function createObservatory({ renderer }) {
  const clock = { value: 0 };
  const scene = new THREE.Scene();
  addSky(scene, renderer, SKY, clock, { intensity: 0.42, lights: [softbox('#ffb45e', 5, [5, 4, 4], [3, 3]), softbox('#ffcf94', 3, [-5, 2, 5], [2, 4])] });
  const r = rng(5);
  const brass = new THREE.MeshStandardMaterial({ color: '#d9a04a', metalness: 1, roughness: 0.24, envMapIntensity: 2.6 });
  const [oak, dark] = [wood('#6b3a1c'), wood('#3d2011', 4)];

  // ---- The room: a round wall with one great round window.
  const FRONT = -4.6;
  const wallShape = new THREE.Shape();
  wallShape.moveTo(-9, -0.2);
  wallShape.lineTo(9, -0.2);
  wallShape.lineTo(9, 7.5);
  wallShape.lineTo(-9, 7.5);
  const hole = new THREE.Path();
  hole.absarc(0, 2.35, 2.95, 0, Math.PI * 2, true);
  wallShape.holes.push(hole);
  const plaster = relief(new THREE.MeshStandardMaterial({ color: '#33413f', roughness: 0.85 }), 'return noiseR(p*8.)+.5*noiseR(p*19.);', { depth: 0.006 });
  const wall = new THREE.Mesh(new THREE.ExtrudeGeometry(wallShape, { depth: 0.35, bevelEnabled: false, curveSegments: 64 }), plaster);
  wall.position.z = FRONT - 0.35;
  wall.receiveShadow = true;
  scene.add(wall);
  const frame = (radius, tube, z = 0) => {
    const m = new THREE.Mesh(new THREE.TorusGeometry(radius, tube, 20, 128), brass);
    m.position.set(0, 2.35, FRONT + z);
    scene.add(m);
    return m;
  };
  frame(2.95, 0.1, 0.02);
  frame(2.78, 0.03, 0.05);
  for (let i = 0; i < 12; i++) {
    const a = (i / 12) * Math.PI * 2;
    const bar = new THREE.Mesh(new THREE.CylinderGeometry(0.026, 0.026, 1.66, 10), brass);
    bar.position.set(Math.cos(a) * 2.08, 2.35 + Math.sin(a) * 2.08, FRONT);
    bar.rotation.z = a - Math.PI / 2;
    scene.add(bar);
  }
  const floor = mirrorFloor({
    size: [18, 16], clock, resolution: 1024, blur: 0.02,
    glsl: `float row=floor(p.x/.24);float seam=smoothstep(.012,.003,abs(fract(p.x/.24)-.5+.5-step(.5,fract(p.x/.24)))*.24);
      float end=smoothstep(.006,.002,abs(fract(p.z*.42+hash11(row)*3.)-.5)*2.);
      float g=fbm(vec3(p.x*26.+row*7.,p.z*1.7+row,1.));
      base=mix(vec3(.052,.021,.009),vec3(.145,.062,.024),g*.8+.35*hash11(row+floor(p.z*.42+hash11(row)*3.+.5)*3.7))*(1.-.7*max(seam,end));
      float lamp=exp(-dot(p.xz-vec2(-1.5,.6),p.xz-vec2(-1.5,.6))*.24);base*=.45+lamp*1.7*vec3(1.,.78,.5);gloss=.10+.05*g;`,
  });
  floor.position.z = 1.5;
  scene.add(floor);
  const rug = new THREE.Mesh(
    new THREE.CircleGeometry(1.75, 96),
    new THREE.MeshStandardMaterial({ roughness: 1, color: '#ffffff' }),
  );
  rug.material.onBeforeCompile = (s) => {
    s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nvarying vec2 vP;').replace('#include <begin_vertex>', '#include <begin_vertex>\nvP=position.xy;');
    s.fragmentShader = s.fragmentShader.replace('#include <common>', `#include <common>\nvarying vec2 vP;${NOISE}`).replace('#include <color_fragment>', `
      float r0=length(vP),a0=atan(vP.y,vP.x);
      vec3 rg=mix(vec3(.30,.035,.045),vec3(.035,.12,.14),step(.5,fract(r0*2.3)));
      rg=mix(rg,vec3(.72,.42,.12),smoothstep(.06,.02,abs(abs(sin(a0*12.))*.10+.0-abs(fract(r0*2.3)-.25)*.9)));
      rg=mix(rg,vec3(.8,.6,.32),smoothstep(.03,.02,abs(r0-1.66)));
      diffuseColor.rgb=rg*(.65+.6*noise3(vec3(vP*150.,1.)));`);
  };
  rug.rotation.x = -Math.PI / 2;
  rug.position.y = 0.008;
  rug.receiveShadow = true;
  scene.add(rug);

  // ---- Shelves on both sides, full of a life.
  const spines = ['#7a2230', '#1f5a5c', '#c08a2c', '#2e3f66', '#8c5a34', '#466b46', '#b9a88a', '#5b2f55'].map((c) => new THREE.Color(c));
  const slots = [];
  for (const side of [-1, 1]) {
    const shelf = new THREE.Group();
    shelf.position.set(side * 3.35, 0, -1.6);
    shelf.rotation.y = -side * 1.12;
    scene.add(shelf);
    const plank = (w, h, d, x, y, z) => {
      const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), oak);
      m.position.set(x, y, z);
      m.castShadow = m.receiveShadow = true;
      shelf.add(m);
    };
    for (let y = 0; y < 7; y++) plank(3.8, 0.05, 0.42, 0, 0.12 + y * 0.62, 0);
    for (const x of [-1.9, -0.63, 0.63, 1.9]) plank(0.06, 4.0, 0.42, x, 1.98, 0);
    plank(3.8, 4.0, 0.03, 0, 1.98, -0.2);
    for (let y = 0; y < 6; y++)
      for (let c = 0; c < 3; c++) {
        let x = -1.83 + c * 1.265;
        const end = x + 1.14 * (0.55 + r() * 0.45);
        while (x < end) {
          const w = 0.03 + r() * 0.045;
          slots.push({ shelf, x: x + w / 2, y: 0.145 + y * 0.62, w, h: 0.34 + r() * 0.17, d: 0.22 + r() * 0.08, lean: r() < 0.06 ? 0.16 : 0 });
          x += w + 0.003;
        }
      }
    // A strip of light under every shelf.
    for (let y = 1; y < 7; y += 1) {
      const strip = new THREE.Mesh(new THREE.BoxGeometry(3.7, 0.012, 0.02), new THREE.MeshBasicMaterial({ color: new THREE.Color('#ffae55').multiplyScalar(2.1) }));
      strip.position.set(0, 0.088 + y * 0.62, 0.17);
      shelf.add(strip);
    }
    const wash = new THREE.PointLight('#ffa860', 5, 4.4);
    wash.position.set(side * 2.5, 2.2, -0.7);
    scene.add(wash);
  }
  scene.updateMatrixWorld(true);
  const books = scatter(new RoundedBoxGeometry(1, 1, 1, 2, 0.08), new THREE.MeshPhysicalMaterial({ roughness: 0.55, clearcoat: 0.25 }), slots.length, (i, o) => {
    const s = slots[i];
    o.position.set(s.x, s.y + s.h / 2, 0.02).applyMatrix4(s.shelf.matrixWorld);
    o.quaternion.setFromRotationMatrix(s.shelf.matrixWorld);
    o.rotateZ(s.lean);
    o.scale.set(s.w, s.h, s.d);
    return spines[Math.floor(r() * 8)];
  });
  books.receiveShadow = true;
  scene.add(books);

  // ---- The city outside.
  const towers = 420;
  const city = scatter(
    new THREE.BoxGeometry(1, 1, 1),
    new THREE.ShaderMaterial({
      uniforms: { uTime: clock },
      vertexShader: 'varying vec3 vP,vN,vS;varying float vI,vZ;void main(){vS=vec3(length(instanceMatrix[0].xyz),length(instanceMatrix[1].xyz),length(instanceMatrix[2].xyz));vP=position*vS;vN=normal;vec4 w=instanceMatrix*vec4(position,1.);vI=instanceMatrix[3].x*1.37+instanceMatrix[3].z*.71;vZ=-w.z;gl_Position=projectionMatrix*viewMatrix*w;}',
      fragmentShader: `${NOISE}uniform float uTime;varying vec3 vP,vN,vS;varying float vI,vZ;
        void main(){vec2 q=abs(vN.x)>.5?vP.zy:vP.xy;vec2 g=q*vec2(2.6,2.0);vec2 id=floor(g);vec2 f=abs(fract(g)-.5);
          float on=step(.62,hash31(vec3(id,floor(vI*10.))));float win=smoothstep(.36,.28,f.x)*smoothstep(.34,.26,f.y)*(1.-step(.5,abs(vN.y)));
          vec3 tone=mix(vec3(1.,.55,.2),vec3(.55,.85,1.),step(.82,hash31(vec3(id,vI))));
          float far=smoothstep(24.,150.,vZ);
          vec3 c=mix(vec3(.022,.026,.048),vec3(.05,.03,.05),vN.x*.5+.5)+tone*on*win*(.35+1.5*hash31(vec3(id.yx,vI+4.)));
          c+=vec3(1.,.38,.14)*pow(max(0.,-vN.x),1.)*.05;
          float top=smoothstep(.5,.0,vS.y*.5-vP.y);c+=mix(vec3(.1,.9,.85),vec3(1.,.35,.25),step(.5,hash11(vI)))*top*step(.6,hash11(vI+3.))*2.2*(1.-step(.5,abs(vN.y)));
          gl_FragColor=vec4(mix(c,vec3(.55,.20,.17),far*.86),1.);}`,
    }),
    towers,
    (i, o) => {
      const z = -20 - (i / towers) * 130;
      const w = 2.5 + r() * 5;
      let h = 9 + r() * r() * 34 + (r() < 0.07 ? 22 : 0);
      const x = (r() - 0.5) * (50 - z * 1.5);
      if (Math.abs(x) < 7 && z > -60) h *= 0.5;
      o.position.set(x, -21 + h / 2, z);
      o.scale.set(w, h, w * (0.7 + r() * 0.6));
    },
  );
  scene.add(city);
  // Traffic in the air between the towers.
  const cars = scatter(
    new THREE.BoxGeometry(1, 0.05, 0.05),
    new THREE.ShaderMaterial({
      uniforms: { uTime: clock }, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
      vertexShader: 'uniform float uTime;varying float vK,vD;void main(){vec4 w=instanceMatrix*vec4(position,1.);float s=instanceMatrix[3].y;vD=step(.5,fract(s*3.7));float dir=vD*2.-1.;w.x=mod(w.x+dir*uTime*(4.+fract(s*9.)*4.)+60.,120.)-60.;vK=position.x*dir+.5;gl_Position=projectionMatrix*viewMatrix*w;}',
      fragmentShader: 'varying float vK,vD;void main(){gl_FragColor=vec4(mix(vec3(1.,.12,.06),vec3(1.,.86,.6),vD)*3.,pow(vK,3.));}',
    }),
    150,
    (i, o) => {
      o.position.set((r() - 0.5) * 120, -7 + Math.floor(r() * 7) * 1.9 + r() * 0.3, -26 - Math.floor(r() * 5) * 13);
      o.scale.x = 0.9 + r() * 1.6;
    },
  );
  cars.renderOrder = 1;
  scene.add(cars);

  // ---- Furniture: desk with a lamp, armchair with the cat, a telescope.
  const put = (geo, mat, [x, y, z], rot) => {
    const m = new THREE.Mesh(geo, mat);
    m.position.set(x, y, z);
    if (rot) m.rotation.set(...rot);
    m.castShadow = m.receiveShadow = true;
    scene.add(m);
    return m;
  };
  put(new THREE.CylinderGeometry(0.42, 0.42, 0.045, 64), oak, [-1.32, 0.68, 0.3]);
  put(new THREE.CylinderGeometry(0.035, 0.05, 0.66, 20), brass, [-1.32, 0.34, 0.3]);
  put(new THREE.CylinderGeometry(0.24, 0.27, 0.03, 40), brass, [-1.32, 0.02, 0.3]);
  put(new THREE.CylinderGeometry(0.09, 0.11, 0.025, 32), brass, [-1.48, 0.715, 0.16]);
  put(new THREE.CylinderGeometry(0.011, 0.011, 0.5, 12), brass, [-1.48, 0.96, 0.16]);
  const shade = put(new THREE.CylinderGeometry(0.11, 0.21, 0.22, 48, 1, true), new THREE.MeshStandardMaterial({ color: '#ffdca8', emissive: '#ff9a3c', emissiveIntensity: 1.7, side: THREE.DoubleSide, roughness: 0.9 }), [-1.48, 1.24, 0.16]);
  shade.castShadow = false;
  const mug = new THREE.MeshPhysicalMaterial({ color: '#1f7f8a', roughness: 0.2, clearcoat: 1 });
  put(new THREE.CylinderGeometry(0.052, 0.044, 0.105, 40), mug, [-1.13, 0.757, 0.42]);
  put(new THREE.TorusGeometry(0.032, 0.008, 12, 32), mug, [-1.076, 0.757, 0.42]);
  const steam = lightPlane({ size: [0.2, 0.42], color: '#ffe3c0', gain: 0.7, clock, glsl: 'float x=(p.x-.5)*2.+sin(p.y*7.-uTime*1.6)*.22*p.y;return .34*exp(-x*x*(16.-p.y*9.))*smoothstep(0.,.15,p.y)*smoothstep(1.,.35,p.y)*(.5+noise3(vec3(p*5.-vec2(0.,uTime*.9),1.)));' });
  steam.position.set(-1.13, 1.0, 0.42);
  scene.add(steam);
  const velvet = relief(new THREE.MeshPhysicalMaterial({ color: '#0f4a4a', roughness: 0.75, sheen: 1, sheenRoughness: 0.3, sheenColor: new THREE.Color('#4fc7b6') }), 'return noiseR(p*60.);', { depth: 0.002 });
  const chair = new THREE.Group();
  chair.position.set(1.2, 0, -0.75);
  chair.rotation.y = -0.5;
  scene.add(chair);
  for (const [w, h, d, x, y, z, tilt] of [[0.86, 0.26, 0.82, 0, 0.36, 0, 0], [0.86, 0.86, 0.22, 0, 0.8, -0.36, -0.13], [0.2, 0.42, 0.82, -0.47, 0.52, 0, 0], [0.2, 0.42, 0.82, 0.47, 0.52, 0, 0]]) {
    const m = new THREE.Mesh(new RoundedBoxGeometry(w, h, d, 6, 0.09), velvet);
    m.position.set(x, y, z);
    m.rotation.x = tilt;
    m.castShadow = m.receiveShadow = true;
    chair.add(m);
  }
  const loaf = cat();
  loaf.position.set(0, 0.49, 0.08);
  loaf.castShadow = true;
  chair.add(loaf);
  const scope = new THREE.Group();
  scope.position.set(1.55, 1.42, -2.7);
  scope.rotation.set(0, 0.5, 0);
  scene.add(scope);
  const tube = new THREE.Group();
  tube.rotation.x = 0.55;
  scope.add(tube);
  for (const [r0, len, z, mat] of [[0.13, 0.95, -0.25, brass], [0.145, 0.07, -0.74, dark], [0.1, 0.5, 0.4, dark], [0.112, 0.05, 0.17, brass], [0.045, 0.16, 0.72, brass]]) {
    const m = new THREE.Mesh(new THREE.CylinderGeometry(r0, r0, len, 40), mat);
    m.rotation.x = Math.PI / 2;
    m.position.z = z;
    m.castShadow = true;
    tube.add(m);
  }
  for (let i = 0; i < 3; i++) {
    const a = (i / 3) * Math.PI * 2 + 0.4;
    const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.022, 0.03, 1.55, 12), oak);
    leg.position.set(Math.sin(a) * 0.28, -0.7, Math.cos(a) * 0.28);
    leg.rotation.set(-Math.cos(a) * 0.37, 0, Math.sin(a) * 0.37);
    leg.castShadow = true;
    scope.add(leg);
  }

  // ---- The archive: a small brass armillary with a warm core, the box in the
  // room that everything lives in.
  const orrery = new THREE.Group();
  orrery.position.set(0.02, 2.55, -1.15);
  scene.add(orrery);
  const hoops = [0.62, 0.8, 0.98].map((radius, i) => {
    const h = new THREE.Mesh(new THREE.TorusGeometry(radius, 0.013, 12, 128), brass);
    const bead = new THREE.Mesh(new THREE.SphereGeometry(0.045 - i * 0.006, 24, 16), new THREE.MeshBasicMaterial({ color: new THREE.Color(['#ffc163', '#5fd6c4', '#ff8c6b'][i]).multiplyScalar(1.8) }));
    bead.position.x = radius;
    h.add(bead);
    orrery.add(h);
    return h;
  });
  const core = new THREE.Mesh(new THREE.IcosahedronGeometry(0.17, 5), new THREE.ShaderMaterial({
    uniforms: { uTime: clock, uTalk: { value: 0 } },
    vertexShader: `${NOISE}uniform float uTime,uTalk;varying float vN;varying vec3 vNo,vV;void main(){vN=fbm(position*19.+uTime*.8);vec3 p=position*(1.+uTalk*.35*(noise3(position*16.+uTime*7.)-.35));vNo=normalMatrix*normal;vec4 v=modelViewMatrix*vec4(p,1.);vV=-v.xyz;gl_Position=projectionMatrix*v;}`,
    fragmentShader: 'uniform float uTalk;varying float vN;varying vec3 vNo,vV;void main(){float f=pow(1.-max(dot(normalize(vNo),normalize(vV)),0.),1.6);gl_FragColor=vec4(mix(vec3(.5,.07,.01),vec3(1.,.55,.16),smoothstep(.25,.75,vN))*(.5+f*2.2+uTalk*1.3)+vec3(1.,.8,.5)*pow(smoothstep(.5,.85,vN),2.)*(1.2+uTalk*2.),1.);}',
  }));
  orrery.add(core);
  const halo = lightPlane({ size: [2.6, 2.6], color: '#ff9c3f', gain: 0.6, clock, glsl: 'float r=length(p-.5)*2.;return .5*pow(max(0.,1.-r),2.6);' });
  halo.position.copy(orrery.position);
  scene.add(halo);

  // ---- What she says, as light: it rises from her to the core, then a card.
  const VOICE = 46;
  const voice = scatter(new THREE.CapsuleGeometry(0.0055, 1, 4, 10), new THREE.MeshBasicMaterial({ color: new THREE.Color('#ffc870').multiplyScalar(2.6), transparent: true }), VOICE, () => {});
  scene.add(voice);
  const bar = new THREE.Object3D();
  const curveOf = new THREE.CatmullRomCurve3([[-0.1, 1.26, 0.34], [-0.36, 1.33, 0.52], [-0.52, 1.62, 0.42], [-0.34, 2.05, -0.2], [0.0, 2.5, -1.0]].map((p) => new THREE.Vector3(...p)));

  const card = cardMaker({ palette: PALETTE, sky: SKY, glass: '#2a1609', edge: '#ffc074', gain: 1.0, edgeGain: 1.25, alpha: 0.84, reflect: 0.7, clock });
  const task = card('task', { width: 0.54, props: { title: 'Fix the garden gate', status: 'New, from your voice', items: ['Buy two hinges', 'Ask Theo for the drill', 'Paint it green'], done: 0 } });
  scene.add(task);
  const archive = [['photo', { scene: 'snow', caption: 'Snow day' }], ['voice', { title: 'Recipe, by heart' }], ['photo', { scene: 'garden', caption: 'First roses' }], ['person', {}], ['summary', { title: 'Your week', lines: ['Four walks, two calls.', 'The gate still squeaks.', 'Rosa comes on Thursday.'] }], ['photo', { scene: 'cake', caption: 'Eighty!' }], ['habit', {}], ['time', {}], ['photo', { scene: 'sunset' }], ['goal', {}]].map(([kind, props], i) => {
    const m = card(kind, { width: { photo: 0.52, person: 0.44, goal: 0.34, habit: 0.4 }[kind] ?? 0.5, props });
    scene.add(m);
    return { m, i };
  });

  const granny = createGranny({ hands: { r: 'open', l: 'open' } });
  scene.add(granny.root);

  // ---- Light: a lamp, the last of the sun, the core.
  const lamp = new THREE.SpotLight('#ffd0a0', 40, 9, 0.62, 0.8);
  lamp.position.set(-2.0, 2.5, 2.5);
  lamp.target.position.set(0, 1, 0);
  lamp.castShadow = true;
  lamp.shadow.mapSize.set(2048, 2048);
  lamp.shadow.bias = -0.0005;
  lamp.shadow.normalBias = 0.012;
  const bulb = new THREE.PointLight('#ff9a42', 4.5, 5);
  bulb.position.set(-1.48, 1.22, 0.16);
  const dusk = new THREE.DirectionalLight('#ff7a55', 2.2);
  dusk.position.set(1.5, 2.2, -6);
  const ember = new THREE.PointLight('#ffb765', 5, 5);
  ember.position.copy(orrery.position);
  const fill = new THREE.PointLight('#5fb4e0', 9, 7);
  fill.position.set(2.6, 1.7, 2.6);
  scene.add(lamp, lamp.target, bulb, dusk, ember, fill, new THREE.AmbientLight('#3d3a5c', 1.2));
  for (let i = 0; i < 4; i++) {
    const beam = lightPlane({ size: [1.5, 7], color: '#ff8a4a', gain: 0.7, clock, glsl: 'float x=abs(p.x-.5)*2.;return .11*pow(1.-x,1.5)*smoothstep(0.,.25,p.y)*smoothstep(1.,.7,p.y)*(.5+.6*noise3(vec3(p.x*6.,p.y*2.,uTime*.2)));' });
    beam.position.set(-1.7 + i * 1.15, 1.6, -2.2);
    beam.rotation.set(-0.95, 0, 0.1 * (i - 1.5));
    scene.add(beam);
  }
  scene.add(motes({ count: 420, box: [[-3.2, 0.1, -4], [3.2, 4, 3.5]], color: '#ffc988', size: 0.013, gain: 1.7, clock, seed: 8 }));

  const gate = createGate({ radius: 1.24, position: [0, 2.35, FRONT], color: '#5fe0c8', clock, frame: frame(1.24, 0.045) });
  scene.add(gate.group);

  const path = cameraPath([
    [-1.9, 3.1, 1.15, 4.6, 0.6, 1.25, 0, 40, 0],
    [0, 2.35, 1.12, 3.3, 0.3, 1.25, 0, 40, 0],
    [2.0, 0.42, 1.3, 2.5, 0.0, 1.36, 0, 40, 0],
    [3.8, -0.12, 1.36, 2.55, 0.15, 1.3, 0, 40, 0.01],
    [5.05, -0.85, 1.75, 1.2, -0.05, 1.9, -2.2, 50, 0.04],
    [6.2, -0.45, 2.3, -1.0, 0, 2.35, -8, 54, 0.02],
    [7.5, 0, 2.35, FRONT + 0.1, 0, 2.35, -16, 58, 0],
  ], { shake: 0.004 });

  const [hand, other, p, start, end] = Array.from({ length: 5 }, () => new THREE.Vector3());
  return {
    name: 'Observatory',
    note: 'Say it once. It stays with you.',
    scene,
    look: { exposure: 1.04, saturation: 0.96, contrast: 0.3, bloom: 0.24, bloomRadius: 0.7, threshold: 1.0, vignette: 0.36, blur: 1 },
    hero: 3.3,
    target: () => new THREE.Vector3(0, 1.2, 0),
    aim: path,
    focus: (t, camera) => lerp(camera.position.distanceTo(p.set(0, 1.3, 0.08)), 12, smooth(4.7, 5.6, t)),
    update(t, ambient) {
      clock.value = ambient;
      hoops.forEach((h, i) => h.rotation.set(ambient * (0.32 - i * 0.07) + i, ambient * (0.21 + i * 0.05) + i * 1.3, 0));
      halo.quaternion.set(0, 0, 0, 1);
      // She speaks from 0.7 to 2.7; the words arrive and become the task.
      const talk = smooth(0.6, 0.9, t) * smooth(3.0, 2.6, t);
      core.material.uniforms.uTalk.value = smooth(1.3, 1.8, t) * smooth(3.4, 2.8, t);
      for (let i = 0; i < VOICE; i++) {
        const k = i / (VOICE - 1);
        curveOf.getPoint(k, bar.position);
        const wave = Math.abs(Math.sin(k * 30 - ambient * 9) * Math.sin(k * 11 - ambient * 4.3)) * Math.sin(Math.PI * Math.min(1, k * 1.15 + 0.08));
        const here = smooth(k * 1.0 + 0.5, k * 1.0 + 0.8, t) * smooth(k * 1.0 + 3.0, k * 1.0 + 2.5, t);
        bar.scale.set(1, Math.max(0.0001, (0.016 + wave * 0.17) * here), 1);
        if (here < 0.01) bar.scale.setScalar(0.0001);
        bar.updateMatrix();
        voice.setMatrixAt(i, bar.matrix);
      }
      voice.instanceMatrix.needsUpdate = true;
      const made = smooth(2.5, 3.5, t);
      start.copy(orrery.position);
      end.set(0.33, 1.02 + Math.sin(ambient * 1.2) * 0.012, 0.52);
      task.position.lerpVectors(start, end, made);
      task.position.y += Math.sin(made * Math.PI) * 0.25;
      task.rotation.set(0, lerp(2.6, -0.3, made), 0);
      task.scale.setScalar(Math.max(0.001, made));
      task.fade = made;
      task.lit = Math.exp(-Math.max(0, t - 3.2) * 1.5) * made * 1.2;
      for (const { m, i } of archive) {
        // The archive circles the core on two slow orbits.
        const a = (i / archive.length) * Math.PI * 2 + ambient * 0.16;
        const ringR = i % 2 ? 1.75 : 1.45;
        m.position.set(Math.cos(a) * ringR, 2.62 + Math.sin(a * 2 + i) * 0.16 + (i % 2) * 0.3, -1.2 + Math.sin(a) * ringR * 0.62);
        m.rotation.set(0.1, Math.cos(a) * -0.5, 0);
      }
      const up = smooth(2.5, 3.3, t);
      // She talks with her hands: they open and close, never quite together.
      const beat = Math.sin(ambient * 3.1) * talk;
      const after = Math.sin(ambient * 3.1 - 1.1) * talk;
      const calm = Math.sin(ambient * 1.5) * 0.014;
      other.set(lerp(-0.2, -0.27, up) - after * 0.045, lerp(0.99, 0.84, up) + beat * 0.055 + calm, lerp(0.29, 0.24, up) + after * 0.025);
      hand.set(lerp(0.2, 0.28, up) + beat * 0.04, lerp(0.86, 0.8, up) + after * 0.05 - calm, lerp(0.27, 0.35, up));
      granny.pose({
        time: ambient, left: hand, right: other,
        leftHand: { palm: [-0.35, 0.9, 0.2], along: [0.35, 0.3, 0.9] },
        rightHand: { palm: [0.3, 0.75, 0.5], along: [-0.25 - after * 0.35, 0.5 + beat * 0.35, 0.8] },
        look: [lerp(-0.45, 0.62, smooth(2.6, 3.1, t)), lerp(1.6, 1.28, up), 1.6], tilt: -0.05 + 0.03 * Math.sin(ambient * 3) * talk, wind: 0.002,
      });
      granny.root.rotation.y = 0.02;
      gate.update(t, WORLD_SECONDS);
    },
  };
}
