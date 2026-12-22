// Scenery shared by the four worlds: sky, gate, mirror floor, dust, light.
import * as THREE from 'three';
import { Reflector } from 'three/addons/objects/Reflector.js';
import { curve } from './timeline.js';
import { NOISE, rng, smooth } from './util.js';

const WORLD_VERT = 'varying vec3 vW;varying vec2 vUv;void main(){vUv=uv;vec4 w=modelMatrix*vec4(position,1.);vW=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;}';

/**
 * The sky is one GLSL function, `vec3 sky(vec3 d)`. It paints the dome, lights
 * the scene (as its environment) and is what the cards mirror, so all agree.
 */
export function addSky(scene, renderer, glsl, clock, { lights = [], intensity = 1 } = {}) {
  const dome = () =>
    new THREE.Mesh(
      new THREE.SphereGeometry(300, 48, 32),
      new THREE.ShaderMaterial({
        uniforms: { uTime: clock }, side: THREE.BackSide, depthWrite: false,
        vertexShader: 'varying vec3 vD;void main(){vD=position;vec4 p=projectionMatrix*mat4(mat3(modelViewMatrix))*vec4(position,1.);gl_Position=p.xyww;}',
        fragmentShader: `${NOISE}uniform float uTime;varying vec3 vD;${glsl}void main(){gl_FragColor=vec4(sky(normalize(vD)),1.);}`,
      }),
    );
  const probe = new THREE.Scene();
  probe.add(dome(), ...lights);
  const pmrem = new THREE.PMREMGenerator(renderer);
  scene.environment = pmrem.fromScene(probe, 0.02, 0.1, 1000).texture;
  scene.environmentIntensity = intensity;
  pmrem.dispose();
  const mesh = dome();
  mesh.frustumCulled = false;
  mesh.renderOrder = -10;
  scene.add(mesh);
}

/** A bright panel for the environment only: the softbox seen in glass and eyes. */
export function softbox(color, gain, [x, y, z], [w, h]) {
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ color: new THREE.Color(color).multiplyScalar(gain), side: THREE.DoubleSide }));
  m.position.set(x, y, z);
  m.lookAt(0, 0, 0);
  return m;
}

/**
 * The way out. Unseen until the last seconds; then a veil of light gathers and
 * tears open. The hole erases colour and alpha, and the engine shows the next
 * world wherever alpha is gone: a real hole, hidden by what is in front.
 */
export function createGate({ radius, position, color, clock, frame = null }) {
  const group = new THREE.Group();
  group.position.set(...position);
  const u = { uTime: clock, uOpen: { value: 0 }, uShow: { value: 0 }, uColor: { value: new THREE.Color(color) } };
  const disc = (order, blend, body) => {
    const m = new THREE.Mesh(
      new THREE.CircleGeometry(radius * 0.985, 96),
      new THREE.ShaderMaterial({
        uniforms: u, transparent: true, side: THREE.DoubleSide, blending: THREE.CustomBlending, ...blend, vertexShader: WORLD_VERT,
        fragmentShader: `${NOISE}uniform float uTime,uOpen,uShow;uniform vec3 uColor;varying vec2 vUv;
          void main(){
            vec2 p=(vUv-.5)*2.;float r=length(p),a=atan(p.y,p.x);
            float n=fbm(vec3(p*2.4+vec2(cos(a+r*3.-uTime*.6),sin(a+r*3.-uTime*.6)),uTime*.35));
            float tear=uOpen*1.35-r-(n-.5)*.35; // opens from the middle, ragged
            float hole=smoothstep(0.,.16,tear)*(1.-smoothstep(.95,1.,r)*.4);${body}}`,
      }),
    );
    m.renderOrder = order;
    group.add(m);
    return m;
  };
  const hole = disc(-2, { blendSrc: THREE.ZeroFactor, blendDst: THREE.OneMinusSrcAlphaFactor }, 'if(cameraPosition.y<0.)discard;gl_FragColor=vec4(0.,0.,0.,hole);'); // a mirror floor looks from below: no hole there
  const veil = disc(-1, { blendSrc: THREE.OneFactor, blendDst: THREE.OneMinusSrcAlphaFactor, blendSrcAlpha: THREE.ZeroFactor, blendDstAlpha: THREE.OneFactor, depthFunc: THREE.LessEqualDepth }, `
    float rim=smoothstep(.2,0.,abs(tear-.06))*step(.001,uOpen)*(1.-smoothstep(.85,1.,uOpen));
    float gather=uShow*(1.-hole);
    vec3 c=uColor*(pow(n,2.2)*1.5+smoothstep(.7,1.,r)*.45);
    gl_FragColor=vec4(c*gather+uColor*rim*1.6*uShow+uColor*smoothstep(.95,1.,r)*.4*uShow,gather*.92);`);
  const ring = frame ?? new THREE.Mesh(new THREE.TorusGeometry(radius, radius * 0.018, 20, 160), new THREE.MeshBasicMaterial({ color: new THREE.Color(color).multiplyScalar(1.6), transparent: true }));
  if (!frame) group.add(ring);
  return {
    group,
    /** `t` is the world's own time; the gate lives in the last three seconds. */
    update(t, seconds) {
      u.uShow.value = smooth(seconds - 3.1, seconds - 2.1, t);
      u.uOpen.value = smooth(seconds - 1.8, seconds - 0.85, t);
      hole.visible = u.uOpen.value > 0;
      veil.visible = u.uShow.value > 0.001;
      hole.material.depthWrite = veil.material.depthWrite = u.uShow.value > 0.6;
      if (!frame) {
        ring.material.opacity = u.uShow.value;
        ring.visible = veil.visible;
      }
    },
  };
}

