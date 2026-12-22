// World 4. The living deep: she drifts among memories that breathe. She
// touches one and light runs to everything it belongs to. The idea: Lotti
// sees how the pieces of a life connect.
import * as THREE from 'three';
import { cardMaker } from '../core/cards.js';
import { createGranny } from '../core/granny.js';
import { addSky, cameraPath, createGate, lightPlane, motes, scatter, softbox } from '../core/kit.js';
import { WORLD_SECONDS } from '../core/timeline.js';
import { NOISE, lerp, lerp3, rng, smooth } from '../core/util.js';

const SKY = /* glsl */ `
vec3 sky(vec3 d){
  float up=d.y*.5+.5;
  vec3 c=mix(vec3(.004,.012,.030),vec3(.004,.055,.075),pow(up,2.2));
  float n=fbm(d*2.6+vec3(0.,2.,5.));
  c+=vec3(.20,.04,.30)*pow(n,3.)*1.0+vec3(.0,.22,.20)*pow(fbm(d*3.8+9.),4.)*1.6;
  // The surface, far above, still lets some light down.
  c+=vec3(.05,.30,.30)*pow(max(d.y,0.),5.)*(.5+.8*noise3(vec3(d.xz*9.,1.)));
  return c;
}`;
const PALETTE = { ink: '#effff8', muted: '#8fc9bd', soft: 'rgba(120,255,214,.18)', accent: '#6dffd0', accent2: '#ffd27a', accent3: '#ff8fd0', agent: '#c9a2ff', onAccent: '#04251d' };
const TOUCH = 2.35; // the second her finger lands

