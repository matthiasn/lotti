// World 2. Deep space: she surfs the year on a disc of light, months going by
// as rings. The idea: Lotti's time tunnel, your whole year in one ride.
import * as THREE from 'three';
import { cardMaker, PHOTOS } from '../core/cards.js';
import { createGranny } from '../core/granny.js';
import { addSky, cameraPath, createGate, lightPlane, motes, scatter, softbox } from '../core/kit.js';
import { WORLD_SECONDS } from '../core/timeline.js';
import { NOISE, lerp, rng, smooth } from '../core/util.js';

const SKY = /* glsl */ `
vec3 sky(vec3 d){
  vec3 p=d*2.1;
  float n=fbm(p*1.6+vec3(3.,1.,0.)),m=fbm(p*2.7+n*2.4+7.);
  vec3 c=vec3(.004,.007,.020);
  c+=vec3(.05,.16,.42)*pow(m,3.4)*1.1+vec3(.62,.16,.10)*pow(n*m*1.7,4.2)*1.3+vec3(.10,.42,.50)*pow(max(0.,1.-abs(d.y*1.8+n-.6)),5.)*.34;
  // The planet she is heading past, lit from one side.
  vec3 at=normalize(vec3(-.58,.24,-.78));float q=dot(d,at),R=.952;
  if(q>R){
    vec3 u=normalize(cross(at,vec3(0,1,0))),v=cross(u,at);
    vec2 s=vec2(dot(d,u),dot(d,v))/sqrt(1.-R*R);float z=sqrt(max(0.,1.-dot(s,s)));
    vec3 nn=vec3(s,z);float l=max(dot(nn,normalize(vec3(-.8,.45,.25))),0.);
    float band=fbm(vec3(s.y*7.+fbm(vec3(s*3.,1.))*1.6,s.x*.8,2.));
    c=mix(vec3(.12,.34,.50),vec3(.95,.62,.42),band)*l*.42+vec3(.2,.7,1.)*pow(1.-z,3.)*(.05+l*.8);
  }else{
    c+=vec3(.2,.6,1.)*exp(-(R-q)*85.)*.18;
    vec3 g=floor(d*170.);float h=hash31(g);
    if(h>.9972){vec3 f=fract(d*170.)-.5;c+=mix(vec3(.6,.8,1.),vec3(1.,.8,.6),hash31(g+3.))*smoothstep(.42,0.,length(f))*(h-.9972)*900.;}
  }
  return c;
}`;
const PALETTE = { ink: '#eefaff', muted: '#8fb4c9', soft: 'rgba(110,225,255,.18)', accent: '#6fe3ff', accent2: '#ff9a5c', accent3: '#9d8cff', agent: '#c4a8ff', onAccent: '#04202c' };
const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const STEP = 4.6;
const SPEED = 3.9;
const GATE_Z = -46;

function monthLabel(name) {
  const c = document.createElement('canvas');
  c.width = 768;
  c.height = 160;
  const g = c.getContext('2d');
  g.font = '700 112px Inter, system-ui, sans-serif';
  g.textAlign = 'center';
  g.shadowColor = '#4fd8ff';
  g.shadowBlur = 26;
  g.fillStyle = '#eafcff';
  g.fillText(name, 384, 118);
  const map = new THREE.CanvasTexture(c);
  map.colorSpace = THREE.SRGBColorSpace;
  const m = new THREE.Mesh(new THREE.PlaneGeometry(1.7, 0.354), new THREE.MeshBasicMaterial({ map, transparent: true, depthWrite: false, side: THREE.DoubleSide, color: new THREE.Color(1.1, 1.1, 1.1) }));
  m.renderOrder = 2;
  return m;
}

