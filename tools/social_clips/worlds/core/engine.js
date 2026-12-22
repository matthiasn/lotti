// From worlds to pixels: scene → depth of field → the next world through the
// gate → optional motion blur → bloom → grade.
import * as THREE from 'three';
import { FullScreenQuad } from 'three/addons/postprocessing/Pass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { lerp } from './util.js';

const VERT = 'varying vec2 vUv;void main(){vUv=uv;gl_Position=vec4(position.xy,1.,1.);}';
const quad = (uniforms, fragmentShader, extra = {}) =>
  new FullScreenQuad(
    new THREE.ShaderMaterial({ uniforms, vertexShader: VERT, fragmentShader, depthTest: false, depthWrite: false, ...extra }),
  );

export function createEngine(canvas) {
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, powerPreference: 'high-performance', preserveDrawingBuffer: true });
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFShadowMap;
  renderer.setClearColor(0x000000, 1);

  const hdr = { type: THREE.HalfFloatType, minFilter: THREE.LinearFilter, magFilter: THREE.LinearFilter };
  const raw = new THREE.WebGLRenderTarget(4, 4, { ...hdr, samples: 4, depthTexture: new THREE.DepthTexture(4, 4, THREE.UnsignedIntType) });
  const here = new THREE.WebGLRenderTarget(4, 4, { ...hdr, depthBuffer: false });
  const there = here.clone();
  const sum = here.clone();
  const bloom = new UnrealBloomPass(new THREE.Vector2(4, 4), 0.6, 0.6, 1);

  const lens = quad(
    { tColor: { value: raw.texture }, tDepth: { value: raw.depthTexture }, uPx: { value: new THREE.Vector2() }, uNear: { value: 0.05 }, uFar: { value: 400 }, uFocus: { value: 3 }, uBlur: { value: 1 } },
    /* glsl */ `
    uniform sampler2D tColor,tDepth;uniform vec2 uPx;uniform float uNear,uFar,uFocus,uBlur;varying vec2 vUv;
    float dist(vec2 uv){float z=texture2D(tDepth,uv).r*2.-1.;return 2.*uNear*uFar/(uFar+uNear-z*(uFar-uNear));}
    float coc(float d){return clamp(abs(1.-uFocus/d)*uBlur,0.,1.);}
    void main(){
      const float R=13.;
      float d0=dist(vUv),c0=coc(d0);
      // Turned a little per pixel, so the samples never show as a pattern.
      float turn=fract(52.9829*fract(dot(gl_FragCoord.xy,vec2(.06711,.00584))));
      vec4 s=texture2D(tColor,vUv);s.rgb=min(s.rgb,vec3(24.));float w=1.;
      for(int i=1;i<44;i++){
        float r=sqrt((float(i)+turn-.5)/44.),a=(float(i)+turn)*2.39996;
        vec2 uv=vUv+vec2(cos(a),sin(a))*r*R*uPx;
        float d=dist(uv),c=coc(d);
        // A sharp point behind must not smear over a blurred one, nor in front.
        float reach=d>d0?min(c,c0*1.2):c;
        float k=smoothstep(r-.12,r+.02,reach);
        s+=vec4(min(texture2D(tColor,uv).rgb,vec3(24.)),texture2D(tColor,uv).a)*k;w+=k;
      }
      gl_FragColor=s/w;
    }`,
  );
  const gate = quad(
    { tHere: { value: here.texture }, tThere: { value: there.texture }, uGain: { value: 1 }, uOpen: { value: 0 } },
    /* glsl */ `
    uniform sampler2D tHere,tThere;uniform float uGain,uOpen;varying vec2 vUv;
    // The gate wrote alpha 0: there, and only there, the next world shows.
    void main(){vec4 a=texture2D(tHere,vUv);gl_FragColor=vec4((a.rgb+texture2D(tThere,vUv).rgb*(1.-clamp(a.a,0.,1.))*uOpen)*uGain,1.);}`,
    { blending: THREE.CustomBlending, blendSrc: THREE.OneFactor, blendDst: THREE.OneFactor },
  );
  const grade = quad(
    { tMap: { value: null }, uExposure: { value: 1 }, uTime: { value: 0 }, uAspect: { value: 1 }, uVignette: { value: 0.3 }, uRush: { value: 0 }, uPunch: { value: new THREE.Vector2(1, 0) } },
    /* glsl */ `
    uniform sampler2D tMap;uniform float uExposure,uTime,uAspect,uVignette,uRush;uniform vec2 uPunch;varying vec2 vUv;
    vec3 aces(vec3 x){return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}
    float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
    void main(){
      vec2 c=vUv-.5;float r2=dot(c*vec2(min(uAspect,1.),min(1./uAspect,1.)),c);
      vec3 col=vec3(0.);
      float ca=.0011+uRush*.010;
      for(int i=0;i<4;i++){
        float k=float(i)/3.;vec2 o=c*r2*ca*8.;vec2 z=c*uRush*.05*k;
        col+=vec3(texture2D(tMap,vUv-o-z).r,texture2D(tMap,vUv-z).g,texture2D(tMap,vUv+o-z).b)*.25;
      }
      col*=uExposure*(1.-uVignette*smoothstep(.05,.62,dot(c,c)*1.6));
      col=aces(col);
      col=mix(vec3(dot(col,vec3(.2126,.7152,.0722))),col,uPunch.x);col=clamp(col,0.,1.);col=mix(col,col*col*(3.-2.*col),uPunch.y);
      col=mix(col*12.92,1.055*pow(col,vec3(1./2.4))-.055,step(.0031308,col));
      col+=(h(gl_FragCoord.xy+fract(uTime)*311.)-.5)*.018;
      gl_FragColor=vec4(col,1.);
    }`,
  );

  const camera = new THREE.PerspectiveCamera(45, 1, 0.05, 400);
  let [width, height] = [4, 4];

  function draw(shot, target) {
    const { world } = shot;
    world.update(shot.t, shot.ambient);
    shot.aim(camera);
    camera.aspect = width / height;
    // Keys are framed for landscape; portrait needs a wider lens to keep the sides.
    if (camera.aspect < 1) camera.fov = Math.min(88, camera.fov * 1.24);
    camera.updateProjectionMatrix();
    camera.updateMatrixWorld();
    renderer.setRenderTarget(raw);
    renderer.render(world.scene, camera);
    const u = lens.material.uniforms;
    u.uFocus.value = shot.focus ?? world.focus(shot.t, camera);
    u.uBlur.value = world.look.blur;
    renderer.setRenderTarget(target);
    lens.render(renderer);
  }

  return {
    renderer,
    resize(w, h, ratio = 1) {
      renderer.setPixelRatio(ratio);
      renderer.setSize(w, h, false);
      [width, height] = [Math.round(w * ratio), Math.round(h * ratio)];
      for (const rt of [raw, here, there, sum]) rt.setSize(width, height);
      bloom.setSize(width, height);
      // The blur is measured on a 1080 px picture, whatever the real size.
      const px = Math.min(width, height) / 1080;
      lens.material.uniforms.uPx.value.set(px / width, px / height);
      grade.material.uniforms.uAspect.value = w / h;
    },
    /** `frames` are moments of one exposure: one is a crisp frame, several are motion blur. */
    render(frames) {
      renderer.setRenderTarget(sum);
      renderer.clear();
      for (const { shot, next } of frames) {
        draw(shot, here);
        if (next) draw(next, there);
        gate.material.uniforms.uGain.value = 1 / frames.length;
        gate.material.uniforms.uOpen.value = next ? 1 : 0;
        renderer.setRenderTarget(sum);
        renderer.autoClear = false;
        gate.render(renderer);
        renderer.autoClear = true;
      }
      const { shot, next } = frames[frames.length - 1];
      const k = next ? shot.arrival : 0;
      const look = (key) => lerp(shot.world.look[key], next ? next.world.look[key] : 0, k);
      bloom.strength = look('bloom');
      bloom.radius = look('bloomRadius');
      bloom.threshold = look('threshold');
      bloom.render(renderer, null, sum, 0, false);
      const g = grade.material.uniforms;
      g.tMap.value = sum.texture;
      g.uExposure.value = look('exposure');
      g.uVignette.value = look('vignette');
      g.uPunch.value.set(look('saturation'), look('contrast'));
      g.uRush.value = shot.rush ?? 0;
      g.uTime.value = shot.ambient;
      renderer.setRenderTarget(null);
      grade.render(renderer);
    },
  };
}