/** Wet, polished ground: mirrors the world, broken up by `glsl` (vec3 base, float gloss). */
export function mirrorFloor({ size, resolution = 1024, clock, glsl, blur = 0.004 }) {
  const floor = new Reflector(new THREE.PlaneGeometry(...size), {
    textureWidth: resolution, textureHeight: resolution, multisample: 0, clipBias: 0.001,
    shader: {
      name: 'floor',
      uniforms: { color: { value: null }, tDiffuse: { value: null }, textureMatrix: { value: null }, uTime: { value: 0 } },
      vertexShader: 'uniform mat4 textureMatrix;varying vec4 vR;varying vec3 vW;void main(){vR=textureMatrix*vec4(position,1.);vec4 w=modelMatrix*vec4(position,1.);vW=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;}',
      fragmentShader: `${NOISE}uniform sampler2D tDiffuse;uniform float uTime;varying vec4 vR;varying vec3 vW;
        void ground(vec3 p,inout vec3 base,inout float gloss,inout vec2 bend){${glsl}}
        void main(){
          vec3 base=vec3(0.);float gloss=0.;vec2 bend=vec2(0.);ground(vW,base,gloss,bend);
          vec2 uv=vR.xy/vR.w+bend;vec3 m=vec3(0.);float w=0.;
          for(int i=0;i<10;i++){float a=float(i)*2.4,r=sqrt(float(i)/10.);
            m+=min(texture2D(tDiffuse,uv+vec2(cos(a),sin(a)*2.2)*r*${blur.toFixed(4)}).rgb,vec3(8.));w+=1.;}
          float f=pow(1.-clamp(normalize(cameraPosition-vW).y,0.,1.),4.);
          gl_FragColor=vec4(base+m/w*mix(gloss,1.,f*.75)*(gloss>0.?1.:0.),1.);
        }`,
    },
  });
  floor.material.uniforms.uTime = clock;
  floor.rotation.x = -Math.PI / 2;
  return floor;
}