export function createLivingDeep({ renderer }) {
  const clock = { value: 0 };
  const pulse = { value: -1 }; // seconds since the touch, for everything that lights up
  const origin = { value: new THREE.Vector3(0.46, 1.5, 0.42) };
  const scene = new THREE.Scene();
  scene.fog = new THREE.FogExp2('#04161f', 0.052);
  addSky(scene, renderer, SKY, clock, { intensity: 0.8, lights: [softbox('#3dffd0', 3, [-5, 6, 3], [4, 4]), softbox('#ff6fc8', 3.4, [6, -1, -4], [2.5, 7]), softbox('#a9fff0', 2.4, [2, 6, 6], [5, 3])] });
  const r = rng(77);
  const WAVE = /* glsl */ `uniform float uPulse;uniform vec3 uOrigin;
    float wave(vec3 w){if(uPulse<0.)return 0.;float d=length(w-uOrigin),R=uPulse*4.6;return smoothstep(1.3,0.,abs(d-R))*exp(-uPulse*.3)*.55+smoothstep(0.,2.5,R-d)*.16;}`;
  const shared = { uTime: clock, uPulse: pulse, uOrigin: origin };

  // ---- The sea floor and its walls: veined, breathing, not a tunnel but a
  // hollow that opens towards the light.
  const reef = new THREE.PlaneGeometry(40, 46, 220, 240).rotateX(-Math.PI / 2);
  const height = (x, z) => {
    const side = Math.max(0, Math.abs(x + Math.sin(z * 0.23) * 1.3) - 2.0);
    return -1.1 + 0.34 * side ** 1.45 + 0.34 * Math.sin(x * 0.9 + z * 0.55) * Math.sin(z * 0.7 - x * 0.35) + 0.12 * Math.sin(x * 2.7 + z * 1.9);
  };
  {
    const p = reef.attributes.position;
    for (let i = 0; i < p.count; i++) {
      p.setZ(i, p.getZ(i) - 9);
      p.setY(i, height(p.getX(i), p.getZ(i)));
    }
    reef.computeVertexNormals();
  }
  const FOG = 'float fg=1.-exp(-pow(length(cameraPosition-vW)*.052,2.));';
  const ground = new THREE.Mesh(
    reef,
    new THREE.ShaderMaterial({
      uniforms: shared,
      vertexShader: 'varying vec3 vW,vN;void main(){vW=(modelMatrix*vec4(position,1.)).xyz;vN=normal;gl_Position=projectionMatrix*viewMatrix*vec4(vW,1.);}',
      fragmentShader: `${NOISE}${WAVE}uniform float uTime;varying vec3 vW,vN;
        vec2 cell(vec2 p){vec2 g=floor(p),f=fract(p);float a=9.,b=9.;for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){vec2 o=vec2(x,y);vec2 h=vec2(hash21(g+o),hash21(g+o+31.));float d=length(o+h-f);if(d<a){b=a;a=d;}else b=min(b,d);}return vec2(a,b);}
        void main(){
          vec2 q=vW.xz+vec2(noise3(vW*1.7),noise3(vW*1.7+9.))*.75;
          vec2 c=cell(q*1.15),e=cell(q*3.6+4.);
          float vein=smoothstep(.14,.0,c.y-c.x),fine=smoothstep(.10,0.,e.y-e.x);
          float n=fbm(vW*2.3);
          vec3 N=normalize(vN+vec3(noise3(vW*9.)-.5,0.,noise3(vW*9.+5.)-.5)*.7);
          vec3 col=mix(vec3(.004,.022,.030),vec3(.020,.075,.080),n)*(.4+.9*max(N.y,0.));
          float run=.35+.65*smoothstep(.55,1.,sin(uTime*1.1-length(vW.xz)*1.4+n*6.)*.5+.5);
          vec3 hue=mix(vec3(.05,.95,.72),vec3(.75,.18,.95),smoothstep(.35,.7,fbm(vW*.33+3.)));
          float w=wave(vW);
          col+=hue*(vein*.55*run+fine*.10)*(1.+w*7.);
          col+=hue*pow(smoothstep(.28,0.,e.x),3.)*(.5+w*3.)*step(.6,hash21(floor(q*3.6+4.)));
          col+=vec3(.3,1.,.85)*w*.05;
          ${FOG}gl_FragColor=vec4(mix(col,vec3(.004,.030,.042),fg),1.);}`,
    }),
  );
  scene.add(ground);

  // ---- Fronds: thousands of them, each with a lantern at its tip.
  const spots = Array.from({ length: 2600 }, () => {
    const z = 9 - r() * 34;
    const side = r() < 0.5 ? -1 : 1;
    const x = side * (1.7 + r() * r() * 7) - Math.sin(z * 0.23) * 1.3;
    return { x, z, y: height(x, z), h: 0.35 + r() * r() * 1.7, a: r() * 6.3, hue: r() };
  });
  const SWAY = /* glsl */ `uniform float uTime;vec3 bend(vec3 p,float k,mat4 m){float s=m[3].x*1.3+m[3].z*.9;float h=length(m[1].xyz);p.x+=(sin(uTime*.9+s)*.22+sin(uTime*1.7+s*2.)*.05)*k*k*h;p.z+=cos(uTime*.7+s*1.4)*.2*k*k*h;return p;}`;
  const frondGeo = new THREE.CylinderGeometry(0.004, 0.02, 1, 5, 9, true).translate(0, 0.5, 0);
  const place = (i, o) => {
    const s = spots[i];
    o.position.set(s.x, s.y - 0.04, s.z);
    o.rotation.set(0, s.a, 0);
    o.scale.set(1, s.h, 1);
    return new THREE.Color().setHSL(s.hue < 0.62 ? 0.42 + s.hue * 0.12 : 0.8 + (s.hue - 0.62) * 0.3, 0.95, 0.6);
  };
  const fronds = scatter(frondGeo, new THREE.ShaderMaterial({
    uniforms: shared, side: THREE.DoubleSide,
    vertexShader: `${SWAY}varying vec3 vW,vC;varying float vK;void main(){vK=position.y;vC=instanceColor;vec4 w=instanceMatrix*vec4(position,1.);w.xyz=bend(w.xyz,vK,instanceMatrix);vW=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;}`,
    fragmentShader: `${WAVE}varying vec3 vW,vC;varying float vK;void main(){vec3 c=vC*(.03+pow(vK,3.)*.55)*(1.+wave(vW)*3.5);${FOG}gl_FragColor=vec4(mix(c,vec3(.004,.030,.042),fg),1.);}`,
  }), spots.length, place);
  const tips = scatter(new THREE.IcosahedronGeometry(0.021, 1), new THREE.ShaderMaterial({
    uniforms: shared,
    vertexShader: `${SWAY}varying vec3 vW,vC;varying float vR;void main(){vC=instanceColor;vec3 b=(instanceMatrix*vec4(0.,1.,0.,1.)).xyz;b=bend(b,1.,instanceMatrix);vR=fract(instanceMatrix[3].x*7.3);vW=b+position*(.7+vR);gl_Position=projectionMatrix*viewMatrix*vec4(vW,1.);}`,
    fragmentShader: `${WAVE}uniform float uTime;varying vec3 vW,vC;varying float vR;void main(){float b=.5+.5*sin(uTime*(1.+vR)+vR*40.);vec3 c=vC*(.4+b*1.1)*(1.+wave(vW)*3.);${FOG}gl_FragColor=vec4(c*(1.-fg*.9),1.);}`,
  }), spots.length, place);
  scene.add(fronds, tips);

  // ---- Jellyfish, slow as thought.
  const bell = new THREE.SphereGeometry(1, 72, 40, 0, Math.PI * 2, 0, Math.PI * 0.56);
  const jellies = Array.from({ length: 11 }, (_, i) => {
    const g = new THREE.Group();
    const hue = new THREE.Color(['#4dffd2', '#ff7fd6', '#8f9bff', '#ff9a4d'][i % 4]);
    const u = { ...shared, uHue: { value: hue }, uSeed: { value: i * 1.7 } };
    const JELLY = 'uniform float uTime,uSeed;float beat(){float s=fract(uTime*.42+uSeed);return smoothstep(0.,.25,s)*smoothstep(1.,.3,s);}';
    const cap = new THREE.Mesh(bell, new THREE.ShaderMaterial({
      uniforms: u, transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending,
      vertexShader: `${JELLY}varying vec3 vN,vV,vW,vP;void main(){float b=beat();vec3 p=position;float low=smoothstep(.6,-.2,p.y);float a=atan(p.z,p.x);p.xz*=1.-b*.26*low+.03*sin(a*12.)*low;p.y*=.78+b*.16;vP=position;vec4 w=modelMatrix*vec4(p,1.);vW=w.xyz;vN=normalize(mat3(modelMatrix)*normal);vV=cameraPosition-w.xyz;gl_Position=projectionMatrix*viewMatrix*w;}`,
      fragmentShader: `${WAVE}uniform vec3 uHue;varying vec3 vN,vV,vW,vP;void main(){float f=pow(1.-abs(dot(normalize(vN),normalize(vV))),2.2);float a=atan(vP.z,vP.x);float ribs=pow(abs(sin(a*8.)),14.)*smoothstep(1.,.2,vP.y);float rim=smoothstep(-.02,-.17,vP.y);
        gl_FragColor=vec4(uHue*(f*.62+ribs*.22+rim*.55+.03)*(1.+wave(vW)*1.6),.75);}`,
    }));
    g.add(cap);
    const heart = new THREE.Mesh(new THREE.SphereGeometry(0.3, 24, 16), new THREE.MeshBasicMaterial({ color: hue.clone().multiplyScalar(0.7), transparent: true, opacity: 0.35, blending: THREE.AdditiveBlending, depthWrite: false }));
    heart.scale.y = 0.6;
    heart.position.y = 0.3;
    g.add(heart);
    const arms = scatter(new THREE.CylinderGeometry(0.012, 0.004, 1, 5, 24, true).translate(0, -0.5, 0), new THREE.ShaderMaterial({
      uniforms: u, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide,
      vertexShader: `${JELLY}varying float vK;void main(){vK=-position.y;vec4 p=instanceMatrix*vec4(position,1.);float s=instanceMatrix[3].x*5.+uSeed;p.x+=sin(uTime*1.3-vK*5.+s)*.22*vK;p.z+=cos(uTime*1.1-vK*4.+s*1.7)*.22*vK;p.xz*=1.-beat()*.2;gl_Position=projectionMatrix*modelViewMatrix*p;}`,
      fragmentShader: 'uniform vec3 uHue;varying float vK;void main(){gl_FragColor=vec4(uHue*.5,pow(max(0.,1.-vK),1.3)*.6);}',
    }), 26, (k, o) => {
      const a = (k / 26) * Math.PI * 2;
      const d = k % 3 ? 0.9 : 0.3;
      o.position.set(Math.cos(a) * d, -0.08, Math.sin(a) * d);
      o.scale.set(k % 3 ? 1 : 4, 1.6 + r() * 1.8, k % 3 ? 1 : 4);
    });
    g.add(arms);
    g.traverse((m) => (m.renderOrder = 2));
    const s = [0.34, 0.5, 0.3, 0.75, 0.42, 0.6, 0.36, 0.9, 0.5, 0.45, 0.7][i];
    g.scale.setScalar(s);
    const home = [[-1.75, 2.35, -0.9], [1.95, 2.75, -2.4], [-2.6, 1.3, 1.6], [-1.3, 3.6, -5.2], [2.5, 1.35, 0.6], [3.2, 3.2, -6.5], [-3.4, 2.2, -4.4], [0.9, 4.4, -9], [-1.9, 2.0, 4.6], [1.9, 3.1, 4.2], [-3.4, 4.0, -11]][i];
    scene.add(g);
    return { g, home, i };
  });

  // ---- The web: memories as nodes, and the threads between them.
  const card = cardMaker({ palette: PALETTE, sky: SKY, glass: '#05252a', edge: '#6dffd8', gain: 0.72, edgeGain: 1.3, alpha: 0.5, reflect: 1.6, clock });
  const things = [
    ['photo', { scene: 'pond', caption: 'The ducks' }, 0.44, [0.5, 1.52, 0.38]],
    ['person', {}, 0.44, [-0.72, 1.72, 0.12]],
    ['voice', { title: 'Rosa, laughing' }, 0.46, [-0.86, 1.12, 0.3]],
    ['task', { title: 'Bring bread on Thursday', status: 'With Rosa', items: ['Ask at the bakery', 'Old crusts are fine'], done: 1 }, 0.48, [0.98, 0.98, 0.0]],
    ['goal', { title: 'More time outside', share: 0.64 }, 0.36, [0.3, 2.06, -0.2]],
    ['photo', { scene: 'garden', caption: 'Her garden' }, 0.5, [-0.42, 2.26, -0.5]],
    ['habit', {}, 0.44, [1.28, 1.86, -0.6]],
    ['summary', { title: 'You are happiest', lines: ['on days you see Rosa,', 'and most of them start', 'with a walk to the pond.'] }, 0.6, [-1.35, 2.05, -0.75]],
    ['photo', { scene: 'sunset' }, 0.6, [1.5, 2.65, -1.7]],
    ['time', {}, 0.55, [-1.75, 1.05, -1.0]],
  ].map(([kind, props, width, at], i) => {
    const m = card(kind, { width, props });
    scene.add(m);
    return { m, at: new THREE.Vector3(...at), i };
  });
  const LINKS = [[0, 1], [0, 3], [0, 4], [1, 2], [1, 7], [4, 5], [4, 6], [5, 7], [6, 8], [7, 9], [3, 6], [2, 9]];
  const SEG = 40;
  const threads = LINKS.map(([a, b], i) => {
    const geo = new THREE.PlaneGeometry(1, 1, SEG, 1);
    const mat = new THREE.ShaderMaterial({
      uniforms: { ...shared, uA: { value: new THREE.Vector3() }, uB: { value: new THREE.Vector3() }, uS: { value: i * 2.3 }, uOn: { value: 0 } },
      transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide,
      vertexShader: `uniform vec3 uA,uB;uniform float uTime,uS;varying vec2 vUv;
        vec3 at(float k){vec3 p=mix(uA,uB,k);float s=sin(3.14159*k);p.y-=s*.12;p+=s*vec3(sin(uTime*.7+uS+k*4.),cos(uTime*.8+uS+k*5.),-1.2)*.05;return p;}
        void main(){vUv=uv;vec3 p=at(uv.x),q=at(uv.x+.01);vec3 side=normalize(cross(q-p,cameraPosition-p));gl_Position=projectionMatrix*viewMatrix*vec4(p+side*(uv.y-.5)*.034,1.);}`,
      fragmentShader: `uniform float uTime,uS,uOn;varying vec2 vUv;void main(){float y=abs(vUv.y-.5)*2.;float core=pow(1.-y,5.);
        float reach=smoothstep(vUv.x-.03,vUv.x+.03,uOn*1.06);float head=exp(-pow((vUv.x-uOn)*14.,2.))*step(.001,uOn)*step(uOn,.999);
        float flow=pow(fract(vUv.x*2.-uTime*.7+uS),8.);
        vec3 c=mix(vec3(.2,1.,.78),vec3(1.,.62,.9),fract(uS*.37));
        gl_FragColor=vec4(c*(core*(.07+reach*(.7+flow*1.7))+pow(1.-y,2.)*head*3.),1.);}`,
    });
    const m = new THREE.Mesh(geo, mat);
    m.frustumCulled = false;
    m.renderOrder = 2;
    scene.add(m);
    // Light travels outwards: a thread wakes when its nearer card has.
    const step = [0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 1, 2][i];
    return { mat, a, b, from: TOUCH + 0.05 + step * 0.42 };
  });
  const wakes = things.map((_, i) => (i ? Math.min(...threads.filter((l) => l.b === i).map((l) => l.from + 0.42)) : TOUCH));

  const granny = createGranny({ hands: { l: 'point' } });
  scene.add(granny.root);
  const burst = lightPlane({ size: [1.5, 1.5], color: '#7dffe0', gain: 1.2, clock, glsl: 'float r=length(p-.5)*2.;return pow(max(0.,1.-r),4.);' });
  burst.renderOrder = 4;
  scene.add(burst);

  const key = new THREE.SpotLight('#c9fff4', 17, 10, 0.6, 0.8);
  key.position.set(1.7, 3.6, 2.6);
  key.target.position.set(0, 1, 0);
  key.castShadow = true;
  key.shadow.mapSize.set(1024, 1024);
  key.shadow.bias = -0.0006;
  key.shadow.normalBias = 0.01;
  const pink = new THREE.PointLight('#ff3fb8', 13, 7);
  pink.position.set(-1.5, 1.2, -1.4);
  const teal = new THREE.PointLight('#28ffc4', 8, 7);
  teal.position.set(1.6, 0.4, -1.0);
  const touchLight = new THREE.PointLight('#d8fff0', 0, 4);
  touchLight.position.set(0.5, 1.5, 0.6);
  const face = new THREE.PointLight('#ffd2b0', 2.6, 4);
  face.position.set(-0.5, 1.7, 1.7);
  scene.add(key, key.target, pink, teal, touchLight, face, new THREE.AmbientLight('#1d4a55', 0.9));

  scene.add(motes({ count: 2200, box: [[-5, -1, -20], [5, 5.5, 8]], color: '#6dffd8', color2: '#ff9be0', size: 0.017, gain: 2.2, clock, seed: 14, drift: 0.4 }));
  for (let i = 0; i < 7; i++) {
    const ray = lightPlane({ size: [2.2, 13], color: '#1f9c96', gain: 0.4, clock, glsl: `float x=abs(p.x-.5)*2.;return .17*pow(1.-x,1.7)*smoothstep(0.,.5,p.y)*smoothstep(1.,.85,p.y)*(.35+.9*noise3(vec3(p.x*5.,${i}.,uTime*.35)));` });
    ray.position.set(-4 + i * 1.5, 4.2, -5 - (i % 3) * 2.5);
    ray.rotation.z = 0.32 - i * 0.05;
    scene.add(ray);
  }

  const gate = createGate({ radius: 1.5, position: [0, 2.3, -15], color: '#ffe2a8', clock });
  scene.add(gate.group);

  const path = cameraPath([
    [-1.9, -1.5, 0.25, 6.6, 0, 1.6, 0, 48, -0.18],
    [0, -1.35, 0.62, 3.9, 0.05, 1.5, 0, 46, -0.12],
    [2.2, 0.2, 1.25, 2.6, 0.13, 1.42, 0, 42, 0.0],
    [3.5, 0.6, 1.42, 3.1, 0.02, 1.5, -0.2, 46, 0.03],
    [4.8, 1.25, 1.95, 1.9, -0.05, 1.75, -1.4, 52, 0.09],
    [6.1, 0.7, 2.4, -3.2, 0, 2.3, -15, 58, 0.05],
    [7.5, 0, 2.3, -14.9, 0, 2.3, -27, 58, 0],
  ], { shake: 0.012 });

  const [hand, other, p] = [new THREE.Vector3(), new THREE.Vector3(), new THREE.Vector3()];
  return {
    name: 'Living deep',
    note: 'See how it all connects',
    scene,
    look: { exposure: 1.08, saturation: 1.06, contrast: 0.35, bloom: 0.32, bloomRadius: 0.66, threshold: 0.8, vignette: 0.36, blur: 0.8 },
    hero: 3.6,
    target: () => new THREE.Vector3(0, 1.4, 0),
    aim: path,
    focus: (t, camera) => lerp(camera.position.distanceTo(p.set(0, 1.45, 0.2)), 9, smooth(4.7, 5.7, t)),
    update(t, ambient) {
      clock.value = ambient;
      pulse.value = t < TOUCH ? -1 : t - TOUCH;
      const rise = Math.sin(ambient * 0.9) * 0.045;
      for (const { g, home, i } of jellies) {
        g.position.set(home[0] + Math.sin(ambient * 0.3 + i) * 0.25, home[1] + Math.sin(ambient * 0.42 * 6.283 + i * 1.7 * 6.283) * 0.03 * g.scale.x + Math.sin(ambient * 0.21 + i * 2) * 0.2, home[2]);
        g.rotation.set(Math.sin(ambient * 0.4 + i) * 0.2, 0, Math.cos(ambient * 0.35 + i * 2) * 0.22);
      }
      for (const { m, at, i } of things) {
        m.position.set(at.x + Math.sin(ambient * 0.6 + i * 1.3) * 0.025, at.y + Math.sin(ambient * 0.8 + i * 2.1) * 0.03, at.z);
        m.rotation.set(Math.sin(ambient * 0.5 + i) * 0.05, -at.x * 0.34 + Math.sin(ambient * 0.4 + i) * 0.06, Math.sin(ambient * 0.45 + i * 3) * 0.04);
        const on = smooth(wakes[i] - 0.05, wakes[i] + 0.25, t);
        m.lit = on * (0.08 + 0.5 * Math.exp(-Math.max(0, t - wakes[i]) * 1.8));
        m.fade = 0.5 + 0.5 * on;
        m.scale.setScalar(0.94 + 0.06 * on + 0.07 * on * Math.exp(-Math.max(0, t - wakes[i]) * 3));
      }
      for (const { mat, a, b, from } of threads) {
        mat.uniforms.uA.value.copy(things[a].m.position);
        mat.uniforms.uB.value.copy(things[b].m.position);
        mat.uniforms.uOn.value = smooth(from, from + 0.5, t);
      }
      const flash = t < TOUCH ? 0 : Math.exp(-(t - TOUCH) * 2.4);
      touchLight.intensity = flash * 1.1 + smooth(TOUCH, TOUCH + 0.6, t) * 0.5;
      const reach = smooth(1.2, TOUCH, t) * (1 - 0.35 * smooth(3.0, 3.9, t));
      hand.set(lerp(0.3, 0.38, reach), lerp(0.92, 1.33, reach), lerp(0.18, 0.33, reach));
      // The light runs out from her finger, and her other arm opens with it.
      const open = smooth(2.7, 4.0, t);
      other.set(...lerp3([-0.27, 0.8, 0.22], [-0.41, 1.14, 0.18], open));
      other.y += Math.sin(ambient * 1.3) * 0.035;
      other.x += Math.sin(ambient * 0.9) * 0.02;
      granny.root.position.set(0, 0.28 + rise, 0);
      granny.root.rotation.set(-0.1, 0.1 + Math.sin(ambient * 0.3) * 0.04, Math.sin(ambient * 0.5) * 0.035);
      hand.y -= 0.2;
      granny.pose({
        time: ambient, left: hand, right: other,
        leftHand: { palm: [-0.3, -0.35, 0.9], along: [0.3, 1, 0.25] },
        rightHand: { palm: lerp3([0.5, 0.7, 0.4], [0.15, 0.8, 0.6], open), along: lerp3([-0.2, 0, 0.9], [-0.9, 0.6 + Math.sin(ambient * 1.3 - 0.8) * 0.25, 0.35], open) },
        look: [lerp(0.4, lerp(0.75, -0.55, smooth(3.0, 3.8, t)), reach), lerp(1.4, lerp(1.25, 1.75, smooth(3.0, 3.8, t)), reach), 1.7], tilt: 0.05, wind: 0.028, float: 0.55,
      });
      burst.position.set(0.44, 1.5, 0.47);
      burst.material.uniforms.uK.value = flash;
      burst.scale.setScalar(0.6 + (1 - flash) * 1.2);
      gate.update(t, WORLD_SECONDS);
    },
  };
}