export function createTimeTunnel({ renderer }) {
  const clock = { value: 0 };
  const scene = new THREE.Scene();
  addSky(scene, renderer, SKY, clock, { intensity: 0.7, lights: [softbox('#6fdcff', 5, [-7, 3, 2], [3, 9]), softbox('#ff9a5c', 6, [7, 1, -4], [2.5, 8]), softbox('#dff4ff', 3, [2, 7, 7], [6, 3])] });

  const rings = [];
  const ringGlass = new THREE.MeshPhysicalMaterial({ color: '#0b1a2a', metalness: 0.9, roughness: 0.16, clearcoat: 1, envMapIntensity: 2.2 });
  const [cyan, amber] = [new THREE.Color('#58dcff'), new THREE.Color('#ff8a3c')];
  for (let i = 0; i < 16; i++) {
    const z = 12 - i * STEP;
    const g = new THREE.Group();
    g.position.set(0, 1.25, z);
    const body = new THREE.Mesh(new THREE.TorusGeometry(3.35, 0.075, 16, 128), ringGlass);
    const hot = new THREE.MeshBasicMaterial({ color: cyan });
    const line = new THREE.Mesh(new THREE.TorusGeometry(3.25, 0.016, 8, 160), hot);
    const thin = new THREE.Mesh(new THREE.TorusGeometry(3.62, 0.006, 6, 160, Math.PI * 1.35), hot);
    g.add(body, line, thin);
    // One tick for every day of the month.
    const ticks = scatter(new THREE.BoxGeometry(0.014, 0.11, 0.014), hot, 31, (k, o) => {
      const a = (k / 31) * Math.PI * 2;
      const long = k % 7 ? 1 : 1.9;
      o.position.set(Math.cos(a) * (3.1 - 0.05 * long), Math.sin(a) * (3.1 - 0.05 * long), 0);
      o.rotation.z = a - Math.PI / 2;
      o.scale.y = long;
    });
    g.add(ticks);
    const label = monthLabel(MONTHS[(((i + 10) % 12) + 12) % 12]);
    label.position.set(0, 2.62, 0.05);
    g.add(label);
    scene.add(g);
    rings.push({ g, hot, ticks, thin, z });
  }

  // Streams of the year's data along the walls: bright packets on fine wires.
  const r = rng(21);
  const wires = scatter(
    new THREE.CylinderGeometry(1, 1, 80, 5, 1, true).rotateX(Math.PI / 2),
    new THREE.ShaderMaterial({
      uniforms: { uTime: clock }, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
      vertexShader: 'varying float vZ,vI;void main(){vec4 w=instanceMatrix*vec4(position,1.);vZ=w.z;vI=instanceMatrix[3].x*3.1+instanceMatrix[3].y*5.7;gl_Position=projectionMatrix*viewMatrix*w;}',
      fragmentShader: `${NOISE}uniform float uTime;varying float vZ,vI;void main(){float s=.5+hash11(floor(vI*9.))*1.3;float k=fract(vZ*.055*s-uTime*s*.55+hash11(vI));
        float p=pow(k,18.)*4.+.05;vec3 c=mix(vec3(.16,.72,1.),vec3(1.,.42,.12),step(.72,hash11(floor(vI*7.)+2.)));gl_FragColor=vec4(c*p,.85);}`,
    }),
    120,
    (i, o) => {
      const a = r() * Math.PI * 2;
      const d = 3.5 + r() * 0.75;
      o.position.set(Math.cos(a) * d, 1.25 + Math.sin(a) * d, -20);
      o.scale.set(0.006 + r() * 0.006, 0.006 + r() * 0.006, 1);
    },
  );
  wires.renderOrder = 2;
  scene.add(wires);
  scene.add(motes({ count: 1500, box: [[-5, -3, -52], [5, 5.5, 16]], color: '#8fe6ff', color2: '#ffb27a', size: 0.022, gain: 2.4, clock, seed: 4, flow: 2.2 }));
  for (let i = 0; i < 13; i++) {
    const fog = lightPlane({ size: [13, 10], color: i % 3 ? '#1b5f96' : '#a3431c', gain: 1, clock, glsl: `vec2 c=p-.5;float r=length(c)*2.;return .2*smoothstep(1.,.25,r)*smoothstep(.08,.55,r)*pow(fbm(vec3(p*3.4+${(i * 1.7).toFixed(1)},uTime*.12)),1.8)*2.1;` });
    fog.position.set(0, 1.25, 8 - i * 4.4);
    scene.add(fog);
  }

  const card = cardMaker({ palette: PALETTE, sky: SKY, glass: '#0a2236', edge: '#63ddff', gain: 1.05, edgeGain: 1.5, alpha: 0.5, reflect: 1.4, clock });
  const captions = { sunset: 'Last evening at sea', mountains: 'The long climb', pond: 'Ducks again', cake: 'Eighty!', garden: 'First roses', snow: 'Snow day' };
  const TITLES = [['task', { title: 'Knitting club site', status: 'Done', items: ['Sign-up form', 'Photos page', 'Thank-you note'], done: 3 }], ['goal', {}], ['voice', { title: 'Idea on the bus' }], ['person', {}], ['time', {}], ['habit', {}], ['summary', { title: 'March in short', lines: ['12 walks, 3 new recipes.', 'The club site went live.', 'You saw Rosa twice.'] }]];
  const memories = Array.from({ length: 44 }, (_, i) => {
    const photo = i % 2 === 0;
    const scenePick = PHOTOS[(i / 2) % PHOTOS.length | 0];
    const [kind, props] = photo ? ['photo', { scene: scenePick, caption: captions[scenePick] }] : TITLES[((i - 1) / 2) % TITLES.length | 0];
    const m = card(kind, { width: photo ? 1.05 : kind === 'goal' || kind === 'habit' ? 0.8 : 1.05, props });
    const a = i * 2.4 + 0.5;
    const d = 2.15 + (i % 3) * 0.28;
    const home = new THREE.Vector3(Math.cos(a) * d, 1.25 + Math.sin(a) * d * 0.86, 9 - i * 1.22);
    m.position.copy(home);
    m.rotation.set(Math.sin(a) * 0.35, -Math.cos(a) * 0.75, 0);
    scene.add(m);
    return { m, home, i };
  });

  // ---- Her, on her disc.
  const rider = new THREE.Group();
  scene.add(rider);
  const granny = createGranny({ hands: { r: 'open', l: 'point' } });
  rider.add(granny.root);
  const disc = new THREE.Mesh(new THREE.CylinderGeometry(0.46, 0.38, 0.05, 72), ringGlass);
  disc.position.y = -0.055;
  const glowRing = new THREE.Mesh(new THREE.TorusGeometry(0.46, 0.012, 10, 96), new THREE.MeshBasicMaterial({ color: new THREE.Color('#5fe4ff').multiplyScalar(4) }));
  glowRing.rotation.x = Math.PI / 2;
  glowRing.position.y = -0.05;
  const wash = lightPlane({ size: [2.2, 2.2], color: '#48ccff', gain: 0.7, clock, glsl: 'float r=length(p-.5)*2.;return .75*pow(max(0.,1.-r),2.4);' });
  wash.rotation.x = -Math.PI / 2;
  wash.position.y = -0.12;
  // The light she leaves behind.
  const wake = lightPlane({ size: [0.95, 7], color: '#59d8ff', gain: 2.2, clock, glsl: 'float x=abs(p.x-.5)*2.;float w=.25+.75*p.y;return .5*pow(max(0.,1.-x/w),2.)*pow(p.y,1.4)*(.5+.7*noise3(vec3(p.x*16.,p.y*6.+uTime*7.,1.)));' });
  wake.rotation.x = Math.PI / 2;
  wake.position.set(0, -0.06, 3.5);
  rider.add(disc, glowRing, wash, wake);

  const key = new THREE.SpotLight('#d8f0ff', 17, 9, 0.55, 0.7);
  key.castShadow = true;
  key.shadow.mapSize.set(1024, 1024);
  key.shadow.bias = -0.0006;
  key.shadow.normalBias = 0.01;
  const warm = new THREE.PointLight('#ff7a2c', 13, 7);
  const cool = new THREE.PointLight('#3fc6ff', 9, 7);
  key.position.set(1.5, 2.7, 2.6);
  warm.position.set(-1.5, 1.4, -1.3);
  cool.position.set(1.4, 0.2, -1.0);
  key.target.position.set(0, 1, 0);
  rider.add(key, key.target, warm, cool, new THREE.AmbientLight('#24405c', 0.9));

  const gate = createGate({ radius: 1.7, position: [0, 1.25, GATE_Z], color: '#ff9a4a', clock });
  scene.add(gate.group);

  const z = (t) => 4 - (t + 1.9) * SPEED;
  // Keys follow her until she waves us on; then we take the lead.
  const lead = smooth.bind(null, 4.7, 7.5);
  const path = cameraPath(
    [
      [-1.9, -0.9, 1.7, 6.4, 0, 1.1, -3, 58, 0.18],
      [0, -1.25, 1.62, 3.1, 0.1, 1.15, -1.2, 54, 0.12],
      [1.7, 0.15, 0.95, 2.45, 0, 1.12, 0, 46, -0.04],
      [3.3, 1.12, 1.28, 1.42, 0.0, 1.2, -0.05, 44, -0.1],
      [4.6, 1.0, 1.5, 0.7, -0.12, 1.24, -2.2, 54, -0.12],
      [5.9, 0.45, 1.45, -5.2, 0, 1.25, -14, 66, 0.1],
      [7.5, 0, 1.25, GATE_Z + 0.1 - z(7.5), 0, 1.25, GATE_Z - 12 - z(7.5), 62, 0],
    ],
    { offset: (t) => [0, 0, z(t)], shake: 0.012 },
  );

  const [hand, other, eyes] = [new THREE.Vector3(), new THREE.Vector3(), new THREE.Vector3()];
  return {
    name: 'Deep space',
    note: 'Ride through your year',
    scene,
    look: { exposure: 1.06, saturation: 1.05, contrast: 0.35, bloom: 0.32, bloomRadius: 0.62, threshold: 0.9, vignette: 0.34, blur: 0.75 },
    hero: 3.1,
    target: (t) => new THREE.Vector3(0, 1.15, z(t)),
    aim: path,
    focus: (t, camera) => lerp(camera.position.distanceTo(eyes.set(0, 1.25, z(t))), 7, lead(t)),
    update(t, ambient) {
      clock.value = ambient;
      const at = z(t);
      const sway = Math.sin(ambient * 1.25);
      rider.position.set(sway * 0.09, Math.sin(ambient * 1.9) * 0.035, at);
      rider.rotation.set(0, 0, -sway * 0.07);
      // She rides side on, like a surfer, and leans into it.
      granny.root.rotation.set(0.0, 0.62, 0.05);
      for (const ring of rings) {
        const near = Math.exp(-((ring.z - at) ** 2) * 0.22);
        ring.hot.color.lerpColors(cyan, amber, near).multiplyScalar(1.1 + near * 2.6);
        ring.ticks.rotation.z = ambient * 0.12 + ring.z;
        ring.thin.rotation.z = -ambient * 0.35 + ring.z;
        ring.g.scale.setScalar(1 + near * 0.045);
      }
      for (const { m, home, i } of memories) {
        const d = home.z - at;
        // Each memory leans in as she passes it.
        const near = Math.exp(-((d + 0.4) ** 2) * 0.5);
        m.position.set(lerp(home.x, home.x * 0.72, near), lerp(home.y, 1.25 + (home.y - 1.25) * 0.8, near) + Math.sin(ambient + i) * 0.04, home.z);
        m.lit = near * 0.8;
      }
      // One arm balances against the board, the other follows what flies past.
      const point = Math.sin(ambient * 1.6);
      hand.set(0.36 + point * 0.03, 1.12 + point * 0.09, 0.24 - point * 0.03);
      other.set(-0.41, 0.98 + Math.sin(ambient * 1.25 + 0.5) * 0.11, 0.1 + Math.cos(ambient * 1.25) * 0.05);
      const seen = smooth(1.3, 2.2, t) * (1 - smooth(4.2, 4.7, t));
      granny.pose({
        time: ambient, left: hand, right: other,
        leftHand: { palm: [-0.3, -0.7, 0.6], along: [0.5, 0.25 + point * 0.4, 0.9] },
        rightHand: { palm: [0, -1, 0.25], along: [-1, 0.15 + Math.sin(ambient * 1.25) * 0.4, 0.15] },
        look: [lerp(-1.6, 0.55, seen), lerp(1.4, 1.3, seen), 3], tilt: 0.05, wind: 0.02, float: 0.0,
      });
      gate.update(t, WORLD_SECONDS);
    },
  };
}