/** Drifting specks of light. `flow` streams them along z and wraps them round. */
export function motes({ count, box, color, color2 = color, size = 0.03, gain = 2, clock, seed = 1, flow = 0, drift = 0.25 }) {
  const r = rng(seed);
  const [lo, hi] = box;
  const pos = new Float32Array(count * 3);
  const rnd = new Float32Array(count * 2);
  for (let i = 0; i < count; i++) {
    for (let a = 0; a < 3; a++) pos[i * 3 + a] = lo[a] + r() * (hi[a] - lo[a]);
    rnd.set([r(), r()], i * 2);
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  geo.setAttribute('aRnd', new THREE.BufferAttribute(rnd, 2));
  const mat = new THREE.ShaderMaterial({
    uniforms: { uTime: clock, uA: { value: new THREE.Color(color) }, uB: { value: new THREE.Color(color2) }, uHeight: { value: 1080 } },
    transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `uniform float uTime,uHeight;attribute vec2 aRnd;varying vec2 vR;varying float vF;
      void main(){vR=aRnd;vec3 p=position;float t=uTime;
        p+=vec3(sin(t*.31+aRnd.x*40.),sin(t*.23+aRnd.y*50.),cos(t*.27+aRnd.x*60.))*${drift.toFixed(3)};
        ${flow ? `float len=${(hi[2] - lo[2]).toFixed(3)};p.z=(${lo[2].toFixed(3)})+mod(p.z-(${lo[2].toFixed(3)})+t*${flow.toFixed(3)}*(.5+aRnd.y),len);` : ''}
        vec4 v=modelViewMatrix*vec4(p,1.);gl_Position=projectionMatrix*v;
        float s=${size.toFixed(4)}*(.35+aRnd.y*aRnd.y*1.6)*projectionMatrix[1][1]*uHeight*.5/-v.z;
        vF=min(1.,s/1.5)*smoothstep(.15,.9,-v.z);gl_PointSize=clamp(s,1.5,70.);}`,
    fragmentShader: `uniform float uTime;uniform vec3 uA,uB;varying vec2 vR;varying float vF;
      void main(){float d=length(gl_PointCoord-.5)*2.;float a=exp(-d*d*5.)*smoothstep(1.,.6,d);
        a*=.45+.55*sin(uTime*(1.+vR.x*2.)+vR.y*30.);gl_FragColor=vec4(mix(uA,uB,vR.x)*${gain.toFixed(2)},max(a,0.)*vF);}`,
  });
  const points = new THREE.Points(geo, mat);
  points.frustumCulled = false;
  points.renderOrder = 3;
  // A speck keeps its size whatever the picture's resolution.
  points.onBeforeRender = (renderer) => {
    const rt = renderer.getRenderTarget();
    if (rt) mat.uniforms.uHeight.value = rt.height;
  };
  return points;
}

/** A soft additive glow or light shaft on a plane; `glsl` returns its strength at `p` (0..1). */
export function lightPlane({ size, color, gain = 1, glsl, clock }) {
  const m = new THREE.Mesh(
    new THREE.PlaneGeometry(...size),
    new THREE.ShaderMaterial({
      uniforms: { uTime: clock, uColor: { value: new THREE.Color(color).multiplyScalar(gain) }, uK: { value: 1 } },
      transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending, vertexShader: WORLD_VERT,
      fragmentShader: `${NOISE}uniform float uTime,uK;uniform vec3 uColor;varying vec2 vUv;varying vec3 vW;float at(vec2 p){${glsl}}
        void main(){float a=at(vUv)*uK*smoothstep(.2,1.6,length(cameraPosition-vW));gl_FragColor=vec4(uColor,clamp(a,0.,1.));}`,
    }),
  );
  m.renderOrder = 2;
  return m;
}

/**
 * Camera keys `[t, x,y,z, lookX,lookY,lookZ, fov, roll]`, with a breath of handheld.
 * The last key stops 0.1 short of the gate: nearer than the camera's near plane
 * (0.05) the gate would be clipped, and the old world would flash up.
 */
export function cameraPath(keys, { offset = null, shake = 0.006 } = {}) {
  const at = curve(keys);
  const look = new THREE.Vector3();
  return (camera, t) => {
    const [x, y, z, lx, ly, lz, fov, roll] = at(t);
    const [ox, oy, oz] = offset ? offset(t) : [0, 0, 0];
    camera.position.set(x + ox + Math.sin(t * 1.7) * shake, y + oy + Math.sin(t * 2.3 + 1) * shake, z + oz);
    camera.up.set(Math.sin(roll), Math.cos(roll), 0);
    camera.lookAt(look.set(lx + ox, ly + oy, lz + oz));
    camera.fov = fov;
  };
}

/** Many copies of one shape; `place(i, dummy)` sets each and may return its colour. */
export function scatter(geo, mat, count, place) {
  const mesh = new THREE.InstancedMesh(geo, mat, count);
  const dummy = new THREE.Object3D();
  for (let i = 0; i < count; i++) {
    dummy.position.set(0, 0, 0);
    dummy.rotation.set(0, 0, 0);
    dummy.scale.set(1, 1, 1);
    const color = place(i, dummy);
    dummy.updateMatrix();
    mesh.setMatrixAt(i, dummy.matrix);
    if (color?.isColor) mesh.setColorAt(i, color);
  }
  mesh.frustumCulled = false;
  return mesh;
}
